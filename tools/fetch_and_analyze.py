#!/usr/bin/env python3
"""
Fetch Atlas BSS telemetry sessions from the private GitHub repository (via authenticated `gh` CLI)
and immediately run tools/analyze_logs.py on the selected (or latest) session.
"""

from __future__ import annotations

import argparse
import base64
import json
import subprocess
import sys
from pathlib import Path
from typing import Any

SCRIPT_DIR = Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parent
DEFAULT_CACHE = REPO_ROOT / ".telemetry_cache"


def gh_api_json(endpoint: str) -> tuple[int, Any, str]:
    proc = subprocess.run(
        ["gh", "api", endpoint],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    if proc.returncode != 0:
        return proc.returncode, None, (proc.stderr or proc.stdout).strip()
    try:
        return 0, json.loads(proc.stdout), ""
    except json.JSONDecodeError as exc:
        return 1, None, f"Invalid JSON from gh api: {exc}"


def list_remote_sessions(repo: str) -> list[tuple[str, str, str]]:
    rc, dates, err = gh_api_json(f"repos/{repo}/contents/sessions")
    if rc != 0:
        if "404" in err or "Not Found" in err:
            return []
        raise RuntimeError(f"Failed to list sessions in {repo}: {err}")
    if not isinstance(dates, list):
        return []

    found: list[tuple[str, str, str]] = []
    for d_item in dates:
        if not isinstance(d_item, dict) or d_item.get("type") != "dir":
            continue
        date_name = str(d_item.get("name") or "")
        rc2, s_list, _ = gh_api_json(f"repos/{repo}/contents/sessions/{date_name}")
        if rc2 != 0 or not isinstance(s_list, list):
            continue
        for s_item in s_list:
            if isinstance(s_item, dict) and s_item.get("type") == "dir":
                sid = str(s_item.get("name") or "")
                found.append((date_name, sid, f"sessions/{date_name}/{sid}"))
    found.sort(key=lambda t: (t[0], t[1]))
    return found


def download_session(repo: str, remote_dir: str, local_dir: Path) -> int:
    local_dir.mkdir(parents=True, exist_ok=True)
    rc, entries, err = gh_api_json(f"repos/{repo}/contents/{remote_dir}")
    if rc != 0 or not isinstance(entries, list):
        raise RuntimeError(f"Failed to list {remote_dir}: {err}")

    downloaded = 0
    for item in entries:
        if not isinstance(item, dict) or item.get("type") != "file":
            continue
        name = str(item.get("name") or "")
        if not (name.endswith(".jsonl") or name == "meta.json"):
            continue
        dest = local_dir / name
        expected_size = int(item.get("size") or 0)
        # Chunks are immutable; skip re-downloading if already cached with matching size
        if dest.is_file() and expected_size > 0 and dest.stat().st_size == expected_size:
            continue
        rc_f, file_obj, err_f = gh_api_json(f"repos/{repo}/contents/{remote_dir}/{name}")
        if rc_f != 0 or not isinstance(file_obj, dict):
            print(f"[warn] Skipping {name}: {err_f}", file=sys.stderr)
            continue
        b64 = str(file_obj.get("content") or "")
        if b64:
            raw = base64.b64decode(b64)
            dest.write_bytes(raw)
            downloaded += 1
    return downloaded


def main() -> int:
    parser = argparse.ArgumentParser(description="Fetch & analyze Atlas BSS telemetry logs from private GitHub repo.")
    parser.add_argument("--repo", default="eqwfqwfqwfqwf/bss-logs", help="Private GitHub repository (owner/repo)")
    parser.add_argument("--list", action="store_true", help="List available sessions and exit")
    parser.add_argument("--session", default="latest", help="Session ID (or substring) to analyze, default: latest")
    parser.add_argument("--cache-dir", default=str(DEFAULT_CACHE), help="Local cache folder for downloaded logs")
    parser.add_argument("--out", "-o", help="Optional output Markdown report path")
    args = parser.parse_args()

    sessions = list_remote_sessions(args.repo)
    if args.list:
        if not sessions:
            print(f"No telemetry sessions found in {args.repo} yet.")
            return 0
        for d, sid, path in sessions:
            print(f"{d}  {sid}  ({path})")
        return 0

    if not sessions:
        print(f"No telemetry sessions found in {args.repo} yet.")
        return 0

    chosen = None
    if args.session == "latest":
        chosen = sessions[-1]
    else:
        for item in reversed(sessions):
            if args.session == item[1] or args.session in item[1]:
                chosen = item
                break
    if not chosen:
        print(f"Session matching '{args.session}' not found in {args.repo}.", file=sys.stderr)
        return 2

    date_str, sid, remote_dir = chosen
    local_dir = Path(args.cache_dir) / sid
    dl_count = download_session(args.repo, remote_dir, local_dir)
    print(f"[fetch] Session {sid} ({date_str}): downloaded {dl_count} new file(s) -> {local_dir}", file=sys.stderr)

    # Import sibling analyzer directly
    sys.path.insert(0, str(SCRIPT_DIR))
    import analyze_logs  # type: ignore

    meta, events, malformed = analyze_logs.load_session(local_dir)
    report = analyze_logs.analyze(meta, events, malformed)

    report_path = Path(args.out) if args.out else (local_dir / "report.md")
    report_path.write_text(report, encoding="utf-8")
    sys.stdout.write(report)
    print(f"\n[saved] {report_path}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
