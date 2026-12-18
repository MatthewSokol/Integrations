-- Ways in: /intg (and /integrations), a key binding, the AddOns compartment button, and a page in
-- Esc > Options > AddOns that points to the window. Also the login tip about new matches.
local ADDON, ns = ...
local IG = ns.IG

local function CreatePanel()
  local panel = CreateFrame("Frame")
  panel.name = ns.NAME
  local icon = ns.Heading(panel, ns.NAME, 16, -16)
  local note = ns.Label(panel, "One window for your bridge addons: which you have, a tab with each one's settings, " ..
    "and bridges recommended for the addons you have. Type /intg to open it.")
  note:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -8)
  note:SetWidth(560)
  local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  open:SetSize(200, 24)
  open:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -12)
  open:SetText("Open " .. ns.NAME)
  ns.Marker(panel, "TOPRIGHT", -16, -16)
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
    if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then HideUIPanel(InterfaceOptionsFrame) end
    IG.Open("overview")
  end)
  if Settings and Settings.RegisterCanvasLayoutCategory then
    Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(panel, panel.name))
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
  end
end

function ns.OnLogin()
  CreatePanel()
  -- After the other addons' own login messages.
  if C_Timer and C_Timer.After then C_Timer.After(6, ns.TellNewMatches) else ns.TellNewMatches() end
end

local function Help()
  ns.Print("Commands:")
  print("  /intg - open or close the window")
  print("  /intg settings (or options) - Integrations' own settings, on the Overview tab")
  print("  /intg recommended - bridges recommended for the addons you have")
  print("  /intg status - your bridges, the addons they connect, and their versions")
  print("  /intg log off|basic|verbose - how much Integrations says in chat (now: " .. ns.ChatLevel() .. ")")
  print("  /intg demo - a two-minute tour with made-up addons (next, back, off)")
  print("  /intg whatsnew - what's new in this version")
  for _, b in ipairs(IG.TabBridges()) do
    print(("  /intg %s - open %s's tab"):format(b.folder:lower(), b.title))
  end
end

local SETTINGS_WORDS = { settings = true, options = true, overview = true, config = true }
local RECOMMENDED_WORDS = { recommended = true, recs = true, recommend = true }

BINDING_HEADER_INTEGRATIONS = ns.NAME
BINDING_NAME_INTEGRATIONS_TOGGLE = "Open or close Integrations"
function Integrations_OnAddonCompartmentClick() IG.Open() end

SLASH_INTEGRATIONS1 = "/intg"
SLASH_INTEGRATIONS2 = "/integrations"
SlashCmdList.INTEGRATIONS = function(msg)
  local cmd = (msg or ""):lower():match("^%s*(.-)%s*$")
  if cmd == "" then return IG.Open() end
  if cmd == "help" or cmd == "?" then return Help() end
  if cmd == "status" then return IG.Status() end
  local word, arg = cmd:match("^(%S+)%s*(.-)$")
  if word == "demo" then return ns.Demo.Command(arg) end
  if cmd == "whatsnew" or cmd == "new" then return ns.WhatsNewShow(true) end
  if word == "log" then
    if arg == "" then return ns.Print("Chat logging: %s.", ns.ChatLevel()) end
    if not ns.SetChatLevel(arg) then return ns.Print("Chat logging is off, basic or verbose: /intg log basic.") end
    ns.Print("Chat logging: %s.", arg)
    return IG.Refresh()
  end
  if SETTINGS_WORDS[cmd] then return IG.Open("overview") end
  if RECOMMENDED_WORDS[cmd] then return IG.Open("recommended") end
  for _, b in ipairs(IG.Bridges()) do
    if cmd == b.folder:lower() or cmd == b.short:lower() or (b.cmd and cmd == b.cmd:sub(2):lower()) then
      if not b.loaded then return ns.Print("%s isn't loaded (%s).", b.title, ns.StatusText(b)) end
      return IG.Open(b.folder)
    end
  end
  ns.Print("Unknown command '%s': /intg help lists them.", cmd)
end
