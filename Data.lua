local ADDON, ns = ...

--[[
  Activity definitions.

  Quest IDs are NOT hardcoded: they change between patches and differ for
  rotating quests (Special Assignments). Instead each activity has title
  patterns (plain, case-insensitive substring match). The first time a
  matching quest enters your quest log or is turned in, its quest ID is
  learned account-wide, after which completion is detected with
  C_QuestLog.IsQuestFlaggedCompleted on every character.

  Learned IDs can be reviewed / cleared in the Setup tab or with
  /gc forget <key>, and set manually with /gc learn <key> <questID>.

  gold    = default estimated gold per completion (replaced automatically by
            the real average once you've opened a cache / turned one in)
  bags    = smaller bags from its events: { [itemID] = exact name } (any
            other key when the ID isn't known). Every
            one opened is credited to the activity (before, during or after
            the quest); it's never a completion
  bagsPer / bagGold = how many of them one completion takes, and gold in
            each until its average is known: only for the estimate
  minutes = your estimated time per completion (used for gold/minute routing)
  count   = completions available per week
  caches  = names of the reward container(s); gold looted from these is
            attributed to the activity
  cacheIDs = item IDs of those containers (more reliable than the name)
  cacheSource = cashflow line for gold from its caches (default "Weekly Cache")
  zone    = default zone; overwritten by the zone you actually turn it in
  unlockPerChar = every character has to do the unlock quests, or skip them
            once another one has (else: once per Warband)
  unlock  = what has to be done before it's offered (shown on hover;
            and in the Unlock guide)
  unlockNeeds = what a character needs before the first unlock quest
            (unlockLevel = the level in it: orange while you're below it)
  unlockSteps = the unlock quests in order: id, name, who starts it, where
            (at = { mapID, x, y }, nil when not known). Whether they're done
            is read from the Warband's completed quests
            (accept = true: having it in the quest log is enough)
            text = what to do, spots = { { label, zone, { mapID, x, y } } },
            group = quests taken together, in any order
  unlockPaths = { name = steps }: ways the chain can end, after unlockSteps
            (the one you've started, else ns.UnlockWeekPath's)
  minLevel = character level needed to pick it up (default 80)
  backlog = how many can be up at once after skipping weeks
  families = kinds of quest that each reset every second week, a week
            apart ({ kind = { [questID] = true } }; the activity's other
            quests are the "main" kind): one completion per kind
  eventTab = names it has in the map's Events tab: where it is (marker,
            zone), whether it's running, and reward claimed = done
            (eventDone = false: location only; eventMarker: clicking it
            goes to the event's spot; pickupMoves: a quest giver you
            talked to only counts the week you talked to them)
  again90 = a level-90 version is offered on reaching 90, even if the
            80-89 one was done this week
  remind  = default minutes before an event starts to remind you (0 = off)
  pickup  = { mapID, x, y }: where the quest giver stands, until the addon
            learns it in game (then the learned spot wins)
  pickupWeeks = the same for a giver that takes turns between zones:
            { [ns.UnlockWeekPath()] = { mapID, x, y, name } }
--]]

ns.ACTIVITIES = {
  -- Apex Cache: two kinds of quest take turns. A "Midnight: X" weekly from
  -- Lady Liadrin in Silvermoon (Unity Against the Void, or Saltheril's
  -- Soiree) and Trailing Xal'atath each reset every second week, a week
  -- apart. Both are up on a fresh 90, or after two weeks without them.
  { key = "apex", name = "Apex Cache", short = "Apex",
    desc = "A 'Midnight:' weekly (Unity Against the Void) and Trailing Xal'atath each give an Apex Cache. Each resets every second week, a week apart, so one or both can be up.",
    -- the second kind of quest; every other Apex quest is the "Midnight:" kind
    families = { xalatath = { [98172] = true } },
    -- not "Saltheril": the "Saltheril's Soiree" world quest has nothing to
    -- do with it ("Midnight: Saltheril's Soiree" is matched by "Midnight:")
    patterns = { "Unity Against the Void", "Midnight:" },
    caches = { "Apex Cache" }, cacheIDs = { [279527] = true },
    ids = {
      [93912] = "Midnight: Raid", [93911] = "Midnight: Dungeons",
      [94457] = "Midnight: Battlegrounds", [93769] = "Midnight: Housing",
      [93910] = "Midnight: Prey", [93913] = "Midnight: World Boss",
      [93767] = "Midnight: Arcantina", [93890] = "Midnight: Abundance",
      [93889] = "Midnight: Saltheril's Soiree", [98232] = "Midnight: Vaults of Atal'Utek",
      [93909] = "Midnight: Delves", [93766] = "Midnight: World Quests",
      [95843] = "Midnight: Ritual Sites", [95842] = "Midnight: Void Assaults",
      [98172] = "Trailing Xal'atath", -- no "Midnight:" in its name, so only known by ID
    },
    -- (every quest Wowhead lists as rewarding the Apex Cache, item 279527)
    pickup = { 2393, 0.49, 0.65 }, -- Silvermoon City
    gold = 2000, minutes = 10, count = 1, enabled = true, minLevel = 90 },

  { key = "venom", name = "Turn Back the Surge", short = "Surge",
    desc = "Weekly quest: 3 Curse Surges. Rewards the Venom-Covered Chest, and each surge gives a Venom-Soaked Satchel.",
    patterns = { "Turn Back the Surge" },
    caches = { "Venom-Covered Chest" }, cacheIDs = { [275911] = true },
    bags = { [275899] = "Venom-Soaked Satchel" }, bagsPer = 3, bagGold = 160,
    ids = { [96995] = "Turn Back the Surge" },
    gold = 2500, minutes = 15, count = 1, enabled = true, minLevel = 90 },

  { key = "harandar", name = "Harandar", short = "Hrnd",
    desc = "Legends of the Haranir weekly",
    patterns = { "Legends of the Haranir", "Haranir" },
    caches = { "Avid Learner's Supply Pack" }, cacheIDs = { [269703] = true, [279525] = true }, zone = "Harandar",
    -- the weekly "The Story of ..." quests (one per week, per Wowhead);
    -- 88993-88997 are the one-time story quests (see NOT_WEEKLY)
    ids = { [92716] = "The Story of ...", [92719] = "The Story of ...",
            [92720] = "The Story of Aln'hara's Bloom", [92721] = "The Story of ...",
            [92722] = "The Story of ...", [92724] = "The Story of ...",
            [92725] = "The Story of ..." },
    pickup = { 2413, 0.54, 0.53 }, -- Harandar
    gold = 2000, minutes = 5, count = 1, enabled = true, again90 = true },

  -- Pick one of four runestone quests each week, picked up at Saltheril's
  -- Soiree. The Soiree's Events-tab entry isn't used: its "reward claimed"
  -- is set by just picking up the quest, and clicking Runestones tracks the
  -- quest offer instead of its marker (only quests get the game's arrow
  -- through portals from another zone).
  { key = "runestones", name = "Runestones", short = "Rune",
    desc = "Pick one of the four runestone weeklies",
    unlock = "Lord Saltheril's intro quests in Eversong Woods",
    unlockNeeds = "Level 90, and world quests unlocked (the Midnight campaign)",
    unlockLevel = 90,
    unlockSteps = {
      { id = 91627, name = "Saltheril's Haven", who = "Jonas Everdawn", zone = "Silvermoon City", at = { 2393, 0.46, 0.63 },
        text = "Talk to Lord Saltheril at Saltheril's Haven in Eversong Woods.",
        spots = {
          { "Lord Saltheril, Saltheril's Haven", "Eversong Woods", { 2395, 0.43, 0.47 } },
        } },
      { id = 91628, name = "Honored Guests", who = "Lord Saltheril", zone = "Eversong Woods", at = { 2395, 0.43, 0.47 },
        text = "Bring an invitation to each of the four groups in Silvermoon City, then go back to Lord Saltheril.",
        spots = {
          { "Magisters: Magistrix Bloodflame, Thalassian University", "Silvermoon City", { 2393, 0.34, 0.51 } },
          { "Blood Knights: Knight-Lord Sunguard, Sanctum of Light", "Silvermoon City", { 2393, 0.44, 0.72 } },
          { "Farstriders: Ranger-Captain Dawnfletch, Sunwing Rookery", "Silvermoon City", { 2393, 0.24, 0.71 } },
          { "Shades of the Row: Vyrin the Supplier, Silver Chalice", "Silvermoon City", { 2393, 0.53, 0.62 } },
        } },
      { id = 91629, name = "High Esteem", who = "Lord Saltheril", zone = "Eversong Woods", at = { 2395, 0.43, 0.47 },
        text = "Visit the four guests' vendors next to Lord Saltheril, then pick the group you want to invite." },
      { id = 91693, name = "The Subtle Game", who = "Lord Saltheril", zone = "Eversong Woods", at = { 2395, 0.43, 0.47 },
        text = "Give a Saltheril's Favor token to three of the four groups, then go back to Lord Saltheril.",
        spots = {
          { "Magisters: Magistrix Bloodflame, Thalassian University", "Silvermoon City", { 2393, 0.34, 0.51 } },
          { "Blood Knights: Knight-Lord Sunguard, Sanctum of Light", "Silvermoon City", { 2393, 0.44, 0.72 } },
          { "Farstriders: Ranger-Captain Dawnfletch, Sunwing Rookery", "Silvermoon City", { 2393, 0.24, 0.71 } },
          { "Shades of the Row: Vyrin the Supplier, Silver Chalice", "Silvermoon City", { 2393, 0.53, 0.62 } },
        } },
    },
    patterns = { "Runestone" },
    caches = { "Surplus Bag of Party Favors" }, cacheIDs = { [269701] = true, [279522] = true },
    ids = { [90573] = "Runestone", [90574] = "Runestone", [90575] = "Runestone", [90576] = "Runestone" },
    pickup = { 2395, 0.43, 0.47 }, -- Eversong Woods
    gold = 2000, minutes = 5, count = 1, enabled = true, again90 = true },

  -- Abundant Offerings: one of four zones each week. The map's Events tab
  -- lists this week's one ("Abundance: Herbalism Grotto") with its zone,
  -- which is where the marker goes.
  { key = "abundance", name = "Abundance", short = "Abund",
    desc = "Abundant Offerings (one zone per week)",
    unlock = "The Abundant Lands questline from Chel the Chip in Zul'Aman",
    unlockNeeds = "Level 90, and the Midnight campaign finished",
    unlockLevel = 90,
    unlockSteps = {
      { id = 91930, name = "The Abundant Lands", who = "Chel the Chip", zone = "Zul'Aman", at = { 2437, 0.4501, 0.6762 },
        text = "Meet Chel the Chip at Loaknit Den, a cave in the west of Zul'Aman.",
        spots = {
          { "Loaknit Den, cave entrance", "Zul'Aman", { 2437, 0.316, 0.2614 } },
        } },
      { id = 91932, name = "The Abundant Awakening", who = "Chel the Chip", zone = "Zul'Aman", at = { 2437, 0.316, 0.2614 },
        text = "In the den: talk to Dundun, mine Loanite Nodes, defeat an Abundant Combatant, and bring what you gather to the Altar of Abundance until you reach 300." },
      { id = 91933, name = "The Abundant Honor", who = "Dundun", zone = "Zul'Aman", at = { 2437, 0.316, 0.2614 },
        text = "Buy an Abundant Beacon from Chel the Chip with the Unalloyed Abundance Dundun gives you, then talk to Dundun." },
    },
    -- only the exact name: "Abundance: <grotto>", the intro chain etc. aren't the weekly
    patterns = { "Abundant Offerings" },
    caches = { "Overflowing Abundant Satchel" }, cacheIDs = { [269702] = true, [279523] = true },
    eventTab = { "Abundance" },
    eventDone = false, -- a grotto's reward isn't the weekly; only its location is used
    eventMarker = true, -- clicking it goes to this week's spot
    pickupMoves = true, -- the quest giver is in that week's zone
    ids = { [89507] = "Abundant Offerings" },
    gold = 2000, minutes = 3, count = 1, enabled = true, again90 = true },

  -- How many are up comes from the map (up to 3 if you haven't done any
  -- in a while); Coiled Isle ones need level 90.
  { key = "special", name = "Special Assignments", short = "SA",
    desc = "Unlock after 3 world quests in their zone; up to 3 at a time. Rewards the Fabled Veteran's Cache.",
    patterns = { "Special Assignment" },
    caches = { "Fabled Veteran's Cache", "Fabled Coiled Isle Veteran's Cache", "Fabled Adventurer's Cache" },
    cacheIDs = { [279520] = true },
    cacheSource = "Special Assignment", -- its own cashflow line, not "Weekly Cache"
    gold = 2000, minutes = 15, count = 3, enabled = true },

  { key = "crafting", name = "Crafting Orders", short = "CO", kind = "crafting",
    desc = "Fulfil patron/public orders (per crafting profession: done after 1 order with it this week)",
    patterns = {}, caches = {},
    gold = 500, minutes = 5, count = 1, enabled = true },

  -- Optional extra (off by default, enable in Setup). An event in the map's
  -- Events tab, tracked from there: running, and reward claimed.
  { key = "stormarion", name = "Stormarion Assault", short = "Storm",
    desc = "Weekly event in Voidstorm (map Events tab)",
    -- the cache comes from completing the event (that's where the gold is)
    patterns = { "Stormarion" }, caches = { "Victorious Stormarion Pinnacle Cache" }, cacheIDs = { [279526] = true },
    cacheDone = true, -- receiving the cache = done for the week
    eventTab = { "Stormarion Assault" },
    eventMarker = true,
    gold = 2000, minutes = 20, count = 1, enabled = false },

  -- Optional extras (off by default: less gold than the others).
  -- Void Assaults: one zone each week. About 200g from the cache, plus
  -- 50-60g from each small assault on the way (about five fill the quest's
  -- bar). The colon keeps "Midnight: Void Assaults" (Apex) out.
  { key = "voidassault", name = "Void Assaults", short = "Void",
    desc = "Weekly in Eversong Woods or Zul'Aman (they take turns), rewards the Ranger's Cache (Recruit's Cache below 90)",
    unlock = "The Void Strike quest from Ranger Captain Lilatha",
    unlockNeeds = "Level 80",
    unlockLevel = 80,
    unlockSteps = {
      { id = 96080, name = "Void Strike", who = "Ranger Captain Lilatha", zone = "Silvermoon City", at = { 2393, 0.4808, 0.4965 }, accept = true,
        text = "Go to the Void Strike marked on your map, then back to Lilatha." },
    },
    patterns = { "Void Assaults:" },
    caches = { "Ranger's Cache", "Recruit's Cache" }, cacheIDs = { [264914] = true },
    ids = { [94385] = "Void Assaults: Eversong Woods", [94386] = "Void Assaults: Zul'Aman" },
    bags = { [270244] = "Field Pouch", [270933] = "Bulging Field Pouch",
             recruit = "Recruit's Field Pouch", recruitBulging = "Recruit's Bulging Field Pouch" }, -- (below 90; IDs not known)
    bagsPer = 5, bagGold = 55,
    gold = 475, minutes = 25, count = 1, enabled = false },

  -- Only by quest ID: the normal versions have nearly the same names but
  -- give another cache.
  { key = "showdown", name = "Heroic Showdown", short = "Shwd",
    desc = "Heroic Showdown and More Disruption weeklies on Naigtal and Val, reward Riftstalker's Overflowing caches. The game recommends a group of 3 or more geared players.",
    pickupMoves = true, -- Val or Naigtal, whichever is up (Val's seen in game)
    pickupWeeks = {
      val = { 2599, 0.5971, 0.2187, "Riftblade Maella" },
      naigtal = { 2600, 0.4836, 0.8216, "Decimus" },
    },
    unlockPerChar = true, -- alts get the quests too, with a skip (seen in game)
    unlock = "Riftblade Maella's intro quests in Silvermoon City",
    unlockNeeds = "Level 80 (the heroic weeklies need 90)",
    unlockLevel = 80,
    unlockSteps = {
      { id = 96048, name = "The Time to Strike", who = "Riftblade Maella", zone = "Silvermoon City", at = { 2393, 0.476, 0.51 },
        text = "Meet Riftblade Maella, above the Bazaar in Silvermoon City." },
      { id = 96049, name = "Stalkers of the Stars", who = "Riftblade Maella", zone = "Silvermoon City", at = { 2393, 0.476, 0.51 }, group = 1,
        text = "Meet the Illidari in upper Murder Row, then use the shard they give you to reveal and kill 12 shadows, and bring it back." },
      { id = 96703, name = "Veterans of the Great Dark", who = "Riftblade Maella", zone = "Silvermoon City", at = { 2393, 0.476, 0.51 }, group = 1,
        text = "Meet the Lightforged on the ramparts at the north-east gate, then test their tether." },
      { id = 96708, name = "To the Voidstorm and Beyond!", who = "Riftblade Maella", zone = "Silvermoon City", at = { 2393, 0.476, 0.51 },
        text = "Take the portal from Silvermoon City to Voidstorm and talk to Maella at Howling Ridge.",
        spots = {
          { "Riftblade Maella, Howling Ridge", "Voidstorm", { 2405, 0.5143, 0.7133 } },
        } },
    },
    -- the rift leads to one of them, taking turns by week: do the one that's up
    unlockPaths = {
      val = {
        { id = 96051, name = "Through the Cold Rift", who = "Riftblade Maella", zone = "Voidstorm", at = { 2405, 0.5143, 0.7133 },
          text = "Get the Cynosure of Twilight, open the rift with it, and go through to Val." },
        { id = 96053, name = "Surveying the Frozen Wastes", who = "Riftblade Maella", zone = "Val", at = { 2599, 0.5971, 0.2187 },
          text = "Place the beacons around Val, then talk to Belath Dawnblade." },
        { id = 97071, name = "A Frigid Welcome to Val", who = "Belath Dawnblade", zone = "Val",
          text = "Use the Lightveil Recall Beacon to go back to Umbral Base Camp, then talk to Maella.",
          spots = {
            { "Riftblade Maella, Umbral Base Camp", "Val", { 2599, 0.5971, 0.2187 } },
          } },
      },
      naigtal = {
        { id = 96052, name = "Through the Mana Rift", who = "Riftblade Maella", zone = "Voidstorm", at = { 2405, 0.5143, 0.7133 },
          text = "Get the Cynosure of Twilight, open the rift with it, and go through to Naigtal." },
        { id = 96054, name = "Surveying the Mana-Bog", who = "Riftblade Maella", zone = "Naigtal", at = { 2600, 0.4836, 0.8216 },
          text = "Place the beacons around Naigtal, then talk to Commander Tala'saan at Command Point: Primos.",
          spots = {
            { "Commander Tala'saan, Command Point: Primos", "Naigtal", { 2600, 0.784, 0.692 } },
          } },
        { id = 97072, name = "A Swampy Welcome to Naigtal", who = "Commander Tala'saan", zone = "Naigtal", at = { 2600, 0.784, 0.692 },
          text = "Use the Lightveil Recall Beacon to go back to Umbral Base Camp, then talk to Maella.",
          spots = {
            { "Riftblade Maella, Umbral Base Camp", "Naigtal", { 2600, 0.4836, 0.8216 } },
          } },
      },
    },
    patterns = {},
    caches = { "Riftstalker's Overflowing" }, cacheIDs = { [275691] = true, [276388] = true },
    ids = { [96718] = "Showdown on Naigtal (Heroic)", [96714] = "Showdown on Val (Heroic)",
            [97087] = "More Disruption: Naigtal (Heroic)", [97081] = "More Disruptions: Val (Heroic)" },
    gold = 1000, minutes = 20, count = 2, enabled = false, minLevel = 90 },
}

-- Activities taken out (little gold) or merged (the Soiree is an Apex Cache
-- quest); their saved data is moved or cleared on load. Their past gold
-- stays in the ledger. Aqir: the event ended with 12.1.7.
ns.REMOVED_ACTIVITIES = { soiree = "apex", prey = false, amani = false, aqir = false }

-- Quests whose titles match a pattern above but are not weeklies.
ns.NOT_WEEKLY = {
  [95245] = true, -- Midnight: World Tour (campaign, not an Apex weekly)
  [91966] = true, -- Saltheril's Soiree (world quest, not the Apex weekly)
  -- Abundance quests learned by the old broad "Abundance"/"Abundant" match
  [94361] = true, -- The Abundant Life (intro chain)
  [97625] = true, -- Glorious Abundance
  [91457] = true, -- Abundance: Watha'nan Crypts
  [91302] = true, -- Abundance: Abundant Grove
  [90739] = true, -- Legends of the Haranir (stays completed, not the Harandar weekly)
  -- Harandar story quests: done once, they stay completed
  [88993] = true, -- Wey'nan's Ward
  [88994] = true, -- The Cauldron of Echoes
  [88995] = true, -- Aln'hara's Bloom
  [88996] = true, -- The Echoless Flame
  [88997] = true, -- Russula's Outreach
}

-- Events-tab markers by area POI ID, for when the game doesn't place one
-- on the map: { mapID, x, y, name }. A spot seen in game wins.
ns.EVENT_SPOTS = {
  [8525] = { 2437, 0.316, 0.261, "Abundance: Skinning Den" }, -- Zul'Aman
}

-- IDs that were wrong in earlier data (NPC IDs, not quests); removed on load.
ns.BAD_IDS = { [241928] = true, [248658] = true, [257632] = true, [257633] = true }

-- Level below which nothing is tracked (Midnight starts at 80).
ns.MIN_LEVEL = 80

ns.ACT_BY_KEY = {}
for _, a in ipairs(ns.ACTIVITIES) do ns.ACT_BY_KEY[a.key] = a end

-- Any opened container whose name contains one of these (and isn't mapped
-- above) is logged as "Container" income rather than plain loot.
ns.GENERIC_CONTAINER_WORDS = { "Cache", "Chest", "Satchel", "Coffer", "Pack", "Bag of", "Pouch" }

-- Cashflow source categories (display order)
ns.SOURCES = {
  "Quest", "World Quest", "Weekly Cache", "Special Assignment", "Container", "Loot", "Crafting Order", "Auction",
  "Vendor", "Repair", "Mail", "Trade", "Flight", "Trainer", "Other", "Transfer",
}

ns.SOURCE_COLORS = {
  ["Quest"] = { 1.00, 0.82, 0.00 },
  ["World Quest"] = { 0.95, 0.95, 0.45 },
  ["Weekly Cache"] = { 1.00, 0.55, 0.10 },
  ["Special Assignment"] = { 1.00, 0.40, 0.25 },
  ["Container"] = { 0.90, 0.70, 0.30 },
  ["Loot"] = { 0.60, 0.80, 0.30 },
  ["Crafting Order"] = { 0.40, 0.75, 1.00 },
  ["Auction"] = { 0.75, 0.50, 1.00 },
  ["Vendor"] = { 0.70, 0.70, 0.70 },
  ["Repair"] = { 0.90, 0.35, 0.35 },
  ["Mail"] = { 0.50, 0.90, 0.90 },
  ["Trade"] = { 0.95, 0.60, 0.80 },
  ["Flight"] = { 0.60, 0.60, 0.90 },
  ["Trainer"] = { 0.80, 0.80, 0.50 },
  ["Other"] = { 0.55, 0.55, 0.55 },
  ["Transfer"] = { 0.40, 0.40, 0.40 },
}

-- Each way an unlock chain can go, start to end: a.unlockRoutes[name].
for _, a in ipairs(ns.ACTIVITIES) do
  if a.unlockSteps then
    a.unlockRoutes = {}
    for name, last in pairs(a.unlockPaths or { only = {} }) do
      local r = {}
      for _, st in ipairs(a.unlockSteps) do r[#r + 1] = st end
      for _, st in ipairs(last) do r[#r + 1] = st end
      a.unlockRoutes[name] = r
    end
  end
end
