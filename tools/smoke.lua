-- Smoke test: loads Standing Orders in a Lua VM with a small stubbed WoW API and drives it.
-- Run by tools/run.js, which passes the addon's files (TOC order) as FILES = { {name, source}, ... }.
-- Character names never appear here: Integrations touches none.
local failures, out = 0, {}
local function ok(cond, what)
  if cond then out[#out + 1] = "  ok    " .. what else failures = failures + 1; out[#out + 1] = "  FAIL  " .. what end
end

---------------------------------------------------------------------------------------------------
-- Frames

local frames = {}
local M = {}
local FIELDS = { TitleText = true, text = true, Text = true, name = true, Left = true, CloseButton = true }
local MT = { __index = function(_, k) if FIELDS[k] or k:sub(1, 1) == "_" then return nil end; return M[k] or function() end end }
local function New(kind, name, parent)
  local f = setmetatable({ _kind = kind, _parent = parent, _shown = true, _scripts = {}, _text = "", _h = 100, _w = 100 }, MT)
  if name then _G[name] = f end
  frames[#frames + 1] = f
  return f
end
function M:SetParent(p) self._parent = p end
function M:GetParent() return self._parent end
function M:Show() local was = self:IsShown(); self._shown = true; if not was and self._scripts.OnShow then self._scripts.OnShow(self) end end
function M:Hide() local was = self:IsShown(); self._shown = false; if was and self._scripts.OnHide then self._scripts.OnHide(self) end end
function M:IsShown() return self._shown end
function M:SetScript(k, fn) self._scripts[k] = fn end
function M:GetScript(k) return self._scripts[k] end
function M:Click() if self._scripts.OnClick then self._scripts.OnClick(self, "LeftButton") end end
function M:SetText(t) self._text = t end
function M:GetText() return self._text end
function M:GetStringWidth() return #tostring(self._text) * 6 end
function M:CreateFontString() return New("FontString", nil, self) end
function M:CreateTexture() return New("Texture", nil, self) end
function M:GetFontString() self._fs = self._fs or New("FontString", nil, self); return self._fs end
function M:SetHeight(h) self._h = h end
function M:GetHeight() return self._h end
function M:SetWidth(w) self._w = w end
function M:GetWidth() return self._w end
function M:SetSize(w, h) self._w, self._h = w, h end
function M:GetTop() return 500 end
function M:GetBottom() return 450 end
function M:GetRegions() return end
function M:GetChildren() return end
function M:SetChecked(v) self._checked = v and true or false end
function M:SetTexture(t) self._tex = t end
function M:GetChecked() return self._checked end

function CreateFrame(kind, name, parent, template)
  local f = New(kind, name, parent)
  f._template = template
  if template == "PanelTopTabButtonTemplate" then f.Left, f.Text = New("Texture", nil, f), New("FontString", nil, f); f.Left._tex = "tab art" end
  if kind == "CheckButton" then f.Text = New("FontString", nil, f) end
  if kind == "Frame" and template == nil and parent == nil then f._shown = true end
  return f
end
UIParent = New("Frame", "UIParent")


---------------------------------------------------------------------------------------------------
-- Addons, settings, misc. Made-up third-party bridge with the older title: Bridge: Foo<>Bar.

-- { folder, title, loadable, reason, version, meta }
local ADDONS = {
  { "Integrations", "Integrations", true, nil, "v0.1.0" },
  { "Bridge_AltStable_TalentsForever", "Integration: AltStable + Talents Forever", true, nil, "v0.2.0",
    { ["X-Bridge"] = "AltStable, TalentsForeverBook", ["X-Bridge-Command"] = "/astf" } },
  { "AltStable", "AltStable Forever edition", true, nil, "v1.25.0" },
  { "TalentsForeverBook", "|cffffd75eTalents Forever|r", true, nil, "0.38" },
  { "Skillet", "Skillet", true, nil, "5.70" },
  { "Bridge_Foo_Bar", "Bridge: Foo<>Bar", false, "DISABLED", "1.0.0", { ["X-Bridge"] = "Foo, Bar" } },
  { "Foo", "Foo", true, nil, "1.0" },
  { "OtherAddon", "Something Else", true, nil, "1.0" },
}
local hidden = {} -- [folder] = true: treated as not installed
local function Find(x)
  local a = type(x) == "number" and ADDONS[x] or nil
  if not a then for _, b in ipairs(ADDONS) do if b[1] == x then a = b end end end
  if a and not hidden[a[1]] then return a end
end
C_AddOns = {
  GetNumAddOns = function() return #ADDONS end,
  GetAddOnInfo = function(x)
    local a = Find(x)
    if not a then return type(x) == "number" and ADDONS[x][1] or x, nil, nil, false, "MISSING" end
    return a[1], a[2], "", a[3], a[4]
  end,
  GetAddOnMetadata = function(x, field)
    local a = Find(x)
    if not a then return nil end
    if field == "Version" then return a[5] end
    return a[6] and a[6][field] or nil
  end,
  IsAddOnLoaded = function(x) local a = Find(x); return a and a[3] or false end,
}
function hooksecurefunc(a, b, c)
  local tbl, name, fn = a, b, c
  if type(a) == "string" then tbl, name, fn = _G, a, b end
  local orig = tbl[name]
  tbl[name] = function(...) local r = { orig(...) }; fn(...); return (table.unpack or unpack)(r) end
end
local categories = {}
Settings = {
  RegisterCanvasLayoutCategory = function(frame, name) local c = { frame = frame, name = name }; return c end,
  RegisterAddOnCategory = function(c) categories[#categories + 1] = c end,
}
C_Timer = { After = function(_, fn) fn() end }
dropdownItems = {}
function UIDropDownMenu_SetWidth() end
function UIDropDownMenu_Initialize(dd, fn) dd._init = fn end
function UIDropDownMenu_CreateInfo() return {} end
function UIDropDownMenu_AddButton(info) dropdownItems[#dropdownItems + 1] = info end
function UIDropDownMenu_SetText(dd, t) dd._ddText = t end
function CloseDropDownMenus() end
function PanelTemplates_TabResize(tab, pad) tab._w = #tostring(tab._text) * 6 + 32 + (pad or 0) end
function PanelTemplates_SelectTab(tab) tab._selected = true end
function PanelTemplates_DeselectTab(tab) tab._selected = false end
time, date = os.time, os.date
tinsert = table.insert
UISpecialFrames, SlashCmdList = {}, {}
local printed = {}
print = function(...) printed[#printed + 1] = table.concat({ ... }, " ") end

local function Printed(pattern)
  for _, l in ipairs(printed) do if l:find(pattern) then return true end end
  return false
end

---------------------------------------------------------------------------------------------------
-- Load and drive

local ns = {}
for _, file in ipairs(FILES) do
  local chunk, err = load(file[2], "@" .. file[1])
  if not chunk then error(err) end
  chunk("Integrations", ns)
end
local function Fire(event, ...)
  for _, f in ipairs(frames) do if f._scripts.OnEvent then f._scripts.OnEvent(f, event, ...) end end
end

Fire("ADDON_LOADED", "Integrations")
ok(ns.freshInstall and IntegrationsDB and IntegrationsDB.loginTips == true, "fresh install: saved data made, login tips on")
ok(ns.ChatLevel() == "off", "chat logging starts at off")
-- The AltStable bridge registers its Options page at PLAYER_LOGIN, like the real one; Foo<>Bar is disabled.
local page = CreateFrame("Frame")
page.name = "Integration: AltStable + Talents Forever"
Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(page, page.name))
page:Hide()
local function BridgeCmd(msg) BridgeCmd.last = msg end
SLASH_BRIDGEALTSTABLETF1, SlashCmdList.BRIDGEALTSTABLETF = "/astf", BridgeCmd
Fire("PLAYER_LOGIN")
Fire("PLAYER_ENTERING_WORLD")

local IG = Integrations
ok(IG and ns.pages["Integration: AltStable + Talents Forever"] == page, "captures a bridge's Options page")
ok(#categories == 2 and categories[2].name == "Integrations", "registers its own Options page")
ok(ns.WhatsNewPopup() and ns.WhatsNewPopup():IsShown(), "fresh install shows the welcome popup")
ns.WhatsNewPopup():Hide()
ok(IntegrationsDB.lastSeenVersion == "0.1.0", "closing the popup saves the version seen")

local bridges = {}
for _, b in ipairs(IG.Bridges()) do bridges[b.folder] = b end
local ast, sk, foo = bridges.Bridge_AltStable_TalentsForever, bridges.Bridge_Skillet_SkillUpForever, bridges.Bridge_Foo_Bar
ok(ast and ast.loaded and ast.state[1].installed and ast.state[2].installed, "library bridge: installed, both sides seen")
ok(sk and not sk.installed and sk.state[1].installed and not sk.state[2].installed, "library bridge not installed: Skillet yes, SkillUp no")
ok(foo and foo.installed and not foo.loaded and foo.mods[1].name == "Foo" and foo.mods[2].name == "Bar", "finds an unknown bridge by its title and X-Bridge")
ok(not foo.state[2].installed, "unknown bridge's missing side")
ok(bridges.OtherAddon == nil, "ignores other addons")
ok(IntegrationsDB.seen.Bridge_AltStable_TalentsForever.version == "v0.2.0", "remembers versions seen")

local ready, explore = ns.Recommendations()
ok(#ready == 0, "nothing ready: the AltStable bridge is already installed")
local exByFolder = {}
for _, e in ipairs(explore) do exByFolder[e.bridge.folder] = e end
local exSk, exAs = exByFolder.Bridge_Skillet_SkillUpForever, exByFolder.Bridge_AltStable_SkillUpForever
local exWt = exByFolder.Bridge_AltStable_WhatsTraining
local nExplore = #explore -- every library bridge with one side installed (AltStable or Skillet here)
ok(exSk and exAs and exWt, "explore: the Skillet bridge and both AltStable bridges with one side missing")
ok(exWt.need[1].name == "What's Training?" and exWt.have[1].name == "AltStable", "explore: AltStable you have, What's Training? to try")
ok(exSk.need[1].name == "SkillUp Forever" and exSk.have[1].name == "Skillet", "explore recommends SkillUp Forever with the bridge")
ok(exAs.need[1].name == "SkillUp Forever" and exAs.have[1].name == "AltStable", "explore: AltStable you have, SkillUp Forever to try")
hidden.Bridge_AltStable_TalentsForever = true
ready = ns.Recommendations()
ok(#ready == 1 and ready[1].bridge.folder == "Bridge_AltStable_TalentsForever", "ready: both addons, no bridge")
printed = {}
ns.TellNewMatches()
ok(Printed("You have AltStable and Talents Forever: Integration: AltStable %+ Talents Forever connects them"), "login tip for a new match")
printed = {}
ns.TellNewMatches()
ok(not Printed("connects them"), "the login tip shows once per bridge")
hidden.Bridge_AltStable_TalentsForever = nil

-- The window
SlashCmdList.INTEGRATIONS("")
local win = IntegrationsFrame
ok(win and win:IsShown() and ns.ShownPage() == "overview", "/intg opens the window on the Overview")
ok(ns.overview.recs:GetText():find("0 ready to connect, " .. nExplore .. " worth exploring"), "Overview counts recommendations")
SlashCmdList.INTEGRATIONS("bridge_altstable_talentsforever")
ok(page:IsShown() and page:GetParent() ~= nil and page:GetParent() ~= UIParent, "bridge tab shows its Options page in the window")
SlashCmdList.INTEGRATIONS("recommended")
ok(ns.ShownPage() == "recommended" and page:GetParent() == nil and not page:IsShown(), "switching tabs gives the page back")
local shownBlocks = 0
for _, b in ipairs(ns.recommended.blocks) do if b:IsShown() then shownBlocks = shownBlocks + 1 end end
ok(shownBlocks == 1 + nExplore, "Recommended: an empty Ready note and one block per Worth exploring match")
local blk
for _, b in ipairs(ns.recommended.blocks) do
  if b:IsShown() and b.head and (b.head:GetText() or ""):find("You have Skillet: try SkillUp Forever, with Integration: Skillet %+ SkillUp Forever") then blk = b end
end
ok(blk, "Worth exploring headline names the addon and the bridge")
ok(blk.get1:IsShown() and blk.get2:IsShown(), "two Get buttons: the addon and the bridge")
blk.get1:Click()
ok(ns.LinkPopup():IsShown() and ns.LinkPopup().box:GetText() == "https://www.curseforge.com/wow/addons/skillup-forever", "Get shows the addon's CurseForge link")
blk.get2:Click()
ok(ns.LinkPopup().box:GetText() == "https://www.curseforge.com/wow/addons/integration-skillet-skillup-forever", "a published bridge's Get shows its CurseForge page")
ns.ShowLink("Integration: AltStable + Talents Forever", nil)
ok(ns.LinkPopup().box:GetText():find("^https://www%.curseforge%.com/wow/search%?search=Integration%%3A%%20AltStable%%20%%2B%%20Talents"), "an unpublished bridge gets a CurseForge search")
ns.LinkPopup():Hide()
SlashCmdList.INTEGRATIONS("astf")
win:Hide()
ok(page:GetParent() == nil and not page:IsShown(), "closing the window gives the page back")
for _, word in ipairs({ "settings", "options", " Settings " }) do
  win:Hide()
  SlashCmdList.INTEGRATIONS(word)
  ok(win:IsShown() and ns.ShownPage() == "overview", "/intg " .. word .. " opens the Overview")
end
printed = {}
SlashCmdList.INTEGRATIONS("bogus")
ok(Printed("Unknown command 'bogus': /intg help lists them"), "unknown command says how to get help")
SlashCmdList.INTEGRATIONS("log basic")
ok(IntegrationsDB.chatLog == "basic", "/intg log basic saves the choice")
printed = {}
SlashCmdList.INTEGRATIONS("status")
ok(Printed("Integration: AltStable %+ Talents Forever") and Printed(nExplore .. " worth exploring"), "/intg status lists bridges and recommendations")

-- The demo tour
local before = IntegrationsDB.chatLog
SlashCmdList.INTEGRATIONS("demo")
ok(ns.demo and ns.markers[1]:IsShown(), "demo starts, DEMO marker shown")
local r2, e2 = ns.Recommendations()
ok(#r2 == 1 and #e2 == 1 and r2[1].bridge.title == "Integration: Ledger + Coinpurse", "demo: made-up recommendations")
for i = 2, #ns.Demo.STEPS do SlashCmdList.INTEGRATIONS("demo next") end
ok(ns.demo.step == #ns.Demo.STEPS, "demo: every step runs")
SlashCmdList.INTEGRATIONS("demo tabs")
ok(not page:IsShown(), "demo: a bridge tab never shows a real Options page")
ns.SetChatLevel("verbose")
ns.TellNewMatches()
SlashCmdList.INTEGRATIONS("demo off")
ok(not ns.demo and IntegrationsDB.chatLog == before, "demo: nothing saved")
ok(not ns.markers[1]:IsShown(), "demo off hides the marker")

-- The library itself: every row names known addons, links only to CurseForge, and has a Bridge: title.
local libOk, seenFolder = true, {}
for _, k in ipairs(ns.LIBRARY) do
  if seenFolder[k.folder] or not k.title:find("^Integration: .+ %+ .+$") or #k.mods ~= 2 or not k.about then libOk = false end
  seenFolder[k.folder] = true
  for _, key in ipairs(k.mods) do if not ns.MODS[key] then libOk = false end end
  if k.url and not k.url:find("^https://www%.curseforge%.com/wow/addons/[%w%-]+$") then libOk = false end
end
for _, m in pairs(ns.MODS) do
  if not (m.name and m.folders[1] and m.url and m.url:find("^https://www%.curseforge%.com/wow/addons/[%w%-]+$")) then libOk = false end
end
ok(libOk, "library: known addons, CurseForge links, Integration: A + B titles")
local fooA, fooB
for _, b in ipairs(IG.Bridges()) do if b.folder == "Bridge_Foo_Bar" then fooA, fooB = b.mods[1].name, b.short end end
ok(fooB == "Foo<>Bar" and ns.Short("Integration: A + B") == "A + B" and ns.Short("Other") == nil, "older Bridge: titles still count")

RESULT = table.concat(out, "\n")
FAILURES = failures
