-- The demo tour: /intg demo walks the player through Integrations with made-up addons in the real window.
-- While it runs, ns.demo holds an in-memory copy of the settings (ns.DB) and a made-up bridge list
-- (IG.Bridges), so nothing is saved and no bridge's settings can change: each bridge's tab shows a note
-- instead of its real Options page. /reload or logging out ends it too.
local ADDON, ns = ...
local IG = ns.IG
local Demo = {}
ns.Demo = Demo

local DAY = 86400

-- Made-up addons and bridges, obviously not real ones. "have": the addon's demo state.
local MODS = {
  Lorekeeper = { name = "Lorekeeper", about = "quest journal", have = "loaded" },
  Waypointer = { name = "Waypointer", about = "travel planner", have = "loaded" },
  Hearthbook = { name = "Hearthbook", about = "cooking log", have = "loaded" },
  Pantry = { name = "Pantry", about = "reagent tracker", have = "loaded" },
  Ledger = { name = "Ledger", about = "gold tracker", have = "loaded" },
  Coinpurse = { name = "Coinpurse", about = "auction helper", have = "loaded" },
  Fishmonger = { name = "Fishmonger", about = "fishing guide" },
}
local FAKE = {
  { a = "Lorekeeper", b = "Waypointer", state = "loaded", version = "1.3.0", ago = 2,
    about = "Puts your quest journal's next steps on Waypointer's route." },
  { a = "Hearthbook", b = "Pantry", state = "DISABLED", version = "0.9.0", ago = 20,
    about = "Shows which cooking recipes your Pantry can make right now." },
  { a = "Ledger", b = "Coinpurse",
    about = "Sends Coinpurse's auction sales to Ledger, so your gold history includes them." },
  { a = "Pantry", b = "Fishmonger",
    about = "Adds the fish your Pantry needs to Fishmonger's catch list." },
}

local function State(mod)
  return { installed = mod.have ~= nil, loaded = mod.have == "loaded", folder = mod.name }
end

local function BuildBridges(now)
  local list = {}
  for _, f in ipairs(FAKE) do
    local a, b = MODS[f.a], MODS[f.b]
    local title = ("Bridge: %s<>%s"):format(a.name, b.name)
    list[#list + 1] = {
      folder = "Demo_" .. f.a .. "_" .. f.b, title = title, short = title:sub(#ns.PREFIX + 1), demo = true,
      about = f.about, mods = { a, b }, state = { State(a), State(b) },
      installed = f.state ~= nil, loaded = f.state == "loaded", reason = f.state ~= "loaded" and f.state or nil,
      version = f.version, seen = f.version and { version = f.version, at = now - f.ago * DAY },
    }
  end
  return list
end

---------------------------------------------------------------------------------------------------
-- The steps, in the README's feature order. Each stages its scenario and prints 1-3 chat lines.

local panel
local function Say(...)
  local lines = {}
  for i = 1, select("#", ...) do
    lines[i] = select(i, ...)
    ns.Print(lines[i])
  end
  if panel then
    panel.text:SetText(table.concat(lines, "\n\n"))
    panel:SetHeight(math.max(150, (panel.text:GetStringHeight() or 0) + 100))
  end
end

local function CloseLink() local p = ns.LinkPopup(); if p then p:Hide() end end

local STEPS = {
  { key = "overview", name = "Your bridges", run = function()
    CloseLink()
    IG.Open("overview")
    Say("This is the Overview: the bridges you have, the two addons each one connects, and whether those are loaded.",
      "Here Hearthbook<>Pantry is installed but disabled, so it gets no tab.")
  end },
  { key = "tabs", name = "One tab per bridge", run = function()
    CloseLink()
    IG.Open("Demo_Lorekeeper_Waypointer")
    Say("Each loaded bridge gets its own tab with its real settings: the same page as Esc > Options > AddOns, so a change here is the real change.",
      "The demo shows a note there instead, so nothing can change.")
  end },
  { key = "ready", name = "Ready to connect", run = function()
    CloseLink()
    IG.Open("recommended")
    Say("Recommended, first section: Ready to connect. You have Ledger and Coinpurse, and the library knows a bridge between them.",
      "These come from Integrations' library of bridges, matched against the addons you have installed.")
  end },
  { key = "exploring", name = "Worth exploring", run = function()
    CloseLink()
    IG.Open("recommended")
    Say("Second section: Worth exploring. You have Pantry, so Integrations suggests Fishmonger together with the bridge that connects them.",
      "Each suggestion has a Get button for the addon and one for the bridge.")
  end },
  { key = "link", name = "Getting an addon", run = function()
    IG.Open("recommended")
    ns.ShowLink("Fishmonger", nil)
    Say("The game can't open web pages, so a Get button shows the CurseForge address, selected: press Ctrl+C and paste it in your browser or the CurseForge app.",
      "Made-up addons aren't on CurseForge, so here it's a search.")
  end },
  { key = "settings", name = "Settings", run = function()
    CloseLink()
    IG.Open("overview")
    Say("On the Overview: a login tip, once per bridge, when you have both addons it connects. And Chat logging: Off, Basic or Verbose.",
      "Chat logging starts at Off. Replies to commands like /intg status always show.")
  end },
  { key = "finish", name = "Start for real", run = function()
    CloseLink()
    IG.Open("overview")
    Say("That's the tour. Type /intg to open the real window, /intg recommended for your recommendations, or /intg status in chat.",
      "/intg demo replays this tour.")
  end },
}
Demo.STEPS = STEPS -- for the smoke test

---------------------------------------------------------------------------------------------------
-- The tour panel: step count and name, the step's lines, Back, Next, End tour. Anchored beside the
-- window's right edge (top center when there's no window); once dragged, it stays where it's put.

local PANEL_W = 300
local function CreatePanel()
  panel = CreateFrame("Frame", "IntegrationsTour", UIParent, "BasicFrameTemplateWithInset")
  panel:SetSize(PANEL_W, 150)
  panel:SetFrameStrata("DIALOG")
  panel:SetClampedToScreen(true)
  panel:SetMovable(true)
  panel:EnableMouse(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetScript("OnDragStart", function() panel.dragged = true; panel:StartMoving() end)
  panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
  local title = panel.TitleText or panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  if not panel.TitleText then title:SetPoint("TOP", 0, -5) end
  title:SetText(ns.NAME .. " tour")
  panel.marker = ns.Marker(panel)
  panel.step = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  panel.step:SetPoint("TOPLEFT", 14, -32)
  panel.text = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  panel.text:SetPoint("TOPLEFT", panel.step, "BOTTOMLEFT", 0, -8)
  panel.text:SetWidth(PANEL_W - 28)
  panel.text:SetJustifyH("LEFT")
  panel.text:SetJustifyV("TOP")
  local function Button(text, x, onClick)
    local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    b:SetSize(86, 22)
    b:SetPoint("BOTTOM", x, 12)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
  end
  panel.back = Button("Back", -92, function() Demo.Go(ns.demo.step - 1) end)
  panel.next = Button("Next", 0, function() Demo.Go(ns.demo.step + 1) end)
  panel.stop = Button("End tour", 92, function() Demo.Stop() end)
  if panel.CloseButton then panel.CloseButton:SetScript("OnClick", function() Demo.Stop() end) end
end

local function ShowPanel()
  if not panel then CreatePanel() end
  local i = ns.demo.step
  panel.step:SetText(("%d/%d  %s"):format(i, #STEPS, STEPS[i].name))
  panel.back[i > 1 and "Enable" or "Disable"](panel.back)
  panel.next[i < #STEPS and "Enable" or "Disable"](panel.next)
  local win = _G.IntegrationsFrame
  if not panel.dragged then
    panel:ClearAllPoints()
    if win and win:IsShown() then panel:SetPoint("TOPLEFT", win, "TOPRIGHT", 4, 0)
    else panel:SetPoint("TOP", UIParent, "TOP", 0, -80) end
  end
  panel[ns.demo.noPanel and "Hide" or "Show"](panel) -- screenshot mode "clean" hides it (DemoShots.lua)
  ns.UpdateMarkers()
end
Demo.ShowPanel = ShowPanel -- for DemoShots.lua
Demo.Panel = function() return panel end -- for the smoke test

---------------------------------------------------------------------------------------------------
-- Start, step, stop

function Demo.Start(key)
  if not ns.demo then
    local d = ns.RealDB() or {}
    ns.demo = { db = { chatLog = d.chatLog, loginTips = true, seen = {}, told = {} }, step = 1 }
    ns.demo.bridges = BuildBridges(time())
    ns.demo.Bridges = function() return ns.demo.bridges end
    IG.Refresh()
    ns.Print("Demo tour: made-up addons and bridges, marked DEMO. Nothing is saved, and no bridge's settings can change.")
  end
  local i = 1
  for n, s in ipairs(STEPS) do if s.key == key then i = n end end
  Demo.Go(i)
end

function Demo.Go(i)
  if not ns.demo or i < 1 or i > #STEPS then return end
  ns.demo.step = i
  if not panel then CreatePanel() end
  STEPS[i].run()
  IG.Refresh()
  ShowPanel()
end

function Demo.Stop()
  if not ns.demo then return end
  ns.demo = nil
  if panel then panel:Hide() end
  CloseLink()
  IG.Refresh()
  ns.UpdateMarkers()
  ns.Print("Demo tour ended. Everything is back to your real addons and settings.")
end

-- /intg demo [next|back|off|<step>]
function Demo.Command(arg)
  if arg == "" then return Demo.Start() end
  if arg == "off" or arg == "end" or arg == "stop" then return Demo.Stop() end
  local shots, how = arg:match("^(shots)%s*(%S*)$")
  if shots and ns.DemoShots then return ns.DemoShots(how) end
  if arg == "next" or arg == "back" then
    if not ns.demo then return Demo.Start() end
    return Demo.Go(ns.demo.step + (arg == "next" and 1 or -1))
  end
  for _, s in ipairs(STEPS) do if s.key == arg then return Demo.Start(arg) end end
  local keys = {}
  for _, s in ipairs(STEPS) do keys[#keys + 1] = s.key end
  ns.Print("/intg demo [next|back|off], or a step: %s.", table.concat(keys, ", "))
end
