# MouseTip

Shows tooltips at the mouse cursor instead of the corner of the screen, and switches to the corner by itself when you pick up a controller. An addon for World of Warcraft: Forever (client 1.60.x), made for PCs and handhelds alike (Legion Go, Steam Deck, ROG Ally).

## What it does

World of Warcraft puts the tooltip for anything in the world (a creature, a player, a mailbox) in the bottom-right corner of the screen. MouseTip shows it at your mouse cursor instead.

Tooltips for buttons, bag items and spells already appear beside what you point at, and are left alone. At a vendor they go beside the window, so they don't cover the things for sale, and a wide one gets a little smaller to stay off your open bags. For gear, the "Equipped" tooltips show under it, side by side (turn that off in the options or with `/mousetip vendor`).

## Options

New here? **How to use**, at the top of the options (or `/mousetip how`), is one short page with the few things to know. It shows by itself the first time a new player opens the options.

Type `/mousetip` (or `/mtip`) to open the options, use the addon's entry in the minimap's addon list, find it in the game's **Options > AddOns**, or set a key for it in Key Bindings.

| Setting | What it does | Command |
|---|---|---|
| Show tooltips at the mouse | Turns the addon on or off. Off leaves every tooltip alone: the game's own place and size | `/mousetip on`, `off`, `toggle` |
| In combat too | Whether tooltips also follow the mouse during combat | `/mousetip combat` |
| With a controller: lower right corner | While you play with a controller (no mouse pointer to follow), tooltips go to the lower right corner of the screen; back on the mouse, they follow the cursor again. On by default | `/mousetip pad` |
| Position | Above, to the right of, or to the left of the cursor | `/mousetip above`, `right`, `left` |
| Size with the mouse / with a controller | Tooltip text size, set apart for each (bigger on a handheld, the usual size on a PC). At 100% the game's own size is left alone | `/mousetip size` (for the input in use) |

The options also say which input the game sees you using now (controller or mouse), so you know which size applies. Hover a row, or move the controller's cursor onto it, for a one-line explanation.

## Known limits

- During combat the game restricts what addons may do. If it refuses to move a tooltip, the tooltip stays where the game put it.
- Another addon that places tooltips itself (ElvUI, TipTac and similar) will pull against MouseTip; MouseTip says so once if it finds one. Turn placement off in one of the two.
- `/mousetip debug` prints the version and settings, handy for a bug report.

## Controller

With the game's controller menus on, a line under the window says what each button does right now, with pictures that match your controller (Xbox, PlayStation or Nintendo). This page uses the Xbox names: on a PlayStation controller A is Cross, B is Circle, X is Square and Y is Triangle, and on a Nintendo one A and B, and X and Y, are the other way around.

While you play with a controller, tooltips for things in the world go to the lower right corner of the screen instead of following a mouse pointer that is not there. The moment you use the mouse again they follow the cursor. After logging in it starts the way you last played on that computer, so a handheld starts in the corner. Turn this off with `/mousetip pad` or in the options.

With a game controller, the **B** button closes the MouseTip options, like the X and Escape do. While a window is open, B closes it; once it is closed, B goes back to whatever you have it set to. When a fight starts, B goes straight back to its usual job, even with the window open.

With a controller, tooltips keep off the window: beside it where there is room. Where there isn't, the button hints say **X Details**; X shows the tooltip under or over the row you're on, and X again puts it away.

## Found a bug?

If something goes wrong, MouseTip notes the Lua error and says so in chat once. Type `/mousetip errors` to see what it noted, or `/mousetip errors copy` to open it ready to copy (Ctrl+C), then paste it into a comment on the addon's CurseForge page or an [issue on GitHub](https://github.com/bizzal70/MouseTip/issues). Read it first: it can name items or characters. `/mousetip errors clear` empties the log.

## More from this author

Other small addons for World of Warcraft: Forever, all free:

- **[Bizzal's Forever Toolkit](https://www.curseforge.com/wow/addons/bizzals-forever-toolkit)** installs all of these at once with the CurseForge app, and shows in one window which you have, what each adds to the others, and when one needs updating.
- **[MailMate Forever](https://www.curseforge.com/wow/addons/mailmate-forever)** gives you a clean mail window: take everything in a press, and send to your own characters in a press.
- **[BagMate](https://www.curseforge.com/wow/addons/bagmate)** gives you a clean bank window and clean bags: move things in a press, put materials in all at once, and see what each of your characters keeps. Gear your SecondOpinion plan wants gets its own group.
- **[GatherLog](https://www.curseforge.com/wow/addons/gatherlog)** remembers ore, herbs, fishing pools, skinning spots, chests and rares across all your characters, and guides you back to the best spots.
- **[JunkMate](https://www.curseforge.com/wow/addons/junkmate)** sells junk and repairs at vendors, makes room for loot when your bags are full, and tidies your bank.
- **[AltGlance](https://www.curseforge.com/wow/addons/altglance)** shows all your characters at a glance: level, gold, rested and where you left them, with a profession planner that says what to send to whom.
- **[SwiftQuest](https://www.curseforge.com/wow/addons/swiftquest)** accepts quests and hands them in as soon as you talk to the quest giver, without ever choosing a reward for you, and points out which reward is an upgrade.
- **[SessionRecap](https://www.curseforge.com/wow/addons/sessionrecap)** keeps a running tally of your play session: gold, experience per hour, quests, gathering and loot.
- **[MacroKit](https://www.curseforge.com/wow/addons/macrokit)** adds ready-made macros for your class and spec, for all nine classes, and never overwrites your own.
- **[ZoomPad](https://www.curseforge.com/wow/addons/zoompad)** puts big + and - buttons on screen that zoom the camera, made for handheld touchscreens like the Legion Go and Steam Deck.
- **[GamepadMacros](https://www.curseforge.com/wow/addons/gamepadmacros)** adds ready-made macros for controller players, on a PC or a handheld like the Legion Go or Steam Deck: heal yourself, use a quest item, eat and drink, save and wear gear, leave a group, emotes.
- **[FDR - Flight Data Recorder](https://www.curseforge.com/wow/addons/fdr-flight-data-recorder)** times every flight-master flight and counts your next one down to landing.
- **[AuctionMate](https://www.curseforge.com/wow/addons/auctionmate)** gives you a clean auction house window: what to price things at, shopping lists, and which of your auctions are undercut. With SecondOpinion, its Upgrades tab shows the gear for sale that your AI picked.
- **[TalentMate](https://www.curseforge.com/wow/addons/talentmate)** picks a leveling talent build for your class and the tree you want, from Forever community guides, and says which talent to take with each new point, and why.
- **[SecondOpinion](https://www.curseforge.com/wow/addons/secondopinion)** records your fights, shows what to fix first with the evidence, and writes a report your own AI (Claude, ChatGPT, any chat) can coach you from. Its plan picks your gear: first at the auction house with AuctionMate, and grouped first in your bags with BagMate.
- **[RangeShade](https://www.curseforge.com/wow/addons/rangeshade)** shades action buttons red when your target is out of range, and flashes them when they're ready again.
- **[CooldownMate](https://www.curseforge.com/wow/addons/cooldownmate)** shows only your abilities on cooldown, in one bar you can drag anywhere, with a countdown, and your missing buffs above it. It works with macros and in fights.

## Installing

Copy this folder into `World of Warcraft\_forever_\Interface\AddOns\` as `MouseTip`, restart the game, and enable MouseTip on the character select screen.

## Developing

- `tools\Link-Addon.ps1` links this folder into the game's AddOns folder, so edits are live after `/reload`.
- `python tests/run.py` runs the tests (`pip install lupa` once). They run the addon in real Lua 5.1 against a fake of the game's API.
- `tools\Publish.ps1 -Message "..."` runs the tests and pushes to GitHub. GitHub runs the tests again on every push.

## Releasing

`tools\Publish.ps1 -Message "Release x.y.z" -Tag vx.y.z` publishes and tags. The tag makes GitHub package the addon and attach the zip to a GitHub release.

To also upload to CurseForge and Wago, two things are needed once:

1. Create the project on each site, then add its ID to `MouseTip.toc`:
   `## X-Curse-Project-ID: 123456` and `## X-Wago-ID: abc123`.
2. Create an upload token on each site and add it to this repository's secrets (Settings, Secrets and variables, Actions) as `CF_API_KEY` and `WAGO_API_TOKEN`.

Before each release: raise `## Version:` in `MouseTip.toc` and add the version to `CHANGELOG.md`.

## License

MIT. See `LICENSE`.
