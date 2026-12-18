-- The Recommended tab: bridges from the library for the addons you have, in two sections.
--   Ready to connect: you have both addons a bridge connects, so get the bridge.
--   Worth exploring:  you have one of them, so try the other addon together with the bridge.
-- Links can't be opened from the game: the Get buttons show the CurseForge address, selected, to copy.
local ADDON, ns = ...
local IG = ns.IG
local Label = ns.Label

local page
local blocks = {} -- reused row frames

local function Button(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w or 140, 22)
  b:SetText(text)
  if onClick then b:SetScript("OnClick", onClick) end
  return b
end

-- One recommendation: a headline, a line or two about it, and up to two Get buttons.
local function Block(i)
  if blocks[i] then return blocks[i] end
  local f = CreateFrame("Frame", nil, page)
  f:SetSize(ns.W - 80, 64)
  f.head = Label(f, "", "GameFontNormal")
  f.head:SetPoint("TOPLEFT", 0, 0)
  f.head:SetWidth(ns.W - 80)
  f.text = Label(f, "", "GameFontHighlightSmall")
  f.text:SetPoint("TOPLEFT", f.head, "BOTTOMLEFT", 0, -4)
  f.text:SetWidth(ns.W - 100)
  f.get1 = Button(f, "", 170)
  f.get1:SetPoint("TOPLEFT", f.text, "BOTTOMLEFT", 0, -6)
  f.get2 = Button(f, "", 170)
  f.get2:SetPoint("LEFT", f.get1, "RIGHT", 8, 0)
  blocks[i] = f
  return f
end

local function Fill(f, head, text, links)
  f.head:SetText(head)
  f.text:SetText(text)
  for n, btn in ipairs({ f.get1, f.get2 }) do
    local l = links[n]
    if l then
      btn:SetText("Get " .. l.name)
      btn:SetWidth(math.max(140, (btn:GetFontString() and btn:GetFontString():GetStringWidth() or 100) + 30))
      btn:SetScript("OnClick", function() ns.ShowLink(l.title or l.name, l.url) end)
      btn:Show()
    else
      btn:Hide()
    end
  end
  f:Show()
end

local function Names(mods)
  local n = {}
  for i, m in ipairs(mods) do n[i] = m.name end
  return table.concat(n, " and ")
end

function ns.RefreshRecommended()
  local ready, explore = ns.Recommendations()
  local y, i = -70, 0
  local function Place(sectionLabel, items, empty, fill)
    sectionLabel:ClearAllPoints()
    sectionLabel:SetPoint("TOPLEFT", 0, y)
    y = y - 24
    if #items == 0 then
      i = i + 1
      local f = Block(i)
      Fill(f, "", empty, {})
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", 0, y)
      y = y - 30
    end
    for _, r in ipairs(items) do
      i = i + 1
      local f = Block(i)
      fill(f, r)
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", 0, y)
      y = y - 74
    end
    y = y - 10
  end
  Place(page.ready, ready, "None right now: no bridge in the library connects two addons you have without it.", function(f, r)
    local b = r.bridge
    Fill(f, b.title, ("You have %s. %s"):format(Names(r.have), b.about or ""),
      { { name = "the bridge", url = b.url, title = b.title } })
  end)
  Place(page.explore, explore, "None right now: the library has no bridge for the addons you have.", function(f, r)
    local b, need = r.bridge, r.need[1]
    Fill(f, ("You have %s: try %s, with %s"):format(Names(r.have), need.name, b.title),
      ("%s%s. %s"):format(need.name, need.about and (", a " .. need.about) or "", b.about or ""),
      { { name = need.name, url = need.url }, { name = "the bridge", url = b.url, title = b.title } })
  end)
  for n = i + 1, #blocks do blocks[n]:Hide() end
end

function ns.CreateRecommended(holder)
  page = CreateFrame("Frame", nil, holder)
  ns.recommended = page
  local icon, title = ns.Heading(page, "Recommended for your addons", 0, 0)
  local note = Label(page, "From Integrations' library of bridges, by the addons you have installed. " ..
    "Bridges you already have are on the Overview.")
  note:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -8)
  note:SetWidth(ns.W - 80)
  page.ready = Label(page, "Ready to connect", "GameFontNormalLarge")
  page.explore = Label(page, "Worth exploring", "GameFontNormalLarge")
  page.blocks = blocks -- for the smoke test
end

---------------------------------------------------------------------------------------------------
-- The link popup: the address in a selected edit box, ready for Ctrl+C. Typing doesn't change it.

local popup
local function CreateLinkPopup()
  popup = CreateFrame("Frame", "IntegrationsLink", UIParent, "BasicFrameTemplateWithInset")
  popup:SetSize(440, 140)
  popup:SetPoint("CENTER", 0, 80)
  popup:SetFrameStrata("FULLSCREEN_DIALOG")
  popup:SetClampedToScreen(true)
  popup:EnableMouse(true)
  tinsert(UISpecialFrames, "IntegrationsLink")
  local title = popup.TitleText or Label(popup, "", "GameFontHighlight")
  if not popup.TitleText then title:SetPoint("TOP", 0, -5) end
  popup.title = title
  popup.note = Label(popup, "")
  popup.note:SetPoint("TOPLEFT", 16, -34)
  popup.note:SetWidth(408)
  local box = CreateFrame("EditBox", "IntegrationsLinkBox", popup, "InputBoxTemplate")
  box:SetSize(396, 24)
  box:SetPoint("TOPLEFT", popup.note, "BOTTOMLEFT", 6, -10)
  box:SetAutoFocus(true)
  box:SetScript("OnTextChanged", function(self, user)
    if user then self:SetText(popup.url or ""); self:HighlightText() end
  end)
  box:SetScript("OnEscapePressed", function() popup:Hide() end)
  box:SetScript("OnEnterPressed", function() popup:Hide() end)
  popup.box = box
  local close = Button(popup, "Close", 100, function() popup:Hide() end)
  close:SetPoint("BOTTOM", 0, 12)
  ns.Marker(popup, "TOPRIGHT", -30, -30)
end

-- A search on CurseForge's WoW addons, for an addon the library has no page for yet.
local function SearchURL(text)
  return "https://www.curseforge.com/wow/search?search=" .. text:gsub("[^%w]", function(c)
    return ("%%%02X"):format(c:byte())
  end)
end

function ns.ShowLink(name, url)
  if not popup then CreateLinkPopup() end
  local search = not url
  popup.url = url or SearchURL(name)
  popup.title:SetText(name)
  popup.note:SetText(search and ("%s isn't on CurseForge yet. Here's a search for it there; press Ctrl+C to copy."):format(name)
    or "Press Ctrl+C to copy the link, then paste it in your browser or the CurseForge app.")
  popup.box:SetText(popup.url)
  popup:Show()
  popup.box:SetFocus()
  popup.box:HighlightText()
  ns.UpdateMarkers()
end
ns.LinkPopup = function() return popup end -- for the smoke test
