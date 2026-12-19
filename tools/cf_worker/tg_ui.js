// Atlas BSS :: Cloudflare Worker Telegram Inline UI Renderer (Bot API 9.4)
// 100% unified native Telegram iOS icon set from `tgiosicons` (visually verified from contact sheets).
// Compact, logical 6-row Home layout, zero duplicate rows, zero truncated buttons, 100% inline editMessageText.

export const EMOJI = {
  deck:       { id: "6035162669948867129", fb: "🔮" }, // #5   Command Hub (Header)
  crown:      { id: "5805553606635559688", fb: "👑" }, // #382 Crown (Main Account)
  bot:        { id: "6030400221232501136", fb: "🤖" }, // #70  Robot (Twink / Scout)
  solo:       { id: "6035084557378654059", fb: "👤" }, // #185 Single User (Solo)
  users:      { id: "6032609071373226027", fb: "👥" }, // #191 Group (All Accounts)
  verified:   { id: "5938252440926163756", fb: "✅" }, // #398 Verified Badge (Online)
  moon:       { id: "5938342819922973434", fb: "🌙" }, // #272 Moon (Offline)
  play:       { id: "5773626993010546707", fb: "🟢" }, // #61  Play Circle (Resume)
  power:      { id: "6030537007350944596", fb: "🔴" }, // #93  Power Shield (Pause)
  ok:         { id: "5774022692642492953", fb: "✅" }, // #64  Check Circle (Toggle ON)
  off:        { id: "5774077015388852135", fb: "❌" }, // #63  Cross Circle (Toggle OFF)
  alert:      { id: "6030563507299160824", fb: "🚨" }, // #60  Exclamation Circle (Warning)
  thumb:      { id: "6041720006973067267", fb: "👍" }, // #224 Thumbs Up (Notice)
  autohop:    { id: "5769248574499983619", fb: "⚡" }, // #266 Cycle Lightning (AutoHop)
  jump:       { id: "5904650558127478452", fb: "🚀" }, // #243 Navigation Arrow (Hop Now)
  sparkle:    { id: "5890925363067886150", fb: "✨" }, // #363 Sparkles (Autofarm)
  pin:        { id: "6042011682497106307", fb: "📍" }, // #241 Location Pin (Field Picker)
  convert:    { id: "5902206159095339799", fb: "💱" }, // #344 Convert Coin Arrows (Convert)
  combat:     { id: "6032949275732742941", fb: "🎯" }, // #197 Target Reticle (Combat)
  quest:      { id: "6030425896546996257", fb: "🔖" }, // #71  Bookmark (AutoQuests)
  prog:       { id: "6028205772117118673", fb: "📈" }, // #65  Level-Up Badge (AutoProg)
  world:      { id: "5776233299424843260", fb: "🌐" }, // #333 Globe (World / Planters / Toys)
  speed:      { id: "6030537810509828330", fb: "🔋" }, // #359 Speedometer (Move & Anti-Lag / Bag)
  gear:       { id: "6032742198179532882", fb: "🔧" }, // #8   Gear (Settings)
  sliders:    { id: "5776424837786374634", fb: "🔧" }, // #14  Sliders (Settings Hub Header)
  folder:     { id: "6039630677182254664", fb: "📁" }, // #96  Folder (Configs / Preset)
  folderOk:   { id: "6039348811363520645", fb: "📂" }, // #99  Folder Check (Active Preset)
  folderPlus: { id: "5805648413743651862", fb: "➕" }, // #385 Folder+ (New Preset)
  save:       { id: "6032745346390560408", fb: "💾" }, // #87  Save Box (Save Config)
  userOk:     { id: "5891207662678317861", fb: "👤" }, // #189 User Check (Personal Profile)
  list:       { id: "5766994197705921104", fb: "📋" }, // #23  List (Room Log)
  chart:      { id: "5936143551854285132", fb: "📊" }, // #332 Bar Chart (Report / Stats)
  refresh:    { id: "6030657343744644592", fb: "🔄" }, // #27  Refresh Arrows (Refresh)
  home:       { id: "5938537205847822613", fb: "🏠" }, // #245 House (Home)
  back:       { id: "5960671702059848143", fb: "🔙" }, // #26  Left Arrow (Back)
  edit:       { id: "6039614175917903752", fb: "📝" }, // #30  Pencil (Cycle / Edit)
  trash:      { id: "6039522349517115015", fb: "🔥" }, // #76  Trash Bin (Reset)
  gift:       { id: "6032644646587338669", fb: "🎁" }, // #201 Gift Box (Sprout Drops)
  wallet:     { id: "5769126056262898415", fb: "💼" }, // #357 Wallet (Honey Balance)
  pulse:      { id: "6044117517847236354", fb: "📡" }, // #291 Live Pulse (Room Status)
  timer:      { id: "6037268453759389862", fb: "⏳" }, // #139 Stopwatch (Period / Time)
  diamond:    { id: "6037083366438737901", fb: "💎" }, // #338 Diamond (Sprouts Popped)
  star:       { id: "6034923938486684992", fb: "⭐" }, // #203 Star (Session Summary)
  tg:         { id: "6028346797368283073", fb: "🚀" }, // #0   Telegram Plane
};

export function em(key) {
  const e = EMOJI[key];
  if (!e) return "";
  return `<tg-emoji emoji-id="${e.id}">${e.fb}</tg-emoji>`;
}

export function escHtml(str) {
  return String(str ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;");
}

export function btn(text, callbackData, iconKey, style) {
  const b = { text: String(text), callback_data: String(callbackData) };
  if (iconKey && EMOJI[iconKey]) {
    b.icon_custom_emoji_id = EMOJI[iconKey].id;
  }
  if (style === "primary" || style === "success" || style === "danger") {
    b.style = style;
  }
  return b;
}

export function fmtNum(n) {
  const v = Number(n) || 0;
  if (v >= 1e12) return `${(v / 1e12).toFixed(2)}T`;
  if (v >= 1e9) return `${(v / 1e9).toFixed(2)}B`;
  if (v >= 1e6) return `${(v / 1e6).toFixed(2)}M`;
  if (v >= 1e3) return `${(v / 1e3).toFixed(1)}K`;
  return String(Math.floor(v));
}

export function fmtAgo(sec) {
  const s = Math.max(0, Math.floor(Number(sec) || 0));
  if (s < 60) return `${s}с`;
  const m = Math.floor(s / 60);
  if (m < 60) return `${m}м`;
  return `${Math.floor(m / 60)}ч ${m % 60}м`;
}

// All 17 Bee Swarm Simulator fields (exact names from Atlas.State.FieldTokens)
export const BSS_FIELDS = [
  "Dandelion Field",
  "Sunflower Field",
  "Mushroom Field",
  "Blue Flower Field",
  "Clover Field",
  "Strawberry Field",
  "Spider Field",
  "Bamboo Field",
  "Pineapple Patch",
  "Stump Field",
  "Cactus Field",
  "Pumpkin Patch",
  "Pine Tree Forest",
  "Rose Field",
  "Mountain Top Field",
  "Pepper Patch",
  "Coconut Field",
];

export function shortFieldName(f) {
  if (!f || f === "None") return "Нет";
  return String(f)
    .replace(" Field", "")
    .replace(" Patch", "")
    .replace(" Forest", "");
}

function shortRoleName(role) {
  if (role === "Main") return "Main";
  if (role === "Scout (Twink)") return "Twink";
  return "Solo";
}

function roleIconKey(role) {
  if (role === "Main") return "crown";
  if (role === "Scout (Twink)") return "bot";
  return "solo";
}

const RARITY_RU = {
  Basic: "Обычный",
  Rare: "Редкий",
  Moon: "Лунный",
  Gummy: "Мармелад",
  "Epic+": "Эпик+",
};

function ruRarity(r) {
  return RARITY_RU[String(r || "")] || String(r || "Спраут");
}

function prettifyPhase(raw) {
  const s = String(raw || "").trim();
  if (!s || s === "Idle") return "Ожидание";
  if (s === "Paused" || s.startsWith("Paused")) return "На паузе";
  if (s.includes("Waiting 6/6")) return "Ждёт слот на сервере";
  if (s.includes("Waiting")) return "Ждёт спраут от твинков";
  const scM = s.match(/Turbo Scout\s*·\s*Srv\s*#(\d+)/i);
  if (scM) return `Ищет спрауты (серв. #${scM[1]})`;
  if (s.startsWith("Turbo Scout")) return "Твинк ищет спрауты";
  if (s.startsWith("Farming ")) return `Фармит: ${shortFieldName(s.slice(8))}`;
  if (s.startsWith("Scanning")) return "Сканирует сервер...";
  return s.slice(0, 34);
}

function formatLogEvent(ev, includeVerbose) {
  const t = String(ev.type || "");
  const ago = fmtAgo(ev.agoSec);
  const m = ev.meta || {};
  const msg = String(ev.msg || "");

  if (t === "main_sprout_popped") {
    const rar = ruRarity(m.rarityName || (msg.match(/^Popped\s+([^\s@]+)/) || [])[1]);
    const fld = shortFieldName(m.field || (msg.match(/@\s*([^(]+)/) || [])[1] || "");
    const dropsMatch = msg.match(/\(([^)]+)\)$/);
    const drops = dropsMatch
      ? dropsMatch[1].split(",").map((x) => x.trim()).slice(0, 3).join(", ")
      : "";
    return `${em("ok")} <code>${ago}</code> · Лопнул <b>${escHtml(rar)}</b> (${escHtml(fld)})${drops ? `\n   <i>└ ${escHtml(drops)}</i>` : ""}`;
  }
  if (t === "scout_sprout") {
    const first = Array.isArray(m.sprouts) && m.sprouts[0] ? String(m.sprouts[0]) : "";
    const spParts = first.split(":");
    const rar = ruRarity(spParts[0] || (msg.match(/^Found\s+([^\s@]+)/) || [])[1]);
    const fld = shortFieldName((spParts[1] || (msg.match(/@\s*([^(]+)/) || [])[1] || "").replace("(mondo)", ""));
    return `${em("autohop")} <code>${ago}</code> · Твинк нашёл <b>${escHtml(rar)}</b> (${escHtml(fld)})`;
  }
  if (t === "main_arrived_gone") {
    const rar = ruRarity(m.rarityName);
    const fld = shortFieldName(m.field);
    return `${em("alert")} <code>${ago}</code> · <b>${escHtml(rar)}</b> (${escHtml(fld)}) пропал до прилёта`;
  }
  if (t === "main_join_fail") {
    return `${em("off")} <code>${ago}</code> · Не удалось зайти на сервер`;
  }
  if (t === "main_walk_fail" || t === "main_sprout_timeout") {
    const fld = shortFieldName(m.field || "");
    return `${em("alert")} <code>${ago}</code> · Проблема на поле ${escHtml(fld || "спраута")}`;
  }
  if (t === "scout_hop_fail") {
    return `${em("alert")} <code>${ago}</code> · Твинк не смог сменить сервер`;
  }

  if (!includeVerbose) return null;

  if (t === "main_claim") {
    const rar = ruRarity(m.rarityName);
    const fld = shortFieldName(m.field);
    return `${em("jump")} <code>${ago}</code> · Основа летит на <b>${escHtml(rar)}</b> (${escHtml(fld)})`;
  }
  if (t === "main_farm_start") {
    const rar = ruRarity(m.rarityName);
    const fld = shortFieldName(m.field);
    return `${em("sparkle")} <code>${ago}</code> · Фармит <b>${escHtml(rar)}</b> (${escHtml(fld)})`;
  }
  if (t === "main_boot") {
    return `${em("crown")} <code>${ago}</code> · Основа зашла на сервер (${Number(m.bees) || 0} пчёл)`;
  }
  if (t === "scout_empty") {
    return `${em("bot")} <code>${ago}</code> · Твинк: пустой сервер`;
  }
  return `${em("pulse")} <code>${ago}</code> · ${escHtml(msg.slice(0, 60))}`;
}

// Declarative schema for ALL 8 remote-controllable settings categories
// Every sec/key maps 1:1 to Atlas.Config[sec][key] in atlas_bss/core/config.lua!
// Labels sized <= 11 chars so 2-col buttons NEVER truncate in Telegram.
export const SETTINGS_CATEGORIES = {
  hop: {
    title: "AutoHop",
    fullTitle: "AutoHop (Спрауты)",
    icon: "autohop",
    items: [
      { id: "en",   sec: "autohop", key: "enabled",           label: "AutoHop",    type: "bool" },
      { id: "mode", sec: "autohop", key: "mode",              label: "Роль",       type: "cycle", opts: ["Solo", "Scout (Twink)", "Main"] },
      { id: "rar",  sec: "autohop", key: "min_rarity",        label: "Редкость",   type: "cycle", opts: ["Any", "Rare+", "Moon+", "Gummy+", "Epic+"] },
      { id: "trb",  sec: "autohop", key: "turbo",             label: "Turbo Hop",  type: "bool" },
      { id: "asc",  sec: "autohop", key: "auto_scout_others", label: "Auto-Scout", type: "bool" },
      { id: "cnv",  sec: "autohop", key: "auto_convert",      label: "Conv Bag",   type: "bool" },
      { id: "dly",  sec: "autohop", key: "hop_delay",         label: "Скан (с)",   type: "cycle", opts: [0, 1, 2, 3, 5] },
      { id: "tge",  sec: "autohop", key: "tg_enabled",        label: "TG Отчёты",  type: "bool" },
      { id: "tgi",  sec: "autohop", key: "tg_interval",       label: "Интервал",   type: "cycle", opts: ["5 min", "10 min", "15 min", "30 min"] },
    ],
    actions: [
      { label: "Hop сейчас",  cb: "act:hop",     icon: "jump",  style: "primary" },
      { label: "Сброс статы", cb: "act:rst_hop", icon: "trash", style: "danger" },
    ],
  },
  farm: {
    title: "Фарм и Поля",
    fullTitle: "Фарм и Поля",
    icon: "sparkle",
    items: [
      { id: "en",   sec: "autofarm", key: "enabled",        label: "Autofarm",   type: "bool" },
      { id: "f1",   sec: "autofarm", key: "field1",         label: "Поле 1",     type: "field" },
      { id: "f2",   sec: "autofarm", key: "field2",         label: "Поле 2",     type: "field", allowNone: true },
      { id: "f3",   sec: "autofarm", key: "field3",         label: "Поле 3",     type: "field", allowNone: true },
      { id: "dig",  sec: "autofarm", key: "autodig",        label: "Auto Dig",   type: "bool" },
      { id: "spr",  sec: "autofarm", key: "sprinklers",     label: "Sprinklers", type: "bool" },
      { id: "igh",  sec: "autofarm", key: "ignorehoney",    label: "No Honey",   type: "bool" },
      { id: "bub",  sec: "autofarm", key: "bubbles",        label: "Bubbles",    type: "bool" },
      { id: "flm",  sec: "autofarm", key: "flames",         label: "Flames",     type: "bool" },
      { id: "mrk",  sec: "autofarm", key: "marks",          label: "Marks",      type: "bool" },
      { id: "prc",  sec: "autofarm", key: "precise",        label: "Precise",    type: "bool" },
      { id: "coc",  sec: "autofarm", key: "coconuts",       label: "Coconuts",   type: "bool" },
      { id: "bal",  sec: "autofarm", key: "balloons",       label: "Balloons",   type: "bool" },
      { id: "cld",  sec: "autofarm", key: "clouds",         label: "Clouds",     type: "bool" },
      { id: "blm",  sec: "autofarm", key: "blooms",         label: "Blooms",     type: "bool" },
      { id: "pet",  sec: "autofarm", key: "petals",         label: "Petals",     type: "bool" },
      { id: "lf",   sec: "autofarm", key: "leaves",         label: "Leaves",     type: "bool" },
      { id: "spk",  sec: "autofarm", key: "sparklesany",    label: "Sparkles",   type: "bool" },
      { id: "gds",  sec: "autofarm", key: "guiding",        label: "Guiding",    type: "bool" },
      { id: "bdg",  sec: "autofarm", key: "badges",         label: "Badges",     type: "bool" },
    ],
  },
  conv: {
    title: "Конверт",
    fullTitle: "Конверт и Маски",
    icon: "convert",
    items: [
      { id: "hon",  sec: "convert", key: "honey",        label: "Convert",    type: "bool" },
      { id: "hat",  sec: "convert", key: "honeyat",      label: "Honey %",    type: "cycle", opts: [80, 90, 95, 100] },
      { id: "bal",  sec: "convert", key: "balloon",      label: "Balloon",    type: "bool" },
      { id: "bat",  sec: "convert", key: "balloonat",    label: "Bal (min)",  type: "cycle", opts: [10, 20, 30, 40, 50] },
      { id: "hmk",  sec: "convert", key: "honeymask",    label: "HoneyMask",  type: "bool" },
      { id: "dmk",  sec: "convert", key: "defaultmask",  label: "Маска",      type: "cycle", opts: ["Diamond Mask", "Demon Mask", "Gummy Mask", "Bubble Mask", "Fire Mask", "Honey Mask", "Beekeeper's Mask"] },
      { id: "ins",  sec: "convert", key: "instant",      label: "Instant",    type: "bool" },
      { id: "fld",  sec: "convert", key: "convertfield", label: "In Field",   type: "bool" },
      { id: "rst",  sec: "convert", key: "resetconvert", label: "ResetConv",  type: "bool" },
      { id: "enz",  sec: "convert", key: "enzymes",      label: "Enzymes",    type: "bool" },
    ],
  },
  comb: {
    title: "Бой и Боссы",
    fullTitle: "Бой, Боссы и Мобы",
    icon: "combat",
    items: [
      { id: "avd",  sec: "combat", key: "avoidmobs",  label: "AvoidMobs",  type: "bool" },
      { id: "vic",  sec: "combat", key: "vicious",    label: "Vicious",    type: "bool" },
      { id: "wnd",  sec: "combat", key: "windy",      label: "Windy Bee",  type: "bool" },
      { id: "mnd",  sec: "combat", key: "mondo",      label: "Mondo",      type: "bool" },
      { id: "mlt",  sec: "combat", key: "lootmondo",  label: "LootMondo",  type: "bool" },
      { id: "crb",  sec: "combat", key: "crab",       label: "Coco Crab",  type: "bool" },
      { id: "crm",  sec: "combat", key: "crabmethod", label: "CrabMode",   type: "cycle", opts: ["Walk", "Tween"] },
      { id: "tnl",  sec: "combat", key: "tunnelbear", label: "Tunnel",     type: "bool" },
      { id: "kbt",  sec: "combat", key: "kingbeetle", label: "KingBeetle", type: "bool" },
      { id: "snl",  sec: "combat", key: "snail",      label: "Snail",      type: "bool" },
      { id: "ant",  sec: "combat", key: "ant",        label: "Ant Chal",   type: "bool" },
      { id: "stg",  sec: "combat", key: "stingers",   label: "Stingers",   type: "bool" },
      { id: "blv",  sec: "combat", key: "babylove",   label: "Baby Love",  type: "bool" },
      { id: "ldb",  sec: "combat", key: "ladybug",    label: "Ladybug",    type: "bool" },
      { id: "btl",  sec: "combat", key: "beetle",     label: "Beetle",     type: "bool" },
      { id: "spd",  sec: "combat", key: "spider",     label: "Spider",     type: "bool" },
      { id: "mnt",  sec: "combat", key: "mantis",     label: "Mantis",     type: "bool" },
      { id: "scr",  sec: "combat", key: "scorpion",   label: "Scorpion",   type: "bool" },
      { id: "wrw",  sec: "combat", key: "werewolf",   label: "Werewolf",   type: "bool" },
      { id: "aph",  sec: "combat", key: "aphid",      label: "Aphid",      type: "bool" },
    ],
  },
  qst: {
    title: "Авто-Квесты",
    fullTitle: "Авто-Квесты и NPC",
    icon: "quest",
    items: [
      { id: "en",   sec: "autoquest", key: "enabled",      label: "AutoQuest",  type: "bool" },
      { id: "clm",  sec: "autoquest", key: "claim",        label: "AutoClaim",  type: "bool" },
      { id: "pol",  sec: "autoquest", key: "pollen",       label: "Pollen",     type: "bool" },
      { id: "goo",  sec: "autoquest", key: "goo",          label: "Goo",        type: "bool" },
      { id: "mob",  sec: "autoquest", key: "mobs",         label: "Mobs",       type: "bool" },
      { id: "ant",  sec: "autoquest", key: "ants",         label: "Ants",       type: "bool" },
      { id: "puf",  sec: "autoquest", key: "puffshrooms",  label: "Puffs",      type: "bool" },
      { id: "toy",  sec: "autoquest", key: "toys",         label: "Toys",       type: "bool" },
      { id: "plt",  sec: "autoquest", key: "planters",     label: "Planters",   type: "bool" },
      { id: "mm",   sec: "autoquest", key: "memorymatch",  label: "MemMatch",   type: "bool" },
      { id: "jb",   sec: "autoquest", key: "sharebeans",   label: "J-Beans",    type: "bool" },
      { id: "ws",   sec: "autoquest", key: "windshrine",   label: "Shrine",     type: "bool" },
      { id: "crf",  sec: "autoquest", key: "craft",        label: "Craft",      type: "bool" },
      { id: "lvl",  sec: "autoquest", key: "levelbees",    label: "LevelBees",  type: "bool" },
      { id: "blk",  sec: "autoquest", key: "blackbear",    label: "Black Bear", type: "bool" },
      { id: "brn",  sec: "autoquest", key: "brownbear",    label: "Brown Bear", type: "bool" },
      { id: "mth",  sec: "autoquest", key: "motherbear",   label: "Mother",     type: "bool" },
      { id: "pnd",  sec: "autoquest", key: "pandabear",    label: "Panda",      type: "bool" },
      { id: "sci",  sec: "autoquest", key: "sciencebear",  label: "Science",    type: "bool" },
      { id: "plr",  sec: "autoquest", key: "polarbear",    label: "Polar",      type: "bool" },
      { id: "bck",  sec: "autoquest", key: "buckobee",     label: "Bucko Bee",  type: "bool" },
      { id: "rly",  sec: "autoquest", key: "rileybee",     label: "Riley Bee",  type: "bool" },
      { id: "hny",  sec: "autoquest", key: "honeybee",     label: "Honey Bee",  type: "bool" },
      { id: "dpr",  sec: "autoquest", key: "dapperbear",   label: "Dapper",     type: "bool" },
      { id: "spr",  sec: "autoquest", key: "spiritbear",   label: "Spirit",     type: "bool" },
      { id: "ont",  sec: "autoquest", key: "onett",        label: "Onett",      type: "bool" },
    ],
  },
  prog: {
    title: "AutoProg",
    fullTitle: "AutoProg (Прогрессия)",
    icon: "prog",
    items: [
      { id: "en",   sec: "autoprog", key: "enabled",               label: "AutoProg",   type: "bool" },
      { id: "clr",  sec: "autoprog", key: "hive_color",            label: "Улей",       type: "cycle", opts: ["Blue", "Red"] },
      { id: "tbe",  sec: "autoprog", key: "target_bees",           label: "Пчёл",       type: "cycle", opts: [35, 40, 45, 50] },
      { id: "aft",  sec: "autoprog", key: "after_goal",            label: "Финал",      type: "cycle", opts: ["Farm", "Stop"] },
      { id: "crb",  sec: "autoprog", key: "farm_crab",             label: "Farm Crab",  type: "bool" },
      { id: "snl",  sec: "autoprog", key: "farm_snail",            label: "Farm Snail", type: "bool" },
      { id: "tkt",  sec: "autoprog", key: "buy_ticket_shop_items", label: "Tickets",    type: "bool" },
      { id: "amu",  sec: "autoprog", key: "auto_amulets",          label: "Amulets",    type: "bool" },
      { id: "crf",  sec: "autoprog", key: "craft_gear_mats",       label: "CraftGear",  type: "bool" },
      { id: "beeq", sec: "autoprog", key: "auto_beequips",         label: "Beequips",   type: "bool" },
    ],
  },
  wrld: {
    title: "Мир и Игрушки",
    fullTitle: "Мир: Плантеры / Игрушки / RBC",
    icon: "world",
    items: [
      { id: "ple",  sec: "planters",    key: "enabled",        label: "Planters",   type: "bool" },
      { id: "plm",  sec: "planters",    key: "method",         label: "Режим",      type: "cycle", opts: ["Manual", "Nectar", "Cycles"] },
      { id: "tye",  sec: "toys",        key: "enabled",        label: "Auto Toys",  type: "bool" },
      { id: "wlc",  sec: "toys",        key: "wealthclock",    label: "W. Clock",   type: "bool" },
      { id: "hst",  sec: "toys",        key: "honeystorm",     label: "Honeystorm", type: "bool" },
      { id: "mtr",  sec: "toys",        key: "meteor",         label: "Meteor",     type: "bool" },
      { id: "ssm",  sec: "toys",        key: "sproutsummoner", label: "SproutSum",  type: "bool" },
      { id: "stk",  sec: "toys",        key: "stacker",        label: "Stacker",    type: "bool" },
      { id: "bst",  sec: "boosters",    key: "enabled",        label: "Boosters",   type: "bool" },
      { id: "spr",  sec: "sprouts",     key: "enabled",        label: "AF Sprout",  type: "bool" },
      { id: "puf",  sec: "puffshrooms", key: "enabled",        label: "Puffs",      type: "bool" },
      { id: "rbc",  sec: "rbc",         key: "enabled",        label: "Auto RBC",   type: "bool" },
      { id: "dgl",  sec: "dispensers",  key: "glue",           label: "Glue Disp",  type: "bool" },
      { id: "drj",  sec: "dispensers",  key: "royaljelly",     label: "RJ Disp",    type: "bool" },
      { id: "dcc",  sec: "dispensers",  key: "coconut",        label: "Coco Disp",  type: "bool" },
      { id: "dbl",  sec: "dispensers",  key: "blueberry",      label: "Blueb",      type: "bool" },
      { id: "dst",  sec: "dispensers",  key: "strawberry",     label: "Strawb",     type: "bool" },
      { id: "mmb",  sec: "memorymatch", key: "basic",          label: "MM Basic",   type: "bool" },
      { id: "mmm",  sec: "memorymatch", key: "mega",           label: "MM Mega",    type: "bool" },
      { id: "mmx",  sec: "memorymatch", key: "extreme",        label: "MM Extr",    type: "bool" },
    ],
  },
  move: {
    title: "Ход и AntiLag",
    fullTitle: "Движение и Anti-Lag",
    icon: "speed",
    items: [
      { id: "mov",  sec: "vars",    key: "movement",      label: "Ход",        type: "cycle", opts: ["Walk", "Tween"] },
      { id: "wse",  sec: "vars",    key: "wsenabled",     label: "WalkSpeed",  type: "bool" },
      { id: "ws",   sec: "vars",    key: "walkspeed",     label: "WS",         type: "cycle", opts: [45, 65, 82, 100, 120] },
      { id: "tws",  sec: "vars",    key: "tweenspeed",    label: "TweenSpd",   type: "cycle", opts: [4, 6, 8, 10, 12] },
      { id: "ag",   sec: "vars",    key: "antiglide",     label: "AntiGlide",  type: "bool" },
      { id: "can",  sec: "vars",    key: "cannon",        label: "Cannon",     type: "bool" },
      { id: "jmp",  sec: "vars",    key: "jumpshortcuts", label: "JumpCut",    type: "bool" },
      { id: "arj",  sec: "misc",    key: "autorejoin",    label: "AutoRejoin", type: "bool" },
      { id: "al1",  sec: "antilag", key: "particles",     label: "Particles",  type: "bool" },
      { id: "al2",  sec: "antilag", key: "flowers",       label: "Flowers",    type: "bool" },
      { id: "al3",  sec: "antilag", key: "decorations",   label: "Decors",     type: "bool" },
      { id: "al4",  sec: "antilag", key: "norender",      label: "3D Off",     type: "bool" },
    ],
  },
};

export const CATEGORY_ORDER = ["hop", "farm", "conv", "comb", "qst", "prog", "wrld", "move"];

export function findSettingItem(catKey, itemId) {
  const cat = SETTINGS_CATEGORIES[catKey];
  if (!cat) return null;
  return cat.items.find((it) => it.id === itemId) || null;
}

export function getCfgVal(acc, sec, key) {
  const cfg = acc && acc.cfg;
  if (!cfg || typeof cfg !== "object") return undefined;
  const s = cfg[sec];
  if (!s || typeof s !== "object") return undefined;
  return s[key];
}

export function accDisplayLabel(acc) {
  if (!acc) return "Нет аккаунта";
  const role = acc.role || (acc.cfg && acc.cfg.autohop && acc.cfg.autohop.mode) || "Solo";
  const tag = role === "Main" ? "Main" : role === "Scout (Twink)" ? "Twink" : (acc.name || acc.uid);
  const bees = Number(acc.beeCount) || 0;
  return bees > 0 ? `${tag} · ${bees} пчёл` : tag;
}

export function accIconKey(acc) {
  const role = acc && (acc.role || (acc.cfg && acc.cfg.autohop && acc.cfg.autohop.mode));
  return roleIconKey(role);
}

function buildAccountSwitcherRows(accounts, selectedUid) {
  if (!accounts || accounts.length === 0) return [];
  const row = [];
  for (const acc of accounts.slice(0, 2)) {
    const isSel = selectedUid === acc.uid;
    const baseTag = acc.role === "Main"
      ? "Main"
      : acc.role === "Scout (Twink)"
      ? "Twink"
      : String(acc.shortName || acc.uid.slice(-4)).slice(0, 5);
    const label = accounts.length === 1
      ? `${baseTag} · ${acc.online ? "ON" : "OFF"}`
      : baseTag;
    const style = isSel ? "primary" : (acc.online ? "success" : undefined);
    row.push(btn(label, `acc:${acc.uid}`, accIconKey(acc), style));
  }
  if (accounts.length > 1) {
    row.push(btn("Все", "acc:all", "users", selectedUid === "all" ? "primary" : undefined));
  }
  return [row];
}

function resolveTargetAccount(accounts, selectedUid) {
  if (selectedUid === "all") return accounts[0] || null;
  return accounts.find((a) => a.uid === selectedUid) || accounts[0] || null;
}

export function renderHome({ accounts, selectedUid, roomStats, notice }) {
  const isAll = selectedUid === "all" && accounts.length > 1;
  const acc = resolveTargetAccount(accounts, selectedUid);
  const lines = [];

  lines.push(`${em("deck")} <b>Atlas BSS · Пульт</b>`);
  if (notice) {
    lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);
  }

  if (accounts.length === 0) {
    lines.push("");
    lines.push(`<blockquote>${em("alert")} <b>Аккаунты не подключены</b>\nЗапусти <code>loader.lua</code> в игре — аккаунты появятся здесь за 3 сек.</blockquote>`);
  } else if (isAll) {
    lines.push("");
    const accLines = accounts.map((a) => {
      const ico = a.online ? em("verified") : em("moon");
      const st = a.online ? "Онлайн" : `Офлайн · ${fmtAgo(a.seenAgoSec)}`;
      return `${ico} <b>${escHtml(accDisplayLabel(a))}</b> — ${st}`;
    });
    lines.push(`<blockquote>${em("users")} <b>Все аккаунты (${accounts.length})</b>\n${accLines.join("\n")}</blockquote>`);
  } else if (acc) {
    const statusChip = acc.online
      ? `${em("verified")} <b>Онлайн</b>`
      : `${em("moon")} Офлайн · ${fmtAgo(acc.seenAgoSec)}`;
    const runTxt = acc.isRunning === false ? "На паузе" : prettifyPhase(acc.phase || acc.curField || "Ожидание");
    const ahOn = getCfgVal(acc, "autohop", "enabled") === true;
    const ahMode = String(getCfgVal(acc, "autohop", "mode") || acc.role || "Solo");
    const f1 = shortFieldName(getCfgVal(acc, "autofarm", "field1") || acc.curField || "");

    const card = [
      `${em(accIconKey(acc))} <b>${escHtml(accDisplayLabel(acc))}</b> — ${statusChip}`,
    ];
    if (acc.isTurboScout) {
      card.push(`${em("autohop")} AutoHop: <b>${ahOn ? "Твинк" : "Выкл"}</b> · ${em("chart")} Серв. <b>${Number(acc.scanned) || 0}</b>`);
      card.push(`${em("pulse")} ${escHtml(runTxt)}`);
    } else if (acc.hasCtrlSync) {
      card.push(`${em("wallet")} <b>${fmtNum(acc.honey)}</b> · ${em("speed")} <b>${Math.round(Number(acc.bagPct) || 0)}%</b>${f1 && f1 !== "Нет" ? ` · ${em("pin")} ${escHtml(f1)}` : ""}`);
      card.push(`${em("pulse")} ${escHtml(runTxt)}`);
      card.push(`${em("folderOk")} <code>${escHtml(acc.configName || "Preset 1")}</code> · ${em(roleIconKey(ahMode))} <b>${shortRoleName(ahMode)}</b>`);
    } else {
      card.push(`${em("diamond")} Лопнуто: <b>${Number(acc.popped) || 0}</b> · ${em(roleIconKey(ahMode))} <b>${shortRoleName(ahMode)}</b>`);
      card.push(`${em("alert")} <i>Билд <code>${escHtml(acc.build || "old")}</code> — перезапусти loader.lua</i>`);
    }
    lines.push("");
    lines.push(`<blockquote>${card.join("\n")}</blockquote>`);
  }

  if (roomStats) {
    const qPart = (roomStats.queueSize || 0) > 0 ? ` · Оч. <b>${roomStats.queueSize}</b>` : "";
    lines.push(
      `${em("pulse")} <b>${escHtml(roomStats.room || "atlas1")}</b>: ` +
      `Основы <b>${roomStats.mainsOnline || 0}</b> · Твинки <b>${roomStats.scoutsOnline || 0}</b> · ` +
      `Лопнуто <b>${roomStats.sproutsPoppedTotal || 0}</b>${qPart}`
    );
  }

  const kb = [];
  // Row 1: Account Switcher (Main | Twink | Все)
  for (const r of buildAccountSwitcherRows(accounts, selectedUid)) kb.push(r);

  if (acc) {
    const afOn = getCfgVal(acc, "autofarm", "enabled") === true;
    const ahOn = getCfgVal(acc, "autohop", "enabled") === true;
    const aqOn = getCfgVal(acc, "autoquest", "enabled") === true;
    const apOn = getCfgVal(acc, "autoprog", "enabled") === true;
    const running = acc.isRunning !== false;
    const ahMode = String(getCfgVal(acc, "autohop", "mode") || acc.role || "Solo");
    const f1Short = shortFieldName(getCfgVal(acc, "autofarm", "field1") || "Dandelion Field").slice(0, 8);

    // Row 2: Primary Modes (mutually exclusive)
    kb.push([
      btn(`Фарм: ${afOn ? "ON" : "OFF"}`,    "q:af", afOn ? "sparkle" : "off", afOn ? "success" : "danger"),
      btn(`AutoHop: ${ahOn ? "ON" : "OFF"}`, "q:ah", ahOn ? "autohop" : "off", ahOn ? "success" : "danger"),
    ]);
    // Row 3: Auxiliary Automation
    kb.push([
      btn(`Квесты: ${aqOn ? "ON" : "OFF"}`, "q:aq", "quest", aqOn ? "success" : undefined),
      btn(`Прог: ${apOn ? "ON" : "OFF"}`,   "q:ap", "prog",  apOn ? "success" : undefined),
    ]);
    // Row 4: Master Power + Smart Context Action (Role cycle in AutoHop, Field 1 picker in Farm!)
    const contextBtn = ahOn
      ? btn(`Роль: ${shortRoleName(ahMode)}`, "q:role_cyc", roleIconKey(ahMode), "primary")
      : btn(`Поле: ${f1Short}`, "fpk:field1", "pin", "primary");
    kb.push([
      btn(running ? "Пауза" : "Запуск", "q:run", running ? "power" : "play", running ? "danger" : "success"),
      contextBtn,
    ]);
  }

  // Row 5: Deep Navigation
  kb.push([
    btn("Настройки", "nav:hub",     "gear",   "primary"),
    btn("Конфиги",   "nav:presets", "folder"),
  ]);
  // Row 6: Live Telemetry & Refresh (3, 5, 4 chars -> ZERO truncation!)
  kb.push([
    btn("Лог",   "nav:log",  "list"),
    btn("Отчёт", "act:rpt",  "chart"),
    btn("Обн.",  "nav:home", "refresh"),
  ]);

  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderSettingsHub({ accounts, selectedUid, notice }) {
  const isAll = selectedUid === "all" && accounts.length > 1;
  const acc = resolveTargetAccount(accounts, selectedUid);
  const targetLbl = isAll ? `Все аккаунты (${accounts.length})` : accDisplayLabel(acc);
  const lines = [
    `${em("sliders")} <b>Все настройки Atlas BSS</b>`,
    `<blockquote>${em(isAll ? "users" : accIconKey(acc))} <b>${escHtml(targetLbl)}</b>\nВыбери раздел — изменения применятся в игре за 2–3с.</blockquote>`,
  ];
  if (notice) lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);

  const kb = [];
  for (const r of buildAccountSwitcherRows(accounts, selectedUid)) kb.push(r);
  for (let i = 0; i < CATEGORY_ORDER.length; i += 2) {
    const row = [];
    for (let j = i; j < Math.min(i + 2, CATEGORY_ORDER.length); j++) {
      const ck = CATEGORY_ORDER[j];
      const cat = SETTINGS_CATEGORIES[ck];
      row.push(btn(cat.title, `cat:${ck}:0`, cat.icon));
    }
    kb.push(row);
  }
  kb.push([
    btn("Конфиги", "nav:presets", "folder", "primary"),
    btn("Главная", "nav:home",    "home"),
  ]);
  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderCategory({ accounts, selectedUid, catKey, page = 0, notice }) {
  const cat = SETTINGS_CATEGORIES[catKey];
  if (!cat) return renderSettingsHub({ accounts, selectedUid, notice: "Раздел не найден" });

  const isAll = selectedUid === "all" && accounts.length > 1;
  const acc = resolveTargetAccount(accounts, selectedUid);
  const targetLbl = isAll ? `Все аккаунты (${accounts.length})` : accDisplayLabel(acc);

  const PAGE_SIZE = 10;
  const totalPages = Math.max(1, Math.ceil(cat.items.length / PAGE_SIZE));
  const curPage = Math.max(0, Math.min(page, totalPages - 1));
  const slice = cat.items.slice(curPage * PAGE_SIZE, (curPage + 1) * PAGE_SIZE);

  const lines = [
    `${em(cat.icon)} <b>${escHtml(cat.fullTitle || cat.title)}</b>${totalPages > 1 ? ` <i>(${curPage + 1}/${totalPages})</i>` : ""}`,
    `<blockquote>${em(isAll ? "users" : accIconKey(acc))} <b>${escHtml(targetLbl)}</b>${acc && !acc.online ? " · офлайн (в очереди)" : ""}</blockquote>`,
  ];
  if (notice) lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);

  const kb = [];
  for (let i = 0; i < slice.length; i += 2) {
    const row = [];
    for (let j = i; j < Math.min(i + 2, slice.length); j++) {
      const it = slice[j];
      const val = getCfgVal(acc, it.sec, it.key);
      if (it.type === "bool") {
        const on = val === true;
        row.push(btn(
          `${it.label}: ${on ? "ON" : "OFF"}`,
          `tog:${catKey}:${it.id}:${curPage}`,
          on ? "ok" : "off",
          on ? "success" : undefined
        ));
      } else if (it.type === "cycle") {
        const curStr = val !== undefined && val !== null ? String(val) : String(it.opts[0]);
        const shortVal = curStr.replace(" Mask", "").replace(" (Twink)", "").replace(" min", "м");
        row.push(btn(
          `${it.label}: ${shortVal}`,
          `cyc:${catKey}:${it.id}:${curPage}`,
          "edit",
          "primary"
        ));
      } else if (it.type === "field") {
        row.push(btn(
          `${it.label}: ${shortFieldName(val)}`,
          `fpk:${it.key}`,
          "pin",
          "primary"
        ));
      }
    }
    kb.push(row);
  }

  if (Array.isArray(cat.actions) && cat.actions.length > 0) {
    kb.push(cat.actions.map((a) => btn(a.label, a.cb, a.icon, a.style)));
  }

  if (totalPages > 1) {
    const prevP = (curPage - 1 + totalPages) % totalPages;
    const nextP = (curPage + 1) % totalPages;
    kb.push([
      btn(`◀ Стр ${prevP + 1}`, `cat:${catKey}:${prevP}`),
      btn(`Стр ${nextP + 1} ▶`, `cat:${catKey}:${nextP}`),
    ]);
  }

  kb.push([
    btn("Разделы", "nav:hub",  "back"),
    btn("Главная", "nav:home", "home"),
  ]);

  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderFieldPicker({ accounts, selectedUid, fieldKey, notice }) {
  const acc = resolveTargetAccount(accounts, selectedUid);
  const curField = String(getCfgVal(acc, "autofarm", fieldKey) || "None");
  const slotNum = fieldKey === "field1" ? "1" : fieldKey === "field2" ? "2" : "3";
  const allowNone = fieldKey !== "field1";

  const lines = [
    `${em("pin")} <b>Выбор поля — Поле ${slotNum}</b>`,
    `<blockquote>${em(accIconKey(acc))} <b>${escHtml(accDisplayLabel(acc))}</b>\nТекущее: <b>${escHtml(curField)}</b></blockquote>`,
  ];
  if (notice) lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);

  const kb = [];
  if (allowNone) {
    kb.push([btn("Отключить (None)", `fset:${fieldKey}:-1`, "off", curField === "None" ? "danger" : undefined)]);
  }
  for (let i = 0; i < BSS_FIELDS.length; i += 2) {
    const row = [];
    for (let j = i; j < Math.min(i + 2, BSS_FIELDS.length); j++) {
      const f = BSS_FIELDS[j];
      const isCur = f === curField;
      row.push(btn(
        shortFieldName(f),
        `fset:${fieldKey}:${j}`,
        isCur ? "ok" : "pin",
        isCur ? "success" : undefined
      ));
    }
    kb.push(row);
  }
  kb.push([
    btn("Назад",   "cat:farm:0", "back"),
    btn("Главная", "nav:home",   "home"),
  ]);
  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderPresets({ accounts, selectedUid, notice }) {
  const acc = resolveTargetAccount(accounts, selectedUid);
  const presets = (acc && Array.isArray(acc.presets) && acc.presets.length > 0) ? acc.presets : ["Preset 1"];
  const cur = (acc && acc.configName) || "Preset 1";

  const lines = [
    `${em("folder")} <b>Конфиги и Пресеты</b>`,
    `<blockquote>${em(accIconKey(acc))} <b>${escHtml(accDisplayLabel(acc))}</b>\nАктивный: <code>${escHtml(cur)}</code>\n<i>Общий <code>Preset 1</code> сам изолируется в личный профиль при правках из TG.</i></blockquote>`,
  ];
  if (notice) lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);

  const kb = [];
  for (const r of buildAccountSwitcherRows(accounts, selectedUid)) kb.push(r);
  for (let i = 0; i < Math.min(presets.length, 12); i += 2) {
    const row = [];
    for (let j = i; j < Math.min(i + 2, Math.min(presets.length, 12)); j++) {
      const pName = presets[j];
      const isCur = pName === cur;
      row.push(btn(
        pName.slice(0, 14),
        `prs:load:${j}`,
        isCur ? "folderOk" : "folder",
        isCur ? "success" : undefined
      ));
    }
    kb.push(row);
  }
  kb.push([
    btn("Личный",  "prs:isolate", "userOk",     "primary"),
    btn("Новый",   "prs:new",     "folderPlus"),
  ]);
  kb.push([
    btn("Сохранить", "prs:save", "save", "success"),
    btn("Главная",   "nav:home", "home"),
  ]);
  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderRoomLog({ roomDebug, logMode = "sprouts", notice }) {
  const isAll = logMode === "all";
  const st = (roomDebug && roomDebug.stats) || {};
  const rawEvs = (roomDebug && Array.isArray(roomDebug.events)) ? roomDebug.events : [];
  const q = (roomDebug && Array.isArray(roomDebug.queue)) ? roomDebug.queue : [];

  const qSuffix = (roomDebug?.queueSize || 0) > 0 ? ` · Очередь: <b>${roomDebug.queueSize}</b>` : "";
  const lines = [
    `${em("list")} <b>Лог комнаты <code>${escHtml(roomDebug?.room || "atlas1")}</code></b>`,
    `<blockquote>${em("pulse")} Основы: <b>${roomDebug?.mainsOnline || 0}</b> · Твинки: <b>${roomDebug?.scoutsOnline || 0}</b>${qSuffix}\n` +
    `${em("diamond")} Серв. <b>${st.serversScanned || 0}</b> · Найдено <b>${st.sproutsFound || 0}</b> · Лопн. <b>${st.sproutsPoppedTotal || 0}</b></blockquote>`,
  ];

  if (q.length > 0) {
    const qLines = q.slice(0, 4).map((it) => `• <b>${escHtml(ruRarity(it.rarityName))}</b> (${escHtml(shortFieldName(it.field))}) — ${it.players}/${it.maxPlayers} игр., ${it.ageSec}с`);
    lines.push(`${em("autohop")} <b>Сейчас в очереди:</b>\n<blockquote>${qLines.join("\n")}</blockquote>`);
  }

  const formatted = [];
  const limit = isAll ? 12 : 8;
  for (const ev of rawEvs) {
    const line = formatLogEvent(ev, isAll);
    if (line) {
      formatted.push(line);
      if (formatted.length >= limit) break;
    }
  }

  if (formatted.length > 0) {
    const header = isAll ? `${em("list")} <b>Все события:</b>` : `${em("diamond")} <b>Последние спрауты:</b>`;
    const tag = formatted.length > 6 ? "<blockquote expandable>" : "<blockquote>";
    lines.push(`${header}\n${tag}${formatted.join("\n")}</blockquote>`);
  } else {
    lines.push(`<i>Событий по спраутам пока нет.</i>`);
  }
  if (notice) lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);

  return {
    text: lines.join("\n"),
    reply_markup: {
      inline_keyboard: [
        [
          btn("Спрауты",  "nav:log",     "diamond", !isAll ? "primary" : undefined),
          btn("Подробно", "nav:log:all", "list",    isAll  ? "primary" : undefined),
        ],
        [
          btn("Обновить", isAll ? "nav:log:all" : "nav:log", "refresh"),
          btn("Главная",  "nav:home",                        "home"),
        ],
      ],
    },
  };
}

export function renderSproutReport(data) {
  const mode = String(data.mode || "Main");
  const headerTag = data.isManual
    ? "Ручной отчёт"
    : `За последние ~${Math.max(1, Math.floor(Number(data.periodMin) || 5))} мин`;
  const lines = [
    `${em("autohop")} <b>Atlas AutoHop (${escHtml(shortRoleName(mode))}) — Спрауты</b>`,
    `${em("timer")} <i>${escHtml(headerTag)}</i>`,
  ];

  const rarStr = data.periodRarityStr ? ` (${escHtml(data.periodRarityStr)})` : "";
  if (mode === "Main") {
    lines.push(
      `<blockquote>${em("bot")} Твинков: <b>${Math.floor(Number(data.scoutsOnline) || 0)}</b> · ` +
      `Комната: <b>${Math.floor(Number(data.roomScanned) || 0)}</b> серв.\n` +
      `${em("diamond")} Лопнуто: <b>${Math.floor(Number(data.periodSprouts) || 0)}</b>${rarStr}</blockquote>`
    );
  } else {
    lines.push(
      `<blockquote>${em("pulse")} Серверов: <b>${Math.floor(Number(data.periodServers) || 0)}</b> (~${Math.floor(Number(data.ratePer10m) || 0)}/10м)\n` +
      `${em("diamond")} Спраутов: <b>${Math.floor(Number(data.periodSprouts) || 0)}</b>${rarStr}</blockquote>`
    );
  }

  const drops = Array.isArray(data.periodDrops) ? data.periodDrops : [];
  if (drops.length > 0) {
    const dropLines = drops.slice(0, 22).map((d) => `• ${escHtml(d.name)}: <b>+${fmtNum(d.count)}</b>`);
    if (drops.length > 22) dropLines.push(`<i>...и ещё ${drops.length - 22} видов</i>`);
    lines.push(`${em("gift")} <b>Добыто за период:</b>\n<blockquote>${dropLines.join("\n")}</blockquote>`);
  } else {
    lines.push(`${em("gift")} За период дропов со спраутов пока не было.`);
  }

  if ((Number(data.periodHoney) || 0) > 0) {
    lines.push(`${em("wallet")} Мёд со спраутов: <b>+${fmtNum(data.periodHoney)}</b>`);
  }

  const totRarStr = data.totalRarityStr ? ` (${escHtml(data.totalRarityStr)})` : "";
  lines.push(
    `${em("star")} <b>Сессия (${escHtml(data.elapsedStr || "0м")}):</b> ` +
    `Серв. <b>${Math.floor(Number(data.totalServers) || 0)}</b> · ` +
    `Спраутов <b>${Math.floor(Number(data.totalSprouts) || 0)}</b>${totRarStr}`
  );

  const totDrops = Array.isArray(data.totalDrops) ? data.totalDrops : [];
  if (totDrops.length > 0) {
    const chunks = totDrops.slice(0, 14).map((d) => `${escHtml(d.name)} +${fmtNum(d.count)}`);
    lines.push(`<blockquote expandable><code>${chunks.join(" | ")}</code></blockquote>`);
  }

  let text = lines.join("\n");
  if (text.length > 3950) text = text.slice(0, 3920) + "\n<i>...обрезано</i>";

  return {
    text,
    reply_markup: {
      inline_keyboard: [
        [
          btn("Пульт", "nav:home", "deck",  "primary"),
          btn("Лог",   "nav:log",  "list"),
          btn("Отчёт", "act:rpt",  "chart"),
        ],
      ],
    },
  };
}

function stripPremiumButtonProps(markup) {
  if (!markup || !Array.isArray(markup.inline_keyboard)) return markup;
  return {
    inline_keyboard: markup.inline_keyboard.map((row) =>
      row.map((b) => {
        const clean = { text: b.text };
        if (b.callback_data !== undefined) clean.callback_data = b.callback_data;
        if (b.url !== undefined) clean.url = b.url;
        return clean;
      })
    ),
  };
}

export async function tgApi(token, method, payload) {
  if (!token) return { ok: false, description: "TG_BOT_TOKEN not configured" };
  const url = `https://api.telegram.org/bot${token}/${method}`;
  const sendOnce = async (bodyObj) => {
    const res = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(bodyObj),
    });
    const txt = await res.text();
    try { return JSON.parse(txt); } catch (_) { return { ok: false, description: txt.slice(0, 200) }; }
  };

  let out = await sendOnce(payload);
  if (!out.ok) {
    const desc = String(out.description || "").toLowerCase();
    if (!desc.includes("message is not modified")) {
      console.error("tgApi_fail_1", method, out.error_code, out.description);
    }
    if (desc.includes("emoji") || desc.includes("style") || desc.includes("button") || desc.includes("entit") || desc.includes("document")) {
      const fb1 = { ...payload };
      if (fb1.reply_markup) fb1.reply_markup = stripPremiumButtonProps(fb1.reply_markup);
      if (typeof fb1.text === "string" && (desc.includes("emoji") || desc.includes("entit") || desc.includes("document"))) {
        fb1.text = fb1.text.replace(/<tg-emoji[^>]*>([^<]*)<\/tg-emoji>/g, "$1");
      }
      out = await sendOnce(fb1);
      if (!out.ok && typeof fb1.text === "string" && fb1.text.includes("<tg-emoji")) {
        console.error("tgApi_fail_2", method, out.error_code, out.description);
        const fb2 = { ...fb1, text: fb1.text.replace(/<tg-emoji[^>]*>([^<]*)<\/tg-emoji>/g, "$1") };
        out = await sendOnce(fb2);
      }
    }
  }
  return out;
}
