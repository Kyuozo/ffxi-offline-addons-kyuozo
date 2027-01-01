# Endgame Zone

## v0.22.2 (2027-01-01, own change)

- Works with game version v0.5.9 and newer: the camp monsters and all bosses come up again. The server now picks base monsters by name
  (`template`, `templateZone`) instead of by group number; the same monsters are used as before.
- INSTALL, VERIFY and ROLLBACK no longer stop on the database table `instance_list`, which the game update removed.
- Needs server v0.5.9 or newer. The window (addon) is unchanged and still says v0.22.1.

## v0.22.1 (2026-12-27)

- No more hitch while you play: the list for Battle Pilot Desk and the look through your bags are now done in small parts, a little each
  frame, instead of all in one.
- Fewer file reads: Desk clicks are looked for every 2 seconds with the Desk open (every half second after a click), every 10 with it closed.
- The shop says what to know about ammo that comes one at a time: Hauksbok Bullet is for magic damage only and cannot be shot; of Hauksbok
  Arrow and Hauksbok Bolt you can hold only one, and a shot may use it up.

## v0.22.0 (2026-12-27)

- Machinist sets in the shop, one set and its gun a section: Foundry (Ambuscade, with Master Gauge, Revolver Belt and Fanwheel Mantle),
  Siege (Skirmish), Storm Coil (Escha), Fathom (Dynamis), Aeronaut (Omen), Reactor (Odyssey), Firebird (Sortie). The last four come with
  Machinist 0.0.37; what that kit does not bring yet is not shown and not sold. Only a Machinist sees and buys them; the preview says what each piece does for the job.
- The Road's checks know these pieces, and a Machinist has checks of their own, apart from the Corsair's.
- SCAN and INSTALL notice when the Time Mage or Machinist gear got new stats and bring them to the shop preview.

## v0.21.0 (2026-12-26)

- The squad's puller hits wide monsters. It stops a little over 3 yalms from one like the Lapinion, and its swing waited for 3 yalms, so
  it stood there until it gave up. It now swings as soon as its reach allows. This helps in every camp, not only the endgame zones.
- Time Mage sets in the shop, one set and its staff a section: Living Clock (Ambuscade, with neck, belt and back), Night Watch (Skirmish),
  Astral (Escha), Dusk (Dynamis), Moonlit (Omen), Stargazer (Odyssey), Eclipse (Sortie). Only a Time Mage sees and buys them.
  The preview also says what each piece does for the job.
- The "Squad pulls" tooltip no longer asks to turn off Battle Pilot's Camp pulling; Battle Pilot 0.30.0 and later waits by itself.

## v0.20.0 (2026-12-26)

- The squad pulls in every endgame zone. Its puller only took monsters up to 2 levels over the lowest in the party, and every boss here
  is higher; now it goes for the boss you travelled to, or the camp's monsters, without picking the kind by hand.
- "Squad pulls" on the Fight page and the Desk: on, the squad's camp is set where you land and the pulling starts by itself, about
  20 seconds after you arrive and when everyone is ready. It is off until you turn it on.
- In the three camps the zone no longer sends monsters while the squad's puller is at work, so two do not come at once.

## v0.19.0 (2026-12-25)

- B on the controller closes the /egz window, as in the game's own menus: an open question first (B never buys), then the cart, then
  the window. With L2 or R2 held, in a cutscene, or with a game menu opened after it, B stays with the game and the crossbar.
- A switch in Settings, or /egz pad, turns it off.

## v0.18.0 (2026-12-25)

- A cart in the shop: "Add to cart" on every item, and "Cart (3)" beside the filters opens it. It shows each item, the total of every
  currency, what you would have left and the bag room, and buys everything with Purchase all (it asks once). Kept per character.
- The server checks the whole cart first (currency, bag room, Rare pieces you own, prices) and names what is in the way. Each piece is
  paid only when it is in your bag, so nothing is lost if one cannot be given; the rest stays in the cart. Up to 40 different items.
- /egz cart opens it. The Desk's Endgame tab has a Cart section: add, take out, purchase all.
- Fixed: Regal Ring, Regal Earring, Niqmaddu Ring and Sherida Earring are sold in two shops, but only one of the two prices was accepted.
- Buying a single item, bosses, prices and pay are as before.

## v0.17.0 (2026-12-25)

- New look, "Painted gold": the window takes its colours from your job's painting, with the painting behind it, gold letters for headings
  and tabs, and metal edges. It is on once after this update; YunaUI and Classic are still in Settings, and your choice stays.
- Settings: the painting and the gold letters can each be switched off. Numbers and sentences keep your own font.
- In this look the window has its own top line with Close instead of a title bar; drag it by any empty place.
- The currency tracker follows the look.
- Item pictures lose the grey frame the game paints around most +1 pieces (every theme).
- /egz speed measures how long each page takes to draw (config\addons\endgamezone\speed.txt).
- No boss, price, pay or command has changed.

## v0.16.0 (2026-12-25)

- Salvage, on step 3 of the Road (level 85): the four chariots of the Remnants, each in an outer hall of the Alzadaal Undersea Ruins,
  pay Salvage Cells for the Salvage armor: Ares, Skadi, Usukane, Marduk and Morrigan +1, and Ker, Sigyn, Omodaka, Nabu and Fea.
  Two sets for every job; a full set is about 12 wins. Homing Missile (nine tenths of your HP) and Discoid are not used.
- Installing right after a server update no longer puts level 99 stats in the shop window: the level 75 ones are kept, or taken from
  the kit on a first install.
- No older boss, price or pay has changed.

## v0.15.0 (2026-12-25)

- A new layout for the /egz window: five tabs (Road, Fight, Shop, Boss log, Settings) instead of 24.
- Road opens with what to do next, the pieces you have and miss, and one button to get there; then today's bounties and the nine steps.
- Fight: pick a step, then an activity; its bosses are in a table with your wins and best times. The camps are here too.
- Shop: search across every shop, "I can afford", "Hide owned" and only gear your job can wear. Each piece says Owned, Ready or how many wins
  it takes. Its details open beside the list and show the difference from what you wear (the augments
  on your worn piece are not counted).
- The top of the window shows where you are (with Leave) and the piece you are saving for.
- Settings has a text size.
- Faster: lists are built only when something changes, and the Desk's file is no longer rebuilt every two seconds.

## v0.14.1 (2026-12-25)

- A comment in the code uses a made-up character name. Nothing else has changed.

## v0.14.0 (2026-12-25)

- The Road to Sortie checks off its steps: each has a short list of key pieces for your job, and gets a green check once you own them all,
  worn or in any of your bags. A step still open says what is missing. A check stays, even if you sell the gear later.
- "Farm next" is now the first step without a check.
- The names on the left no longer run past their buttons.

## v0.13.0 (2026-12-24)

- Reisenjima, on step 6 of the Road (level 89): ten Geas Fete monsters in Reisenjima, away from the Odyssey camps, Schah the hardest,
  pay Tribulens for the Reisenjima weapons, armor and accessories.
- The camps and these bosses share a zone: the window and the way home know which of the two you came for.
- Nothing in the new shop is sold at another step. No older boss, price or pay has changed.

## v0.12.0 (2026-12-24)

- Domain Invasion, on step 4 of the Road (level 86): four dragons over Escha - Ru'Aun, Mireu the hardest, pay Domain Points for the
  Hervor, Heidrek and Angantyr sets, ammo and accessories.
- Vagary, on step 5 (level 88): five lords of the dead in Outer Ra'Kaznar, Plouton the hardest, pay Tartarian Souls for the Vagary
  weapons, armor and accessories.
- The stat lists name the percent bonuses properly (HP, Attack and Ranged Attack percent).
- Nothing in the two new shops is sold at another step. No older boss, price or pay has changed.

## v0.11.0 (2026-12-24)

- Unity, on step 3 of the Road (level 83): seven notorious monsters of the old lands, each in its own zone, pay Unity Accolades for
  the Unity gear (+1).
- Odyssey Gaol, on step 8 (level 91): eight prisoners in Cirdas Caverns, Gogmagog the hardest, pay Mog Segments for the Gaol weapons
  and late ammo, rings, belts and earrings.
- Nothing in the two new shops is sold at another step. No older boss, price or pay has changed.

## v0.10.0 (2026-12-24)

- Daily bounties: three bosses a day (one each from the Road's steps 1-3, 4-6 and 7-9); the first win over each that day pays triple.
  A page in /egz, /egz bounty, a mark on the boss's own page, and the Desk.
- The camps' three notorious monsters are in the Boss Log: wins, best time, a second pay for the first win, 100 more for all three.
- Reives shop: Frenzy Sallet and Berserker's Torque, 50 Imprimaturs each. Their HP drain ends sleep.
- No boss, price or other pay has changed.

## v0.9.0 (2026-12-24)

- Boss Log: wins and best time for every boss, per character: a page in /egz, on each activity's page, on the Desk, /egz log, and the
  last fight in the currency tracker. The chat line of a kill also tells the win and the time.
- The first win over a boss pays double; beating every boss of an activity pays 100 more, once. Nothing else pays differently, and no
  boss has changed.
- The map server log gets one line per fight, so the steps can be set by real times.

## v0.8.3 (2026-12-24)

- The currency tracker shows only what the boss you are at pays: Reforge its one currency instead of all three, Omen's Crowns only at Ou.

## v0.8.2 (2026-12-24)

- Currency tracker: a small movable box while you are in an activity or at a camp: total, gained this visit, last gain, per hour and
  the next piece with the kills it still takes. "Save for it" in the shop picks the piece. Settings, /egz track, /egz track reset and
  the Desk. It only uses what the server already sends after each kill. The server part has not changed since v0.8.1.

## v0.8.1 (2026-12-24)

- Reives: five of the same enemy at each of the four spots instead of one, 14 yalms or more apart. Each has its own pay (40-60, as
  before) and returns 150 seconds after it fell (one boss: 120 before). They don't link or attack first; area attacks can still reach
  a second one. One chat line when all five are down instead of a "returns" line for every kill. Other activities are unchanged.

## v0.8.0 (2026-12-24)

- The Road to Sortie starts with the Adoulin starter sets: 1 Reives (level 79 now, 82 before), 2 Ambuscade, 3 Skirmish and Reforge.
  Steps 4-9 keep their places. Ambuscade, Skirmish, Reforge, Escha and the hard Ambuscade keep their level, HP and attack.
- Steps 5-9 stay fights in full Odyssey gear: more HP (times a normal monster, hardest boss in brackets): step 5 16 (20), before 11
  (14); step 6 16.5 (20.5), before 12 (15); Limbus 17.5 (22), before 14.5 (18); Odyssey notorious monsters 18, before 15; Sortie 26
  (Aminon 34), before 23 (27), and its attack bonus 40% instead of 35%. Levels and defence are unchanged.
- Ten Homestead starter weapons in the Reives shop, 25 Imprimaturs each: plain fillers.

## v0.7.0 (2026-12-24)

- "Road to Sortie" page, the first in /egz and on the Desk: the nine steps, the step your worn gear is at, what to farm next, and
  buttons to each activity and shop. Pages and shop tabs now go from easiest to hardest.
- Hard Ambuscade (step 4, level 86): the six bosses again with one special each, for Badges of Gallantry. The Ambuscade armor (+2)
  moved here at the same prices. The first Ambuscade keeps the weapons, capes and cape augments, and gains ten rings.
- Reforge sells the Artifact +1, Relic +1 and Empyrean +1 sets. The final sets keep their prices in other currencies: Artifact +4 and
  Relic +4 for Limbus Units, Empyrean +3 for Gallimaufry.
- Reives (step 2, level 82, light): four bosses in Ceizak Battlegrounds, Imprimaturs, and six Adoulin starter sets with their +1.
- 83 accessories (44 job necks among them). Rune Fencer is in the job list; its armor shows for the day the job arrives.
- 1,412 items, 15 activities, 21 currencies. Two activities added; no boss, price or currency from v0.6.0 changed otherwise.

## v0.6.0 (2026-12-24)

- The Road to Sortie: the bosses now get harder in nine steps. Level, total HP (times a normal monster), attack bonus:
  1 Ambuscade 80, 7, 0; 2 Skirmish 82, 9, 0; 3 Reforge 84, 9.5, 5%; 4 Escha 86, 10, 10%; 5 Dynamis, Trials, Abyssea, Geas Fete,
  Delve 88, 11, 15%; 6 Omen, Battlefields 89, 12, 20%; 7 Limbus 90, 14.5, 25%; 8 Odyssey notorious monsters 91, 15, 30% (camp
  monsters 2.5, 15%); 9 Sortie 92, 23, 35% (Aminon 27). The hardest boss of steps 4-7 has 20-30% more.
- No defence bonuses any more, and levels stop at 92: above that, level 75 players miss too often on this server.
- Prices, currencies, moves and respawn times are unchanged. Nothing is locked.

## v0.5.5 (2026-12-24)

- Ambuscade: no defence bonus any more, so the bosses stay doable in 75-era gear. HP +900% and attack +10% as in v0.5.4.

## v0.5.4 (2026-12-24)

- Ambuscade: HP +900%, four times what the bosses had in v0.5.1, where a kill took 20-30 seconds. Meant for about 1.5 to 2 minutes
  a boss. Attack and defence stay +10%.

## v0.5.3 (2026-12-24)

- Ambuscade: the bosses died too fast. HP doubled again (+550%; +225% in v0.5.2, +150% before). Attack +10% instead of +15%,
  defence stays +10%.

## v0.5.2 (2026-12-24)

- Ambuscade: the six bosses are a step harder. 30% more HP (+225% instead of +150%), 15% more attack, 10% more defence. Level 85,
  moves and Hallmarks are the same; no other activity changed.

## v0.5.1 (2026-12-23)

- Odyssey shop: Bunzi's Gloves and Gleti's Breeches, 150 Aegis Plates each (GearSync+ gave them their looks). 919 items in all.

## v0.5.0 (2026-12-23)

- New: Isle of Trials. Cerberus, Hydra, Khimaira, Alexander and Odin, each in its own zone, level 90; Alexandrite; 20 Mythic weapons.
- New: Geas Fete. Eight bosses in Escha - Zi'Tah, level 90; Escha Beads; 16 Aeonic weapons.
- New: Delve. The six great beasts of Adoulin, each in its own zone, level 90; Bayld; the Ergon weapons Idris and Epeolatry.
- Each weapon costs 1,200 of its activity's currency, with GearSync+'s rank 15 augment where it has one.
- Odyssey shop: nine weapons that had no stats before: Agwu's Claymore and Axe, Ikenga's Axe and Lance, Bunzi's Chopper and Rod,
  Mpaca's Staff and Bow, Gleti's Crossbow. 917 items in all.
- Alexander's one-hit moves and 30 second Terror, and the rafflesia's charm, are switched off for the module's bosses.

## v0.4.2 (2026-12-23)

- New shop tab: Ambuscade augment. Lists the Ambuscade capes you own; pick one and give it one augment of each of five kinds, as in the
  original game: Thread 60, Dust 60, Sap 100, Dye 40, Resin 60 Hallmarks. An augment goes on at its full amount and can be replaced. The
  amounts are the level-75 limits the user chose for the Odyssey augments. A cape with Augment Artisan augments is left alone. In the
  Desk too (section Ambuscade Augment).
- New in the Ambuscade shop: all 22 job capes, 100 Hallmarks each. 870 items in all.
- The shop tabs scroll sideways: when they do not all fit, use the < and > buttons or turn the mouse wheel over the row.
- The page buttons on the left are a little wider ("Battlefields" fits).
- Item window: less damage taken, delay or recast is no longer shown as a penalty.

## v0.4.1 (2026-12-23)
- New: Limbus. Five bosses in Apollyon, level 90, and their own currency, Limbus Units (40-60 a boss, Omega Forerunner 100-150). New
  shop section: the fifteen new Limbus sets, one for each job in three tiers. Their looks come from GearSync+ v0.1.97.
- New in the Abyssea shop: Crepuscular helm, mail and cloak. 848 items in all.
- Two activities can share a zone (Limbus and Reforge in Apollyon).
- Also switched off for the module's bosses: Luminous Drape (yovra: charms the party).

## v0.4.0 (2026-12-23)

- New: Reforge, the activity for the reforged armor. Nine bosses in Apollyon, level 85, three for each set, made easier than the
  Odyssey monsters as the user asked: less HP than a camp notorious monster, no attack or defence bonus, no specials.
- New currencies: Artifact Cards, Relic Shards and Empyrean Seals, 40-60 a boss. New shop section, Reforge: 320 pieces for 21
  jobs (Artifact +4, Relic +4, Empyrean +3). Hands and feet 100, head and legs 150, body 200: about 14 kills for a job's set.
- New: Ambuscade. Six easy bosses on Abdhaljs Isle-Purgonorgo, level 85, and their own currency, Hallmarks (40-60 a boss). New
  shop section: ten armor sets in their +2 form (50 pieces) and the 14 final weapons. A set is about 7 kills, a weapon about 6.
- New: Escha. The four sky gods, three more bosses and Kirin in Escha - Ru'Aun, level 90, and their own currency, Escha Silt (40-60
  a boss, Kirin 100-150). New shop section: eleven abjuration sets (+1) and five Reisenjima sets, 80 pieces.
- New: Battlefields (five bosses in Ra'Kaznar Inner Court, level 90, Battle Medals) for Malignance and Founder's armor, and
  Skirmish (four light bosses in Yorcia Weald, level 85, Skirmish Stones) for ten cheap sets.
- More armor in the shops there already: Volte (Dynamis), ten crafted sets +1 (Omen), seven Zi'Tah sets (Escha). 770 items in all.
- Long status replies go out in two chat lines, so more currencies fit.
- The job choice in the shop also works for sets several jobs share.
- Also switched off for the module's bosses: Pile Pitch (Omega) and Petribreath (rams: two minutes of petrify).
- The shop shows the armor of the job you are on; a list picks another job or all of them, and the search takes a job's
  three letters. The Battle Pilot Desk shows your current job's pieces.
- VERIFY says how many of these pieces have no look on this server yet (GearSync+ gives them one).
- No item data is changed here.

## v0.3.4 (2026-12-20)

- Boss levels, as the user asked: Omen, Dynamis and Abyssea (with Voidwatch and Shinryu) 90, were 95; Sortie stays 95. The camps' notorious monsters are 90 (were 92). HP, attack and defence bonuses, moves,
  currencies and prices are unchanged. The window, the Desk and the mobdb list show the new levels.

## v0.3.3 (2026-12-20)

- New: Abyssea, the activity for the Empyrean weapons. 26 bosses, level 95: eighteen Abyssea bosses (two in each of nine
  Abyssea zones), seven Voidwatch bosses in Provenance, and Shinryu in the Empyreal Paradox. A page in /egz with an
  Abyssea and a Voidwatch list (/egz abyssea 1-26), and in the Battle Pilot Desk.
- New currency: Heavy Metal Plates, 40-60 a boss, Shinryu 100-150. New shop section, Abyssea: the 16 Empyrean weapons for
  1,200 each, with GearSync+'s rank 15 augments built in where it has them.
- All bosses have their real looks. Glavoid, Ulhuadshi, Kaggen, Bismarck, Ig-Alima, Morta and Shinryu use a related
  monster's moves, because their own moves have no scripts on this server.
- Moved: the Omen, Sortie, Dynamis and Abyssea bosses now stand in open, tree-free ground, picked by measuring clear space
  around each one (user, 2026-12-20: Kei stood among the trees; Fu was not in the middle of his circle). Kei, Kyou and Ou
  have round flat arenas about 23 yalms clear on every side, Gin, Kin and Fu 17. You land about 20 yalms away on clear
  ground (Fu: the old spot by the trees). Bosses no longer roam, and a Moogle stands at every landing.
- Fixed: the moves v0.3.2 meant to switch off were still on, because the server puts DE_ in front of the bosses' names. They
  are off now, for the Omen, Sortie, Dynamis and Abyssea bosses.
- Fixed: bosses with spells had no casting delay set (the server logged an error for each); now 35 seconds.
- Also switched off for the module's bosses: Absolute Terror, Spike Flail, Mortal Ray, Frozen Mist.
- No Visitant timer for players the module brings in. The Abyssea zones and Provenance keep their own monsters, except
  those within 60 yalms of a boss (the Dynamis zones still keep all of theirs off).

## v0.3.2 (2026-12-20)

- New: Dynamis, the activity for the Relic weapons. The megabosses of eight Dynamis zones, each in its own zone with its
  real look and moves: Overlord's Tombstone (San d'Oria), Gu'Dha Effigy (Bastok), Tzee Xicu Idol (Windurst), Goblin Golem
  (Jeuno), Angra Mainyu (Beaucedine), Apocalyptic Beast (Buburimu), Antaeus (Qufim) and Dynamis Lord (Xarcabard). Level 95,
  one Go button each on the new Dynamis page of /egz (/egz dynamis 1-8) and in the Battle Pilot Desk.
- Dynamis zones normally send out anyone without Dynamis time; a player the module brings in stays. Each zone's own
  monsters are kept off while the module runs.
- Moves that kill outright or are far too strong for the level 75 era are switched off for the module's bosses only (the
  server's own monsters keep them): Tera Slash and Tera Slash II, Oblivion Smash II, Dynamic Implosion, Gates of Hades,
  Thunderstrike, Dreadstorm, Fulmination, Fossilizing Breath, Petro Eyes, Level 5 Petrify. Dynamis Lord's Death spell is
  not in the spell list he gets here.
- New currency: Dynamis Bills, 40-60 a boss, Dynamis Lord 100-150. New shop section, Dynamis: the 16 Relic weapons for
  1,200 Bills each, with GearSync+'s rank 15 augments built in where it has them.
- Fixed: four Omen bosses (Kyou, Kei, Gin, Kin) were given spell lists this server does not have, so they cast nothing;
  they now use existing lists without ancient magic.
- The boss engine now handles an activity whose bosses are in different zones.

## v0.3.1 (2026-12-20)

- New: Sortie, the first of one activity per weapon family (user, 2026-12-20). Sortie's eight sector bosses (Ghatjot,
  Leshonn, Skomora, Degei, Dhartok, Gartell, Triboulex, Aita) and Aminon, level 95, each alone in its own area of Outer
  Ra'Kaznar, one Go button each on the new Sortie page of /egz (/egz sortie 1-9) and in the Battle Pilot Desk.
- This server has Sortie's bosses only as empty placeholders, in zones that work only as instances, so they stand in the
  open Outer Ra'Kaznar, wearing stand-in looks with those monsters' moves: Cerberus, Khimaira, Hydra, King Behemoth,
  Aspidochelone, a dragon, two Sea jailers, and Pandemonium Warden's look for Aminon. No move list that kills outright or has a
  long Terror; specials at HP marks as in Omen (two-hour abilities, Zero Hour, magic wards, short Terror, Gardez).
- New currency: Gallimaufry, 40-60 a boss, Aminon 100-150. New shop section, Sortie: the 16 Prime weapons for 1,200
  Gallimaufry each (about 20-25 kills), with GearSync+'s level 75 stats.
- Omen and Sortie now share one boss engine (and so will the next activities). The status line from the server lists every
  currency and one boss mask per activity.
- Outer Ra'Kaznar's own monsters stay off while the module runs; ROLLBACK gives the zone back.

## v0.3.0 (2026-12-20)

- New: Omen. The six floor-5 bosses of Reisenjima Henge (Fu, Kyou, Kei, Gin, Kin, Ou), level 95, each alone in its own
  arena; /egz has an Omen page with a Go button per boss (the leader takes the party; you land 20-25 yalms away), and the
  Battle Pilot Desk has the same. Bosses return 2 minutes after they fall; an Omen Moogle stands at Fu's arena.
- Toned down (agreed with the user): no Ebullient Nullification, Unfaltering Bravado, Dancing Fullers, Death Sentence or
  Prophylaxis; Terror lasts seconds. Kept: the shared Caturae moves (made by this module: the server had them listed but
  without scripts), spells, the two-hour abilities, Zero Hour (Gin, Ou), magic wards (Kei, Gin), short Terror (Kin, Ou),
  Gardez (Ou). Each boss is about 2-3 times as tough as a camp notorious monster; Ou more.
- Stand-in looks: the retail chess-piece models are not on this server, so the bosses wear the looks of the Sea jailers
  and Absolute Virtue (Ou).
- New currencies: Omen Marks (40-60 a boss, Ou 80-120) and Ou's Crowns (one from each Ou).
- The shop has sections now, one per endgame content: Odyssey (as before) and Omen (33 pieces: the Omen bodies,
  accessories, shields and ammo for 150 or 300 Marks; Ou's Regal gear for 8 Crowns). Each section has its own currencies
  at the top, group filters and the search box.
- Reisenjima Henge's own monsters (level 127) stay off while the module runs; ROLLBACK gives the zone back.
- Status line from the server: ST <ember> <aegis> <lustre> <omen> <crown> <where> <camp or boss> <bosses up>.

## v0.2.8 (2026-12-20)

- New: item preview. Click any shop row (or View / Buy) and a window opens beside the shop: the item's picture large
  in a glowing neon frame (YunaUI) or a plain one (Classic), its name, level, jobs, weapon DMG and Delay, and every
  stat in a table (good values in neon, damage-taken style minus values in pink), with Buy and a second "Yes, buy".
- The picture is the game's own (FFXI only has 32x32 item pictures), read from your client through Ashita and
  enlarged four times with an edge-keeping pixel-art scaler (Scale2x twice, src\addon\egzpic.lua), so it is sharp,
  not blurry.
- The stats are this server's own (the level 75 values GearSync+ set), written by INSTALL into
  Ashita\addons\endgamezone\stats.lua from the database. If GearSync+ changes item stats later, SCAN says REPAIR NEEDED
  and INSTALL writes them again.
- Battle Pilot Desk: the Buy question now carries a short stat line, so the Desk also shows what you get first.

## v0.2.7 (2026-12-20)

- Window: the shop pages are a table now (Item | Slot | Price | Buy) with lines between rows and columns and a header,
  so a long item name no longer runs into its price.

## v0.2.6 (2026-12-20)

- Camp monsters are level 90 again (was 85), notorious monsters 92 (was 87), at the user's request; mobdb shows the same.
- Endgame grind: camp monsters get +50% HP and +10% attack and defence; notorious monsters +300% HP (was +200%)
  and +20% attack and defence (was +15%). Drops unchanged.

## v0.2.5 (2026-12-20)

- Fix: /egz opened no window. Ashita 4.3's ImGui needs numbers for BeginChild's flags and the window passed true/false,
  so drawing stopped with an error the moment the window opened. The flags are numbers now, and the window body runs
  guarded: a drawing error can no longer leave the window half open (it is shown once in chat instead).
- Fix: Reisenjima's own monsters (the server's data/zones/Reisenjima/mobs.yaml: 729 spawns, level 121-126, many
  aggressive) roamed the camps - the Snaggletoothed Tigers and Obstreperous Panopts. While the module runs the zone they
  are kept off (no spawn, no respawn); taking the module out gives the zone back to them at the next server start.
- Tests: the real addon file now runs against a fake Ashita (open with /egz, every page, both themes, Desk file).

## v0.2.4 (2026-12-20)

- Fix: the camp monsters still showed level 121-126. That number came from the mobdb addon, not the server (the server
  log shows the monsters at 85). mobdb looks monsters up by entity index in its retail Reisenjima list, and the camp
  monsters take those indexes. Install now turns that retail index list off in Ashita\addons\mobdb\data\291.lua (this
  server has no retail Reisenjima monsters) and adds the six camp monsters by name at 85 / 87. Backup first; ROLLBACK
  puts the file back byte for byte; a launcher update that restores mobdb's file shows as REPAIR NEEDED.

## v0.2.3 (2026-12-20)

- Fix: camp monsters showed level 121-126 in game. Spawning in Reisenjima puts a monster at the zone's own level, so the
  level is now set again right after each spawn (85, notorious monsters 87), with stats worked out for that level.

## v0.2.2 (2026-12-20)

- Camp monsters are now level 85 (was 90); notorious monsters level 87 (was 92). Drops, HP bonus and camps unchanged.

## v0.2.1 (2026-12-19)
- Fix: arriving at a camp no longer lands you in the middle of it. Each camp's landing spot (and Camp Moogle) is now
  25-31 yalms from the nearest monster, with the 12 monsters three to a spot on four spots beyond it.
- Fix: no camp links any more (tigers and mantises did), so a pull brings one monster.
- Fix: the zone waits 20 seconds after you zone in or move camp before it sends the first monster (it sent one while
  the party was still loading). Pull range 55 yalms.

## v0.2.0 (2026-12-19)
- The zone moves to Reisenjima (zone 291), a big open island: three camps of 12 monsters (was 10) in three parts of
  the island - Fangwood Ridge (tigers, Ember Shards), Carapace Hollow (beetles, Aegis Plates), Scythegrass Lea
  (mantises, Lustre Beads). Same level 90, drops, notorious monsters, Warden, shop, window and Desk tab.
- Open zone instead of a private instance: no database row, no init.txt line, no instance script.
- INSTALL upgrades v0.1.0 and takes out its Ilrusi Atoll leftovers (SQL file, instance script, init.txt line,
  instance_list 5550 when it is v0.1.0's own row), with a backup and put-back on failure; ROLLBACK does the same.

## v0.1.0 (2026-12-19)
- New: private Ilrusi Atoll instance 5550 with three camps (imps / crabs / pugils, level 90, 10 each, 90 s respawn),
  one notorious monster per camp every 18-22 min (level 92, +200% HP, +15% attack/defence).
- Currencies Ember Shards, Aegis Plates, Lustre Beads (char vars, cap 99,999): 1-3 a monster, 15-25 a notorious monster.
- Endgame Warden in Lower Jeuno (Home Point #1): window, party entry (leader takes members within 20 yalms).
- Shop of 60 items (4 Odyssey weapons, 33 Odyssey armour pieces, 2 backs, 21 accessories picked by the user).
- Addon endgamezone: window with YunaUI / Classic themes, Battle Pilot Desk tab "Endgame".
- Kit: SCAN / INSTALL / VERIFY / ROLLBACK / REPORT / TESTS, launcher Python, backups, put-back on failure.
