One window for your **bridge** addons, the small addons that connect two others (titled `Integration: A + B`), plus bridges recommended for the addons you already have. For **WoW Forever**.

**Take the tour:** type `/intg demo` in game. It walks through every feature with made-up addons, step by step, and saves nothing.

![The Overview: every bridge you have, the two addons it connects, and whether they are loaded](https://raw.githubusercontent.com/MatthewSokol/Integrations/main/docs/screenshots/overview.png)

## Features

- **Your bridges in one place.** The Overview lists every bridge you have, the two addons each one connects and whether they're loaded, and its version.
- **Each bridge's settings on its own tab.** A loaded bridge gets a tab showing its real settings, the same page as Esc > Options > AddOns, so a change there is the real change.
- **Recommended for your addons.** Integrations keeps a library of known bridges and matches it against what you have installed:
  - **Ready to connect:** you have both addons a bridge connects. Get the bridge.
  - **Worth exploring:** you have one of them. Try the other addon together with the bridge that connects them. The game can't open web pages, so each **Get** button shows the addon's CurseForge address, selected, ready for Ctrl+C.
- **A login tip,** once per bridge, when you have both addons it connects (a setting, on by default).
- **Chat logging:** Off (the default), Basic or Verbose, from the Overview or `/intg log`.

![Recommended: bridges ready to connect, and addons worth exploring with the bridge that joins them](https://raw.githubusercontent.com/MatthewSokol/Integrations/main/docs/screenshots/recommended.png)

## Commands

| Command | What it does |
| --- | --- |
| `/intg` (or `/integrations`) | Open or close the window |
| `/intg settings` (or `options`) | Integrations' own settings, on the Overview |
| `/intg recommended` | The Recommended tab |
| `/intg status` | Your bridges and their addons, in chat |
| `/intg <bridge>` | A bridge's tab, by its folder or command (`/intg astf`) |
| `/intg log off\|basic\|verbose` | Chat logging |
| `/intg demo` | The tour (`next`, `back`, `off`) |
| `/intg whatsnew` | What's new in this version |
| `/intg help` | The command list |

There's also a key binding (Key Bindings > AddOns > Integrations), the AddOns compartment button, and a page in Esc > Options > AddOns.

## For bridge authors: the pattern

Integrations finds any installed addon whose title starts with `Integration: ` (or the older `Bridge: `). To get the most out of it:

1. **Title:** `## Title: Integration: A + B`, with the two addons' names as their own pages spell them. Use the same name on CurseForge. The folder is `Bridge_A_B`, since folder names can't hold `:`, and plain letters keep the folder easy to type.
2. **Name the two addons:** `## X-Bridge: <folder of A>, <folder of B>`. Integrations then shows each one's state next to the bridge.
3. **Your command:** `## X-Bridge-Command: /yourcmd`. It's used for a fallback settings button.
4. **An Options page named after the title:** register a canvas page in Esc > Options > AddOns at `PLAYER_LOGIN`, with `name` equal to the title (`Integration: A + B`). Integrations shows that page on the bridge's tab, borrowing it only while the tab is open.
5. **`/yourcmd settings` and `/yourcmd options`:** when Integrations is loaded, call `Integrations.Open("<your folder>")`; otherwise open your Options page.

To have a bridge recommended to players who have only one or both of its addons, open an issue or a pull request that adds it to `Integrations/Library.lua`. A library bridge must be on CurseForge, and so must both addons it connects.

## What makes Integrations different

- Addon managers list what you have installed; none suggest what pairs with it. Integrations does, for bridges.
- It never changes another addon: it reads what's installed and borrows a bridge's own Options page.

## Feature status

### In development

Done, not released yet.

- **One window for your bridges:** every bridge addon you have (titled "Integration: A + B"), the two addons it connects, and a tab with each loaded bridge's own settings. Open it with `/intg`, a key binding, the AddOns compartment button or Esc > Options > AddOns.
- **Recommended:** bridges from Integrations' library for the addons you have. Ready to connect: you have both addons. Worth exploring: you have one, so try the other addon with the bridge. Get buttons show the CurseForge link to copy.
- **Login tip:** once per bridge, a chat line when you have both addons it connects (a setting, on by default).
- **Demo tour:** `/intg demo` walks through every feature with made-up addons; nothing is saved.
- **Welcome and What's new:** a popup after install and after each update.
