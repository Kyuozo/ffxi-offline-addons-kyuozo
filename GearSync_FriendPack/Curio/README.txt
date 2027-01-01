Curio Merchant v0.1.36 Complete - installer for XI: Forever Offline v0.5.9 or newer (checked offline on v0.5.10)
================================================================================================================
NEW in v0.1.36: works with game version v0.5.9 and newer again (on an older game keep v0.1.35).
  - Those versions dropped the database table for private zones (instance_list), so SCAN stopped with an error. The
    merit zone is now described in server\modules\curiomerchant\data\ (+ its init.txt line): no database row any more.
    UPGRADE takes the old vc_merit_zone.sql and its init.txt line out.
  - Those versions also pick base monsters by name, so no Locus monster appeared in the merit camps or the merit zone.
    Fixed in vc_merit_camps.lua v0.1.2 and vc_merit_zone.lua v0.1.6: same monsters, levels and spots as before.
  - The window, shop, prices and Growth gear are unchanged (the addon still says v0.1.35).

NEW in v0.1.35: lighter on the game, nothing else changed. Curio looks for Battle Pilot Desk clicks every 2 s only
while the Desk is open (a new file, desk_open.lua, asks Windows without reading a file), every 10 s while it is
closed and every 0.5 s for 20 s after a click. Its Desk tab file gets a fresh time every 5 s, and the shared
accent colour is checked every 5 s (only when that switch is on). About 0.3 file calls a second instead of 1.25.

NEW in v0.1.34: the "Painted gold" look (the window only: shop stock, prices, Growth gear and buying stay the same).
  - Your job's colour and its painting dim behind the window, a metal double frame, soft cards, and gold Cinzel
    letters with a light glow for the title, tabs and headings (numbers keep your own font). Pages fade in.
  - Settings > Look: Painted gold (new default), Classic or YunaUI; switches for job colour (off = your accent
    colour), the painting, the gold letters, and glow/fade-in. Your saved theme and other settings stay as they
    were; Classic and YunaUI look the same as before. The Battle Pilot Desk's Curio tab has the same switches.
  - A narrow window puts the tabs in rows on top and the Shop's categories in a list, so the pages get the whole
    width; buttons, checkboxes, sliders and the bottom line wrap instead of being cut off.
  Credits: Cinzel font by Natanael Gama (SIL Open Font License 1.1, fonts\OFL.txt). The job paintings are fan art
  made for this pack (posters\NOTE.txt); FINAL FANTASY XI is (c) SQUARE ENIX. Painted parts taken over from
  MapFrame 0.5.0 and VanaMenu (same author, own copy in Curio).

NEW in v0.1.33: a cleaner Curio window, same features, commands and settings.
  - 7 main tabs on the left: Home, Shop, Sell, Automation, Travel, Field Manual, Settings. Pages that belong
    together (EXP camps / Merit camps / FFXIPort, Junk list / Auto-Restock, Sell / History) are buttons at the
    top of their tab. The Shop keeps its categories, Favorites and Cart one click away in the sidebar.
  - Home opens first: it says what to do next (load the catalog, buy your cart, train at the camp for your level)
    with one button for it, and a table of how Curio is doing (catalog, gil, cart, Auto-Restock, junk list).
  - Tables with numbers on the right for the cart, junk list, restock rules, history and camps.
  - Shop filters: I can use, I can afford, Hide owned; Max I can afford; a button you can't use says why
    ("Need 1,200 more gil"); gear is compared with what you wear (up / down / same).
  - Buying the cart, clearing it, bulk selling, buying back and deleting a rule now ask first, in the same spot.
  - Text size 16-36 (18 is the new normal) and the window fits it: the sidebar widens, header buttons wrap.
  Ideas taken over (own code): a compact one-line list with search and "can't use" marks and one-click full
  stacks (Gnomish Vendor Shrinker, WoW, by Tekkub); a junk count summary (Scrap, WoW); per-item pass/drop rules
  (Lootwhore, Ashita, by Thorny); "Max I can afford" (common in MMO shops).

NEW in v0.1.32: "Use the shared accent colour" switch (off by default), in Curio's Customize page and on
the Battle Pilot Desk's Curio tab (Settings). While it is on, Curio takes its accent colour from Battle
Pilot's "Share my accent" (Ashita\config\addons\desk_link\shared_color.txt), checked every 3 seconds.
Without that file Curio keeps its own accent colour.

NEW in v0.1.31: your Field Manual page is also asked once a few seconds after Curio loads and after each
zone change, so the Battle Pilot Desk shows your training before the first kill.

NEW in v0.1.30: Field Manual kill counts update by themselves. A few seconds after a Fields/Grounds of
Valor kill (or a finished or restarted page) Curio asks the server for your page again, so the Field
Manual page and the Battle Pilot Desk show the new counts without pressing Refresh.

NEW in v0.1.29: lighter on frames, nothing removed. The Buy and Sell lists only filter and sort when
the search, category, favourites or your inventory change, and only draw the rows you can see. Item
icons and item details are kept for at most 400 items. The Desk link checks for clicks every 2 seconds.

NEW in v0.1.28: Field Manual page (sidebar: Field Manual). Fields of Valor and Grounds of Valor training regimes
  without walking to a book. It opens on the pages of the zone you are in (and follows you when you zone); other zones
  are in the Zone list, by level. Each page shows its monsters, level range and reward; press Pick (Repeat on or off).
  Your page shows its kills; Repeat and Cancel are there too. Only pages up to level 75.
  Field Support for tabs (Reraise I-III, Regen, Refresh, Protect, Shell, Haste, foods, Circumspection) at the book's
  prices - only while the launcher's Field Support switch is on - and the book's teleports Repatriation and Homing
  Instinct (same rules as the camp teleports: Fast travel on, not hardcore, not in combat). The same on the Battle
  Pilot Desk's Curio tab (pages of the zone you are in). Restart the world server after the UPGRADE.
NEW in v0.1.27: Auto-Restock is always on - no setting and no dry run. It buys your restock rules back up for your
  current job (up to the session budget). Turn it off with the Auto-Restock switch in the window, /curio restock off,
  or the Desk's Curio tab; /curio restock on turns it back on. Your choice is kept per character.
Also in v0.1.27: fix - a monster that gets stuck (fights but nobody can reach it) no longer stops the merit zone:
  after 20 s without losing HP it is moved next to the party leader; if it still loses none, it goes back and the next one comes.
NEW in v0.1.26: fix - the merit zone pulling now actually finds the monsters (in v0.1.25 it never sent one).
NEW in v0.1.25: the merit zone pulls for your party. Your squad's own puller cannot see monsters inside the
  merit zone (it is a private copy of the map), so now the zone itself sends the nearest monster to the party leader,
  one at a time, whenever no monster is fighting and everyone is ready (your squad camp's own Ready HP/MP rule).
NEW in v0.1.24: the merit zone now has 50 Locus monsters, all level 84-86 (the level 80-83 ones are gone).
Also lighter on the game, nothing changes in what Curio does. The character/zone check runs 5 times a
second instead of every frame, and the work queue no longer reads your status every frame when nothing is queued.
v0.1.23: the merit zone is a party trip, with its own entry NPC.
 - Merit Zone Moogle: stands by the Runic Portal in Aht Urhgan Whitegate. Talk once (what it is, who would go), talk
   again within 10 s to go. The party LEADER opens the zone and takes every party member (real players too) standing
   within 20 yalms in the same zone. Anyone in the party can come later and join the party's open zone (NPC or Curio).
 - Camp Moogle inside: talk twice; the leader takes everyone still inside back, others go back alone (each to where
   they came from). Curio's Merit camps page and the Desk's Curio tab follow the same rules.
 - It stays a private instance (the map is instance-only on this server) but runs like an open camp: no timer, no
   objective, 60 s respawns; it closes only when nobody is inside, and the next visit opens a fresh full one.
 - After UPGRADE: CLOSE the launcher completely and open it again, start the world server, PLAY, /addon reload curiomerchant.
v0.1.22: a private merit zone - your own instance of Mamool Ja Training Grounds (like retail Sortie reusing an
old map). Merit camps page (or the Desk's Curio tab) > "Merit zone - Mamool Ja Training Grounds" > Teleport. Free.
 - 50 Locus monsters (Ghost Crab, Camelopard, Bight Rarab, Hypnos Eft in turn, all passive), all level 84-86,
   on and beside the map's own monster spots. Each comes back 60 s after it falls. Nobody else is in it; no time limit.
 - A Camp Moogle at the entry: talk once to see how many are up, talk again within 10 s to go back to where you were.
 - Same travel rules as the camps (not in combat, Fast travel on, 30 s between teleports). Assault in this map is not
   touched: every instance is separate.
 - New files: server\modules\custom\late\vc_merit_zone.lua, server\scripts\zones\Mamool_Ja_Training_Grounds\instances\
   vc_merit_zone.lua and (since v0.1.36) server\modules\curiomerchant\data\ with its init.txt line. A game update can
   remove the init.txt line: SCAN then says NEEDS REPAIR; REPAIR puts it back. ROLLBACK removes all of it.
 - After UPGRADE: CLOSE the launcher completely and open it again, start the world server, PLAY, /addon reload curiomerchant.
v0.1.21: Curio in Battle Pilot Desk (the window outside the game, Battle Pilot v0.5.7 or newer). With the game
running and Curio loaded, the Desk gets a "Curio" tab: teleport to the EXP and merit camps, buy your Favourites (pick a
quantity), buy or empty the cart, open the FFXIPort lists in game and refresh the catalog. The Desk asks first before
anything costs gil. Every click goes through the same checks as the Curio window (busy, cooldown, server confirmation).
Mark items as Favorite in /curio to see them in the Desk. New file: Ashita\addons\curiomerchant\desk.lua.
v0.1.20: a YunaUI style for the Curio window. Open /curio > Customize > STYLE and pick YunaUI (or Classic).
YunaUI draws dark neon panels with cut corners and glowing violet corners, slanted sidebar tabs and a glowing bar under the
header. Your font, sizes and opacity still apply; accent colour and trim are for the Classic style.
Look based on YunaUI by Yunas - https://github.com/YunasXI/yunaui (Curio uses its own drawing code, no YunaUI files).
v0.1.19: the merit camp monsters are named by kind (Locus_Ghost_Crab, Locus_Dire_Bat, ...). Before, every one had
its own name (MeritCamp1, MeritCamp2, ...), so the squad camp menu showed 74 "kinds" and the puller's list grew with
each pick. After the UPGRADE and a world server restart, set the puller's list again (!squad camp want any, then pick
the Locus kinds). The squad menu shows them as "DE Locus ..." (DE = a monster made by a server module).
v0.1.18: Merit camps (sidebar, TOOLS), like CatsEyeXI's merit camps:
 - Retail has "Locus" monsters in Bibiki Bay and King Ranperre's Tomb at level 131-139 (a later expansion, so this
   level-75 server never spawns them). CatsEyeXI brought them down to level 80-83 for merit parties. Here a new server
   module (vc_merit_camps.lua) spawns them at level 80-83 on the retail spots, normal HP for their level, back 60 s
   after they fall. At 75 with Limit Points on they give merit points.
 - 4 camps, 74 monsters: Bibiki Bay - East Peninsula (Locus Ghost Crab, Locus Camelopard), Bibiki Bay - North Shore
   (Locus Bight Rarab, Locus Camelopard, Locus Hypnos Eft), Ranperre's Tomb - Underground (Locus Dire Bat, aggressive),
   Ranperre's Tomb - Spartoi Hall (Locus Spartoi Warrior/Sorcerer, Locus Hati, aggressive).
 - Teleport from the Merit camps page: 1,000 gil, the same rules as the EXP camps. A Camp Moogle marks each arrival
   spot (talk to it: how many monsters are up).
 - No drops of their own (the base monsters they are made from have none). No server data files are changed: the
   installer's ROLLBACK removes the module and the camps.
 - After UPGRADE: restart the world server (the camps start with the zones), then /addon reload curiomerchant.
v0.1.17: two new pages in /curio (sidebar, TOOLS):
 - EXP camps: teleport to 12 EXP camps (Valkurm Dunes 15-26 ... Kuftal Tunnel 77-80) for 1,000 gil. Camps for your
   level are marked green. Two clicks (Teleport, then Confirm). Same rules as FFXIPort: not in combat, not mounted,
   not in an event, instance or battlefield, only with Fast travel on, not for Steel/Silver hardcore characters;
   30 s between teleports; you go alone. The camp spots live in the server module (vc_curio.lua v0.1.10).
 - Travel (FFXIPort): buttons that open FFXIPort's window on Home Points, Survival Guides, Gate Crystals, Runic
   Portals or Favorites (FFXIPort does the teleport, with its own prices).
v0.1.16: Armory-style Curio window (the GearSync+ /gsgear look): Eorzea theme with a gold trim, clear Windows
fonts, a sidebar with every shop category (one click to Leveling Equipment), item tooltips, and a Customize page
(theme, trim, font, size, opacity...; saved in config\addons\curiomerchant\settings.txt). Buying, selling, cart,
buyback, Auto-Restock and the junk list work exactly as before. Have v0.1.12-v0.1.15? Use UPGRADE (below).
v0.1.15: STRONGER Leveling Equipment (see STRONGER GROWTH GEAR) and an UPGRADE button for PCs that have
the previous version.
v0.1.14: works on v0.4.26, and a newer server version no longer blocks it by itself.
v0.1.13: REPAIR button for after a game update (see AFTER A GAME UPDATE).

WHAT YOU GET
- Curio Merchant: /curio opens a shop (buy and sell the Curio Moogle's stock anywhere), with a cart, buyback,
  Auto-Restock and the junk list: Auto-Pass (junk in the treasure pool is passed at once) and Auto-Drop (junk in your
  inventory is dropped down to a "keep" amount). Server module 0.1.9 + Ashita addon 0.1.12.
- Leveling Equipment: 30 Lv1 items for all jobs that grow stronger every 10 levels up to 75 - one weapon of every type
  (hand-to-hand, dagger, sword, great sword, axe, great axe, scythe, polearm, katana, great katana, club, staff, bow,
  crossbow, boomerang), arrows, bolts, grip, shield, tathlum, and head/body/hands/legs/feet (+5% Haste each),
  neck, earring, ring, back, waist. Sold for 1 gil each in /curio -> Buy -> "Leveling Equipment".
  They grow every 5 levels up to Lv.70 (see STRONGER GROWTH GEAR).

NEEDS
- XI: Forever Offline (tested on server v0.4.23, v0.4.25 and v0.4.26). On a newer version SCAN adds a note; it still
  checks the exact files, item slots and database columns it changes and refuses if any of them is different.
- Nothing to install: it runs with the launcher's own built-in Python and database tools.

HOW TO INSTALL
 1. Unzip this folder INSIDE your XI Forever Offline folder (the one with "XI Forever Offline.exe").
 2. Open the launcher, but do NOT press PLAY. Close FFXI and STOP the world server in the launcher.
    (Keep the launcher open: it runs the database.)
 3. Double-click "INSTALL Curio Merchant.bat". A window opens and shows the folder it found
    (if it shows nothing, press Browse... and pick the folder with "XI Forever Offline.exe").
 4. Press SCAN.     It should end with:  SCAN RESULT: READY TO INSTALL. Nothing was changed.
 5. Press INSTALL and type:  INSTALL CURIO
                   It should end with:  INSTALL RESULT: SUCCESS. Backup: ...\backups\curio-complete-v0112\<time>
 6. Press VERIFY.   It should end with:  VERIFY RESULT: INSTALLED AND MATCHING (Curio Merchant Complete).
 7. CLOSE the launcher completely and open it again (it keeps an old copy of a file it loads at PLAY until it
    restarts), then start the world server and press PLAY. In game:  /addon load curiomerchant   then   /curio
    To load it every time, add the line  /addon load curiomerchant  to Ashita\scripts\xiforever.txt.

If Curio Merchant was already installed (any older version), the installer replaces it and keeps a backup;
your saved Curio rules and settings stay.

USING IT
  /curio                 open the shop            /curio junk          open the junk list (Auto-Pass / Auto-Drop)
  /curio pass on|off     /curio drop on|off       /curio junk test on|off (only says what it would do)
  /curio stop            turn all automation off
Dropped items are gone. Rare/Ex and Leveling Equipment items ask before they can be put on the junk list.

HAVE A PREVIOUS VERSION? (any Curio installer v0.1.12 - v0.1.20)
 1. Open the launcher, keep FFXI closed and the world server stopped (don't press PLAY).
 2. Double-click "INSTALL Curio Merchant.bat" and press SCAN. It says:  SCAN RESULT: UPGRADE AVAILABLE ...
 3. Press UPGRADE and type:  UPGRADE CURIO
                   It should end with:  UPGRADE RESULT: SUCCESS ...
 4. Press VERIFY.  It should end with:  VERIFY RESULT: INSTALLED AND MATCHING (Curio Merchant Complete).
 5. CLOSE the launcher completely and open it again, then start the world server and press PLAY.
 6. In game: /addon reload curiomerchant (or /addon load curiomerchant), then /curio.
Items you already have change in place. ROLLBACK right after an UPGRADE puts the previous stats back.

AFTER A GAME UPDATE
A game update rebuilds the server's item database and replaces init.txt and the launcher's files, which removes
3 parts: the 30 items' database rows, their init.txt line and the PLAY hook. Your items in the bag stay.
Before you log in after an update:
 1. Open the launcher, keep FFXI closed and the world server stopped (don't press PLAY).
 2. Double-click "INSTALL Curio Merchant.bat" and press SCAN. It says:  SCAN RESULT: NEEDS REPAIR ...
 3. Press REPAIR and type:  REPAIR CURIO
                   It should end with:  REPAIR RESULT: SUCCESS - everything is back.
 4. Press VERIFY.  It should end with:  VERIFY RESULT: INSTALLED AND MATCHING (Curio Merchant Complete).
 5. CLOSE the launcher completely and open it again, then start the world server and press PLAY.
    (Skip this and the weapons show as ".": the launcher still runs the copy of forever_whistle.py it loaded
    before the repair, without the step that puts the weapons back.)
REPAIR only puts back what is missing and keeps the update's own changes. If SCAN shows a FAIL line after an update,
don't repair: send the REPORT_SCAN.txt so the installer can be updated for it.

STRONGER GROWTH GEAR (v2)
Every 5 levels up to Lv.70, each stat is the 3rd-best value of any item of that slot at that level (all gear in the
server's item tables, job-only, Rare and Ex included; the GM-only Judge's set left out). Weapons: damage per delay is
top 3 of that weapon type. No stat ever goes above the best Lv.71-75 item of its slot, so real Lv.71-75 gear stays at
least as good; Lv.70-75 keep the Lv.70 values. Haste+5% on head, body, hands, legs and feet. Earring: no HP/MP.
Values at Lv.1 / 10 / 20 / 30 / 40 / 50 / 60 / 70:
  Growth Cesti: ACC 3 / 4 / 4 / 4 / 4 / 5 / 6 / 9; DMG 2 / 4 / 6 / 8 / 10 / 14 / 18 / 18
  Growth Dagger: ACC 0 / 1 / 2 / 3 / 4 / 4 / 4 / 4; DMG 4 / 5 / 11 / 14 / 15 / 18 / 22 / 30
  Growth Sword: ACC 2 / 2 / 2 / 3 / 4 / 5 / 6 / 7; DMG 7 / 11 / 17 / 21 / 26 / 32 / 38 / 40
  Growth Greatsword: ACC 0 / 1 / 5 / 5 / 5 / 5 / 6 / 7; DMG 12 / 22 / 35 / 39 / 49 / 57 / 74 / 78
  Growth Axe: ACC 0 / 1 / 2 / 3 / 4 / 5 / 6 / 7; DMG 7 / 12 / 19 / 22 / 31 / 36 / 43 / 45
  Growth Greataxe: ACC 0 / 1 / 5 / 5 / 5 / 5 / 6 / 7; DMG 14 / 23 / 32 / 43 / 55 / 73 / 83 / 89
  Growth Scythe: ACC 0 / 1 / 2 / 3 / 4 / 5 / 6 / 7; DMG 13 / 25 / 37 / 40 / 60 / 67 / 77 / 89
  Growth Lance: ACC 0 / 1 / 2 / 3 / 4 / 5 / 6 / 7; DMG 10 / 16 / 30 / 36 / 46 / 56 / 65 / 72
  Growth Katana: ACC 0 / 1 / 2 / 3 / 4 / 5 / 5 / 5; DMG 4 / 6 / 11 / 15 / 19 / 24 / 25 / 31
  Growth Great Katana: ACC 0 / 1 / 2 / 3 / 4 / 5 / 6 / 7; DMG 11 / 20 / 28 / 36 / 51 / 57 / 68 / 75
  Growth Club: ACC 0 / 1 / 2 / 3 / 4 / 5 / 6 / 7; DMG 6 / 8 / 14 / 16 / 22 / 23 / 27 / 32
  Growth Staff: MACC 0 / 1 / 2 / 3 / 4 / 5 / 6 / 7; MATT 0 / 1 / 2 / 3 / 4 / 5 / 6 / 7; DMG 6 / 12 / 19 / 26 / 29 / 37 / 47 / 55
  Growth Bow: RACC 3 / 3 / 3 / 3 / 4 / 5 / 8 / 10; DMG 5 / 13 / 20 / 29 / 36 / 38 / 48 / 50
  Growth Crossbow: RACC 0 / 1 / 2 / 3 / 5 / 6 / 10 / 10; DMG 6 / 9 / 13 / 17 / 24 / 28 / 34 / 38
  Growth Boomerang: RACC 0 / 1 / 2 / 3 / 5 / 5 / 6 / 8; DMG 6 / 9 / 18 / 24 / 29 / 47 / 47 / 47
  Growth Grip: HP 5 / 10 / 15 / 20 / 25 / 30 / 35 / 38; MP 10 / 10 / 15 / 20 / 25 / 30 / 30 / 30
  Growth Tathlum: ACC 1 / 2 / 3 / 4 / 5 / 6 / 7 / 8; ATT 1 / 2 / 3 / 4 / 5 / 6 / 7 / 8
  Growth Shield: DEF 3 / 5 / 7 / 9 / 11 / 14 / 16 / 20; HP 2 / 5 / 10 / 15 / 20 / 25 / 30 / 35
  Growth Cap: DEF 2 / 5 / 8 / 12 / 16 / 19 / 24 / 28; HP 3 / 5 / 10 / 15 / 20 / 25 / 30 / 35; MP 5 / 6 / 11 / 15 / 20 / 25 / 30 / 38
  Growth Harness: AGI 0 / 1 / 1 / 1 / 2 / 2 / 5 / 6; CHR 0 / 0 / 1 / 1 / 2 / 2 / 3 / 4; DEF 4 / 11 / 16 / 23 / 33 / 40 / 47 / 60; DEX 0 / 1 / 1 / 1 / 2 / 3 / 3 / 5; HP 8 / 10 / 20 / 30 / 40 / 50 / 60 / 62; INT 0 / 1 / 1 / 1 / 2 / 2 / 3 / 4; MND 0 / 0 / 1 / 1 / 2 / 2 / 3 / 3; MP 4 / 10 / 20 / 30 / 40 / 45 / 45 / 45; STR 0 / 0 / 1 / 1 / 2 / 2 / 5 / 8; VIT 0 / 0 / 1 / 1 / 2 / 3 / 5 / 6
  Growth Mittens: ACC 0 / 2 / 4 / 6 / 8 / 10 / 10 / 10; DEF 2 / 3 / 6 / 9 / 11 / 14 / 17 / 24; DEX 0 / 0 / 1 / 2 / 2 / 2 / 4 / 4; STR 0 / 0 / 1 / 3 / 3 / 3 / 5 / 7
  Growth Subligar: DEF 3 / 6 / 11 / 17 / 22 / 28 / 34 / 38; HP 0 / 5 / 10 / 15 / 20 / 25 / 30 / 35; INT 0 / 0 / 1 / 1 / 2 / 2 / 3 / 3; MP 9 / 9 / 10 / 15 / 32 / 32 / 32 / 35; VIT 0 / 0 / 1 / 1 / 2 / 2 / 3 / 3
  Growth Leggings: AGI 0 / 3 / 3 / 3 / 3 / 3 / 4 / 5; DEF 2 / 3 / 5 / 8 / 9 / 12 / 14 / 19; EVA 1 / 2 / 4 / 6 / 8 / 10 / 10 / 10; MND 0 / 0 / 1 / 1 / 2 / 2 / 3 / 4
  Growth Necklace: ACC 1 / 2 / 3 / 4 / 5 / 6 / 7 / 8; MACC 1 / 2 / 3 / 3 / 3 / 3 / 3 / 3
  Growth Earring: STR 1 / 1 / 1 / 1 / 1 / 1 / 1 / 2; DEX 0 / 1 / 1 / 1 / 1 / 1 / 1 / 2; INT 0 / 1 / 1 / 1 / 1 / 1 / 2 / 2; MND 0 / 1 / 1 / 1 / 1 / 1 / 1 / 2; ACC 0 / 1 / 1 / 1 / 1 / 1 / 1 / 2; MACC 0 / 1 / 1 / 1 / 1 / 1 / 1 / 1; ATT 0 / 1 / 1 / 2 / 2 / 3 / 5 / 5; MATT 0 / 1 / 1 / 1 / 1 / 5 / 5 / 5
  Growth Ring: ATT 2 / 4 / 6 / 8 / 8 / 8 / 8 / 8; MATT 1 / 1 / 1 / 1 / 1 / 1 / 1 / 1; RATT 2 / 4 / 6 / 8 / 8 / 8 / 8 / 8
  Growth Mantle: DEF 1 / 2 / 3 / 4 / 8 / 8 / 12 / 12; EVA 1 / 2 / 3 / 4 / 5 / 6 / 7 / 8
  Growth Belt: ACC 1 / 2 / 3 / 4 / 5 / 6 / 8 / 8; HP 5 / 10 / 15 / 20 / 24 / 24 / 24 / 24

GOOD TO KNOW
- The launcher puts its own item files back at every PLAY. The installer adds a small step to the launcher's
  forever_whistle.py that puts the Leveling Equipment back right after that.
- If you dual-wield two growth weapons, both damage bonuses go to the main hand.

TO REMOVE EVERYTHING (new in v0.1.24: REMOVE)
Drop or sell every Leveling Equipment item on every character first. Stop the world server, open the installer window,
press REMOVE and type REMOVE CURIO (Battle Pilot Desk can do it for you). Everything Curio Merchant added goes, however
many versions were installed: the addon folder, the server modules, its init.txt lines and SQL files, its database rows,
the PLAY hook and the 30 item records (put back empty). A backup is made first; your Curio settings in
Ashita\config\addons\curiomerchant are kept for a later reinstall.
ROLLBACK is different: it undoes only the last INSTALL, UPGRADE or REPAIR (after an UPGRADE: the previous version).

The window saves a report of each step next to it (REPORT_SCAN.txt and so on); send those if something goes wrong.
Tested offline (tests\test_friend.py, 115/115 installer checks incl. REMOVE, 62/62 window checks, 16/16 Desk link checks, 51/51 camp teleport checks, 35/35 merit camp checks, 48/48 merit zone checks (incl. 14 pulling) and 33/33 junk-list checks - TEST_RESULTS_FRIEND.txt): upgrade over Curio 0.1.9, fresh install,
a failure in the middle undone, a game without era files, PLAY putting the items back, server v0.4.26, a newer version, UPGRADE from the previous version (and a
failed UPGRADE undone, ROLLBACK back to the previous stats), a game update followed by REPAIR (and a failed REPAIR undone), refusals, and rollback returning every file byte for byte.
