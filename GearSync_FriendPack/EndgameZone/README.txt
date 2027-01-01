Endgame Zone v0.22.2 - XI Forever Offline
==========================================

A level 91 hunting ground on Reisenjima (a big open endgame island) with three camps of 12 monsters and three
currencies, the six Omen bosses (level 89, one teleport each), and a shop with a section per endgame content
(Odyssey gear, backs and same-era accessories; Omen gear). Original code for this server.

IN GAME
-------
* Endgame Warden: Lower Jeuno, beside Home Point #1. Talk to it: the Endgame Zone window opens.
  Talk to it twice within 10 seconds to go in (Fangwood Ridge). The party leader takes every party member
  within 20 yalms; a member who was not along joins the party there the same way.
* /egz opens the window: your Ember Shards, Aegis Plates and Lustre Beads, the camps (the leader picks one
  and the party goes), and the shop. Settings: theme Painted gold (default), YunaUI or Classic,
  window opacity. Painted gold: colours from your job's painting; the painting and the gold letters can each be switched off.
  B on the controller closes the window: a question first, then the cart, then the window. /egz pad turns that off.
  /egz speed measures how long each page takes to draw (config\addons\endgamezone\speed.txt).
  Letters: Cinzel, SIL Open Font License (fonts\OFL.txt). Paintings: unofficial fan art, not by Square Enix (posters\NOTE.txt).
  /egz status, /egz go 1|2|3, /egz omen 1-6, /egz sortie 1-9, /egz dynamis 1-8, /egz abyssea 1-26,
  /egz reforge 1-9, /egz ambuscade 1-6, /egz escha 1-8, /egz battle 1-5,
  /egz skirmish 1-4, /egz limbus 1-5, /egz trials 1-5, /egz geas 1-8, /egz delve 1-6, /egz hard 1-6, /egz reive 1-4,
  /egz unity 1-7, /egz gaol 1-8, /egz domain 1-4, /egz vagary 1-5, /egz reisen 1-10, /egz salvage 1-4, /egz leave also work as typed commands.
* The Road to Sortie: the activities get harder in nine steps. Nothing is locked; the gear of one step suits the next.
    1 Reives 79 (the Adoulin starter sets), 2 Ambuscade 80, 3 Skirmish 82, Unity 83, Reforge 84 and Salvage 85, 4 Escha, Domain Invasion and hard Ambuscade 86, 5 Dynamis, Trials, Abyssea, Geas Fete, Delve and Vagary 88,
    6 Omen, Battlefields and Reisenjima 89, 7 Limbus 90, 8 Odyssey camps and Gaol 91, 9 Sortie 92 (the numbers are the monsters' levels)
   The Road tab (first tab of /egz, first list on the Desk) shows the steps, what each gives, and what to farm next.
   A step gets a check mark once you own its key pieces for your job, worn or in any bag, or better ones from a later step. An open
   step says what is missing. Checks are kept in config/addons/endgamezone/road.txt.
* Camps (monsters level 91 with +150% HP and +15% attack, back 90 seconds after they fall; the zone sends them to the party one at a time
  when everyone is ready - char var [EGZ]nopull = 1 turns that off):
    1 Fangwood Ridge    tigers    west, by the entrance  Ember Shards  (weapons)
    2 Carapace Hollow   beetles   north                  Aegis Plates  (armour and backs)
    3 Scythegrass Lea   mantises  north-west             Lustre Beads  (rings, earrings, necks, belts)
  12 monsters in each camp, three to a spot. You land 25-31 yalms from them; nothing links, and the zone
  waits 20 seconds after you arrive before it sends the first one. A monster gives 1-3 of its camp's currency to everyone in Reisenjima; each camp's notorious monster (every 18-22
  minutes, level 91, 18 times the HP, +30% attack) gives 15-25. At most 99,999 of each currency.
* Squad pulls (v0.20.0): a switch on the Fight page of /egz and on the Desk. On: about 20 seconds after you land at a boss or a camp, the
  squad's camp is set there and a squad mate fetches the boss (or the next monster) whenever everyone is ready, again each time it
  comes back. The mate who pulled last does it; the first time a tank. !squad pull <slot> names another one. Off: as before.
  Without the switch, !squad camp, !squad pull <slot> and !squad camp start work too, and no kind has to be picked any more.
* Time Mage sets (v0.21.0): with the Time Mage job kit on this server, a Time Mage finds a set and a staff under "Time Mage" in the shops of
  Ambuscade, Skirmish, Escha, Dynamis, Omen, Odyssey and Sortie. Nobody else sees them.
* Machinist sets (v0.22.1): with the Machinist job kit, a Machinist finds under "Machinist" Foundry (Ambuscade, with neck, belt and back),
  Siege (Skirmish) and Storm Coil (Escha), and from Machinist 0.0.37 on Fathom (Dynamis), Aeronaut (Omen), Reactor (Odyssey) and
  Firebird (Sortie), each with its gun. When a job kit changes its gear, SCAN says so and INSTALL refreshes the preview.
* A Camp Moogle stands at each camp: talk = how the camps stand (and the window); talk again within 10 seconds
  = back to where you came from (the leader takes the party in the zone along).
* Omen (Fight tab, Omen, or /egz omen 1-6): the six floor-5 bosses of Reisenjima Henge, level 89, each in its
  own arena - 1 Fu, 2 Kyou, 3 Kei, 4 Gin, 5 Kin, 6 Ou. The leader takes the party; you land 20-25 yalms from the boss.
  A boss gives 40-60 Omen Marks to everyone in the zone (Ou 80-120 and one Ou's Crown) and returns 2 minutes after it
  falls. No one-shot moves (no Ebullient Nullification, Unfaltering Bravado, Dancing Fullers, Death Sentence or
  Prophylaxis); Terror lasts seconds. Leave with the window (Leave Omen) or /egz leave.
* Sortie (Fight tab, Sortie, or /egz sortie 1-9): Sortie's eight sector bosses and Aminon, level 92, each alone in
  its own area of Outer Ra'Kaznar - 1 Ghatjot, 2 Leshonn, 3 Skomora, 4 Degei, 5 Dhartok, 6 Gartell, 7 Triboulex, 8 Aita,
  9 Aminon. A boss gives 40-60 Gallimaufry to everyone in the zone (Aminon 100-150) and returns 2 minutes after it falls.
  They wear stand-in looks (this server has no Sortie models) and nothing kills outright.
* Sortie shop (Shop tab, Sortie): the 16 Prime weapons, 1,200 Gallimaufry each.
* Dynamis (Fight tab, Dynamis, or /egz dynamis 1-8): eight Dynamis bosses, level 88, each in its own Dynamis zone;
  8 is Dynamis Lord. 40-60 Dynamis Bills a boss (Dynamis Lord 100-150). You are not sent out for having no Dynamis time.
  The Dynamis zones' own monsters are kept off while Endgame Zone is installed.
* Dynamis shop (Shop tab, Dynamis): the 16 Relic weapons, 1,200 Dynamis Bills each.
* Abyssea (Fight tab, Abyssea, or /egz abyssea 1-26), level 88, two buttons on the page switch the list:
  Abyssea: 1 Briareus, 2 Carabosse, 3 Glavoid, 4 Chloris, 5 Kukulkan, 6 Fistule, 7 Itzpapalotl, 8 Ulhuadshi,
  9 Cirein-croin, 10 Sobek, 11 Bukhis, 12 Sedna, 13 Orthrus, 14 Dragua, 15 Apademak, 16 Isgebind, 17 Alfard,
  18 Azdaja, 26 Shinryu. Voidwatch (all in Provenance): 19 Kaggen, 20 Akvan, 21 Pil, 22 Bismarck, 23 Botulus Rex,
  24 Ig-Alima, 25 Morta. 40-60 Heavy Metal Plates a boss (Shinryu 100-150). No visitor timer for you there; the zones'
  own monsters stay, except within 60 yalms of a boss.
* Abyssea shop (Shop tab, Abyssea): the 16 Empyrean weapons, 1,200 Heavy Metal Plates each.
* Reforge (Fight tab, Reforge, or /egz reforge 1-9): nine bosses in Apollyon, level 84,
  no specials. 40-60 a kill to everyone there, back in 2 minutes.
    Artifact Cards: 1 Proto-Omega, 2 Proto-Ultima, 3 Apollyon Adamantoise
    Relic Shards:   4 Elvaanlopper Grokdok, 5 Ko'Dho Cannonball, 6 Foo Peku the Bloodcloak
    Empyrean Seals: 7 Adamastor, 8 La Theine Liege, 9 Tefenet
* Reforge shop (Shop tab, Reforge): Artifact +1, Relic +1 and Empyrean +1 armor for 22 jobs, level 75.
  The final sets are sold at the same prices elsewhere: Artifact +4 and Relic +4 in Limbus, Empyrean +3 in Sortie. Hands or feet 100, head
  or legs 150, body 200 of the set's currency: about 14 kills for one job's set. The shop shows your current job's pieces;
  "Job armor for" picks another job or all. The Desk shows your current job's. Dancer's Artifact armor has a male and a female
  version: buy the one for your character.
* Ambuscade (Fight tab, Ambuscade, or /egz ambuscade 1-6): six bosses on Abdhaljs Isle-Purgonorgo, level 80,
  still doable in 75-era gear. 40-60 Hallmarks a kill to everyone there, back in 2 minutes.
    1 Rambukk, 2 Audumbla, 3 Vulpangue, 4 Hedjedjet, 5 Erawan, 6 Bune
* Ambuscade shop (Shop tab, Ambuscade): 14 weapons at 300 Hallmarks (about 6 kills), ten rings at 75, and the capes.
* Hard Ambuscade (Fight tab, Hard Ambuscade, or /egz hard 1-6): the same six bosses "the Fierce", level 86, one special each,
  elsewhere on the same island. 40-60 Badges of Gallantry a kill to everyone there, back in 2 minutes.
  Shop: the ten Ambuscade armor sets (+2), hands or feet 50, head or legs 75, body 100 (a set is about 7 kills); Cath Palug Ring
  and Earring 150.
* Currency tracker (v0.8.2): a small box shows itself while you are in an activity or at a camp and hides when you leave: only
  the currency your boss or camp pays, with your total, what this visit brought, the last gain, per hour, and how many more kills to the next piece. Drag it where you
  like. Pick the piece with "Save for it" on an item of the shop; without one it is the cheapest your job can wear and you cannot
  afford yet. Settings tab: on/off, lock, size, opacity, start the count again. /egz track turns it on or off, /egz track reset
  counts from zero. The Desk's Endgame tab has the same numbers and buttons.
* Daily bounties (v0.10.0; on the Road tab of /egz, or /egz bounty): three bosses a day, one from the Road's steps 1-3, one
  from 4-6, one from 7-9. The first win over each that day pays its currency three times. New ones come at midnight (the PC's clock);
  every boss of a third has its turn before one comes back. Be within 60 yalms. The Desk has them too.
* Boss Log (v0.9.0; the Boss log tab of /egz, or /egz log): your wins over every boss of the activities and your best time. The first
  win over a boss pays its currency twice, and the win that completes an activity's list pays 100 more. Be within 60 yalms of the boss
  to get the win. Wins count from v0.9.0 on. The camps' three
  notorious monsters are in it since v0.10.0. The Desk has the same list, and the
  currency tracker shows your last fight. The map server log gets one line per fight (seconds, party size, job, gear ids).
* Reives (Fight tab, Reives, or /egz reive 1-4): four spots in Ceizak Battlegrounds, level 79, the first step. Five of the
  same enemy stand at each, spread out; each returns 150 seconds after it fell, so you can stay and farm. 40-60 Imprimaturs a kill.
    1 Ceizak Lapinion, 2 Ceizak Sheep, 3 Ceizak Raptor, 4 Ceizak Uragnite
  Shop: the Adoulin starter sets Karieyh, Gorney (heavy), Thurandaut, Shneddick (light), Orvail, Weatherspoon (mage): 20 / 30 / 40
  (about 3 kills a set), +1 30 / 50 / 65 (about 5). Homestead weapons and shield 25: plain fillers.
  Wake-up gear (Accessories, 50 each): Frenzy Sallet and Berserker's Torque drain your HP while your weapon is drawn, 100 and 50
  every 3 seconds, so put on while asleep they wake you. Take them off again.
* Accessories (v0.7.0): job necks +1 300 and +2 600 Dynamis Bills; more rings, earrings, necks and belts in the Escha, Abyssea,
  Geas Fete, Battlefields, Limbus, Odyssey and Sortie shops.
* Escha (Fight tab, Escha, or /egz escha 1-8): eight bosses in Escha - Ru'Aun, level 86.
  40-60 Escha Silt a kill to everyone there (Kirin 100-150), back in 2 minutes.
    1 Genbu, 2 Seiryu, 3 Byakko, 4 Suzaku, 5 Wepwawet, 6 Urmahlullu, 7 Amymone, 8 Kirin
* Ambuscade capes (Ambuscade shop, Capes): one for each job, 100 Hallmarks. Ambuscade augment beside it puts up to five
  augments on a cape, one of each kind: Thread 60, Dust 60, Sap 100, Dye 40, Resin 60 Hallmarks. The cape must be in the main
  inventory and not worn.
* Escha shop (Shop tab, Escha), level 75: eleven abjuration sets (+1), hands or feet 150, head or legs 200, body 300 Escha Silt
  (a set is about 20 kills, 8 of Kirin); five Reisenjima sets at half that, sold without retail's random augments.
* More armor in the Escha, Dynamis and Omen shops: Zi'Tah sets (Eschite, Despair, Naga, Rawhide, Pursuer's, Psycloth, Vanya) at the
  Reisenjima prices; Volte for Dynamis Bills and ten crafted sets (+1) for Omen Marks at 150 / 200 / 300.
* Battlefields (Fight tab, Battlefields, or /egz battle 1-5): five bosses in Ra'Kaznar Inner Court, level 89. 40-60 Battle
  Medals a kill to everyone there (Lilith Ascendant 100-150), back in 2 minutes.
    1 Lady Lilith, 2 Darrcuiln, 3 Morimar, 4 August, 5 Lilith Ascendant
  Shop: Malignance (hands or feet 200, head or legs 250, body 350) and Founder's (75 / 100 / 150).
* Skirmish (Fight tab, Skirmish, or /egz skirmish 1-4): four bosses in Yorcia Weald, level 82, 40-60 Skirmish Stones a
  kill. Shop: ten sets, hands or feet 40, head or legs 60, body 80 (a set is about 6 kills).
* Salvage (Fight tab, Salvage, or /egz salvage 1-4; v0.16.0): the four chariots of the Remnants, level 85, each in an outer hall of the
  Alzadaal Undersea Ruins. 40-60 Salvage Cells a kill. Shop: two level 75 sets for every job (Ares, Skadi, Usukane, Marduk, Morrigan +1;
  Ker, Sigyn, Omodaka, Nabu, Fea): hands or feet 100, head or legs 125, body 150, a set in about 12 wins.
* Limbus (Fight tab, Limbus, or /egz limbus 1-5): five bosses in Apollyon, level 90. 40-60 Limbus Units a kill to everyone
  there (Omega Forerunner 100-150), back in 2 minutes.
    1 Luminian Yovra, 2 Luminian Euvhi, 3 Luminian Hpemde, 4 Luminian Aern, 5 Omega Forerunner
  Shop: the new Limbus sets, one for each job in three tiers. Tier 1 75 / 100 / 150, Tier 2 150 / 200 / 300, Tier 3 200 / 250 / 350
  (hands or feet / head or legs / body).
* Isle of Trials (Fight tab, Trials, or /egz trials 1-5): five bosses, level 88, each in its own zone. 40-60 Alexandrite a
  kill to everyone there (Alexander and Odin 100-150), back in 2 minutes.
    1 Cerberus, 2 Hydra, 3 Khimaira, 4 Alexander, 5 Odin
  Shop: the 20 Mythic weapons, 1,200 Alexandrite each.
* Geas Fete (Fight tab, Geas Fete, or /egz geas 1-8): eight bosses in Escha - Zi'Tah, level 88. 40-60 Escha Beads a kill to
  everyone there (Animated Claymore 100-150), back in 2 minutes.
    1 Vyala, 2 Gulltop, 3 Cunnast, 4 Ferrodon, 5 Aglaophotis, 6 Angrboda, 7 Alpluachra, 8 Animated Claymore
  Shop: the 16 Aeonic weapons, 1,200 Escha Beads each.
* Delve (Fight tab, Delve, or /egz delve 1-6): the six great beasts of Adoulin, level 88, each in its own zone. 40-60 Bayld a
  kill to everyone there (Kumhau 100-150), back in 2 minutes.
    1 Colkhab, 2 Tchakka, 3 Achuka, 4 Yumcax, 5 Hurkan, 6 Kumhau
  Shop: the Ergon weapons Idris and Epeolatry, 1,200 Bayld each. Epeolatry is a Rune Fencer weapon: useful once that job is on this server.
  In Trials, Geas Fete and Delve the zones' own monsters stay, except within 60 yalms of a boss.
* Crepuscular helm (250), mail and cloak (350) in the Abyssea shop, for Heavy Metal Plates.
* Omen shop (Shop tab, Omen): Omen bodies 300 Omen Marks; Omen rings, earrings, necks, shields, grips and ammo 150;
  Ou's Regal gear 8 Ou's Crowns.
* Odyssey shop (Shop tab, Odyssey) prices: weapon 500 Ember Shards; armour piece 150 Aegis Plates; back 200 Aegis Plates;
  ring or earring 120 Lustre Beads; neck or belt 180 Lustre Beads.
  71 items: Sakpata's Fists, Gleti's Knife, Sakpata's Sword, Agwu's Scythe, Agwu's Claymore, Ikenga's Axe, Agwu's Axe,
  Bunzi's Chopper, Ikenga's Lance, Bunzi's Rod, Mpaca's Staff, Gleti's Crossbow, Mpaca's Bow; the Nyame, Sakpata, Bunzi, Agwu,
  Mpaca, Ikenga and Gleti armour (35 pieces); Moonlight Cape, Repulse Mantle; 21 rings, earrings, necks, belts.
* Level 75: these items need level 99 on a plain server. GearSync+ already makes all 71 of them level 75 with
  stats scaled down by its rules; this project never changes item data. VERIFY shows how many are at 75.
* Battle Pilot Desk: an "Endgame" tab with the three totals, where you are, the camps, Leave and the whole shop.
  Every click goes through the addon and is checked again by the server.
  Reisenjima's own monsters (level 121-126) are kept off while Endgame Zone runs the zone; ROLLBACK gives them back.

KIT
---
  SCAN.bat      read-only. Last line: SCAN RESULT: <READY TO INSTALL | ALREADY INSTALLED | UPGRADE AVAILABLE |
                REPAIR NEEDED | NOT READY> - ... Nothing was changed.
                (looks at the database only when it is already running)
  INSTALL.bat   game, launcher and server closed. Phrase: INSTALL ENDGAME ZONE (put on the clipboard).
                Also the REPAIR after a launcher update (puts back whatever is missing).
  VERIFY.bat    read-only; starts the launcher's portable database for its SELECTs when it is off, then stops it.
                Last line: VERIFY RESULT: PASS|FAIL - ...
  ROLLBACK.bat  takes it all out again. Phrase: REMOVE ENDGAME ZONE. Currencies stay on the characters
                (char vars [EGZ]*) and bought gear stays.
  REPORT.bat    lists the camps and the shop.
  TESTS.bat     the kit's tests (installer on a fake game folder, Lua with the server's own LuaJIT).
  All run with the launcher's own Python:  "XI Forever Offline.exe" --run tool\egz_setup.py scan --root "F:\FFXI OFFLINE"

WHAT IT WRITES (backups in this kit's backups folder)
  server\modules\custom\late\egz_endgame.lua
  Ashita\addons\endgamezone\ (endgamezone.lua, egzcore.lua, catalog.lua, egzpic.lua) + "/addon load endgamezone" in
  Ashita\scripts\xiforever.txt
  Ashita\addons\endgamezone\stats.lua: the shop items' stats for the item details, from this server's database
  (read-only); INSTALL writes it again when GearSync+ changes them (SCAN shows REPAIR NEEDED).
  Ashita\addons\mobdb\data\291.lua: the camp monsters' levels (91) by name, and mobdb's retail Reisenjima
  index list turned off (it showed retail levels 121-126 for the camp monsters). ROLLBACK puts it back exactly.
  No database rows and no init.txt line. server\settings is never opened.
  Upgrading from v0.1.0 takes out what v0.1.0 added for Ilrusi Atoll: its SQL file, its instance script, its
  init.txt line and the database row instance_list 5550 (only v0.1.0's own; all backed up first).
Works on its own: no other project is needed (GearSync+ for the level 75 and Battle Pilot for the Desk tab
are used when present).

Why Reisenjima: it is big and open, this server hosts it but leaves it empty (no monsters or NPCs of its own in the
database), so the three camps have room for 12 monsters each. The monsters are built the same way as the Curio
Merchant merit camps: monster groups this database has (tigers, beetles, mantises) in Reisenjima's own looks and
skills, put in when the zone starts. Escha Zi'Tah would be the fallback if Reisenjima ever got monsters of its own
(TESTS.bat checks that).

YunaUI look based on YunaUI by Yunas - https://github.com/YunasXI/yunaui (own drawing code, no YunaUI files).

The /egz window (v0.15.0): Road (what to do next, bounties, the nine steps), Fight (pick a step, then an activity), Shop (search every
shop, filters, details beside the list compared with what you wear; a cart to buy several items at once, also /egz cart), Boss log, Settings (text size, theme, currency tracker).
