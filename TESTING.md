# Release testing checklist

A standing checklist: each unit of work adds its group under 2, so it always holds everything the next release needs tested. Every row starts with an outline id. `auto executed` rows Claude runs; `auto validated` rows a check proves; untagged rows are yours, in game. A problem written on a row is a failed test and blocks the release unless you defer it.

**Waiting since the last release** (none yet: the first will be 0.1.0): **1 change, 15 rows.**

## 1 Automated · 0 / 1

- [ ] 1.1 `pipeline.js loop` passes (`node tools/run.js` GREEN, install, installed copy verified) `auto executed · after each change` `auto validated` [beta] [P1]

## 2 First version: hub, recommendations, tour (0.1.0) · 0 / 14

- [ ] 2.1 After a full game restart, the Welcome popup shows once; Take the tour starts the tour, and it doesn't show again after `/reload` [release] [P2]
- [ ] 2.2 `/intg` opens the window: Overview lists both bridges, each with "connects A (loaded) and B (loaded)", status and version, and no Lua errors [beta] [P1]
- [ ] 2.3 The AltStable + Talents Forever tab shows the bridge's own settings (chat logging dropdown, status lines); switching to another tab and back still shows it [beta] [P1]
- [ ] 2.4 The Skillet + SkillUp Forever tab shows its settings, including the "Also select recipes in Blizzard's window" checkbox, and ticking it there sticks in Esc > Options > AddOns [release] [P2]
- [ ] 2.5 After closing the window, Esc > Options > AddOns > each bridge still shows its page normally [release] [P2]
- [ ] 2.6 `/astf settings` and `/sksf settings` open the Integrations window on that bridge's tab [release] [P2]
- [ ] 2.7 Disable one of Skillet's two addons (say SkillUp Forever) at the character screen: the Overview shows it "installed, disabled" under that bridge, and `/intg status` agrees [release] [P2]
- [ ] 2.8 Disable the Skillet bridge at the character screen: Recommended lists it under Ready to connect, and a chat line at login says you have both addons (once; not again after `/reload`) [release] [P2]
- [ ] 2.9 On Recommended, a Get button opens a box with the address selected; Ctrl+C then paste into a browser reaches the right CurseForge page [release] [P2]
- [ ] 2.10 The "At login, tell me..." checkbox and the Chat logging dropdown keep their choices after `/reload` [release] [P2]
- [ ] 2.11 `/intg demo` walks all 7 steps with Next/Back, every frame marked DEMO; the bridge tab shows a note, not real settings; End tour returns to your real bridges [release] [P2]
- [ ] 2.12 The key binding (Key Bindings > AddOns > Integrations) and the AddOns compartment button both open and close the window [release] [P2]
- [ ] 2.13 Esc > Options > AddOns > Integrations has an Open Integrations button that opens the window [release] [P2]
- [ ] 2.14 `/intg help` lists the commands; `/intg bogus` says "Unknown command" [release] [P2]
