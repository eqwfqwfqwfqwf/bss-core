// Atlas BSS :: Cloudflare Worker Telegram Inline UI Renderer (Bot API 9.4)
// Visually verified Premium custom emojis from user's packs:
//   - AdaptivePixelEmoji (clean monochrome adaptive pixel UI icons)
//   - ApplicationEmojiCheapLuxuryAIBot (#10 Honeycomb, #13 4-Leaf Clover, #82 Green Check Shield, #83 Sparkle)
// 100% Inline UI (editMessageText in-place, zero ReplyKeyboard, zero truncated buttons).

export const EMOJI = {
  hive:    { id: "6237954339718044833", fb: "🍯" }, // p1#10 Golden Honeycomb
  clover:  { id: "6240279222695239844", fb: "🍀" }, // p1#13 4-Leaf Clover (Farming / Fields)
  shield:  { id: "6238038095875283480", fb: "✅" }, // p1#82 Green Check Shield (Online / Active)
  sparkle: { id: "6237632496343719408", fb: "✨" }, // p1#83 Sparkle
  quest:   { id: "5237868881267153432", fb: "🔖" }, // p3#0  Bookmark (Quests)
  star:    { id: "5460980668378931880", fb: "⭐" }, // p3#1  Star (AutoProg)
  heart:   { id: "5296372434692234934", fb: "❤️" }, // p3#2  Heart
  fire:    { id: "5303040337059543238", fb: "🔥" }, // p3#3  Fire (Active Status)
  thumb:   { id: "5339256974473199519", fb: "👍" }, // p3#4  Thumbs Up (Confirm Notice)
  crown:   { id: "5373346752671804066", fb: "👑" }, // p3#6  Crown (Main Account)
  trophy:  { id: "5312160339335347417", fb: "🏆" }, // p3#7  Trophy #1 (Sprouts Popped)
  gift:    { id: "5235695112419303615", fb: "🎁" }, // p3#8  Gift Box (Drops / World)
  dino:    { id: "5303059389534466718", fb: "🦖" }, // p3#9  Dino (Combat / Bosses)
  alert:   { id: "5258382581375723416", fb: "⚠️" }, // p3#10 Warning Triangle
  hop:     { id: "5296587908906511469", fb: "➡️" }, // p3#11 Right Arrow (AutoHop / Hop Now)
  news:    { id: "5373318693650458620", fb: "📰" }, // p3#12 Newspaper (Room Log)
  ok:      { id: "5294436345039577067", fb: "🆗" }, // p3#13 OK Box (Toggle ON)
  off:     { id: "5339428493992162714", fb: "🚫" }, // p3#14 Prohibited Sign (Toggle OFF)
  tg:      { id: "5314310000531766389", fb: "✈️" }, // p3#16 Paper Plane (Telegram Report)
  cash:    { id: "5372874186010158207", fb: "💵" }, // p3#17 Cash Bill (Honey)
  info:    { id: "5296258510684712098", fb: "💬" }, // p3#18 Info Bubble
  save:    { id: "5373342633798167891", fb: "💾" }, // p3#20 Floppy Disk (Configs / Save)
  diamond: { id: "5307554373457440075", fb: "💎" }, // p3#21 Diamond (All Accounts / Rare)
  bell:    { id: "5373136788900571050", fb: "🔔" }, // p3#22 Bell
  car:     { id: "5375055874777702206", fb: "🚗" }, // p3#23 Car (Scout / Twink Hopper)
  edit:    { id: "5301173701323028420", fb: "✏️" }, // p3#25 Pencil (Cycle / Edit)
  timer:   { id: "5296482716567495148", fb: "⏳" }, // p3#26 Hourglass (Timer / Refresh)
  cool:    { id: "5343978724079467577", fb: "😎" }, // p3#27 Sunglasses (Solo Mode)
  folder:  { id: "5298853345241358103", fb: "📁" }, // p3#28 Folder (Settings Hub)
  coin:    { id: "5318972874726339331", fb: "🪙" }, // p3#31 Coin (Convert / Masks)
  trash:   { id: "5235927882466876283", fb: "🗑" }, // p3#32 Trash Bin (Reset)
  plus:    { id: "5343584360182349563", fb: "➕" }, // p3#34 +1 (New Preset)
  home:    { id: "5305757775752620395", fb: "🏠" }, // p3#35 House (Home / Room)
  battery: { id: "5318941109148219631", fb: "🔋" }, // p3#38 Battery (Bag % / Movement)
  sleep:   { id: "5319193000390194359", fb: "💤" }, // p3#39 Zzz (Pause)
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

// Declarative schema for ALL 8 remote-controllable settings categories
// Every sec/key maps 1:1 to Atlas.Config[sec][key] in atlas_bss/core/config.lua!
// Labels sized <= 11 chars so 2-col buttons NEVER truncate in Telegram.
export const SETTINGS_CATEGORIES = {
  hop: {
    title: "AutoHop",
    fullTitle: "AutoHop (Спрауты)",
    icon: "hop",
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
      { label: "Hop сейчас", cb: "act:hop",     icon: "hop",   style: "primary" },
      { label: "Сброс статы", cb: "act:rst_hop", icon: "trash", style: "danger" },
    ],
  },
  farm: {
    title: "Фарм и Поля",
    fullTitle: "Фарм и Поля",
    icon: "clover",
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
    icon: "coin",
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
    icon: "dino",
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
    icon: "star",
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
    icon: "gift",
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
    icon: "battery",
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
  if (role === "Main") return "crown";
  if (role === "Scout (Twink)") return "car";
  return "cool";
}

function buildAccountSwitcherRows(accounts, selectedUid) {
  if (!accounts || accounts.length === 0) return [];
  // Short <=5 char labels so 3-button row NEVER truncates in Telegram!
  const list = accounts.slice(0, 2);
  const row = [];
  for (const acc of list) {
    const isSel = selectedUid === acc.uid;
    const baseTag = acc.role === "Main"
      ? "Main"
      : acc.role === "Scout (Twink)"
      ? "Twink"
      : String(acc.shortName || acc.uid.slice(-4)).slice(0, 5);
    const label = accounts.length === 1
      ? `${baseTag}${acc.online ? " · ON" : " · OFF"}`
      : baseTag;
    const style = isSel ? "primary" : (acc.online ? "success" : undefined);
    row.push(btn(label, `acc:${acc.uid}`, accIconKey(acc), style));
  }
  if (accounts.length > 1) {
    row.push(btn("Все", "acc:all", "diamond", selectedUid === "all" ? "primary" : undefined));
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

  lines.push(`${em("hive")} <b>Atlas BSS · Пульт управления</b>`);
  if (notice) {
    lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);
  }

  if (accounts.length === 0) {
    lines.push("");
    lines.push(`<blockquote>${em("alert")} <b>Аккаунты не подключены</b>\nЗапусти скрипт через <code>loader.lua</code> — аккаунты появятся здесь через ~3 сек.</blockquote>`);
  } else if (isAll) {
    lines.push("");
    const accLines = accounts.map((a) => {
      const stIcon = a.online ? em("shield") : em("sleep");
      const stTxt = a.online ? "Онлайн" : `Офлайн (${fmtAgo(a.seenAgoSec)})`;
      return `${stIcon} <b>${escHtml(accDisplayLabel(a))}</b> · ${stTxt}`;
    });
    lines.push(`<blockquote>${em("diamond")} <b>Режим: Все аккаунты (${accounts.length})</b>\n${accLines.join("\n")}</blockquote>`);
  } else if (acc) {
    const statusLine = acc.online
      ? `${em("shield")} <b>Онлайн</b>`
      : `${em("sleep")} Офлайн (${fmtAgo(acc.seenAgoSec)} назад)`;
    const runTxt = acc.isRunning === false ? "На паузе" : (acc.phase || acc.curField || "Активен");
    const ahOn = getCfgVal(acc, "autohop", "enabled") === true;
    const ahMode = getCfgVal(acc, "autohop", "mode") || acc.role || "Solo";
    const f1 = shortFieldName(getCfgVal(acc, "autofarm", "field1") || acc.curField || "");
    const cardLines = [
      `${em(accIconKey(acc))} <b>${escHtml(accDisplayLabel(acc))}</b> · ${statusLine}`,
      `${em("fire")} Статус: <code>${escHtml(String(runTxt).slice(0, 38))}</code>`,
    ];
    if (acc.isTurboScout) {
      cardLines.push(`${em("hop")} AutoHop: <b>${ahOn ? "ON (Scout)" : "OFF"}</b> · Серв: <b>${Number(acc.scanned) || 0}</b>`);
    } else if (acc.hasCtrlSync) {
      cardLines.push(`${em("cash")} Мёд: <b>${fmtNum(acc.honey)}</b> · ${em("battery")} Сумка: <b>${Math.round(Number(acc.bagPct) || 0)}%</b>`);
      cardLines.push(`${em("hop")} AutoHop: <b>${ahOn ? `ON (${escHtml(ahMode)})` : "OFF"}</b>${f1 && f1 !== "Нет" ? ` · ${em("clover")} ${escHtml(f1)}` : ""}`);
      cardLines.push(`${em("save")} Пресет: <code>${escHtml(acc.configName || "Preset 1")}</code>`);
    } else {
      cardLines.push(`${em("trophy")} Лопнуто: <b>${Number(acc.popped) || 0}</b> · AutoHop: <b>${escHtml(ahMode)}</b>`);
      cardLines.push(`${em("alert")} <i>Билд <code>${escHtml(acc.build || "old")}</code> — перезапусти loader.lua для управления</i>`);
    }
    lines.push("");
    lines.push(`<blockquote>${cardLines.join("\n")}</blockquote>`);
  }

  if (roomStats) {
    lines.push(
      `${em("home")} <b>${escHtml(roomStats.room || "atlas1")}</b>: ` +
      `Основы <b>${roomStats.mainsOnline || 0}</b> · Твинки <b>${roomStats.scoutsOnline || 0}</b> · ` +
      `Очередь <b>${roomStats.queueSize || 0}</b> · Лопнуто <b>${roomStats.sproutsPoppedTotal || 0}</b>`
    );
  }

  const kb = [];
  for (const r of buildAccountSwitcherRows(accounts, selectedUid)) kb.push(r);

  if (acc) {
    const afOn = getCfgVal(acc, "autofarm", "enabled") === true;
    const ahOn = getCfgVal(acc, "autohop", "enabled") === true;
    const aqOn = getCfgVal(acc, "autoquest", "enabled") === true;
    const apOn = getCfgVal(acc, "autoprog", "enabled") === true;
    const running = acc.isRunning !== false;
    const ahMode = String(getCfgVal(acc, "autohop", "mode") || acc.role || "Solo");

    // 2 wide buttons per row -> ZERO truncation on mobile & desktop!
    kb.push([
      btn(`Autofarm: ${afOn ? "ON" : "OFF"}`, "q:af", afOn ? "clover" : "off", afOn ? "success" : "danger"),
      btn(`AutoHop: ${ahOn ? "ON" : "OFF"}`,  "q:ah", ahOn ? "hop" : "off",    ahOn ? "success" : "danger"),
    ]);
    kb.push([
      btn(`Quests: ${aqOn ? "ON" : "OFF"}`,   "q:aq", "quest", aqOn ? "success" : undefined),
      btn(`AutoProg: ${apOn ? "ON" : "OFF"}`, "q:ap", "star",  apOn ? "success" : undefined),
    ]);
    // 3 ultra-short role buttons (<=5 chars each -> ZERO truncation!)
    kb.push([
      btn("Main",  "q:role:Main",          "crown", ahMode === "Main" ? "primary" : undefined),
      btn("Twink", "q:role:Scout (Twink)", "car",   ahMode === "Scout (Twink)" ? "primary" : undefined),
      btn("Solo",  "q:role:Solo",          "cool",  ahMode === "Solo" ? "primary" : undefined),
    ]);
    kb.push([
      btn(running ? "Пауза" : "Запуск", "q:run", running ? "sleep" : "shield", running ? "danger" : "success"),
      btn("Hop сейчас", "act:hop", "hop"),
    ]);
  }

  kb.push([
    btn("Все настройки", "nav:hub",     "folder", "primary"),
    btn("Конфиги",       "nav:presets", "save"),
  ]);
  // 3 ultra-short utility buttons (3, 5, 4 chars -> ZERO truncation!)
  kb.push([
    btn("Лог",   "nav:log",  "news"),
    btn("Отчёт", "act:rpt",  "tg"),
    btn("Обн.",  "nav:home", "timer"),
  ]);

  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderSettingsHub({ accounts, selectedUid, notice }) {
  const isAll = selectedUid === "all" && accounts.length > 1;
  const acc = resolveTargetAccount(accounts, selectedUid);
  const targetLbl = isAll ? `Все аккаунты (${accounts.length})` : accDisplayLabel(acc);
  const lines = [
    `${em("folder")} <b>Все настройки Atlas BSS</b>`,
    `<blockquote>${em(isAll ? "diamond" : accIconKey(acc))} Аккаунт: <b>${escHtml(targetLbl)}</b>\nВыбери раздел — изменения улетят в игру сразу.</blockquote>`,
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
    btn("Конфиги", "nav:presets", "save", "primary"),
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
    `<blockquote>${em(isAll ? "diamond" : accIconKey(acc))} Аккаунт: <b>${escHtml(targetLbl)}</b>${acc && !acc.online ? " (офлайн, в очереди)" : ""}</blockquote>`,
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
          "clover",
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
    btn("Разделы", "nav:hub",  "folder"),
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
    `${em("clover")} <b>Выбор поля — Поле ${slotNum}</b>`,
    `<blockquote>Аккаунт: <b>${escHtml(accDisplayLabel(acc))}</b>\nТекущее: <b>${escHtml(curField)}</b></blockquote>`,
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
        isCur ? "ok" : "clover",
        isCur ? "success" : undefined
      ));
    }
    kb.push(row);
  }
  kb.push([
    btn("Назад",   "cat:farm:0", "folder"),
    btn("Главная", "nav:home",   "home"),
  ]);
  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderPresets({ accounts, selectedUid, notice }) {
  const acc = resolveTargetAccount(accounts, selectedUid);
  const presets = (acc && Array.isArray(acc.presets) && acc.presets.length > 0) ? acc.presets : ["Preset 1"];
  const cur = (acc && acc.configName) || "Preset 1";

  const lines = [
    `${em("save")} <b>Конфиги и Пресеты</b>`,
    `<blockquote>${em(accIconKey(acc))} Аккаунт: <b>${escHtml(accDisplayLabel(acc))}</b>\nАктивный: <code>${escHtml(cur)}</code>\n<i>При правке настроек из TG общий <code>Preset 1</code> сам изолируется в личный профиль аккаунта.</i></blockquote>`,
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
        isCur ? "ok" : "save",
        isCur ? "success" : undefined
      ));
    }
    kb.push(row);
  }
  kb.push([
    btn("Личный",  "prs:isolate", "crown", "primary"),
    btn("Новый",   "prs:new",     "plus"),
  ]);
  kb.push([
    btn("Сохранить", "prs:save", "save", "success"),
    btn("Главная",   "nav:home", "home"),
  ]);
  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderRoomLog({ roomDebug, notice }) {
  const st = (roomDebug && roomDebug.stats) || {};
  const evs = (roomDebug && Array.isArray(roomDebug.events)) ? roomDebug.events.slice(0, 12) : [];
  const q = (roomDebug && Array.isArray(roomDebug.queue)) ? roomDebug.queue : [];

  const lines = [
    `${em("news")} <b>Лог комнаты <code>${escHtml(roomDebug?.room || "atlas1")}</code></b>`,
    `<blockquote>${em("home")} Основы: <b>${roomDebug?.mainsOnline || 0}</b> · Твинки: <b>${roomDebug?.scoutsOnline || 0}</b> · Очередь: <b>${roomDebug?.queueSize || 0}</b>\n` +
    `${em("trophy")} Серв: <b>${st.serversScanned || 0}</b> · Найдено: <b>${st.sproutsFound || 0}</b> · Лопнуто: <b>${st.sproutsPoppedTotal || 0}</b></blockquote>`,
  ];
  if (q.length > 0) {
    const qLines = q.slice(0, 4).map((it) => `• <b>${escHtml(it.rarityName)}</b> @ ${escHtml(shortFieldName(it.field))} (${it.players}/${it.maxPlayers}p, ${it.ageSec}с)`);
    lines.push(`${em("hop")} <b>В очереди:</b>\n${qLines.join("\n")}`);
  }
  if (evs.length > 0) {
    const evLines = evs.map((e) => `<code>${fmtAgo(e.agoSec)}</code> · ${escHtml(e.msg)}`);
    lines.push(`<blockquote expandable>${evLines.join("\n")}</blockquote>`);
  } else {
    lines.push(`<i>Событий пока нет.</i>`);
  }
  if (notice) lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);

  return {
    text: lines.join("\n"),
    reply_markup: {
      inline_keyboard: [
        [btn("Обновить", "nav:log", "timer", "primary"), btn("Главная", "nav:home", "home")],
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
    `${em("clover")} <b>Atlas AutoHop (${escHtml(mode)}) — Спрауты</b>`,
    `${em("timer")} <i>${escHtml(headerTag)}</i>`,
  ];

  const rarStr = data.periodRarityStr ? ` (${escHtml(data.periodRarityStr)})` : "";
  if (mode === "Main") {
    lines.push(
      `<blockquote>${em("car")} Твинков: <b>${Math.floor(Number(data.scoutsOnline) || 0)}</b> · ` +
      `Комната: <b>${Math.floor(Number(data.roomScanned) || 0)}</b> серв.\n` +
      `${em("trophy")} Лопнуто: <b>${Math.floor(Number(data.periodSprouts) || 0)}</b>${rarStr}</blockquote>`
    );
  } else {
    lines.push(
      `<blockquote>${em("home")} Серверов: <b>${Math.floor(Number(data.periodServers) || 0)}</b> (~${Math.floor(Number(data.ratePer10m) || 0)}/10м)\n` +
      `${em("trophy")} Спраутов: <b>${Math.floor(Number(data.periodSprouts) || 0)}</b>${rarStr}</blockquote>`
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
    lines.push(`${em("cash")} Мёд со спраутов: <b>+${fmtNum(data.periodHoney)}</b>`);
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
          btn("Пульт", "nav:home", "hive", "primary"),
          btn("Лог",   "nav:log",  "news"),
          btn("Отчёт", "act:rpt",  "tg"),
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
  if (!out.ok && payload && payload.reply_markup) {
    const desc = String(out.description || "").toLowerCase();
    if (desc.includes("emoji") || desc.includes("style") || desc.includes("button") || desc.includes("entity")) {
      const fallback = { ...payload, reply_markup: stripPremiumButtonProps(payload.reply_markup) };
      if (typeof fallback.text === "string" && desc.includes("emoji")) {
        fallback.text = fallback.text.replace(/<tg-emoji[^>]*>([^<]*)<\/tg-emoji>/g, "$1");
      }
      out = await sendOnce(fallback);
    }
  }
  return out;
}
