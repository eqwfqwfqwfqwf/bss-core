#!/usr/bin/env python3
"""
Atlas BSS Offline Flight-Recorder Log Analyzer
Parses NDJSON (.jsonl) + meta.json telemetry sessions (from local disk or private bss-logs repo)
and generates a prioritized Markdown bug report covering tracebacks, ping-pong loops,
mob/boss timer mismatches, stalled quests, AutoProg failures, and silent no-ops.
"""

from __future__ import annotations

import argparse
import collections
import glob
import json
import os
import re
import sys
from pathlib import Path
from typing import Any


def load_session(target: Path) -> tuple[dict[str, Any], list[dict[str, Any]], int]:
    meta: dict[str, Any] = {}
    events: list[dict[str, Any]] = []
    malformed = 0

    if target.is_file():
        files = [target]
    elif target.is_dir():
        meta_path = target / "meta.json"
        if meta_path.is_file():
            try:
                meta = json.loads(meta_path.read_text(encoding="utf-8"))
            except Exception:
                meta = {}
        files = sorted(target.glob("*.jsonl"))
    else:
        raise FileNotFoundError(f"Path not found: {target}")

    for fp in files:
        with fp.open("r", encoding="utf-8", errors="replace") as fh:
            for raw in fh:
                line = raw.strip()
                if not line:
                    continue
                try:
                    ev = json.loads(line)
                except json.JSONDecodeError:
                    malformed += 1
                    continue
                if isinstance(ev, dict):
                    events.append(ev)
                    if ev.get("kind") == "meta" and isinstance(ev.get("data"), dict) and not meta:
                        meta = ev["data"]

    events.sort(key=lambda e: (float(e.get("up") or 0.0), str(e.get("t") or "")))
    return meta, events, malformed


def norm_sig(text: str) -> str:
    s = re.sub(r"\b\d+(?:\.\d+)?\b", "#", str(text or ""))
    return s.strip()[:140]


def fmt_dur(sec: float) -> str:
    sec = max(0.0, float(sec))
    h = int(sec // 3600)
    m = int((sec % 3600) // 60)
    s = int(sec % 60)
    if h > 0:
        return f"{h}h {m:02d}m {s:02d}s"
    if m > 0:
        return f"{m}m {s:02d}s"
    return f"{s}s"


def analyze(meta: dict[str, Any], events: list[dict[str, Any]], malformed: int) -> str:
    lines: list[str] = []
    sid = meta.get("sessionId") or (events[0].get("sid") if events else "unknown")
    build_tag = meta.get("buildTag") or "unknown"
    executor = meta.get("executor") or "unknown"
    clock_skew = meta.get("clockSkewSec")

    ups = [float(e["up"]) for e in events if isinstance(e.get("up"), (int, float))]
    dur_sec = (max(ups) - min(ups)) if len(ups) >= 2 else 0.0

    snapshots = [e for e in events if e.get("kind") == "snapshot" and isinstance(e.get("data"), dict)]
    last_snap = snapshots[-1]["data"] if snapshots else {}
    farm_tel = last_snap.get("farmTel") if isinstance(last_snap.get("farmTel"), dict) else {}

    lines.append(f"# Atlas BSS Telemetry Bug Report — `{sid}`")
    lines.append("")
    lines.append("## 1. Session Overview")
    lines.append(f"- **Build Tag:** `{build_tag}` | **Executor:** `{executor}`")
    lines.append(f"- **Events:** `{len(events)}` (malformed lines skipped: `{malformed}`) | **Span:** `{fmt_dur(dur_sec)}`")
    if clock_skew is not None:
        lines.append(f"- **Server-Local Clock Skew (`GetServerTimeNow - os.time`):** `{clock_skew}s`")
    if farm_tel:
        lines.append(
            f"- **Time Split:** Field `{farm_tel.get('fieldPct', '?')}%` | "
            f"Travel `{farm_tel.get('travelPct', '?')}%` | "
            f"Convert `{farm_tel.get('convertPct', '?')}%` | "
            f"Pollen/s `{farm_tel.get('pollenRate', '?')}` | "
            f"Stuck Aborts `{farm_tel.get('stuckAborts', 0)}`"
        )
    if last_snap:
        lines.append(
            f"- **Last State:** Field=`{last_snap.get('curField')}` | Bees=`{last_snap.get('beeCount')}` | "
            f"Bag=`{last_snap.get('bagPct')}%` | AutoFarm=`{last_snap.get('autofarmOn')}` | "
            f"AutoQuest=`{last_snap.get('autoquestOn')}` | AutoProg=`{last_snap.get('autoprogOn')}`"
        )
        if last_snap.get("toysDiag") or last_snap.get("plantersDiag"):
            lines.append(
                f"- **Schedulers Diag:** toys=`{json.dumps(last_snap.get('toysDiag'), ensure_ascii=False)}` | "
                f"planters=`{json.dumps(last_snap.get('plantersDiag'), ensure_ascii=False)}`"
            )
    lines.append("")

    # 2. Manual bug marks
    marks = [e for e in events if e.get("kind") == "user_bug_mark"]
    lines.append(f"## 2. Manual Bug Markers ({len(marks)})")
    if not marks:
        lines.append("- None recorded.")
    else:
        for idx, mk in enumerate(marks, 1):
            m_up = float(mk.get("up") or 0.0)
            m_data = mk.get("data") or {}
            lines.append(f"### Marker #{idx} at `{mk.get('t')}` (uptime `{m_up:.1f}s`) — {m_data.get('note', '')}")
            snap = m_data.get("snapshot") or {}
            lines.append(
                f"- Field: `{snap.get('curField')}` (raw=`{snap.get('rawField')}`) | "
                f"t1=`{snap.get('task1')}` t2=`{snap.get('task2')}` | bag=`{snap.get('bagPct')}%`"
            )
            nearby = [
                e for e in events
                if e is not mk
                and isinstance(e.get("up"), (int, float))
                and abs(float(e["up"]) - m_up) <= 30.0
                and e.get("kind") not in ("snapshot", "meta")
            ]
            if nearby:
                lines.append("- **Context (±30s):**")
                for ne in nearby[-12:]:
                    lines.append(f"  - `+{float(ne['up']) - m_up:+.1f}s` [{ne.get('sev')}] `{ne.get('kind')}`: `{json.dumps(ne.get('data'), ensure_ascii=False)[:180]}`")
    lines.append("")

    # 3. Hard errors & stack traces
    err_groups: dict[str, dict[str, Any]] = {}
    for e in events:
        k = e.get("kind")
        if k not in ("err", "csc_timeout", "console_error"):
            continue
        d = e.get("data") or {}
        src = d.get("source") or k
        msg = d.get("message") or d.get("msg") or d.get("fn") or str(d)
        sig = f"{src} :: {norm_sig(msg)}"
        suppressed = int(d.get("prevSuppressed") or 0)
        g = err_groups.get(sig)
        if not g:
            g = {
                "count": 0,
                "first": e.get("t"),
                "last": e.get("t"),
                "source": src,
                "message": msg,
                "traceback": d.get("traceback"),
                "task1": d.get("task1"),
                "field": d.get("field"),
            }
            err_groups[sig] = g
        g["count"] += 1 + suppressed
        g["last"] = e.get("t")
        if d.get("traceback") and not g.get("traceback"):
            g["traceback"] = d["traceback"]

    lines.append(f"## 3. Hard Errors & Stack Traces ({len(err_groups)} unique)")
    if not err_groups:
        lines.append("- None recorded.")
    else:
        def _is_roblox_internal(g: dict[str, Any]) -> bool:
            if g.get("source") != "LogService":
                return False
            m = str(g.get("message") or "")
            return (
                "ReplicatedStorage." in m
                or "SurfaceAppearance" in m
                or "PBR textures may not be visible" in m
            )

        atlas_errs = [g for g in err_groups.values() if not _is_roblox_internal(g)]
        rbx_errs = [g for g in err_groups.values() if _is_roblox_internal(g)]

        def _emit_err_group(g: dict[str, Any]) -> None:
            lines.append(
                f"- **[{g['count']}x]** `{g['source']}` (field=`{g['field']}`, t1=`{g['task1']}`, `{g['first']}`..`{g['last']}`): `{g['message']}`"
            )
            if g.get("traceback"):
                tb_lines = str(g["traceback"]).splitlines()[:10]
                lines.append("  ```text")
                for tl in tb_lines:
                    lines.append("  " + tl)
                lines.append("  ```")

        if atlas_errs:
            lines.append(f"### Atlas Script Errors ({len(atlas_errs)})")
            for g in sorted(atlas_errs, key=lambda x: -x["count"]):
                _emit_err_group(g)
        else:
            lines.append("- **Atlas Script Errors:** None recorded.")
        if rbx_errs:
            lines.append(f"### Roblox/BSS Internal LogService Errors ({len(rbx_errs)})")
            for g in sorted(rbx_errs, key=lambda x: -x["count"]):
                _emit_err_group(g)
    lines.append("")

    # 4. Mob & Boss timer mismatches
    mob_stats: dict[str, dict[str, Any]] = collections.defaultdict(
        lambda: {"kills": 0, "no_aggro": 0, "real_cd_hits": 0, "true_misses": 0, "skips": 0, "sample_diag": None, "last_dist": None}
    )
    for e in events:
        k = e.get("kind")
        d = e.get("data") or {}
        if k == "mob_kill":
            for sp in d.get("spawners") or []:
                mob_stats[str(sp)]["kills"] += 1
        elif k == "mob_no_aggro":
            sp = str(d.get("spawner") or "unknown")
            st = mob_stats[sp]
            st["no_aggro"] += 1 + int(d.get("prevSuppressed") or 0)
            if d.get("realRem"):
                st["real_cd_hits"] += 1
            else:
                st["true_misses"] += 1
            if d.get("dist") is not None:
                st["last_dist"] = d["dist"]
            if d.get("diag"):
                st["sample_diag"] = d["diag"]
        elif k == "boss_missing":
            sp = str(d.get("spawner") or d.get("boss") or "unknown")
            st = mob_stats[sp]
            st["no_aggro"] += 1 + int(d.get("prevSuppressed") or 0)
            if d.get("fromServerCd"):
                st["real_cd_hits"] += 1
            else:
                st["true_misses"] += 1
            if d.get("diag"):
                st["sample_diag"] = d["diag"]
        elif k == "boss_kill":
            sp = str(d.get("spawner") or d.get("boss") or "unknown")
            mob_stats[sp]["kills"] += 1
        elif k == "quest_mob_skip":
            sp = str(d.get("spawner") or "unknown")
            mob_stats[sp]["skips"] += 1

    lines.append(f"## 4. Mob & Boss Timer Diagnostics ({len(mob_stats)} spawners touched)")
    if not mob_stats:
        lines.append("- No mob/boss events recorded.")
    else:
        lines.append("| Spawner | Kills | No-Aggro/Missing | On-CD Caught | True Miss | Stale-Cache Skips | Last Dist |")
        lines.append("|---|---:|---:|---:|---:|---:|---:|")
        for sp, st in sorted(mob_stats.items(), key=lambda kv: (-kv[1]["no_aggro"], kv[0])):
            lines.append(
                f"| `{sp}` | {st['kills']} | {st['no_aggro']} | {st['real_cd_hits']} | "
                f"{st['true_misses']} | {st['skips']} | {st['last_dist'] if st['last_dist'] is not None else '-'} |"
            )
        diags = [(sp, st["sample_diag"]) for sp, st in mob_stats.items() if st["sample_diag"]]
        if diags:
            lines.append("")
            lines.append("**Sample Live Spawner Diagnostics:**")
            for sp, dg in diags[:12]:
                lines.append(f"- `{sp}`: `{dg}`")
    lines.append("")

    # 5. Ping-pong loops, bounces & stalls
    anomalies = [e for e in events if e.get("kind") == "anomaly"]
    ping_pongs = [e for e in anomalies if (e.get("data") or {}).get("type") == "ping_pong"]
    bounces = [e for e in events if e.get("kind") == "anti_bounce"]
    stalls = [e for e in events if e.get("kind") == "stall_diag"]
    stucks = [e for e in events if e.get("kind") == "move_stuck"]
    mob_trav_fails = [e for e in events if e.get("kind") == "mob_travel_fail"]
    frozens = [e for e in events if e.get("kind") == "player_frozen_cleared"]

    lines.append(
        f"## 5. Loops, Bounces & Stalls (ping_pong={len(ping_pongs)}, anti_bounce={len(bounces)}, stall_diag={len(stalls)}, move_stuck={len(stucks)}, mob_travel_fail={len(mob_trav_fails)}, frozen={len(frozens)})"
    )
    if bounces:
        by_int = collections.Counter(
            f"{(e.get('data') or {}).get('field')} <- {(e.get('data') or {}).get('interrupter')}" for e in bounces
        )
        lines.append("- **Top Field Bounces:** " + ", ".join(f"`{k}` ({v}x)" for k, v in by_int.most_common(6)))
    if ping_pongs:
        for pp in ping_pongs[:5]:
            d = pp.get("data") or {}
            seq = " -> ".join(f"{it.get('name')}({it.get('res')})" for it in (d.get("recent") or [])[-10:])
            lines.append(f"- **Ping-Pong at `{pp.get('t')}`** ({d.get('switches')} switches/{d.get('windowSec')}s): `{seq}`")
    if stalls:
        by_stall = collections.Counter(
            f"{(e.get('data') or {}).get('t1')}/{(e.get('data') or {}).get('t2')}@{((e.get('data') or {}).get('field'))}"
            for e in stalls
        )
        lines.append("- **Top StallDiag Hotspots:** " + ", ".join(f"`{k}` ({v}x)" for k, v in by_stall.most_common(6)))
    if stucks:
        by_st = collections.Counter(
            f"{(e.get('data') or {}).get('field')}({(e.get('data') or {}).get('task1')})" for e in stucks
        )
        lines.append("- **Movement Stuck Hotspots:** " + ", ".join(f"`{k}` ({v}x)" for k, v in by_st.most_common(6)))
    if mob_trav_fails:
        by_mt = collections.Counter(
            f"{(e.get('data') or {}).get('field')}[{(e.get('data') or {}).get('caller')}]" for e in mob_trav_fails
        )
        lines.append("- **Mob Field Travel Failures:** " + ", ".join(f"`{k}` ({v}x)" for k, v in by_mt.most_common(6)))
    if frozens:
        lines.append(f"- **PlayerFrozen Recoveries:** `{len(frozens)}`")
    if not (bounces or ping_pongs or stalls or stucks or mob_trav_fails or frozens):
        lines.append("- None recorded.")
    lines.append("")

    # 6. Stalled quests, dialogs, AutoProg, convert no-ops & console warnings
    q_stalls = [e for e in anomalies if (e.get("data") or {}).get("type") == "quest_stalled"]
    ap_stalls = [e for e in anomalies if (e.get("data") or {}).get("type") == "autoprog_stalled"]
    conv_noops = [e for e in anomalies if (e.get("data") or {}).get("type") == "convert_noop"]
    q_fails = [e for e in events if e.get("kind") in ("quest_dialog_fail", "quest_claim_fail", "quest_dialog_stalled")]
    ap_fails = [e for e in events if e.get("kind") == "autoprog_fail"]
    c_warns = [e for e in events if e.get("kind") == "console_warn"]
    jb_throws = [e for e in events if e.get("kind") == "share_beans_throw"]
    jb_skips = [e for e in events if e.get("kind") == "share_beans_skip"]
    conv_cancels = [
        e for e in events
        if e.get("kind") == "convert_result" and (e.get("data") or {}).get("cancelled") is True
    ]

    lines.append("## 6. Silent Feature Failures (Quests, AutoProg, Convert, Console Warnings)")
    any_silent = False
    if jb_throws or jb_skips:
        any_silent = True
        if jb_throws:
            by_jb = collections.Counter(f"{(e.get('data') or {}).get('field')}({(e.get('data') or {}).get('playerCount', '?')}p)" for e in jb_throws)
            lines.append(
                f"- **Share Jelly Beans Throws ({len(jb_throws)}):** "
                + ", ".join(f"`{k}` ({v}x)" for k, v in by_jb.most_common(6))
            )
        if jb_skips:
            by_jbs = collections.Counter(f"{(e.get('data') or {}).get('reason')}" for e in jb_skips)
            lines.append(
                f"- **Share Jelly Beans Skips ({len(jb_skips)}):** "
                + ", ".join(f"`{k}` ({v}x)" for k, v in by_jbs.most_common(6))
            )
    if q_stalls:
        any_silent = True
        qs_agg: dict[tuple[str, tuple[str, ...]], dict[str, Any]] = {}
        for qs in q_stalls:
            d = qs.get("data") or {}
            q_name = str(d.get("quest") or "?")
            left_list = [str(x) for x in (d.get("left") or [])]
            key = (q_name, tuple(left_list))
            sec = float(d.get("stalledSec") or 0)
            rec = qs_agg.get(key)
            if rec is None:
                qs_agg[key] = {
                    "quest": q_name,
                    "pct": d.get("pct"),
                    "maxSec": sec,
                    "count": 1,
                    "field": d.get("curField"),
                    "left": left_list,
                }
            else:
                rec["count"] += 1
                if sec > rec["maxSec"]:
                    rec["maxSec"] = sec
                rec["pct"] = d.get("pct")
                rec["field"] = d.get("curField")
        for rec in sorted(qs_agg.values(), key=lambda r: (-r["maxSec"], -r["count"]))[:20]:
            cnt_tag = f", {rec['count']}x" if rec["count"] > 1 else ""
            lines.append(
                f"- **Quest Stalled:** `{rec['quest']}` ({rec['pct']}% for {fmt_dur(rec['maxSec'])}{cnt_tag}) "
                f"| field=`{rec['field']}` | left=`{rec['left']}`"
            )
    if conv_cancels:
        any_silent = True
        by_cc = collections.Counter(
            f"{(e.get('data') or {}).get('mode')}:{(e.get('data') or {}).get('cancelBy') or 'unknown'}"
            for e in conv_cancels
        )
        lines.append(
            f"- **Cancelled Converts ({len(conv_cancels)}):** "
            + ", ".join(f"`{k}` ({v}x)" for k, v in by_cc.most_common(6))
        )
    if q_fails:
        any_silent = True
        by_qf = collections.Counter(f"{e.get('kind')}:{(e.get('data') or {}).get('npc')}:{(e.get('data') or {}).get('reason') or (e.get('data') or {}).get('fails')}" for e in q_fails)
        lines.append("- **Quest Claim/Dialog Failures:** " + ", ".join(f"`{k}` ({v}x)" for k, v in by_qf.most_common(8)))
    if ap_stalls:
        any_silent = True
        for ap in ap_stalls:
            d = ap.get("data") or {}
            lines.append(
                f"- **AutoProg Stalled:** goal=`{d.get('goal')}` (affordable streak={d.get('streak')}, tier={d.get('tier')}, lastFail=`{d.get('lastFail')}`)"
            )
    if ap_fails:
        any_silent = True
        by_af = collections.Counter(
            f"{(e.get('data') or {}).get('action')}:{(e.get('data') or {}).get('item')}@{(e.get('data') or {}).get('shop')}({(e.get('data') or {}).get('reason') or (e.get('data') or {}).get('buyRes')})"
            for e in ap_fails
        )
        lines.append("- **AutoProg Action Failures:** " + ", ".join(f"`{k}` ({v}x)" for k, v in by_af.most_common(8)))
    if conv_noops:
        any_silent = True
        for cn in conv_noops[:6]:
            d = cn.get("data") or {}
            lines.append(
                f"- **Convert No-Op at `{cn.get('t')}`:** mode=`{d.get('mode')}` dur=`{d.get('dur')}s` bag `{d.get('startPct')}% -> {d.get('endPct')}%` (cancelled=`{d.get('cancelled')}`)"
            )
    if c_warns:
        any_silent = True
        by_cw = collections.Counter(norm_sig((e.get("data") or {}).get("msg", "")) for e in c_warns)
        lines.append("- **Top Console Warnings:** " + "; ".join(f"`{k}` ({v}x)" for k, v in by_cw.most_common(8)))
    if last_snap and isinstance(last_snap.get("quests"), list) and last_snap["quests"]:
        first_snap = snapshots[0]["data"] if snapshots else {}
        first_q_map = {}
        for fq in (first_snap.get("quests") or []):
            if isinstance(fq, dict) and fq.get("title"):
                first_q_map[fq["title"]] = fq.get("pct")
        lines.append("")
        lines.append("### Quest Progress Delta (First → Last Snapshot)")
        lines.append("| NPC | Quest | Tracked | Start % | End % | Delta | Remaining |")
        lines.append("|---|---|---|---:|---:|---:|---|")
        for q in last_snap["quests"]:
            title = q.get("title") or "?"
            end_p = q.get("pct")
            st_p = first_q_map.get(title)
            delta_s = f"{(end_p - st_p):+.1f}%" if isinstance(end_p, (int, float)) and isinstance(st_p, (int, float)) else "-"
            tr_s = "yes" if q.get("tracked", True) else "off"
            left_s = ", ".join(str(x) for x in (q.get("left") or [])[:3])
            lines.append(f"| `{q.get('npc') or '?'}` | `{title}` | {tr_s} | {st_p if st_p is not None else '-'}% | {end_p if end_p is not None else '-'}% | {delta_s} | `{left_s}` |")
    if not any_silent:
        lines.append("- None recorded.")
    lines.append("")

    # 7. Task duration summary
    task_totals: dict[str, list[float]] = collections.defaultdict(list)
    for e in events:
        if e.get("kind") == "task":
            d = e.get("data") or {}
            dur = d.get("dur")
            if isinstance(dur, (int, float)):
                task_totals[str(d.get("name") or "unknown")].append(float(dur))
    lines.append("## 7. Top Non-Steady Tasks by Total Time")
    if not task_totals:
        lines.append("- No slow/non-farm task transitions recorded.")
    else:
        lines.append("| Task | Runs | Total Time | Avg | Max |")
        lines.append("|---|---:|---:|---:|---:|")
        ranked = sorted(task_totals.items(), key=lambda kv: -sum(kv[1]))[:10]
        for tname, durs in ranked:
            tot = sum(durs)
            lines.append(f"| `{tname}` | {len(durs)} | {fmt_dur(tot)} | {tot / len(durs):.2f}s | {max(durs):.2f}s |")
    lines.append("")

    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Analyze Atlas BSS NDJSON telemetry session logs.")
    parser.add_argument("path", help="Path to session folder (with meta.json / *.jsonl) or a single .jsonl file")
    parser.add_argument("--out", "-o", help="Optional output Markdown file path")
    args = parser.parse_args()

    target = Path(args.path)
    meta, events, malformed = load_session(target)
    report = analyze(meta, events, malformed)

    if args.out:
        out_path = Path(args.out)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(report, encoding="utf-8")
        print(f"Wrote report to {out_path} ({len(events)} events)")
    else:
        sys.stdout.write(report)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
