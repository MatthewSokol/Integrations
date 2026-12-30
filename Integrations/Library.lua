-- The library: addons that bridges connect, and the known bridges between them. Integrations recommends
-- bridges from it by what's installed (ns.Recommendations). Only WoW Forever addons belong here, since
-- that's the client Integrations runs on. To add a bridge: its two addons in MODS (key, name, every folder
-- it has shipped under, its CurseForge page), then a LIBRARY row. tools/test.js checks every row.
-- A bridge that isn't listed is still found once installed, by its "Integration: A + B" title (Core.lua).
local ADDON, ns = ...

ns.MODS = {
  AltStable = { name = "AltStable", folders = { "AltStable" },
    url = "https://www.curseforge.com/wow/addons/altstable", about = "alt tracker" },
  TalentsForever = { name = "Talents Forever", folders = { "TalentsForeverBook" },
    url = "https://www.curseforge.com/wow/addons/talents-forever", about = "talent planner" },
  Skillet = { name = "Skillet", folders = { "Skillet" },
    url = "https://www.curseforge.com/wow/addons/skillet", about = "tradeskill window" },
  SkillUpForever = { name = "SkillUp Forever", folders = { "SkillUpForever" },
    url = "https://www.curseforge.com/wow/addons/skillup-forever", about = "profession leveling guide" },
  WhatsTraining = { name = "What's Training?", folders = { "WhatsTraining" },
    url = "https://www.curseforge.com/wow/addons/whats-training", about = "trainer spell list" },
}
for key, mod in pairs(ns.MODS) do mod.key = key end

-- url: the bridge's CurseForge page, or nil while it isn't published (the link button then says so).
ns.LIBRARY = {
  { folder = "Bridge_AltStable_TalentsForever", title = "Integration: AltStable + Talents Forever",
    mods = { "AltStable", "TalentsForever" }, cmd = "/astf", url = nil,
    about = "Shows each alt's Talents Forever plan in AltStable: on plan or not, the next talent, and a click to open the plan." },
  { folder = "Bridge_Skillet_SkillUpForever", title = "Integration: Skillet + SkillUp Forever",
    mods = { "Skillet", "SkillUpForever" }, cmd = "/sksf",
    url = "https://www.curseforge.com/wow/addons/integration-skillet-skillup-forever",
    about = "Keeps you in Skillet while using SkillUp Forever: its route and shopping list as Skillet tabs." },
  { folder = "Bridge_AltStable_SkillUpForever", title = "Integration: AltStable + SkillUp Forever",
    mods = { "AltStable", "SkillUpForever" }, cmd = "/assu",
    url = "https://www.curseforge.com/wow/addons/integration-altstable-skillup-forever",
    about = "SkillUp Forever's leveling advice for every alt, in AltStable: each character's route, its chance of a skill-up, and what a trainer teaches it now." },
  { folder = "Bridge_AltStable_WhatsTraining", title = "Integration: AltStable + What's Training?",
    mods = { "AltStable", "WhatsTraining" }, cmd = "/aswt",
    url = "https://www.curseforge.com/wow/addons/integration-altstable-whats-training",
    about = "What every alt can train, where and for how much: class spells, weapon skills and profession recipes." },
}

-- The library mod one of whose folders this is, or nil.
function ns.ModByFolder(folder)
  if not folder then return nil end
  for _, mod in pairs(ns.MODS) do
    for _, f in ipairs(mod.folders) do if f == folder then return mod end end
  end
end

-- The two kinds of recommendation, from bridges that aren't installed:
--   ready:   you have both addons it connects: { bridge, have = { mod, mod } }
--   explore: you have one of them: { bridge, have = { mod }, need = { mod } }, recommending the other addon
--            and the bridge together.
-- Each list is sorted by the bridge's title.
function ns.Recommendations()
  local ready, explore = {}, {}
  for _, b in ipairs(ns.IG.Bridges()) do
    if not b.installed then
      local have, need = {}, {}
      for i, mod in ipairs(b.mods) do
        local t = b.state[i].installed and have or need
        t[#t + 1] = mod
      end
      if #need == 0 then ready[#ready + 1] = { bridge = b, have = have }
      elseif #have > 0 then explore[#explore + 1] = { bridge = b, have = have, need = need } end
    end
  end
  local function ByTitle(x, y) return x.bridge.title < y.bridge.title end
  table.sort(ready, ByTitle)
  table.sort(explore, ByTitle)
  return ready, explore
end

-- One line per new "ready to connect" bridge, once each, at login (a setting; off in the demo).
function ns.TellNewMatches()
  local d = ns.RealDB()
  if ns.demo or not d or not d.loginTips then return end
  local ready = ns.Recommendations()
  for _, r in ipairs(ready) do
    if not d.told[r.bridge.folder] then
      d.told[r.bridge.folder] = true
      ns.Print("You have %s and %s: %s connects them. /intg recommended", r.have[1].name, r.have[2].name, r.bridge.title)
    end
  end
end
