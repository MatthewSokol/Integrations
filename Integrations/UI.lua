-- The Integrations window: Overview and Recommended tabs, then one tab per loaded bridge showing its own
-- Options page. A page is borrowed (reparented into the window) only while its tab is shown, and given
-- back when the tab changes or the window closes, so Esc > Options keeps working as before.
local ADDON, ns = ...
local IG = ns.IG

local W, H = 720, 580
ns.W = W
local window, scroll, holder, overview, missing
local tabs, tabButtons, shown, lastKey = {}, {}, nil, "overview"
function ns.ShownPage() -- for the smoke test
  if shown == overview then return "overview" end
  if shown and shown == ns.recommended then return "recommended" end
  return shown
end
local borrowed = {} -- [page frame] = its own parent (false for none)

function ns.Label(parent, text, font)
  local fs = parent:CreateFontString(nil, "ARTWORK", font or "GameFontHighlight")
  fs:SetJustifyH("LEFT")
  fs:SetText(text or "")
  return fs
end
local Label = ns.Label

ns.ICON = "Interface\\AddOns\\Integrations\\Icon"
function ns.Icon(parent, size, path)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetTexture(path or ns.ICON)
  t:SetSize(size, size)
  return t
end
local Icon = ns.Icon

-- A large title with the icon to its left; returns the icon (anchor what follows below it) and the title.
function ns.Heading(parent, text, x, y)
  local icon = Icon(parent, 32)
  icon:SetPoint("TOPLEFT", x, y)
  local title = Label(parent, text, "GameFontNormalLarge")
  title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
  return icon, title
end

-- The DEMO marker: a red label on every Integrations frame, shown while the demo tour runs (hidden only in
-- the dev-only screenshot mode, DemoShots.lua).
local markers = {}
function ns.Marker(parent, point, x, y)
  local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  fs:SetPoint(point or "TOPLEFT", x or 8, y or -4)
  fs:SetText("|cffff3030DEMO|r")
  markers[#markers + 1] = fs
  fs[ns.demo and not ns.demo.shots and "Show" or "Hide"](fs)
  return fs
end
function ns.UpdateMarkers()
  local on = ns.demo and not ns.demo.shots
  for _, fs in ipairs(markers) do fs[on and "Show" or "Hide"](fs) end
end
ns.markers = markers -- for the smoke test

-- The demo guard: everything Integrations does outside its own window (opening a bridge's settings,
-- borrowing its Options page) starts here, and is refused while the demo runs.
function ns.Refused(what)
  if not ns.demo then return false end
  ns.Print("Not in the demo: %s.", what)
  return true
end

local function Later(fn)
  if C_Timer and C_Timer.After then C_Timer.After(0, fn) else fn() end
end

-- How tall a page's content is: from its top to the lowest shown region or child.
local function Extent(frame)
  local top = frame:GetTop()
  if not top then return nil end
  local low = top
  local function Look(r)
    if r:IsShown() then
      local b = r:GetBottom()
      if b and b < low then low = b end
    end
  end
  for _, r in ipairs({ frame:GetRegions() }) do Look(r) end
  for _, c in ipairs({ frame:GetChildren() }) do Look(c) end
  return top - low + 16
end

-- Sizes the scroll area to the page, after the page has laid itself out.
local function Fit(page)
  local view = scroll:GetHeight()
  page:SetHeight(view)
  holder:SetHeight(view)
  Later(function()
    if shown ~= page then return end
    local h = math.max(view, Extent(page) or view)
    page:SetHeight(h)
    holder:SetHeight(h)
  end)
end

local function Borrow(page)
  if page:GetParent() ~= holder then borrowed[page] = page:GetParent() or false end
  page:SetParent(holder)
  page:ClearAllPoints()
  page:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
  page:SetWidth(holder:GetWidth())
  page:Show()
end

-- Gives a page back, unless Esc > Options has taken it in the meantime.
local function Return(page)
  if borrowed[page] == nil or page:GetParent() ~= holder then return end
  page:Hide()
  page:ClearAllPoints()
  page:SetParent(borrowed[page] or nil)
  borrowed[page] = nil
end

local function Hide(page)
  if not page then return end
  if borrowed[page] ~= nil then Return(page) else page:Hide() end
end

-- Opens a bridge's own settings outside the window: its slash command with "settings".
function ns.OpenBridgeSettings(b)
  if ns.Refused("opening a bridge's settings") then return end
  for k in pairs(SlashCmdList) do
    if b.cmd and _G["SLASH_" .. k .. "1"] == b.cmd then return SlashCmdList[k]("settings") end
  end
  ns.Print("%s has no settings command Integrations knows.", b.title)
end

---------------------------------------------------------------------------------------------------
-- Overview tab: the installed bridges, the addons each connects, and Integrations' own settings.

local ROW_H = 40
local COLS = { 0, 330, 470 }
local rows = {}

local function Row(i)
  if rows[i] then return rows[i] end
  local r = {}
  r.name = Label(overview, "", "GameFontNormal")
  r.status = Label(overview, "")
  r.version = Label(overview, "")
  r.sides = Label(overview, "", "GameFontHighlightSmall")
  r.icon = Icon(overview, 16)
  r.open = CreateFrame("Button", nil, overview, "UIPanelButtonTemplate")
  r.open:SetSize(60, 20)
  local y = -96 - (i - 1) * ROW_H
  r.icon:SetPoint("TOPLEFT", COLS[1], y + 2)
  r.name:SetPoint("TOPLEFT", COLS[1] + 20, y)
  r.status:SetPoint("TOPLEFT", COLS[2], y)
  r.version:SetPoint("TOPLEFT", COLS[3], y)
  r.sides:SetPoint("TOPLEFT", COLS[1] + 20, y - 15)
  r.open:SetPoint("TOPLEFT", COLS[3] + 120, y + 3)
  rows[i] = r
  return r
end

local function LevelText(l) return l:sub(1, 1):upper() .. l:sub(2) end -- "basic" -> "Basic"

-- "connects AltStable (loaded) and Talents Forever (not installed)"
function ns.SidesText(b)
  local parts = {}
  for i, mod in ipairs(b.mods) do parts[i] = ("%s (%s)"):format(mod.name, ns.StatusText(b.state[i])) end
  return "connects " .. table.concat(parts, " and ")
end

local function RefreshOverview()
  overview.title:SetText(("%s %s"):format(ns.NAME, ns.HeadingVersion and ns.HeadingVersion() or ns.ShortVersion(ns.Version(ADDON))))
  local list = {}
  for _, b in ipairs(IG.Bridges()) do if b.installed then list[#list + 1] = b end end
  for i, b in ipairs(list) do
    local r = Row(i)
    r.name:SetText(b.title)
    r.icon:SetTexture(b.icon)
    r.icon[b.icon and "Show" or "Hide"](r.icon)
    r.status:SetText(ns.StatusText(b))
    r.version:SetText(ns.ShortVersion(b.version) or "")
    r.sides:SetText(ns.SidesText(b))
    r.open:SetText("Open")
    r.open[b.loaded and "Show" or "Hide"](r.open)
    r.open:SetScript("OnClick", function() IG.Select(b.folder) end)
    for _, k in ipairs({ "name", "status", "version", "sides" }) do r[k]:Show() end
  end
  for i = #list + 1, #rows do
    for _, k in ipairs({ "name", "status", "version", "sides", "icon", "open" }) do rows[i][k]:Hide() end
  end
  local ready, explore = ns.Recommendations()
  overview.empty:SetText(#list == 0 and "No bridges installed yet." or "")
  overview.recs:SetText(("Recommended for your addons: %d ready to connect, %d worth exploring."):format(#ready, #explore))
  overview.recs:ClearAllPoints()
  overview.recs:SetPoint("TOPLEFT", 0, -96 - math.max(#list, 1) * ROW_H - 8)
  overview.tips:SetChecked(ns.DB().loginTips and true or false)
  UIDropDownMenu_SetText(overview.log, LevelText(ns.ChatLevel()))
end

local function CreateOverview()
  overview = CreateFrame("Frame", nil, holder)
  ns.overview = overview -- for the smoke test
  local icon
  icon, overview.title = ns.Heading(overview, "", 0, 0)
  local note = Label(overview, "Your bridges: small addons that connect two others. Each loaded one has its own tab " ..
    "with the same settings as its page in Esc > Options > AddOns.")
  note:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -8)
  note:SetWidth(W - 80)
  local heads = { "Bridge", "Status", "Version" }
  for c = 1, 3 do Label(overview, heads[c], "GameFontDisableSmall"):SetPoint("TOPLEFT", COLS[c] + (c == 1 and 20 or 0), -80) end
  overview.empty = Label(overview, "", "GameFontDisable")
  overview.empty:SetPoint("TOPLEFT", 20, -96)

  overview.recs = Label(overview, "")
  overview.recsOpen = CreateFrame("Button", nil, overview, "UIPanelButtonTemplate")
  overview.recsOpen:SetSize(150, 22)
  overview.recsOpen:SetPoint("TOPLEFT", overview.recs, "BOTTOMLEFT", 0, -6)
  overview.recsOpen:SetText("See recommendations")
  overview.recsOpen:SetScript("OnClick", function() IG.Select("recommended") end)

  -- On/off: a checkbox. Tells you once per bridge at login when you have both addons it connects.
  local tips = CreateFrame("CheckButton", "IntegrationsLoginTips", overview, "UICheckButtonTemplate")
  tips:SetPoint("TOPLEFT", overview.recsOpen, "BOTTOMLEFT", -4, -14)
  local text = tips.Text or _G.IntegrationsLoginTipsText
  if text then text:SetText("At login, tell me about a bridge for two addons I have") end
  tips:SetScript("OnClick", function() ns.DB().loginTips = tips:GetChecked() and true or false end)
  overview.tips = tips

  -- Integrations' own chat logging; Verbose shows only on dev builds (or once chosen).
  overview.logLabel = Label(overview, "Chat logging:", "GameFontNormal")
  overview.logLabel:SetPoint("TOPLEFT", tips, "BOTTOMLEFT", 4, -14)
  local dd = CreateFrame("Frame", "IntegrationsChatLogDropDown", overview, "UIDropDownMenuTemplate")
  dd:SetPoint("LEFT", overview.logLabel, "RIGHT", -8, -2)
  UIDropDownMenu_SetWidth(dd, 110)
  UIDropDownMenu_Initialize(dd, function(_, level)
    for _, l in ipairs(ns.ChatLevelsOffered()) do
      local info = UIDropDownMenu_CreateInfo()
      info.text, info.arg1, info.checked = LevelText(l), l, ns.ChatLevel() == l
      info.func = function(_, v) ns.SetChatLevel(v); CloseDropDownMenus(); IG.Refresh() end
      UIDropDownMenu_AddButton(info, level)
    end
  end)
  overview.log = dd
end

-- Shown on a bridge's tab when it registered no Options page the window could find, and in the demo.
local function CreateMissing()
  missing = CreateFrame("Frame", nil, holder)
  missing.text = Label(missing, "")
  missing.text:SetPoint("TOPLEFT", 0, 0)
  missing.text:SetWidth(W - 80)
  missing.open = CreateFrame("Button", nil, missing, "UIPanelButtonTemplate")
  missing.open:SetSize(280, 24)
  missing.open:SetPoint("TOPLEFT", missing.text, "BOTTOMLEFT", 0, -12)
end

---------------------------------------------------------------------------------------------------
-- Tabs

local FIXED = { overview = "Overview", recommended = "Recommended" }
local function Key(t) return type(t) == "string" and t or t.folder end

-- The tabs are the client's own top tabs (PanelTopTabButtonTemplate on Forever, TabButtonTemplate on older
-- clients). A client with neither gets plain buttons. A template is there when the button has its Left art.
local TAB_TEMPLATES = { "PanelTopTabButtonTemplate", "TabButtonTemplate" }
local tabTemplate -- the one that worked, or false for plain buttons

local function NewTab()
  if tabTemplate == nil then
    for _, t in ipairs(TAB_TEMPLATES) do
      local b = CreateFrame("Button", nil, window, t)
      if b.Left and PanelTemplates_TabResize then tabTemplate = t; return b end
      b:Hide()
    end
    tabTemplate = false
  end
  if tabTemplate then return CreateFrame("Button", nil, window, tabTemplate) end
  local b = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
  b:SetHeight(22)
  return b
end
ns.TabTemplate = function() return tabTemplate end -- for the smoke test

local function LayoutTabs()
  tabs = { "overview", "recommended" }
  for _, b in ipairs(IG.TabBridges()) do tabs[#tabs + 1] = b end
  local prev
  for i, t in ipairs(tabs) do
    local b = tabButtons[i]
    if not b then
      b = NewTab()
      b.icon = Icon(b, 16)
      tabButtons[i] = b
    end
    b:SetText(FIXED[t] or t.short)
    local icon = (t == "overview" and ns.ICON) or (type(t) == "table" and t.icon) or nil
    b.icon:SetTexture(icon)
    b.icon[icon and "Show" or "Hide"](b.icon)
    local fs = b.Text or b:GetFontString()
    local pad = icon and 20 or 0 -- room for the icon, which sits just left of the text
    b.icon:ClearAllPoints()
    if fs then b.icon:SetPoint("RIGHT", fs, "LEFT", -4, 0) end
    b.selectedTextX, b.deselectedTextX = pad / 2, pad / 2 -- tab mixins re-center the text on select
    if tabTemplate then
      PanelTemplates_TabResize(b, 4 + pad)
    else
      b:SetWidth(math.max(80, (fs and fs:GetStringWidth() or 0) + 24 + pad))
    end
    if fs and not tabTemplate then
      fs:ClearAllPoints()
      fs:SetPoint("CENTER", pad / 2, 0)
    end
    b:ClearAllPoints()
    if prev then b:SetPoint("LEFT", prev, "RIGHT", tabTemplate and -6 or 4, 0)
    else b:SetPoint("TOPLEFT", window, "TOPLEFT", 12, tabTemplate and -24 or -30) end
    b:SetScript("OnClick", function() IG.Select(Key(t)) end)
    b:Show()
    prev = b
  end
  for i = #tabs + 1, #tabButtons do tabButtons[i]:Hide() end
end

-- Shows a tab: "overview", "recommended" or a bridge's folder name. Unknown or unloaded ones fall back to Overview.
function IG.Select(key)
  if not window then return end
  local tab = "overview"
  for _, t in ipairs(tabs) do if Key(t) == key then tab = t end end
  Hide(shown)
  shown = nil
  if tab == "overview" then
    RefreshOverview()
    overview:Show()
    shown = overview
  elseif tab == "recommended" then
    ns.RefreshRecommended()
    ns.recommended:Show()
    shown = ns.recommended
  elseif tab.demo then
    -- The demo never shows a real Options page: a note instead, so nothing can change.
    missing.text:SetText(("In real play, this tab shows %s's own settings: the same page as Esc > Options > AddOns. " ..
      "The demo shows this note instead, so nothing can change."):format(tab.title))
    missing.open:Hide()
    missing:Show()
    shown = missing
  elseif ns.pages[tab.title] and not ns.Refused("showing a bridge's settings") then
    shown = ns.pages[tab.title]
    Borrow(shown)
  else
    missing.text:SetText(("%s is loaded, but it hasn't registered an Options page Integrations can show. Update it, or open its own settings."):format(tab.title))
    missing.open:SetText("Open " .. tab.short .. " settings")
    missing.open:SetScript("OnClick", function() ns.OpenBridgeSettings(tab) end)
    missing.open[tab.cmd and "Show" or "Hide"](missing.open)
    missing:Show()
    shown = missing
  end
  lastKey = Key(tab)
  for i, t in ipairs(tabs) do
    local b = tabButtons[i]
    if tabTemplate then
      if t == tab then PanelTemplates_SelectTab(b) else PanelTemplates_DeselectTab(b) end
    elseif t == tab then b:LockHighlight() else b:UnlockHighlight() end
  end
  scroll:SetVerticalScroll(0)
  Fit(shown)
end

-- Re-lays the tabs and stays on the same tab.
function IG.Refresh()
  if not window or not window:IsShown() then return end
  LayoutTabs()
  IG.Select(lastKey)
end

---------------------------------------------------------------------------------------------------
-- Window

local function CreateWindow()
  window = CreateFrame("Frame", "IntegrationsFrame", UIParent, "BasicFrameTemplateWithInset")
  window:SetSize(W, H)
  window:SetPoint("CENTER")
  window:SetFrameStrata("DIALOG")
  window:SetClampedToScreen(true)
  window:SetMovable(true)
  window:EnableMouse(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", window.StopMovingOrSizing)
  window:Hide()
  tinsert(UISpecialFrames, "IntegrationsFrame") -- Esc closes it
  local title = window.TitleText or Label(window, "", "GameFontHighlight")
  if not window.TitleText then title:SetPoint("TOP", 0, -5) end
  title:SetText(ns.NAME)
  Icon(window, 16):SetPoint("RIGHT", title, "LEFT", -4, 0)
  ns.Marker(window, "TOPRIGHT", -36, -32)

  scroll = CreateFrame("ScrollFrame", "IntegrationsScroll", window, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 16, -64)
  scroll:SetPoint("BOTTOMRIGHT", -32, 12)
  holder = CreateFrame("Frame", nil, scroll)
  holder:SetSize(W - 48, H - 76)
  scroll:SetScrollChild(holder)
  CreateOverview()
  CreateMissing()
  ns.CreateRecommended(holder)
  for _, page in ipairs({ overview, missing, ns.recommended }) do
    page:SetAllPoints(holder)
    page:Hide()
  end

  window:SetScript("OnShow", function()
    ns.UpdateMarkers()
    LayoutTabs()
    IG.Select(lastKey)
  end)
  window:SetScript("OnHide", function()
    Hide(shown)
    shown = nil
  end)
end

-- Opens the window, on a tab if given ("overview", "recommended" or a bridge folder); toggles when none is.
-- Bridges call Integrations.Open(<their folder>) for /<cmd> settings when Integrations is loaded.
function IG.Open(key)
  if not window then CreateWindow() end
  if key then lastKey = key end
  if window:IsShown() then
    if key then IG.Select(key) else window:Hide() end
  else
    window:Show()
  end
end
