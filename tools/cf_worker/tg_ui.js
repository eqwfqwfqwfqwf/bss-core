// ============================================================================
// Atlas BSS :: tools/cf_worker/tg_ui.js
// Telegram Bot API 9.4 Premium UI Renderer & Declarative Settings Schema
// - Verified custom_emoji_id map from: AdaptivePixelEmoji, Ilikeai, ApplicationEmojiCheapLuxuryAIBot
// - 100% inline_keyboard inside message text (zero ReplyKeyboard clutter)
// - Colored buttons (style: primary/success/danger) + icon_custom_emoji_id + auto-fallback
// ============================================================================

export const EMOJI = {
  // AdaptivePixelEmoji (40 adaptive light/dark pixel icons)
  crown:   { id: "5373346752671804066", fb: "👑" },
  star:    { id: "5460980668378931880", fb: "⭐" },
  fire:    { id: "5303040337059543238", fb: "🔥" },
  trophy:  { id: "5312160339335347417", fb: "🏆" },
  gift:    { id: "5235695112419303615", fb: "🎁" },
  ok:      { id: "5294436345039577067", fb: "🆗" },
  off:     { id: "5339428493992162714", fb: "🚫" },
  hop:     { id: "5314310000531766389", fb: "🛫" },
  cash:    { id: "5372874186010158207", fb: "💵" },
  save:    { id: "5373342633798167891", fb: "💾" },
  diamond: { id: "5307554373457440075", fb: "💎" },
  bell:    { id: "5373136788900571050", fb: "🔔" },
  edit:    { id: "5301173701323028420", fb: "✏️" },
  timer:   { id: "5296482716567495148", fb: "⌛" },
  skull:   { id: "5343978724079467577", fb: "💀" },
  folder:  { id: "5298853345241358103", fb: "🗂" },
  monitor: { id: "5346207996789684577", fb: "🖥" },
  coin:    { id: "5318972874726339331", fb: "🪙" },
  trash:   { id: "5235927882466876283", fb: "🗑" },
  home:    { id: "5305757775752620395", fb: "🏠" },
  battery: { id: "5318941109148219631", fb: "🔋" },
  sleep:   { id: "5319193000390194359", fb: "💤" },
  quest:   { id: "5237868881267153432", fb: "🔖" },
  arrow:   { id: "5296587908906511469", fb: "➡️" },
  alert:   { id: "5258382581375723416", fb: "❗️" },
  pill:    { id: "5345952703933609287", fb: "💊" },
  news:    { id: "5373318693650458620", fb: "📰" },
  plus:    { id: "5343584360182349563", fb: "➕" },
  thumb:   { id: "5339256974473199519", fb: "👍" },
  // Ilikeai
  bot:     { id: "5271868220339413685", fb: "🤖" },
  sync:    { id: "5246825687670612478", fb: "🤝" },
  cool:    { id: "5244640786267530879", fb: "😎" },
  game:    { id: "5249028146900002082", fb: "👾" },
  rich:    { id: "5247086808797306335", fb: "🤑" },
  // ApplicationEmojiCheapLuxuryAIBot
  bag:     { id: "6240090987163558767", fb: "💰" },
  egg:     { id: "6237995064597945583", fb: "🥚" },
  app:     { id: "6237784705689723439", fb: "📱" },
};

export function escHtml(s) {
  return String(s ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;");
}

export function em(key) {
  const e = EMOJI[key];
  if (!e) return "";
  return `<tg-emoji emoji-id="${e.id}">${e.fb}</tg-emoji>`;
}

export function btn(text, cb, emojiKey, style) {
  const b = { text: String(text), callback_data: String(cb).slice(0, 64) };
  if (emojiKey && EMOJI[emojiKey]) {
    b.icon_custom_emoji_id = EMOJI[emojiKey].id;
  }
  if (style === "primary" || style === "success" || style === "danger") {
    b.style = style;
  }
  return b;
}

export function fmtNum(n) {
  const v = Number(n) || 0;
  const abs = Math.abs(v);
  if (abs >= 1e12) return (v / 1e12).toFixed(2) + "T";
  if (abs >= 1e9) return (v / 1e9).toFixed(2) + "B";
  if (abs >= 1e6) return (v / 1e6).toFixed(2) + "M";
  if (abs >= 1e3) return (v / 1e3).toFixed(1) + "K";
  return String(Math.floor(v));
}

export function fmtAgo(sec) {
  if (sec === null || sec === undefined) return "—";
  const s = Math.max(0, Math.floor(sec));
  if (s < 60) return `${s}с`;
  const m = Math.floor(s / 60);
  if (m < 60) return `${m}м`;
  return `${Math.floor(m / 60)}ч ${m % 60}м`;
}

// 17 standard Bee Swarm Simulator fields (matches Atlas.State.FieldTokens)
export const BSS_FIELDS = [
  "Sunflower Field",
  "Dandelion Field",
  "Mushroom Field",
  "Blue Flower Field",
  "Clover Field",
  "Spider Field",
  "Strawberry Field",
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
  if (!f || f === "None") return "None";
  return String(f)
    .replace(" Field", "")
    .replace(" Patch", "")
    .replace(" Forest", "");
}

// Declarative schema for ALL 8 remote-controllable settings categories
// Every sec/key maps 1:1 to real Atlas.Config[sec][key] in atlas_bss/core/config.lua!
export const SETTINGS_CATEGORIES = {
  hop: {
    title: "AutoHop (Спрауты)",
    icon: "hop",
    items: [
      { id: "en",   sec: "autohop", key: "enabled",           label: "AutoHop",          type: "bool" },
      { id: "mode", sec: "autohop", key: "mode",              label: "Роль",             type: "cycle", opts: ["Solo", "Scout (Twink)", "Main"] },
      { id: "rar",  sec: "autohop", key: "min_rarity",        label: "Мин. редкость",    type: "cycle", opts: ["Any", "Rare+", "Moon+", "Gummy+", "Epic+"] },
      { id: "trb",  sec: "autohop", key: "turbo",             label: "Turbo Fast-Hop",   type: "bool" },
      { id: "asc",  sec: "autohop", key: "auto_scout_others", label: "Auto-Scout Alts",  type: "bool" },
      { id: "cnv",  sec: "autohop", key: "auto_convert",      label: "Convert Full Bag", type: "bool" },
      { id: "dly",  sec: "autohop", key: "hop_delay",         label: "Scan Wait (с)",    type: "cycle", opts: [0, 1, 2, 3, 5] },
      { id: "tge",  sec: "autohop", key: "tg_enabled",        label: "TG Отчёты",        type: "bool" },
      { id: "tgi",  sec: "autohop", key: "tg_interval",       label: "Интервал TG",      type: "cycle", opts: ["5 min", "10 min", "15 min", "30 min"] },
    ],
    actions: [
      { label: "Прыгнуть сейчас", cb: "act:hop",     icon: "hop",   style: "primary" },
      { label: "Отчёт сейчас",    cb: "act:rpt",     icon: "news",  style: "primary" },
      { label: "Сброс статы",     cb: "act:rst_hop", icon: "trash", style: "danger" },
    ],
  },
  farm: {
    title: "Фарм и Поля",
    icon: "fire",
    items: [
      { id: "en",   sec: "autofarm", key: "enabled",        label: "Autofarm",         type: "bool" },
      { id: "f1",   sec: "autofarm", key: "field1",         label: "Поле 1",           type: "field" },
      { id: "f2",   sec: "autofarm", key: "field2",         label: "Поле 2",           type: "field", allowNone: true },
      { id: "f3",   sec: "autofarm", key: "field3",         label: "Поле 3",           type: "field", allowNone: true },
      { id: "dig",  sec: "autofarm", key: "autodig",        label: "Auto Dig",         type: "bool" },
      { id: "spr",  sec: "autofarm", key: "sprinklers",     label: "Sprinklers",       type: "bool" },
      { id: "igh",  sec: "autofarm", key: "ignorehoney",    label: "Ignore Honey Tok", type: "bool" },
      { id: "bub",  sec: "autofarm", key: "bubbles",        label: "Bubbles",          type: "bool" },
      { id: "flm",  sec: "autofarm", key: "flames",         label: "Flames",           type: "bool" },
      { id: "mrk",  sec: "autofarm", key: "marks",          label: "Marks",            type: "bool" },
      { id: "prc",  sec: "autofarm", key: "precise",        label: "Precise Targets",  type: "bool" },
      { id: "coc",  sec: "autofarm", key: "coconuts",       label: "Coconuts",         type: "bool" },
      { id: "bal",  sec: "autofarm", key: "balloons",       label: "Balloons",         type: "bool" },
      { id: "cld",  sec: "autofarm", key: "clouds",         label: "Clouds",           type: "bool" },
      { id: "blm",  sec: "autofarm", key: "blooms",         label: "Blooms",           type: "bool" },
      { id: "pet",  sec: "autofarm", key: "petals",         label: "Petals",           type: "bool" },
      { id: "lf",   sec: "autofarm", key: "leaves",         label: "Leaves",           type: "bool" },
      { id: "spk",  sec: "autofarm", key: "sparklesany",    label: "Sparkles",         type: "bool" },
      { id: "gds",  sec: "autofarm", key: "guiding",        label: "Guiding Star",     type: "bool" },
      { id: "bdg",  sec: "autofarm", key: "badges",         label: "Badges",           type: "bool" },
    ],
  },
  conv: {
    title: "Конверт и Маски",
    icon: "coin",
    items: [
      { id: "hon",  sec: "convert", key: "honey",        label: "Convert Honey",  type: "bool" },
      { id: "hat",  sec: "convert", key: "honeyat",      label: "Honey At %",     type: "cycle", opts: [80, 90, 95, 100] },
      { id: "bal",  sec: "convert", key: "balloon",      label: "Convert Balloon",type: "bool" },
      { id: "bat",  sec: "convert", key: "balloonat",    label: "Balloon (min)",  type: "cycle", opts: [10, 20, 30, 40, 50] },
      { id: "hmk",  sec: "convert", key: "honeymask",    label: "Honey Mask",     type: "bool" },
      { id: "dmk",  sec: "convert", key: "defaultmask",  label: "Default Mask",   type: "cycle", opts: ["Diamond Mask", "Demon Mask", "Gummy Mask", "Bubble Mask", "Fire Mask", "Honey Mask", "Beekeeper's Mask"] },
      { id: "ins",  sec: "convert", key: "instant",      label: "Instant Conv",   type: "bool" },
      { id: "fld",  sec: "convert", key: "convertfield", label: "In Field Only",  type: "bool" },
      { id: "rst",  sec: "convert", key: "resetconvert", label: "Reset Convert",  type: "bool" },
      { id: "enz",  sec: "convert", key: "enzymes",      label: "Balloon Enzymes",type: "bool" },
    ],
  },
  comb: {
    title: "Бой, Боссы и Мобы",
    icon: "skull",
    items: [
      { id: "avd",  sec: "combat", key: "avoidmobs",  label: "Avoid Mobs",    type: "bool" },
      { id: "vic",  sec: "combat", key: "vicious",    label: "Vicious Bee",   type: "bool" },
      { id: "wnd",  sec: "combat", key: "windy",      label: "Windy Bee",     type: "bool" },
      { id: "mnd",  sec: "combat", key: "mondo",      label: "Mondo Chick",   type: "bool" },
      { id: "mlt",  sec: "combat", key: "lootmondo",  label: "Loot Mondo",    type: "bool" },
      { id: "crb",  sec: "combat", key: "crab",       label: "Coconut Crab",  type: "bool" },
      { id: "crm",  sec: "combat", key: "crabmethod", label: "Crab Method",   type: "cycle", opts: ["Walk", "Tween"] },
      { id: "tnl",  sec: "combat", key: "tunnelbear", label: "Tunnel Bear",   type: "bool" },
      { id: "kbt",  sec: "combat", key: "kingbeetle", label: "King Beetle",   type: "bool" },
      { id: "snl",  sec: "combat", key: "snail",      label: "Stump Snail",   type: "bool" },
      { id: "ant",  sec: "combat", key: "ant",        label: "Ant Challenge", type: "bool" },
      { id: "stg",  sec: "combat", key: "stingers",   label: "Auto Stingers", type: "bool" },
      { id: "blv",  sec: "combat", key: "babylove",   label: "Baby Love",     type: "bool" },
      { id: "ldb",  sec: "combat", key: "ladybug",    label: "Ladybug",       type: "bool" },
      { id: "btl",  sec: "combat", key: "beetle",     label: "Rhino Beetle",  type: "bool" },
      { id: "spd",  sec: "combat", key: "spider",     label: "Spider",        type: "bool" },
      { id: "mnt",  sec: "combat", key: "mantis",     label: "Mantis",        type: "bool" },
      { id: "scr",  sec: "combat", key: "scorpion",   label: "Scorpion",      type: "bool" },
      { id: "wrw",  sec: "combat", key: "werewolf",   label: "Werewolf",      type: "bool" },
      { id: "aph",  sec: "combat", key: "aphid",      label: "Aphid",         type: "bool" },
    ],
  },
  qst: {
    title: "Авто-Квесты и NPC",
    icon: "quest",
    items: [
      { id: "en",   sec: "autoquest", key: "enabled",      label: "AutoQuest",       type: "bool" },
      { id: "clm",  sec: "autoquest", key: "claim",        label: "Auto Claim",      type: "bool" },
      { id: "pol",  sec: "autoquest", key: "pollen",       label: "Pollen Tasks",    type: "bool" },
      { id: "goo",  sec: "autoquest", key: "goo",          label: "Goo Tasks",       type: "bool" },
      { id: "mob",  sec: "autoquest", key: "mobs",         label: "Mob Tasks",       type: "bool" },
      { id: "ant",  sec: "autoquest", key: "ants",         label: "Ant Tasks",       type: "bool" },
      { id: "puf",  sec: "autoquest", key: "puffshrooms",  label: "Puff Tasks",      type: "bool" },
      { id: "toy",  sec: "autoquest", key: "toys",         label: "Toy Tasks",       type: "bool" },
      { id: "plt",  sec: "autoquest", key: "planters",     label: "Planter Tasks",   type: "bool" },
      { id: "mm",   sec: "autoquest", key: "memorymatch",  label: "Memory Match",    type: "bool" },
      { id: "jb",   sec: "autoquest", key: "sharebeans",   label: "Share J-Beans",   type: "bool" },
      { id: "ws",   sec: "autoquest", key: "windshrine",   label: "Wind Shrine",     type: "bool" },
      { id: "crf",  sec: "autoquest", key: "craft",        label: "Auto Craft",      type: "bool" },
      { id: "lvl",  sec: "autoquest", key: "levelbees",    label: "Level Bees",      type: "bool" },
      { id: "blk",  sec: "autoquest", key: "blackbear",    label: "NPC: Black Bear", type: "bool" },
      { id: "brn",  sec: "autoquest", key: "brownbear",    label: "NPC: Brown Bear", type: "bool" },
      { id: "mth",  sec: "autoquest", key: "motherbear",   label: "NPC: Mother Bear",type: "bool" },
      { id: "pnd",  sec: "autoquest", key: "pandabear",    label: "NPC: Panda Bear", type: "bool" },
      { id: "sci",  sec: "autoquest", key: "sciencebear",  label: "NPC: Science",    type: "bool" },
      { id: "plr",  sec: "autoquest", key: "polarbear",    label: "NPC: Polar Bear", type: "bool" },
      { id: "bck",  sec: "autoquest", key: "buckobee",     label: "NPC: Bucko Bee",  type: "bool" },
      { id: "rly",  sec: "autoquest", key: "rileybee",     label: "NPC: Riley Bee",  type: "bool" },
      { id: "hny",  sec: "autoquest", key: "honeybee",     label: "NPC: Honey Bee",  type: "bool" },
      { id: "dpr",  sec: "autoquest", key: "dapperbear",   label: "NPC: Dapper",     type: "bool" },
      { id: "spr",  sec: "autoquest", key: "spiritbear",   label: "NPC: Spirit",     type: "bool" },
      { id: "ont",  sec: "autoquest", key: "onett",        label: "NPC: Onett",      type: "bool" },
    ],
  },
  prog: {
    title: "AutoProg (Прогрессия)",
    icon: "star",
    items: [
      { id: "en",   sec: "autoprog", key: "enabled",               label: "AutoProg",      type: "bool" },
      { id: "clr",  sec: "autoprog", key: "hive_color",            label: "Цвет улья",     type: "cycle", opts: ["Blue", "Red"] },
      { id: "tbe",  sec: "autoprog", key: "target_bees",           label: "Цель пчёл",     type: "cycle", opts: [35, 40, 45, 50] },
      { id: "aft",  sec: "autoprog", key: "after_goal",            label: "После цели",    type: "cycle", opts: ["Farm", "Stop"] },
      { id: "crb",  sec: "autoprog", key: "farm_crab",             label: "Farm Crab",     type: "bool" },
      { id: "snl",  sec: "autoprog", key: "farm_snail",            label: "Farm Snail",    type: "bool" },
      { id: "tkt",  sec: "autoprog", key: "buy_ticket_shop_items", label: "Ticket Shop",   type: "bool" },
      { id: "amu",  sec: "autoprog", key: "auto_amulets",          label: "Auto Amulets",  type: "bool" },
      { id: "crf",  sec: "autoprog", key: "craft_gear_mats",       label: "Craft Gear",    type: "bool" },
      { id: "beeq", sec: "autoprog", key: "auto_beequips",         label: "Auto Beequips", type: "bool" },
    ],
  },
  wrld: {
    title: "Мир: Плантеры / Игрушки / RBC",
    icon: "gift",
    items: [
      { id: "ple",  sec: "planters",    key: "enabled",        label: "Planters",        type: "bool" },
      { id: "plm",  sec: "planters",    key: "method",         label: "Planter Mode",    type: "cycle", opts: ["Manual", "Nectar", "Cycles"] },
      { id: "tye",  sec: "toys",        key: "enabled",        label: "Toys Master",     type: "bool" },
      { id: "wlc",  sec: "toys",        key: "wealthclock",    label: "Wealth Clock",    type: "bool" },
      { id: "hst",  sec: "toys",        key: "honeystorm",     label: "Honeystorm",      type: "bool" },
      { id: "mtr",  sec: "toys",        key: "meteor",         label: "Meteor Shower",   type: "bool" },
      { id: "ssm",  sec: "toys",        key: "sproutsummoner", label: "Sprout Summoner", type: "bool" },
      { id: "stk",  sec: "toys",        key: "stacker",        label: "Sticker Stack",   type: "bool" },
      { id: "bst",  sec: "boosters",    key: "enabled",        label: "Field Boosters",  type: "bool" },
      { id: "spr",  sec: "sprouts",     key: "enabled",        label: "AF Sprouts",      type: "bool" },
      { id: "puf",  sec: "puffshrooms", key: "enabled",        label: "Puffshrooms",     type: "bool" },
      { id: "rbc",  sec: "rbc",         key: "enabled",        label: "Robo Bear (RBC)", type: "bool" },
      { id: "dgl",  sec: "dispensers",  key: "glue",           label: "Glue Disp",       type: "bool" },
      { id: "drj",  sec: "dispensers",  key: "royaljelly",     label: "RJ Disp",         type: "bool" },
      { id: "dcc",  sec: "dispensers",  key: "coconut",        label: "Coconut Disp",    type: "bool" },
      { id: "dbl",  sec: "dispensers",  key: "blueberry",      label: "Blueberry Disp",  type: "bool" },
      { id: "dst",  sec: "dispensers",  key: "strawberry",     label: "Strawberry Disp", type: "bool" },
      { id: "mmb",  sec: "memorymatch", key: "basic",          label: "MM Basic",        type: "bool" },
      { id: "mmm",  sec: "memorymatch", key: "mega",           label: "MM Mega",         type: "bool" },
      { id: "mmx",  sec: "memorymatch", key: "extreme",        label: "MM Extreme",      type: "bool" },
    ],
  },
  move: {
    title: "Движение и Anti-Lag",
    icon: "battery",
    items: [
      { id: "mov",  sec: "vars",    key: "movement",      label: "Режим хода",     type: "cycle", opts: ["Walk", "Tween"] },
      { id: "wse",  sec: "vars",    key: "wsenabled",     label: "WalkSpeed",      type: "bool" },
      { id: "ws",   sec: "vars",    key: "walkspeed",     label: "WS Value",       type: "cycle", opts: [45, 65, 82, 100, 120] },
      { id: "tws",  sec: "vars",    key: "tweenspeed",    label: "TweenSpeed",     type: "cycle", opts: [4, 6, 8, 10, 12] },
      { id: "ag",   sec: "vars",    key: "antiglide",     label: "Anti-Glide",     type: "bool" },
      { id: "can",  sec: "vars",    key: "cannon",        label: "Red Cannon",     type: "bool" },
      { id: "jmp",  sec: "vars",    key: "jumpshortcuts", label: "Jump Shortcuts", type: "bool" },
      { id: "arj",  sec: "misc",    key: "autorejoin",    label: "Auto Rejoin",    type: "bool" },
      { id: "al1",  sec: "antilag", key: "particles",     label: "AL: Particles",  type: "bool" },
      { id: "al2",  sec: "antilag", key: "flowers",       label: "AL: Flowers",    type: "bool" },
      { id: "al3",  sec: "antilag", key: "decorations",   label: "AL: Decors",     type: "bool" },
      { id: "al4",  sec: "antilag", key: "norender",      label: "AL: 3D Off",     type: "bool" },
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
  return bees > 0 ? `${tag} · ${bees}🐝` : tag;
}

export function accIconKey(acc) {
  const role = acc && (acc.role || (acc.cfg && acc.cfg.autohop && acc.cfg.autohop.mode));
  if (role === "Main") return "crown";
  if (role === "Scout (Twink)") return "bot";
  return "game";
}

function buildAccountSwitcherRow(accounts, selectedUid) {
  const row = [];
  for (const acc of accounts.slice(0, 3)) {
    const isSel = selectedUid === acc.uid;
    const dot = acc.online ? "🟢" : "⚪";
    const bees = Number(acc.beeCount) || 0;
    const shortTag = acc.role === "Main" ? "Main" : acc.role === "Scout (Twink)" ? "Twink" : (acc.shortName || acc.uid.slice(-4));
    const txt = bees > 0 ? `${dot} ${shortTag} ${bees}` : `${dot} ${shortTag}`;
    row.push(btn(txt, `acc:${acc.uid}`, accIconKey(acc), isSel ? "primary" : undefined));
  }
  if (accounts.length > 1) {
    row.push(btn("Все", "acc:all", "sync", selectedUid === "all" ? "primary" : undefined));
  }
  return row;
}

function resolveTargetAccount(accounts, selectedUid) {
  if (selectedUid === "all") return accounts[0] || null;
  return accounts.find((a) => a.uid === selectedUid) || accounts[0] || null;
}

export function renderHome({ accounts, selectedUid, roomStats, notice }) {
  const isAll = selectedUid === "all" && accounts.length > 1;
  const acc = resolveTargetAccount(accounts, selectedUid);
  const lines = [];

  lines.push(`${em("crown")} <b>Atlas BSS · Remote Control</b>`);
  if (notice) {
    lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);
  }

  if (accounts.length === 0) {
    lines.push("");
    lines.push(`<blockquote>${em("alert")} <b>Аккаунты ещё не подключены</b>\nПерезапусти скрипт через <code>loader.lua</code> — аккаунты появятся здесь автоматически через 3 сек.</blockquote>`);
  } else if (isAll) {
    lines.push("");
    const accLines = accounts.map((a) => {
      const dot = a.online ? "🟢" : "⚪";
      const st = a.phase || (a.isRunning ? (a.curField || "Active") : "Paused");
      return `${dot} <b>${escHtml(accDisplayLabel(a))}</b> · <code>${escHtml(st.slice(0, 32))}</code> (${fmtAgo(a.seenAgoSec)})`;
    });
    lines.push(`<blockquote>${em("sync")} <b>Режим: ВСЕ АККАУНТЫ (${accounts.length})</b>\n${accLines.join("\n")}</blockquote>`);
  } else if (acc) {
    const dot = acc.online ? "🟢 Онлайн" : `⚪ Офлайн (${fmtAgo(acc.seenAgoSec)} назад)`;
    const runTxt = acc.isRunning === false ? "На паузе" : (acc.phase || acc.curField || "Активен");
    const ahOn = getCfgVal(acc, "autohop", "enabled") === true;
    const ahMode = getCfgVal(acc, "autohop", "mode") || acc.role || "Solo";
    const afOn = getCfgVal(acc, "autofarm", "enabled") === true;
    const f1 = shortFieldName(getCfgVal(acc, "autofarm", "field1") || acc.curField || "—");
    lines.push("");
    lines.push(
      `<blockquote>${em(accIconKey(acc))} <b>${escHtml(accDisplayLabel(acc))}</b> · ${dot}\n` +
      `${em("fire")} Статус: <code>${escHtml(String(runTxt).slice(0, 42))}</code>\n` +
      `${em("bag")} Мёд: <b>${fmtNum(acc.honey)}</b> | ${em("battery")} Сумка: <b>${Math.round(Number(acc.bagPct) || 0)}%</b>\n` +
      `${em("hop")} AutoHop: <b>${ahOn ? `ON (${escHtml(ahMode)})` : "OFF"}</b> | Поле: <b>${escHtml(f1)}</b>\n` +
      `${em("save")} Пресет: <code>${escHtml(acc.configName || "Preset 1")}</code></blockquote>`
    );
  }

  if (roomStats) {
    lines.push(
      `${em("monitor")} Комната <code>${escHtml(roomStats.room || "atlas1")}</code>: ` +
      `Твинки <b>${roomStats.scoutsOnline || 0}</b> · Основы <b>${roomStats.mainsOnline || 0}</b> · ` +
      `Очередь <b>${roomStats.queueSize || 0}</b> · Лопнуто <b>${roomStats.sproutsPoppedTotal || 0}</b>`
    );
  }

  const kb = [];
  if (accounts.length > 0) {
    kb.push(buildAccountSwitcherRow(accounts, selectedUid));
  }

  if (acc) {
    const afOn = getCfgVal(acc, "autofarm", "enabled") === true;
    const ahOn = getCfgVal(acc, "autohop", "enabled") === true;
    const aqOn = getCfgVal(acc, "autoquest", "enabled") === true;
    const apOn = getCfgVal(acc, "autoprog", "enabled") === true;
    const running = acc.isRunning !== false;
    const ahMode = String(getCfgVal(acc, "autohop", "mode") || acc.role || "Solo");

    kb.push([
      btn(`Autofarm: ${afOn ? "ON" : "OFF"}`, "q:af", afOn ? "fire" : "off", afOn ? "success" : "danger"),
      btn(`AutoHop: ${ahOn ? "ON" : "OFF"}`, "q:ah", ahOn ? "hop" : "off", ahOn ? "success" : "danger"),
    ]);
    kb.push([
      btn(`Quests: ${aqOn ? "ON" : "OFF"}`, "q:aq", "quest", aqOn ? "success" : undefined),
      btn(`AutoProg: ${apOn ? "ON" : "OFF"}`, "q:ap", "star", apOn ? "success" : undefined),
      btn(running ? "Пауза" : "Запуск", "q:run", running ? "sleep" : "ok", running ? "danger" : "success"),
    ]);
    kb.push([
      btn("Main",  "q:role:Main",          "crown", ahMode === "Main" ? "primary" : undefined),
      btn("Scout", "q:role:Scout (Twink)", "bot",   ahMode === "Scout (Twink)" ? "primary" : undefined),
      btn("Solo",  "q:role:Solo",          "cool",  ahMode === "Solo" ? "primary" : undefined),
      btn("Hop!",  "act:hop",              "hop"),
    ]);
  }

  kb.push([
    btn("Все настройки", "nav:hub",     "folder", "primary"),
    btn("Конфиги",       "nav:presets", "save"),
  ]);
  kb.push([
    btn("Лог комнаты", "nav:log", "news"),
    btn("Отчёт TG",    "act:rpt", "trophy"),
    btn("Обновить",    "nav:home","sync"),
  ]);

  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderSettingsHub({ accounts, selectedUid, notice }) {
  const isAll = selectedUid === "all" && accounts.length > 1;
  const acc = resolveTargetAccount(accounts, selectedUid);
  const targetLbl = isAll ? `Все аккаунты (${accounts.length})` : accDisplayLabel(acc);
  const lines = [
    `${em("folder")} <b>Все настройки Atlas BSS</b>`,
    `<blockquote>${em(isAll ? "sync" : accIconKey(acc))} Аккаунт: <b>${escHtml(targetLbl)}</b>\nВыбери нужный раздел — изменения сразу улетят в игру.</blockquote>`,
  ];
  if (notice) lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);

  const kb = [];
  if (accounts.length > 0) {
    kb.push(buildAccountSwitcherRow(accounts, selectedUid));
  }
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
    btn("Конфиги / Пресеты", "nav:presets", "save", "primary"),
    btn("Главная",           "nav:home",    "home"),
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
    `${em(cat.icon)} <b>${escHtml(cat.title)}</b>${totalPages > 1 ? ` <i>(${curPage + 1}/${totalPages})</i>` : ""}`,
    `<blockquote>${em(isAll ? "sync" : accIconKey(acc))} Аккаунт: <b>${escHtml(targetLbl)}</b>${acc && !acc.online ? ` (офлайн, команды встанут в очередь)` : ""}</blockquote>`,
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
        const shortVal = curStr.replace(" Mask", "").replace(" (Twink)", "");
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
          "fire",
          "primary"
        ));
      }
    }
    kb.push(row);
  }

  if (Array.isArray(cat.actions) && cat.actions.length > 0) {
    kb.push(cat.actions.map((a) => btn(a.label, a.cb, a.icon, a.style)));
  }

  const navRow = [];
  if (totalPages > 1) {
    const prevP = (curPage - 1 + totalPages) % totalPages;
    const nextP = (curPage + 1) % totalPages;
    navRow.push(btn(`◀ Стр ${prevP + 1}`, `cat:${catKey}:${prevP}`));
    navRow.push(btn(`Стр ${nextP + 1} ▶`, `cat:${catKey}:${nextP}`));
  }
  if (navRow.length > 0) kb.push(navRow);

  kb.push([
    btn("Все разделы", "nav:hub",  "folder"),
    btn("Главная",     "nav:home", "home"),
  ]);

  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderFieldPicker({ accounts, selectedUid, fieldKey, notice }) {
  const acc = resolveTargetAccount(accounts, selectedUid);
  const curField = String(getCfgVal(acc, "autofarm", fieldKey) || "None");
  const slotNum = fieldKey === "field1" ? "1" : fieldKey === "field2" ? "2" : "3";
  const allowNone = fieldKey !== "field1";

  const lines = [
    `${em("fire")} <b>Выбор поля · Поле ${slotNum}</b>`,
    `<blockquote>Аккаунт: <b>${escHtml(accDisplayLabel(acc))}</b>\nТекущее: <b>${escHtml(curField)}</b></blockquote>`,
  ];
  if (notice) lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);

  const kb = [];
  if (allowNone) {
    kb.push([btn("None (отключить слот)", `fset:${fieldKey}:-1`, "off", curField === "None" ? "primary" : undefined)]);
  }
  for (let i = 0; i < BSS_FIELDS.length; i += 3) {
    const row = [];
    for (let j = i; j < Math.min(i + 3, BSS_FIELDS.length); j++) {
      const fn = BSS_FIELDS[j];
      const active = curField === fn;
      row.push(btn(shortFieldName(fn), `fset:${fieldKey}:${j}`, active ? "ok" : undefined, active ? "success" : undefined));
    }
    kb.push(row);
  }
  kb.push([
    btn("Назад (Фарм)", "cat:farm:0", "folder"),
    btn("Главная",      "nav:home",   "home"),
  ]);
  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderPresets({ accounts, selectedUid, notice }) {
  const acc = resolveTargetAccount(accounts, selectedUid);
  const presets = (acc && Array.isArray(acc.presets) && acc.presets.length > 0)
    ? acc.presets
    : ["Preset 1"];
  const cur = (acc && acc.configName) || "Preset 1";

  const lines = [
    `${em("save")} <b>Конфиги и Пресеты</b>`,
    `<blockquote>${em(accIconKey(acc))} Аккаунт: <b>${escHtml(accDisplayLabel(acc))}</b>\nАктивный конфиг: <code>${escHtml(cur)}</code>\nДоступно пресетов: <b>${presets.length}</b></blockquote>`,
    `<i>Нажми на пресет, чтобы загрузить его на аккаунт, или изолируй личный профиль, чтобы основа и твинк не перезаписывали друг друга.</i>`,
  ];
  if (notice) lines.push(`${em("thumb")} <i>${escHtml(notice)}</i>`);

  const kb = [];
  if (accounts.length > 0) {
    kb.push(buildAccountSwitcherRow(accounts, selectedUid));
  }
  for (let i = 0; i < Math.min(presets.length, 12); i += 2) {
    const row = [];
    for (let j = i; j < Math.min(i + 2, Math.min(presets.length, 12)); j++) {
      const pName = presets[j];
      const isCur = pName === cur;
      row.push(btn(
        isCur ? `${pName} ✓` : pName,
        `prs:load:${j}`,
        isCur ? "ok" : "save",
        isCur ? "success" : undefined
      ));
    }
    kb.push(row);
  }
  kb.push([
    btn("Личный профиль", "prs:isolate", "crown", "primary"),
    btn("+ Новый пресет", "prs:new",     "plus"),
  ]);
  kb.push([
    btn("Сохранить",  "prs:save",  "save", "success"),
    btn("Главная",    "nav:home",  "home"),
  ]);
  return { text: lines.join("\n"), reply_markup: { inline_keyboard: kb } };
}

export function renderRoomLog({ roomDebug, notice }) {
  const st = (roomDebug && roomDebug.stats) || {};
  const evs = (roomDebug && Array.isArray(roomDebug.events)) ? roomDebug.events.slice(0, 12) : [];
  const q = (roomDebug && Array.isArray(roomDebug.queue)) ? roomDebug.queue : [];

  const lines = [
    `${em("news")} <b>Живой лог комнаты <code>${escHtml(roomDebug?.room || "atlas1")}</code></b>`,
    `<blockquote>${em("monitor")} Твинки: <b>${roomDebug?.scoutsOnline || 0}</b> · Основы: <b>${roomDebug?.mainsOnline || 0}</b> · Очередь: <b>${roomDebug?.queueSize || 0}</b>\n` +
    `${em("trophy")} Серверов: <b>${st.serversScanned || 0}</b> · Найдено: <b>${st.sproutsFound || 0}</b> · Забрано: <b>${st.claimsTotal || 0}</b> · Лопнуто: <b>${st.sproutsPoppedTotal || 0}</b></blockquote>`,
  ];
  if (q.length > 0) {
    const qLines = q.slice(0, 4).map((it) => `• <b>${escHtml(it.rarityName)}</b> @ ${escHtml(it.field)} (${it.players}/${it.maxPlayers}p, ${it.ageSec}с)`);
    lines.push(`${em("hop")} <b>В очереди сейчас:</b>\n${qLines.join("\n")}`);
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
        [btn("Обновить лог", "nav:log", "sync", "primary"), btn("Главная", "nav:home", "home")],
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
    `${em("hop")} <b>Atlas AutoHop (${escHtml(mode)}) — Спрауты</b>`,
    `${em("timer")} <i>${escHtml(headerTag)}</i>`,
  ];

  const rarStr = data.periodRarityStr ? ` (${escHtml(data.periodRarityStr)})` : "";
  if (mode === "Main") {
    lines.push(
      `<blockquote>${em("bot")} Твинков: <b>${Math.floor(Number(data.scoutsOnline) || 0)}</b> | ` +
      `Комната: <b>${Math.floor(Number(data.roomScanned) || 0)}</b> серв.\n` +
      `${em("trophy")} Лопнуто за период: <b>${Math.floor(Number(data.periodSprouts) || 0)}</b>${rarStr}</blockquote>`
    );
  } else {
    lines.push(
      `<blockquote>${em("monitor")} Серверов: <b>${Math.floor(Number(data.periodServers) || 0)}</b> (~${Math.floor(Number(data.ratePer10m) || 0)}/10м)\n` +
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
    lines.push(`${em("bag")} Мёд со спраутов: <b>+${fmtNum(data.periodHoney)}</b>`);
  }

  const totRarStr = data.totalRarityStr ? ` (${escHtml(data.totalRarityStr)})` : "";
  lines.push(
    `${em("star")} <b>Сессия (${escHtml(data.elapsedStr || "0м")}):</b> ` +
    `Серв. <b>${Math.floor(Number(data.totalServers) || 0)}</b> | ` +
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
          btn("Открыть пульт", "nav:home", "crown", "primary"),
          btn("Лог комнаты",   "nav:log",  "news"),
          btn("Обновить",      "act:rpt",  "sync"),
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
