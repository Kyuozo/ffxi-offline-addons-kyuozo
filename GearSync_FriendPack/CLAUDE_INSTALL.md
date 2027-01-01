# Installing this pack (for Claude Code)

**Pack v4.85, built 2027-01-01 11:55** (server it was made on: XI: Forever Offline server v0.5.8)

| Project | Version |
|---|---|
| GearSync+ | v0.1.118 |
| Curio Merchant | v0.1.36 |
| Augment Artisan+ | v0.1.17 |
| Battle Pilot | v0.88.1 |
| VanaBar | v0.5.10 |
| PartyFrame | v0.6.2 |
| MapFrame | v0.5.2 |
| Puppet Heal | v0.7.9 |
| ReShade look | v0.3.0 |
| Blue Mage Plus | v0.2.0 |
| CatsEye Damage | v0.1.0 |
| CatsEye Jobs | v0.3.3 |
| CatsEye Monsters | v0.1.0 |
| Endgame Zone | v0.22.2 |
| Squad All Gear | v0.1.0 |
| VanaMenu | v0.4.14 |
| Squad Deep Gambits | v0.1.4 |
| SwiftDraw | v0.1.2 |
| Prime Weapon Skills | v0.1.0 |
| CamFrame | v0.4.1 |
| Prestige | v0.1.0 |
| Extra jobs | v0.7.3 |
| Squad New Jobs | v0.3.10 |
| Squad Best Gear | v0.2.8 |
| Daily Exp Objective | v0.1.1 |
| Pet Level Exp | v0.1.0 |
| Squad Fresh Call | v0.1.0 |
| Luopan Light | v0.1.0 |
| Squad Merits | v0.1.1 |
| Skillchain Weakness | v0.1.0 |
| Clean Screen | v0.1.0 |
| Port Plus | v0.1.0 |

To see what changed since the friend's last pack, compare this table with the one in their old copy of this file
(before unzipping over it), or with the "Now:" list INSTALL_ALL printed last time.

The owner of this PC asked you to install this pack for them. It is GearSync+ pack v4.85 for XI: Forever Offline
(made on server XI: Forever Offline server v0.5.8): see START_HERE.txt for what is in it. Everything is installed by ONE script that runs each
project's own installer with its own guards (refuses while the game/world server runs, backs up first, verifies after).

## Steps
1. **Where:** this folder must be inside the XI Forever Offline folder (the one with `XI Forever Offline.exe`).
   If it is not, ask the user to move it there (or write that folder's full path, one line, into
   `GearSync\gearsync_root.txt`).
2. **Before:** ask the user to open the launcher WITHOUT pressing PLAY, close FFXI, and stop the world server.
   Wait for their OK.
3. **Run** (from this folder, in a terminal the user can see):
   ```
   cmd /c INSTALL_ALL.bat
   ```
   It waits 5 seconds, then checks and installs. In the middle it prints "Waiting for you to CLOSE the launcher":
   ask the user to close the launcher completely (also from the tray); it continues by itself.
   It ends with "Press any key": the list above that is the result.
4. **After:** ask the user to open the launcher, start the world server and press PLAY once, then exit to the
   launcher, close FFXI, and run `cmd /c INSTALL_ALL.bat` again. Every line should now say OK.

## Updating (a newer pack over an older one)
Same steps. Unzip the new zip over the old `GearSync_FriendPack` folder (replace files): the folder name stays the
same, so the kits' backups and the saved game-folder path stay. Then run INSTALL_ALL as above: each project's check
says `FIX` (UPGRADE AVAILABLE / older version) where the new pack is newer, and its installer upgrades it from the
version that is installed, with a backup. Projects already at the pack's version say `OK` and are not touched.

## What the lines mean
| Line starts with | Meaning |
|---|---|
| `OK` | installed and matching; nothing to do |
| `FIX` | missing or older; INSTALL_ALL installs it (on the second run it should be OK) |
| `!!` (REVIEW / ERROR) | nothing was changed; read the line. Common: game or world server still running, launcher open when it must be closed (or closed when it must be open) |
| `--` | that project's folder is missing from the pack |
| "left alone: ... DLSS5 Clarity" | normal: the launcher's DLSS5 graphics are on and bring their own ReShade |
| `off` | the user chose not to add this project; it is not checked or installed |

## Choosing which projects to add
The user can leave out any add-on or extra (for example VanaBar): in the Battle Pilot Desk, or from this folder:
`GearSync\gsrun.bat after_update.py choices` lists them with their id, and
`GearSync\gsrun.bat after_update.py choose <id> off` (or `on`) switches one. The choice is kept in
`GearSync\project_choices.json` (a newer pack does not overwrite it). Switching one off only stops INSTALL_ALL from
adding or repairing it; to take an already installed one out, use that project's own ROLLBACK. The GearSync core
(item recovery, LuAshitacast, gear menu) is always added.

Details of each installer run are in `GearSync\after_update_install.log`; the check results in
`GearSync\after_update_report.json`.

## Rules
- Run only `INSTALL_ALL.bat` / `AFTER_UPDATE.bat` for installs. Never type, pipe or script a confirmation phrase
  into another installer yourself, never run a ROLLBACK unless the user asks for that rollback, and never remove a
  guard or edit a hash to get past a REVIEW: stop and tell the user what the line says.
- Never print or copy anything from `server\settings`, the launcher's config, or any password.
- Database access outside the installers: SELECT only.
- Say only what you saw happen. In-game checks (the addons showing up) are for the user to confirm.
