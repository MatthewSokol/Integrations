# Release testing checklist

A standing checklist: each unit of work adds its group under 2, so it always holds everything the next release needs tested. Every row starts with an outline id. `auto executed` rows Claude runs; `auto validated` rows a check proves; untagged rows are yours, in game. A problem written on a row is a failed test and blocks the release unless you defer it.

**Waiting since the last release** (1.0.0 shipped 2026-12-21 and 1.0.1 on 2026-12-30 with the rows below untested: they are the testing backlog): **1 change, 15 rows.**

## 1 Automated · 0 / 1

- [ ] 1.1 `pipeline.js loop` passes (`node tools/run.js` GREEN, install, installed copy verified) `auto executed · after each change` `auto validated` [beta] [P1]

## 2 First version: hub, recommendations, tour (0.1.0) · 0 / 14

- [ ] 2.1 After a full game restart, the Welcome popup shows once; Take the tour starts the tour, and it doesn't show again after `/reload` [backlog] [P2]
- [x] 2.2 `/intg` opens the window: Overview lists both bridges, each with "connects A (loaded) and B (loaded)", status and version, and no Lua errors [beta] [P1]
- [x] 2.3 The AltStable + Talents Forever tab shows the bridge's own settings (chat logging dropdown, status lines); switching to another tab and back still shows it [beta] [P1]
- [ ] 2.4 The Skillet + SkillUp Forever tab shows its settings, including the "Also select recipes in Blizzard's window" checkbox, and ticking it there sticks in Esc > Options > AddOns [backlog] [P2]
- [ ] 2.5 After closing the window, Esc > Options > AddOns > each bridge still shows its page normally [backlog] [P2]
- [ ] 2.6 `/astf settings` and `/sksf settings` open the Integrations window on that bridge's tab [backlog] [P2]
- [ ] 2.7 Disable one of Skillet's two addons (say SkillUp Forever) at the character screen: the Overview shows it "installed, disabled" under that bridge, and `/intg status` agrees [backlog] [P2]
- [ ] 2.8 Disable the Skillet bridge at the character screen: Recommended lists it under Ready to connect, and a chat line at login says you have both addons (once; not again after `/reload`) [backlog] [P2]
- [ ] 2.9 On Recommended, a Get button opens a box with the address selected; Ctrl+C then paste into a browser reaches the right CurseForge page [backlog] [P2]
- [ ] 2.10 The "At login, tell me..." checkbox and the Chat logging dropdown keep their choices after `/reload` [backlog] [P2]
- [ ] 2.11 `/intg demo` walks all 7 steps with Next/Back, every frame marked DEMO; the bridge tab shows a note, not real settings; End tour returns to your real bridges [backlog] [P2]
- [ ] 2.12 The key binding (Key Bindings > AddOns > Integrations) and the AddOns compartment button both open and close the window [backlog] [P2]
- [ ] 2.13 Esc > Options > AddOns > Integrations has an Open Integrations button that opens the window [backlog] [P2]
- [ ] 2.14 `/intg help` lists the commands; `/intg bogus` says "Unknown command" [backlog] [P2]

## 3 Library: new bridges and links (1.0.1)

- [ ] 3.1 `/intg demo` off; with the Skillet bridge disabled at the character screen, Recommended > Get the bridge shows https://www.curseforge.com/wow/addons/integration-skillet-skillup-forever (not a search) [backlog] [P2]
- [ ] 3.2 With Integration: AltStable + SkillUp Forever and Integration: AltStable + What's Training? disabled at the character screen (AltStable on), Recommended > Worth exploring lists both, each with its one-line description [backlog] [P2]
- [ ] 3.3 With Integration: AltStable + What's Training? disabled at the character screen, Recommended > Get the bridge shows https://www.curseforge.com/wow/addons/integration-altstable-whats-training (not a search) [backlog] [P2]
- [ ] 3.4 With Integration: AltStable + SkillUp Forever disabled at the character screen, Recommended > Get the bridge shows https://www.curseforge.com/wow/addons/integration-altstable-skillup-forever (not a search) [backlog] [P2]

## 4 LagLens reports (PR #3)

- [ ] 4.1 After a full game restart with LagLens on, open `/intg`, then type `/laglens api`: Integrations is listed with a scan count and addons, bridges, loaded, scanMs (a few ms at most) and scanAgeS; no Lua errors [beta] [P2]
- [ ] 4.2 LagLens saved data shows no performance issue from Integrations over a few days of play (`cpu.top`, watch snapshots, `watchLog.Integrations`) `auto validated · after a few days of play` [release] [P2]
