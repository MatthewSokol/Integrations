# Integrations

Players see it as **Integrations** (`/intg`, `/integrations`). Internal names: folder `Integrations`, global `Integrations` (the public API: `Integrations.Open(key)`), saved variables `IntegrationsDB`, slash key `INTEGRATIONS`, binding header `INTEGRATIONS`.

WoW **Forever** addon (interface 16001): the hub for bridge addons (`Integration: A + B`; the older `Bridge: A<>B` still counts), modelled on the Standing Orders hub (`C:\Users\Matt\code\StandingOrders`), whose page-borrowing it shares. The addon lives in `Integrations/`; `README.md` documents it, including the pattern bridges follow.

The user's own bridges: `C:\Users\Matt\code\Bridge-AltStable-TalentsForever` (`/astf`) and `C:\Users\Matt\code\Bridge-Skillet-SkillUpForever` (`/sksf`). A new bridge follows the README's pattern and gets a row in `Library.lua`.

## Workflow after every edit (always, without being asked)

Pipeline: `.devroutine/pipeline.json`, run with the dev-routine skill. wow-mod-dev covers the rest (branch + PR, no merge until tested in game, "How to test"); wow-mod-debug covers bugs.

1. **Check:** `node tools/run.js` must end with **GREEN** (Lua balance, every .lua in the TOC, What's new versions in the changelog, and `tools/smoke.lua` with stubbed WoW API; `cd tools && npm ci` once).
2. **Install:** `node ~/.claude/skills/wow-mod-dev/scripts/install.js Integrations`, which verifies the copy.
3. **How to test:** mention `/intg`, `/intg status` and `/intg recommended`.

## Notes

- Integrations never changes the other addons. It finds bridges' Options pages with post-hooks (`hooksecurefunc`) on `Settings.RegisterCanvasLayoutCategory` / `InterfaceOptions_AddCategory`, borrows a page only while its tab is shown, and gives it back on tab change or close, unless Esc > Options took it meanwhile. Bridges register their pages at PLAYER_LOGIN, after every addon's files have run, so the hooks are in place even though `Bridge_*` folders load first.
- The library (`Library.lua`) holds WoW Forever addons only, with CurseForge links; the smoke test checks every row. A bridge that isn't on CurseForge yet has `url = nil`, and its Get button shows a CurseForge search instead.
- **Every new bridge ships a release (the user's rule, 2026-12-30):** when a bridge's session reports a new integration, add it to the library (MODS for any new addon, checked against its TOC's X-Curse-Project-ID; a LIBRARY row with `url = nil` until it's published), then release Integrations as a patch: candidate, `prep`, push the `vX.Y.Z` tag, promote. Filling in a bridge's url once it's on CurseForge is another patch. Untested features on other branches stay out of these releases.
- Recommendations come only from bridges that aren't installed. Ready: both addons installed. Exploring: one installed, recommending the other addon with the bridge.
- No real character, guild or realm names anywhere: Integrations touches none.

## Demo

`/intg demo` (Demo.lua): made-up addons and bridges (Lorekeeper, Waypointer, Ledger, Coinpurse, ...) through `IG.Bridges`, and an in-memory settings copy through `ns.DB()`, so nothing is saved. A bridge's tab shows a note instead of its real Options page; `ns.Refused` (UI.lua) guards everything that reaches another addon. The link popup is allowed: copying an address spends nothing and acts on nothing. `/intg demo shots` (DemoShots.lua, dev only, never packaged) hides the DEMO marker.

| Step | What it shows | Screenshot |
| --- | --- | --- |
| `overview` | Two bridges, one loaded and one disabled, with their addons' states | overview.png |
| `tabs` | A bridge's tab (a note in the demo) | none |
| `ready` | Recommended: Ready to connect | recommended.png |
| `exploring` | Recommended: Worth exploring, the addon and the bridge together | (same shot) |
| `link` | The link popup with the address selected | link.png |
| `settings` | Login tip checkbox and the Chat logging dropdown | none |
| `finish` | How to start for real | none |
| real play: `/intg astf` | A real bridge's Options page in its tab | bridge-tab.png |

Welcome and What's new: `WhatsNew.lua` (highlights newest first; `node tools/run.js` checks each version has a CHANGELOG entry). Add a version's lines when its candidate is made.
