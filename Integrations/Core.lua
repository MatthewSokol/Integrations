-- Integrations: one window for your bridge addons (small addons that connect two others, titled
-- "Integration: A + B", or the older "Bridge: A<>B"). It lists the bridges you have, gives each loaded
-- one a tab with its own Options page,
-- and recommends bridges from its library (Library.lua) by the addons you have installed. It never
-- changes another addon: it borrows a bridge's Options page while its tab is open and hands it back (UI.lua).
local ADDON, ns = ...
local IG = {}
_G.Integrations = IG
ns.IG = IG

ns.NAME, ns.PREFIX = "Integrations", "Integration: "
-- Title prefixes a bridge may use: the current one, then the older "Bridge: ", which still works.
ns.PREFIXES = { "Integration: ", "Bridge: " }

-- The title without its bridge prefix, or nil when it isn't a bridge title.
function ns.Short(title)
  if type(title) ~= "string" then return nil end
  for _, p in ipairs(ns.PREFIXES) do
    if title:sub(1, #p) == p then return title:sub(#p + 1) end
  end
end

local A = C_AddOns or {}
local GetNumAddOns = A.GetNumAddOns or GetNumAddOns
local GetAddOnInfo = A.GetAddOnInfo or GetAddOnInfo
local GetMeta = A.GetAddOnMetadata or GetAddOnMetadata
local IsLoaded = A.IsAddOnLoaded or IsAddOnLoaded

local db -- IntegrationsDB, set at ADDON_LOADED
-- The settings everything reads and writes. While the demo tour runs (Demo.lua) this is its in-memory copy,
-- so nothing the tour shows or the player changes there reaches SavedVariables.
function ns.DB() return ns.demo and ns.demo.db or db end
function ns.RealDB() return db end

function ns.Print(fmt, ...)
  print("|cff33bbffIntegrations|r: " .. (select("#", ...) > 0 and fmt:format(...) or fmt))
end

-- Chat logging (wow-mod-dev ui.md §5): off, basic or verbose. ns.Log is for routine lines (basic) and
-- debugging detail (verbose); command replies, warnings and recommendations use ns.Print. Off unless the
-- player chose a level (db.chatLog); a saved choice is never reset or overwritten.
ns.LEVELS = { "off", "basic", "verbose" }
local LEVEL = { off = 0, basic = 1, verbose = 2 }
function ns.IsDevBuild()
  if GetMeta and GetMeta(ADDON, "X-Dev-Build") then return true end -- stamped by an install script; never in release zips
  local v = GetMeta and GetMeta(ADDON, "Version") or ""
  -- Only a clean release tag is a release: 1.2.0, v1.2.0, or a published test tag v1.2.0-beta1 (alpha, beta, rc).
  local core, pre = v:match("^v?(%d+%.%d+%.%d+)(.*)$")
  if not core then return true end
  return not (pre == "" or pre:match("^%-alpha%d*$") or pre:match("^%-beta%d*$") or pre:match("^%-rc%d*$"))
end
function ns.ChatLevel()
  local d = ns.DB()
  return d and LEVEL[d.chatLog or ""] and d.chatLog or "off"
end
-- The levels the dropdown offers: Verbose only on dev builds, or once chosen.
function ns.ChatLevelsOffered()
  if ns.IsDevBuild() or ns.ChatLevel() == "verbose" then return ns.LEVELS end
  return { "off", "basic" }
end
function ns.SetChatLevel(level)
  if not LEVEL[level] then return false end
  ns.DB().chatLog = level
  return true
end
function ns.Log(level, fmt, ...)
  if LEVEL[ns.ChatLevel()] >= LEVEL[level] then ns.Print(fmt, ...) end
end

local function StripColors(s)
  return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

---------------------------------------------------------------------------------------------------
-- Borrowing the bridges' Options pages. Each bridge registers its page at PLAYER_LOGIN, named after its
-- TOC title; these post-hooks (no taint: nothing is replaced) note the frame of every bridge page.

local pages = {} -- [title] = frame
ns.pages = pages

local function Capture(frame, name)
  name = type(name) == "string" and name or (type(frame) == "table" and frame.name)
  if type(frame) == "table" and ns.Short(name) then
    pages[name] = frame
    ns.Log("verbose", "found the Options page of %s, for its tab.", name)
  end
end
if Settings and Settings.RegisterCanvasLayoutCategory then
  hooksecurefunc(Settings, "RegisterCanvasLayoutCategory", Capture)
end
if InterfaceOptions_AddCategory then
  hooksecurefunc("InterfaceOptions_AddCategory", function(frame) Capture(frame) end)
end

---------------------------------------------------------------------------------------------------
-- Installed addons

-- An installed addon's title (colors stripped), whether it can load, and why not; nil when it isn't installed.
function ns.Info(folder)
  local ok, name, title, _, loadable, reason = pcall(GetAddOnInfo, folder)
  if not ok or not name or reason == "MISSING" then return nil end
  return StripColors(title or name), loadable, reason
end

-- A version as players read it: "1.2.0", "0.1.0-beta1", "1.2.0 dev" for a build after (or between) tags,
-- and "dev" before the first tag. The raw string stays in /intg status.
function ns.ShortVersion(v)
  if not v then return nil end
  local core, rest = v:gsub("^candidate/", ""):match("^v?(%d+%.%d+%.%d+)(.*)$")
  if not core then return v end -- "dev", or another addon's own scheme ("5.70")
  local pre = rest:gsub("%-%d+%-g%x+", ""):gsub("%-dirty$", "")
  local dev = pre ~= rest or v:find("^candidate/") ~= nil
  if pre ~= "" and not (pre:match("^%-alpha%d*$") or pre:match("^%-beta%d*$") or pre:match("^%-rc%d*$")) then
    pre, dev = "", true
  end
  return core .. pre .. (dev and " dev" or "")
end

function ns.Version(folder)
  local v = GetMeta and GetMeta(folder, "Version")
  return (v and v ~= "" and v ~= "@project-version@") and v or "dev"
end

function ns.Meta(folder, field)
  local v = GetMeta and GetMeta(folder, field)
  return v ~= "" and v or nil
end

-- A library mod's state: the first of its folders that's installed. { installed, loaded, folder, reason }.
function ns.ModState(mod)
  for _, f in ipairs(mod.folders) do
    local title, _, reason = ns.Info(f)
    if title then
      return { installed = true, loaded = IsLoaded(f) and true or false, folder = f, reason = reason, title = title }
    end
  end
  return { installed = false, loaded = false, folder = mod.folders[1] }
end

function ns.StatusText(m)
  if not m.installed then return "|cff808080not installed|r" end
  if m.loaded then return "|cff40ff40loaded|r" end
  if m.reason == "DISABLED" then return "|cffffd100installed, disabled|r" end
  local why = m.reason and (" (" .. m.reason:lower():gsub("_", " ") .. ")") or ""
  return "|cffff8040installed, not loaded|r" .. why
end

---------------------------------------------------------------------------------------------------
-- Bridges: the library's, plus any installed addon with a bridge title (its ## X-Bridge field names the
-- folders it connects). Each: { folder, title, short, mods = { mod, mod }, cmd, url, about, installed,
-- loaded, reason, version, icon, seen }. The demo tour swaps in its own list (ns.demo.Bridges).

-- The two names in "Integration: A + B" (or "Bridge: A<>B").
local function Sides(title)
  local rest = ns.Short(title) or ""
  local a, b = rest:match("^(.-)%s+%+%s+(.-)$")
  if a then return a, b end
  return rest:match("^(.-)%s*<>%s*(.-)$")
end

-- A mod the library doesn't know, from a bridge's X-Bridge folder (or its title's side, when it has none).
local function UnknownMod(folder, side)
  local title = folder and ns.Info(folder)
  return { key = folder or side, name = title or side or folder or "?", folders = { folder or side or "?" } }
end

local function Enrich(b)
  local title, _, reason = ns.Info(b.folder)
  b.installed = title ~= nil
  if title then b.title = title end
  b.loaded = b.installed and IsLoaded(b.folder) and true or false
  b.reason = reason
  b.version = b.installed and ns.Version(b.folder) or nil
  b.icon = b.installed and ns.Meta(b.folder, "IconTexture") or b.icon
  b.cmd = b.cmd or (b.installed and ns.Meta(b.folder, "X-Bridge-Command")) or nil
  b.seen = db and db.seen[b.folder]
  b.state = {}
  for i, mod in ipairs(b.mods) do b.state[i] = ns.ModState(mod) end
  return b
end

-- The last real scan, for LagLens (LagLensReports.lua): read there, never rescanned.
ns.scan = { addons = 0, bridges = 0, loaded = 0, ms = 0, at = 0 }
local Now = GetTimePreciseSec

function IG.Bridges()
  if ns.demo then return ns.demo.Bridges() end
  local t0 = Now and Now()
  local list, byFolder = {}, {}
  for _, k in ipairs(ns.LIBRARY) do
    local b = { folder = k.folder, title = k.title, short = ns.Short(k.title) or k.title, cmd = k.cmd, url = k.url,
      about = k.about, mods = {} }
    for i, key in ipairs(k.mods) do b.mods[i] = ns.MODS[key] end
    list[#list + 1], byFolder[k.folder] = b, b
  end
  for i = 1, (GetNumAddOns and GetNumAddOns() or 0) do
    local folder = (GetAddOnInfo(i))
    local title = folder and ns.Info(folder)
    if title and folder ~= ADDON and not byFolder[folder] and ns.Short(title) then
      local a, b = Sides(title)
      local f1, f2 = (ns.Meta(folder, "X-Bridge") or ""):match("^%s*([^,%s]+)%s*,%s*([^,%s]+)")
      local entry = { folder = folder, title = title, short = ns.Short(title),
        about = ns.Meta(folder, "Notes"), url = ns.Meta(folder, "X-Website"),
        mods = { ns.ModByFolder(f1) or UnknownMod(f1, a), ns.ModByFolder(f2) or UnknownMod(f2, b) } }
      list[#list + 1], byFolder[folder] = entry, entry
    end
  end
  for _, b in ipairs(list) do Enrich(b) end
  local sc, loaded = ns.scan, 0
  for _, b in ipairs(list) do if b.loaded then loaded = loaded + 1 end end
  sc.addons, sc.bridges, sc.loaded = GetNumAddOns and GetNumAddOns() or 0, #list, loaded
  if t0 then sc.ms, sc.at = (Now() - t0) * 1000, GetTime() end
  if ns.LagCount then ns.LagCount("scan") end
  return list
end

-- The loaded bridges, A-Z: one tab each.
function IG.TabBridges()
  local tabs = {}
  for _, b in ipairs(IG.Bridges()) do if b.loaded then tabs[#tabs + 1] = b end end
  table.sort(tabs, function(a, b) return a.short:lower() < b.short:lower() end)
  return tabs
end

-- Remembers when each bridge's version changed (the Overview's "Version since").
function ns.NoteVersions()
  for _, b in ipairs(IG.Bridges()) do
    local s = db.seen[b.folder]
    if b.installed and (not s or s.version ~= b.version) then
      if s then ns.Log("basic", "%s updated: %s to %s.", b.title, ns.ShortVersion(s.version) or "?", ns.ShortVersion(b.version)) end
      db.seen[b.folder] = { version = b.version, at = time() }
    end
  end
end

function IG.Status()
  local function V(v)
    local short = ns.ShortVersion(v)
    return short == v and v or ("%s (%s)"):format(short, v)
  end
  ns.Print("%s %s", ns.NAME, V(ns.Version(ADDON)))
  for _, b in ipairs(IG.Bridges()) do
    if b.installed then
      print(("  %s: %s  %s"):format(b.title, ns.StatusText(b), V(b.version)))
      for i, mod in ipairs(b.mods) do print(("    %s: %s"):format(mod.name, ns.StatusText(b.state[i]))) end
    end
  end
  local ready, explore = ns.Recommendations()
  print(("  Recommended: %d ready to connect, %d worth exploring (/intg recommended)."):format(#ready, #explore))
end

---------------------------------------------------------------------------------------------------
-- Saved settings and startup.

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" and arg1 == ADDON then
    ns.freshInstall = IntegrationsDB == nil -- no saved data at all: the Welcome popup (WhatsNew.lua)
    IntegrationsDB = IntegrationsDB or {}
    db = IntegrationsDB
    db.seen = db.seen or {} -- [bridge folder] = { version, at }
    db.told = db.told or {} -- [bridge folder] = true once a "ready to connect" tip was printed at login
    if db.loginTips == nil then db.loginTips = true end
  elseif event == "PLAYER_LOGIN" then
    ns.NoteVersions()
    if ns.OnLogin then ns.OnLogin() end
  end
end)
