-- LagLens (optional; see its LagLens/API.md): what Integrations does that could explain a hitch.
-- Count "scan": each walk over every installed addon (IG.Bridges, run by the window, /intg status and
-- Recommended). Provide: the last scan's numbers and how long it took, read from ns.scan, never rescanned.
local ADDON, ns = ...
local LL = LagLens

function ns.LagCount(key, n) if LL and LL.Count then LL.Count(ADDON, key, n) end end

if LL and LL.Provide then
  LL.Provide(ADDON, function()
    local sc = ns.scan
    return { addons = sc.addons, bridges = sc.bridges, loaded = sc.loaded,
      scanMs = math.floor(sc.ms * 100 + 0.5) / 100,
      scanAgeS = sc.at > 0 and math.floor(GetTime() - sc.at) or -1,
      demo = ns.demo and true or false }
  end)
end
