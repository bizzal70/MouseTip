# MouseTip

## 0.10.2

- **Fixed: no tooltip at a vendor selling gear.** When the game made room for the "Equipped" tooltips, the item's own one disappeared.
- **The "Equipped" tooltips show under it, side by side.** With two weapons on, they lay on each other, on your bags, or on the vendor's list.

## 0.10.1

- **At a vendor, a wide tooltip stays off your bags.** With your bags open, it gets a little smaller to fit between the vendor's window and the bags. Before, it lay over the corner of them.

## 0.10.0

- **New: at a vendor, tooltips no longer cover what's for sale.** They show beside the vendor's window, level with its top. Works with the mouse and with a controller, on the Buyback tab too.
  - Rather have the game's own place? Untick **At a vendor: beside the window** in the options, or type `/mousetip vendor`.

## 0.9.1

- **Easier to find in the game's addon list:** it now sits under one heading with the other addons, Bizzal's Forever Toolkit.

## 0.9.0

- **New: How to use.** One short page with pictures: where tooltips show with the mouse and with a controller, making them bigger, and fights. New players see it once, the first time they open the options. Everyone can open it with **How to use** at the top of the options, or `/mousetip how`.
- The options window is solid now, so nothing shows through from behind.
- **Your controller's own button names everywhere:** PlayStation and Nintendo controllers get their own button names in MouseTip's texts.
- New file: needs a full restart of the game (not just /reload).

## 0.8.0

- **With a controller, tooltips no longer cover the window.** With room beside the window, the tooltip sits there. With no room, as on a handheld, the list stays clear and the line of button hints says **X Details**: X shows the tooltip under or over the row you're on, and keeps showing it as you move. X again puts it away. X keeps its usual job when there is nothing to show.
- **The game's "Equipped" tooltip no longer lies on top of the window** unless you hold Shift or asked for details with X.

## 0.7.0

- **With a controller, a line under the window says what each button does right now,** and changes as you move. The pictures match your controller: Cross and Circle on PlayStation, A and B on Xbox, Nintendo's own letters. They only show while the game's controller cursor is on the window.
- New file: needs a full restart of the game (not just /reload).

## 0.6.2

- **B, A, X and Y no longer stop working after you close a window by touching the screen.** Back on the controller, the closed window still held them.

## 0.6.1

- New icon in the AddOns list: an eye (Mind Vision), so it no longer shares MacroKit's note.
- With a controller, B closes the loot window again while one of MouseTip's windows is open (it used to close MouseTip's window and leave the loot up).
- Under the hood: the shared controller files (PadClose.lua, DPad.lua) are now the same in every addon of the suite.
- Under the hood: README's "More from this author" list refreshed (handhelds like the Legion Go, current descriptions).
- Under the hood: when something inside the addon goes wrong, the error log keeps every answer the code was giving back (a function returning a gap, like 1, nil, 3, lost the 3).

## 0.6.0

- **Off means off:** with "Show tooltips at the mouse" unticked (or `/mousetip off`), MouseTip no longer changes the tooltip's size either. A size it had set goes back to the game's own.
- **The options say which input you're using now:** "Using now: controller" or "Using now: mouse", so it's clear which of the two sizes applies. It changes as you pick up or put down the controller.
- **Every option row explains itself:** hover a row, or move the controller's cursor onto it, for a one-line tip.
- **The options window widens to fit** a bigger text size or a handheld's scaling, instead of cutting text off.
- **A little lighter:** placing a tooltip in the controller corner no longer makes a new throwaway function each time a tooltip shows.

## 0.5.4

- **Its page in the game's Options > AddOns is back:** the game refused to place the page's button (an error at every login), so the page wasn't listed. Fixed.

## 0.5.3

- **The controller cursor does less in the background:** it only looks the window over while a controller is in use, and once a second (not four times) while it stays on one button.
- **The shared controller fixes the other addons got on 4 Dec:** the game's yellow pointer is put away if it stays on screen after a window closes.

## 0.5.2

- **Errors from other addons cost less:** when another addon fails over and over, this one no longer reads the whole error trace each time to check whether it was to blame.

## 0.5.1

- **The button on the game's Settings page closes that window cleanly.** It now presses the Settings window's own Close button, as you would, instead of closing it from the addon. Closing it from an addon could leave the controller stuck afterwards.

## 0.5.0

- **The controller's D-pad moves through the window:** A presses, B closes, and the cursor goes where you look: Up and Down keep to the same column, Left and Right to the same row, and back the way you came returns you.

## 0.4.1

- **Every failure goes in the error log:** when a part of MouseTip runs into trouble and carries on (the ones it used to catch quietly), that's now noted in the error log too, with which part it was, as well as Lua errors. `/mousetip errors` shows them; with your saved data shared, they can be read from either device.

## 0.4.0

- **Found a bug? Copy it:** when MouseTip hits a Lua error it now notes it (the last 25, repeats counted rather than repeated) and says so in chat once. `/mousetip errors` lists them, `/mousetip errors copy` opens them ready to copy into a comment on CurseForge or an issue on GitHub, and `/mousetip errors clear` empties the log. The game's own error handling is unchanged.

## 0.3.1

- Leatrix Plus is now among the addons MouseTip mentions once at login if it also places tooltips (with ElvUI, TipTac, TipTop and TinyTooltip), so you know which to turn off if tooltips jump about.

## 0.3.0

- **Starts on the right input:** after logging in, MouseTip now starts the way you last played on that computer: on a handheld, tooltips go straight to the lower right corner instead of the cursor until you touched the controller. It still switches the moment you change between the controller and the mouse.
- **Tooltip size**, set apart for the mouse and for a controller (bigger text on a handheld, the usual size on a PC): two rows in the options, or `/mousetip size` for the input you're using. At 100% the game's own size is left alone.
- Listed in the game's own Options > AddOns. Key bindings to open the options and to switch MouseTip on or off. The options window remembers where you put it. A one-time line on first login says what MouseTip does; another says so if ElvUI, TipTac or a similar addon also places tooltips. `/mousetip debug` for bug reports.

## 0.2.0

- **With a controller, tooltips go to the lower right corner** of the screen, where there is no mouse pointer to follow. As soon as you use the mouse again they follow the cursor; pick up the controller and they go back to the corner. On by default; turn it off in the options (**With a controller: lower right corner**) or with `/mousetip pad`.

## 0.1.3

- **Controller:** when a fight starts, B goes straight back to its usual job, even with a MouseTip window open (it used to stay on closing the window until the fight ended). It closes the window again once the fight is over.

## 0.1.2

- **Controller:** the B button now closes MouseTip's window, like the X and Escape. While one is open, B closes it; once it is closed, B does whatever you have it set to again.

## 0.1.1

- No changes for players. Adds the details needed to publish on CurseForge.

## 0.1.0

- First release.
