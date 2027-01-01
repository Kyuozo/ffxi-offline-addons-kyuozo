# Curio Merchant and Endgame Zone: fixes for game version v0.5.9 and newer

These files go on top of **friend pack v4.85**. They are only the files that differ from it, not a full pack.

| Add-on | In v4.85 | With these files |
|---|---|---|
| Curio Merchant | v0.1.35 | v0.1.36 |
| Endgame Zone | v0.22.1 | v0.22.2 |

## The problem
Game version v0.5.9 changed two things on the server:
- The database table `instance_list` is gone. Curio's SCAN stopped with an error, and the Endgame Zone installer read the same table.
- Base monsters are now picked by name, not by group number. The Locus monsters (merit camps and merit zone) and the
  Endgame Zone monsters and bosses did not appear ("has no mob template" in the map server log).

## The fix
**Curio Merchant**
- `vc_merit_camps.lua`, `vc_merit_zone.lua`: the same base monsters, now by name. The merit zone is opened by map and name.
- New `instances.yaml`: describes the merit zone, in place of the database row.
- `friend_setup.py`: installs the new file and its `init.txt` line, and takes the old SQL file and its line out.
- Tests, hashes, README and version numbers follow.

**Endgame Zone**
- `egz_endgame.lua`: the same base monsters, now by name. If the mantis is not found, Reisenjima's own is used.
- `egz_setup.py`: works without the removed table.
- New `test_monsters.py`. `TESTS.bat` runs it; the two tests it named before are not in the pack.
- Hash, README, change list and version numbers follow.

Windows, shops, prices and rewards are unchanged. The two addon windows still show v0.1.35 and v0.22.1.

## One file must be deleted
`GearSync_FriendPack/Curio/payload/server/modules/custom/sql/vc_merit_zone.sql`

It writes to the table that is gone. Copying these files over a v4.85 pack does not remove it.

## Needs game version v0.5.9 or newer
Both installers refuse older servers. On an older game, keep pack v4.85 as it is.

## Tested
Offline, 2027-01-01, with the v0.5.10 server files:
- Curio: all 8 test files pass.
- Endgame Zone: all 8 checks pass (36 camp monsters and 169 bosses found by name).
- Full pack run: 40 of 42 test files pass. `test_rehook72.py` and `test_after_update.py` (both GearSync) fail, with the same
  failing tests in the unchanged v4.85 pack.

In game, 2027-01-01:
- Curio (server log): all merit camp and merit zone monsters came up, and entering and leaving the merit zone works.
- Endgame Zone: a player saw the monsters appear. The server log shows v0.22.2 placing its bosses in every zone that had
  started, including 21 in Ceizak Battlegrounds, with no "has no mob template" line.

Not confirmed in game:
- Curio: a fight to the end, EXP, and monsters coming back after 60 seconds.
- Endgame Zone: a fight to the end, rewards, and zones nobody has entered yet (many start only on the first visit). The log
  read for this note has no line for the three Reisenjima camps.
