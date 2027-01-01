-----------------------------------
-- Endgame Zone v0.22.2 (server module, egz_endgame.lua) - XI Forever Offline
--
-- A level 91 hunting ground on Reisenjima (zone 291, a big open endgame island) with three camps, three currencies
-- and a shop that sells Odyssey gear and same-era accessories. Original code for this server.
--
-- How it is built:
--   * Reisenjima is an open zone that this server hosts but leaves empty (no monsters or NPCs of its own in the
--     database). When the zone starts, this module puts three camps of 12 monsters each into it, with a Camp Moogle at
--     each camp. Monsters come back 90 seconds after they fall.
--   * Each camp is a different monster family (base monsters from the server's own data, dressed in Reisenjima's own
--     looks and skills):
--       Fangwood Ridge   - tigers   (west, by the zone's entrance) - Ember Shards  (weapons)
--       Carapace Hollow  - beetles  (north)                        - Aegis Plates  (armour and backs)
--       Scythegrass Lea  - mantises (north-west)                   - Lustre Beads  (rings, earrings, necks, belts)
--     Monster stats come from the server's own formulas for their family at level 91 (the same formulas as CatsEyeXI).
--     A normal monster gives 1-3 of its camp's currency to everyone in the zone, each camp's notorious monster (about
--     every 20 minutes) 15-25.
--   * You land 25-31 yalms from the camp and nothing links. From 20 seconds after arriving, the zone sends the nearest
--     monster of the leader's camp to the party leader whenever nobody is fighting and the party is ready (as in the
--     merit zone). Char var [EGZ]nopull = 1 turns that off. While the squad's own puller works, the zone sends nothing.
--   * The Endgame Warden stands in Lower Jeuno next to Home Point #1: the party leader takes everyone within 20 yalms
--     in; talking to the Warden opens the Endgame Zone window (addon endgamezone) with the camps and the shop.
--   * Currencies are char vars ([EGZ]ember, [EGZ]aegis, [EGZ]lustre), at most 99,999 each.
--   * The command !egz is the addon's and the Battle Pilot Desk's way in: !egz <request id> <OP> [args].
--     Replies are lines '#egz1 <request id> <body>' (message type 29) that the addon hides and reads.
--   * Item levels and stats are NOT changed here: GearSync+ already sets these items to level 75 and scales them.
--   * Omen (v0.3.0): the six floor-5 bosses of Reisenjima Henge (zone 292), one teleport each (!egz <rid> OMEN n), level
--     89, toned down; they pay Omen Marks and Ou's Crowns for the shop's Omen section. See the Omen section below.
--   * Sortie (v0.3.1): Sortie's eight sector bosses and Aminon in Outer Ra'Kaznar (zone 274), one teleport each
--     (!egz <rid> SORTIE n), level 92, toned down; they pay Gallimaufry for the shop's Sortie section (Prime weapons).
--   * Dynamis (v0.3.2): the megabosses of eight Dynamis zones, one each (!egz <rid> DYNAMIS n), level 88, toned down;
--     they pay Dynamis Bills for the shop's Dynamis section (Relic weapons, with GearSync+'s rank 15 augments).
--   * Abyssea (v0.3.3): 18 Abyssea bosses, 7 Voidwatch bosses and Shinryu (!egz <rid> ABYSSEA n), level 88, toned down;
--     they pay Heavy Metal Plates for the shop's Abyssea section (Empyrean weapons).
--   * Reforge (v0.4.0): nine easy bosses in Apollyon (!egz <rid> REFORGE n), level 84; they pay Artifact Cards, Relic Shards
--     and Empyrean Seals for the shop's Reforge section (Artifact +4, Relic +4 and Empyrean +3 armor).
--   * Ambuscade (v0.4.0): six easy bosses on Abdhaljs Isle-Purgonorgo (!egz <rid> AMBUSCADE n), level 80; they pay Hallmarks.
--   * Escha (v0.4.0): eight bosses in Escha - Ru'Aun (!egz <rid> ESCHA n), level 86; they pay Escha Silt.
--   * Battlefields and Skirmish (v0.4.0): five bosses in Ra'Kaznar Inner Court (BATTLE n), four in Yorcia Weald (SKIRMISH n).
--   * Limbus (v0.4.1): five bosses in Apollyon beside the Reforge ones (LIMBUS n), level 90; they pay Limbus Units.
--   * Isle of Trials, Geas Fete, Delve (v0.5.0): the Mythic, Aeonic and Ergon weapons (TRIALS n, GEAS n, DELVE n), level 88; they
--     pay Alexandrite, Escha Beads and Bayld.
-----------------------------------
require('modules/module_utils')

local m = Module:new('egz_endgame')
local VERSION = '0.22.2'

-- CATALOG BEGIN (generated from the kit's tool/egz_catalog.py; do not edit by hand)
local CATALOG =
{
    { 21527, 'Sakpata\'s Fists', 'Weapons', 'Hand-to-Hand', 'ember', 500, 'odyssey' },
    { 21567, 'Gleti\'s Knife', 'Weapons', 'Dagger', 'ember', 500, 'odyssey' },
    { 21637, 'Sakpata\'s Sword', 'Weapons', 'Sword', 'ember', 500, 'odyssey' },
    { 21832, 'Agwu\'s Scythe', 'Weapons', 'Scythe', 'ember', 500, 'odyssey' },
    { 21675, 'Agwu\'s Claymore', 'Weapons', 'Great Sword', 'ember', 500, 'odyssey' },
    { 21723, 'Ikenga\'s Axe', 'Weapons', 'Axe', 'ember', 500, 'odyssey' },
    { 21724, 'Agwu\'s Axe', 'Weapons', 'Axe', 'ember', 500, 'odyssey' },
    { 21780, 'Bunzi\'s Chopper', 'Weapons', 'Great Axe', 'ember', 500, 'odyssey' },
    { 21884, 'Ikenga\'s Lance', 'Weapons', 'Polearm', 'ember', 500, 'odyssey' },
    { 22041, 'Bunzi\'s Rod', 'Weapons', 'Club', 'ember', 500, 'odyssey' },
    { 22100, 'Mpaca\'s Staff', 'Weapons', 'Staff', 'ember', 500, 'odyssey' },
    { 22150, 'Gleti\'s Crossbow', 'Weapons', 'Marksmanship', 'ember', 500, 'odyssey' },
    { 22151, 'Mpaca\'s Bow', 'Weapons', 'Archery', 'ember', 500, 'odyssey' },
    { 23761, 'Nyame Helm', 'Armor', 'Head', 'aegis', 150, 'odyssey' },
    { 23768, 'Nyame Mail', 'Armor', 'Body', 'aegis', 150, 'odyssey' },
    { 23775, 'Nyame Gauntlets', 'Armor', 'Hands', 'aegis', 150, 'odyssey' },
    { 23782, 'Nyame Flanchard', 'Armor', 'Legs', 'aegis', 150, 'odyssey' },
    { 23789, 'Nyame Sollerets', 'Armor', 'Feet', 'aegis', 150, 'odyssey' },
    { 23757, 'Sakpata\'s Helm', 'Armor', 'Head', 'aegis', 150, 'odyssey' },
    { 23764, 'Sakpata\'s Breastplate', 'Armor', 'Body', 'aegis', 150, 'odyssey' },
    { 23771, 'Sakpata\'s Gauntlets', 'Armor', 'Hands', 'aegis', 150, 'odyssey' },
    { 23778, 'Sakpata\'s Cuisses', 'Armor', 'Legs', 'aegis', 150, 'odyssey' },
    { 23785, 'Sakpata\'s Leggings', 'Armor', 'Feet', 'aegis', 150, 'odyssey' },
    { 23760, 'Bunzi\'s Hat', 'Armor', 'Head', 'aegis', 150, 'odyssey' },
    { 23767, 'Bunzi\'s Robe', 'Armor', 'Body', 'aegis', 150, 'odyssey' },
    { 23774, 'Bunzi\'s Gloves', 'Armor', 'Hands', 'aegis', 150, 'odyssey' },
    { 23781, 'Bunzi\'s Pants', 'Armor', 'Legs', 'aegis', 150, 'odyssey' },
    { 23788, 'Bunzi\'s Sabots', 'Armor', 'Feet', 'aegis', 150, 'odyssey' },
    { 23759, 'Agwu\'s Cap', 'Armor', 'Head', 'aegis', 150, 'odyssey' },
    { 23766, 'Agwu\'s Robe', 'Armor', 'Body', 'aegis', 150, 'odyssey' },
    { 23773, 'Agwu\'s Gages', 'Armor', 'Hands', 'aegis', 150, 'odyssey' },
    { 23780, 'Agwu\'s Slops', 'Armor', 'Legs', 'aegis', 150, 'odyssey' },
    { 23787, 'Agwu\'s Pigaches', 'Armor', 'Feet', 'aegis', 150, 'odyssey' },
    { 23758, 'Mpaca\'s Cap', 'Armor', 'Head', 'aegis', 150, 'odyssey' },
    { 23765, 'Mpaca\'s Doublet', 'Armor', 'Body', 'aegis', 150, 'odyssey' },
    { 23772, 'Mpaca\'s Gloves', 'Armor', 'Hands', 'aegis', 150, 'odyssey' },
    { 23779, 'Mpaca\'s Hose', 'Armor', 'Legs', 'aegis', 150, 'odyssey' },
    { 23786, 'Mpaca\'s Boots', 'Armor', 'Feet', 'aegis', 150, 'odyssey' },
    { 23755, 'Ikenga\'s Hat', 'Armor', 'Head', 'aegis', 150, 'odyssey' },
    { 23762, 'Ikenga\'s Vest', 'Armor', 'Body', 'aegis', 150, 'odyssey' },
    { 23769, 'Ikenga\'s Gloves', 'Armor', 'Hands', 'aegis', 150, 'odyssey' },
    { 23776, 'Ikenga\'s Trousers', 'Armor', 'Legs', 'aegis', 150, 'odyssey' },
    { 23783, 'Ikenga\'s Clogs', 'Armor', 'Feet', 'aegis', 150, 'odyssey' },
    { 23756, 'Gleti\'s Mask', 'Armor', 'Head', 'aegis', 150, 'odyssey' },
    { 23763, 'Gleti\'s Cuirass', 'Armor', 'Body', 'aegis', 150, 'odyssey' },
    { 23770, 'Gleti\'s Gauntlets', 'Armor', 'Hands', 'aegis', 150, 'odyssey' },
    { 23777, 'Gleti\'s Breeches', 'Armor', 'Legs', 'aegis', 150, 'odyssey' },
    { 23784, 'Gleti\'s Boots', 'Armor', 'Feet', 'aegis', 150, 'odyssey' },
    { 26269, 'Moonlight Cape', 'Backs', 'Back', 'aegis', 200, 'odyssey' },
    { 28639, 'Repulse Mantle', 'Backs', 'Back', 'aegis', 200, 'odyssey' },
    { 26221, 'Sroda Ring', 'Accessories', 'Ring', 'lustre', 120, 'odyssey' },
    { 26214, 'Epaminondas\'s Ring', 'Accessories', 'Ring', 'lustre', 120, 'odyssey' },
    { 28471, 'Gere Ring', 'Accessories', 'Ring', 'lustre', 120, 'odyssey' },
    { 26185, 'Niqmaddu Ring', 'Accessories', 'Ring', 'lustre', 120, 'odyssey' },
    { 26190, 'Moonlight Ring', 'Accessories', 'Ring', 'lustre', 120, 'odyssey' },
    { 26191, 'Regal Ring', 'Accessories', 'Ring', 'lustre', 120, 'odyssey' },
    { 26182, 'Chirich Ring +1', 'Accessories', 'Ring', 'lustre', 120, 'odyssey' },
    { 26118, 'Sroda Earring', 'Accessories', 'Earring', 'lustre', 120, 'odyssey' },
    { 26116, 'Schere Earring', 'Accessories', 'Earring', 'lustre', 120, 'odyssey' },
    { 26084, 'Sherida Earring', 'Accessories', 'Earring', 'lustre', 120, 'odyssey' },
    { 26085, 'Regal Earring', 'Accessories', 'Earring', 'lustre', 120, 'odyssey' },
    { 26088, 'Malignance Earring', 'Accessories', 'Earring', 'lustre', 120, 'odyssey' },
    { 26107, 'Thrud Earring', 'Accessories', 'Earring', 'lustre', 120, 'odyssey' },
    { 26037, 'Moonlight Necklace', 'Accessories', 'Neck', 'lustre', 180, 'odyssey' },
    { 26023, 'Sanctity Necklace', 'Accessories', 'Neck', 'lustre', 180, 'odyssey' },
    { 27505, 'Warder\'s Charm +1', 'Accessories', 'Neck', 'lustre', 180, 'odyssey' },
    { 26364, 'Sroda Belt', 'Accessories', 'Belt', 'lustre', 180, 'odyssey' },
    { 26365, 'Cornelia\'s Belt', 'Accessories', 'Belt', 'lustre', 180, 'odyssey' },
    { 28413, 'Kentarch Belt +1', 'Accessories', 'Belt', 'lustre', 180, 'odyssey' },
    { 26334, 'Ioskeha Belt +1', 'Accessories', 'Belt', 'lustre', 180, 'odyssey' },
    { 26351, 'Sacro Cord', 'Accessories', 'Belt', 'lustre', 180, 'odyssey' },
    { 25789, 'Nisroch Jerkin', 'Armor', 'Body', 'omen', 300, 'omen' },
    { 26185, 'Niqmaddu Ring', 'Accessories', 'Ring', 'omen', 150, 'omen' },
    { 26026, 'Shulmanu Collar', 'Accessories', 'Neck', 'omen', 150, 'omen' },
    { 25788, 'Udug Jacket', 'Armor', 'Body', 'omen', 300, 'omen' },
    { 26083, 'Enmerkar Earring', 'Accessories', 'Earring', 'omen', 150, 'omen' },
    { 26027, 'Iskur Gorget', 'Accessories', 'Neck', 'omen', 150, 'omen' },
    { 25787, 'Shamash Robe', 'Armor', 'Body', 'omen', 300, 'omen' },
    { 26419, 'Ammurapi Shield', 'Off-hand and Ammo', 'Shield', 'omen', 150, 'omen' },
    { 26082, 'Lugalbanda Earring', 'Accessories', 'Earring', 'omen', 150, 'omen' },
    { 25786, 'Ashera Harness', 'Armor', 'Body', 'omen', 300, 'omen' },
    { 26187, 'Dingir Ring', 'Accessories', 'Ring', 'omen', 150, 'omen' },
    { 22280, 'Yamarang', 'Off-hand and Ammo', 'Ammo', 'omen', 150, 'omen' },
    { 25785, 'Dagon Breastplate', 'Armor', 'Body', 'omen', 300, 'omen' },
    { 26186, 'Ilabrat Ring', 'Accessories', 'Ring', 'omen', 150, 'omen' },
    { 22212, 'Utu Grip', 'Off-hand and Ammo', 'Grip', 'omen', 150, 'omen' },
    { 25825, 'Regal Captain\'s Gloves', 'Armor', 'Hands', 'crown', 8, 'omen' },
    { 25824, 'Regal Gauntlets', 'Armor', 'Hands', 'crown', 8, 'omen' },
    { 25826, 'Regal Gloves', 'Armor', 'Hands', 'crown', 8, 'omen' },
    { 25827, 'Regal Cuffs', 'Armor', 'Hands', 'crown', 8, 'omen' },
    { 26038, 'Regal Necklace', 'Accessories', 'Neck', 'crown', 8, 'omen' },
    { 26085, 'Regal Earring', 'Accessories', 'Earring', 'crown', 8, 'omen' },
    { 26191, 'Regal Ring', 'Accessories', 'Ring', 'crown', 8, 'omen' },
    { 26342, 'Regal Belt', 'Accessories', 'Belt', 'crown', 8, 'omen' },
    { 21396, 'Regal Gem', 'Off-hand and Ammo', 'Ammo', 'crown', 8, 'omen' },
    { 26420, 'Adapa Shield', 'Off-hand and Ammo', 'Shield', 'omen', 150, 'omen' },
    { 26028, 'Adad Amulet', 'Accessories', 'Neck', 'omen', 150, 'omen' },
    { 22281, 'Knobkierrie', 'Off-hand and Ammo', 'Ammo', 'omen', 150, 'omen' },
    { 26421, 'Nusku Shield', 'Off-hand and Ammo', 'Shield', 'omen', 150, 'omen' },
    { 26029, 'Anu Torque', 'Accessories', 'Neck', 'omen', 150, 'omen' },
    { 26084, 'Sherida Earring', 'Accessories', 'Earring', 'omen', 150, 'omen' },
    { 22213, 'Enki Strap', 'Off-hand and Ammo', 'Grip', 'omen', 150, 'omen' },
    { 26030, 'Erra Pendant', 'Accessories', 'Neck', 'omen', 150, 'omen' },
    { 26188, 'Kishar Ring', 'Accessories', 'Ring', 'omen', 150, 'omen' },
    { 21535, 'Varga Purnikawa', 'Prime Weapons', 'Hand-to-Hand', 'galli', 1200, 'sortie' },
    { 21590, 'Mpu Gandring', 'Prime Weapons', 'Dagger', 'galli', 1200, 'sortie' },
    { 21646, 'Caliburnus', 'Prime Weapons', 'Sword', 'galli', 1200, 'sortie' },
    { 21649, 'Helheim', 'Prime Weapons', 'Great Sword', 'galli', 1200, 'sortie' },
    { 21730, 'Spalirisos', 'Prime Weapons', 'Axe', 'galli', 1200, 'sortie' },
    { 21785, 'Laphria', 'Prime Weapons', 'Great Axe', 'galli', 1200, 'sortie' },
    { 21837, 'Foenaria', 'Prime Weapons', 'Scythe', 'galli', 1200, 'sortie' },
    { 21891, 'Gae Buide', 'Prime Weapons', 'Polearm', 'galli', 1200, 'sortie' },
    { 21932, 'Dokoku', 'Prime Weapons', 'Katana', 'galli', 1200, 'sortie' },
    { 21986, 'Kusanagi-no-Tsurugi', 'Prime Weapons', 'Great Katana', 'galli', 1200, 'sortie' },
    { 21998, 'Lorg Mor', 'Prime Weapons', 'Club', 'galli', 1200, 'sortie' },
    { 22106, 'Opashoro', 'Prime Weapons', 'Staff', 'galli', 1200, 'sortie' },
    { 22163, 'Pinaka', 'Prime Weapons', 'Archery', 'galli', 1200, 'sortie' },
    { 22164, 'Earp', 'Prime Weapons', 'Marksmanship', 'galli', 1200, 'sortie' },
    { 22307, 'Loughnashade', 'Prime Weapons', 'Wind', 'galli', 1200, 'sortie' },
    { 26495, 'Duban', 'Prime Weapons', 'Shield', 'galli', 1200, 'sortie' },
    { 20509, 'Spharai', 'Relic Weapons', 'Hand-to-Hand', 'bills', 1200, 'dynamis' },
    { 20583, 'Mandau', 'Relic Weapons', 'Dagger', 'bills', 1200, 'dynamis' },
    { 20685, 'Excalibur', 'Relic Weapons', 'Sword', 'bills', 1200, 'dynamis' },
    { 21683, 'Ragnarok', 'Relic Weapons', 'Great Sword', 'bills', 1200, 'dynamis' },
    { 21750, 'Guttler', 'Relic Weapons', 'Axe', 'bills', 1200, 'dynamis' },
    { 21756, 'Bravura', 'Relic Weapons', 'Great Axe', 'bills', 1200, 'dynamis' },
    { 21808, 'Apocalypse', 'Relic Weapons', 'Scythe', 'bills', 1200, 'dynamis' },
    { 21857, 'Gungnir', 'Relic Weapons', 'Polearm', 'bills', 1200, 'dynamis' },
    { 21906, 'Kikoku', 'Relic Weapons', 'Katana', 'bills', 1200, 'dynamis' },
    { 21954, 'Amanomurakumo', 'Relic Weapons', 'Great Katana', 'bills', 1200, 'dynamis' },
    { 21077, 'Mjollnir', 'Relic Weapons', 'Club', 'bills', 1200, 'dynamis' },
    { 22060, 'Claustrum', 'Relic Weapons', 'Staff', 'bills', 1200, 'dynamis' },
    { 22129, 'Yoichinoyumi', 'Relic Weapons', 'Archery', 'bills', 1200, 'dynamis' },
    { 22140, 'Annihilator', 'Relic Weapons', 'Marksmanship', 'bills', 1200, 'dynamis' },
    { 18840, 'Gjallarhorn', 'Relic Weapons', 'Wind', 'bills', 1200, 'dynamis' },
    { 16200, 'Aegis', 'Relic Weapons', 'Shield', 'bills', 1200, 'dynamis' },
    { 20512, 'Verethragna', 'Empyrean Weapons', 'Hand-to-Hand', 'plates', 1200, 'abyssea' },
    { 20587, 'Twashtar', 'Empyrean Weapons', 'Dagger', 'plates', 1200, 'abyssea' },
    { 20689, 'Almace', 'Empyrean Weapons', 'Sword', 'plates', 1200, 'abyssea' },
    { 21684, 'Caladbolg', 'Empyrean Weapons', 'Great Sword', 'plates', 1200, 'abyssea' },
    { 21752, 'Farsha', 'Empyrean Weapons', 'Axe', 'plates', 1200, 'abyssea' },
    { 21758, 'Ukonvasara', 'Empyrean Weapons', 'Great Axe', 'plates', 1200, 'abyssea' },
    { 21810, 'Redemption', 'Empyrean Weapons', 'Scythe', 'plates', 1200, 'abyssea' },
    { 21859, 'Rhongomiant', 'Empyrean Weapons', 'Polearm', 'plates', 1200, 'abyssea' },
    { 21908, 'Kannagi', 'Empyrean Weapons', 'Katana', 'plates', 1200, 'abyssea' },
    { 21956, 'Masamune', 'Empyrean Weapons', 'Great Katana', 'plates', 1200, 'abyssea' },
    { 21079, 'Gambanteinn', 'Empyrean Weapons', 'Club', 'plates', 1200, 'abyssea' },
    { 22064, 'Hvergelmir', 'Empyrean Weapons', 'Staff', 'plates', 1200, 'abyssea' },
    { 22130, 'Gandiva', 'Empyrean Weapons', 'Archery', 'plates', 1200, 'abyssea' },
    { 22142, 'Armageddon', 'Empyrean Weapons', 'Marksmanship', 'plates', 1200, 'abyssea' },
    { 18839, 'Daurdabla', 'Empyrean Weapons', 'Stringed', 'plates', 1200, 'abyssea' },
    { 16199, 'Ochain', 'Empyrean Weapons', 'Shield', 'plates', 1200, 'abyssea' },
    { 27684, 'Pummeler\'s Mask +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27828, 'Pummeler\'s Lorica +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27964, 'Pummeler\'s Mufflers +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28111, 'Pummeler\'s Cuisses +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28244, 'Pummeler\'s Calligae +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27685, 'Anchorite\'s Crown +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27829, 'Anchorite\'s Cyclas +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27965, 'Anchorite\'s Gloves +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28112, 'Anchorite\'s Hose +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28245, 'Anchorite\'s Gaiters +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27686, 'Theophany Cap +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27830, 'Theophany Bliaut +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27966, 'Theophany Mitts +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28113, 'Theophany Pantaloons +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28246, 'Theophany Duckbills +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27687, 'Spaekona\'s Petasos +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27831, 'Spaekona\'s Coat +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27967, 'Spaekona\'s Gloves +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28114, 'Spaekona\'s Tonban +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28247, 'Spaekona\'s Sabots +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27688, 'Atrophy Chapeau +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27832, 'Atrophy Tabard +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27968, 'Atrophy Gloves +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28115, 'Atrophy Tights +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28248, 'Atrophy Boots +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27689, 'Pillager\'s Bonnet +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27833, 'Pillager\'s Vest +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27969, 'Pillager\'s Armlets +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28116, 'Pillager\'s Culottes +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28249, 'Pillager\'s Poulaines +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27690, 'Reverence Coronet +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27834, 'Reverence Surcoat +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27970, 'Reverence Gauntlets +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28117, 'Reverence Breeches +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28250, 'Reverence Leggings +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27691, 'Ignominy Burgeonet +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27835, 'Ignominy Cuirass +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27971, 'Ignominy Finger Gauntlets +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28118, 'Ignominy Flanchard +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28251, 'Ignominy Sollerets +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27692, 'Totemic Helm +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27836, 'Totemic Jackcoat +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27972, 'Totemic Gloves +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28119, 'Totemic Trousers +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28252, 'Totemic Gaiters +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27693, 'Brioso Roundlet +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27837, 'Brioso Justaucorps +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27973, 'Brioso Cuffs +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28120, 'Brioso Cannions +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28253, 'Brioso Slippers +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27694, 'Orion Beret +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27838, 'Orion Jerkin +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27974, 'Orion Bracers +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28121, 'Orion Braccae +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28254, 'Orion Socks +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27695, 'Wakido Kabuto +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27839, 'Wakido Domaru +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27975, 'Wakido Kote +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28122, 'Wakido Haidate +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28255, 'Wakido Sune-Ate +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27696, 'Hachiya Hatsuburi +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27840, 'Hachiya Chainmail +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27976, 'Hachiya Tekko +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28123, 'Hachiya Hakama +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28256, 'Hachiya Kyahan +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27697, 'Vishap Armet +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27841, 'Vishap Mail +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27977, 'Vishap Finger Gauntlets +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28124, 'Vishap Brais +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28257, 'Vishap Greaves +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27698, 'Convoker\'s Horn +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27842, 'Convoker\'s Doublet +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27978, 'Convoker\'s Bracers +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28125, 'Convoker\'s Spats +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28258, 'Convoker\'s Pigaches +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27699, 'Assimilator\'s Keffiyeh +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27843, 'Assimilator\'s Jubbah +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27979, 'Assimilator\'s Bazubands +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28126, 'Assimilator\'s Shalwar +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28259, 'Assimilator\'s Charuqs +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27700, 'Laksamana\'s Tricorne +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27844, 'Laksamana\'s Frac +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27980, 'Laksamana\'s Gants +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28127, 'Laksamana\'s Trews +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28260, 'Laksamana\'s Bottes +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27701, 'Foire Taj +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27845, 'Foire Tobe +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27981, 'Foire Dastanas +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28128, 'Foire Churidars +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28261, 'Foire Babouches +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27702, 'Maxixi Tiara +1 (male)', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27703, 'Maxixi Tiara +1 (female)', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27846, 'Maxixi Casaque +1 (male)', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27847, 'Maxixi Casaque +1 (female)', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27982, 'Maxixi Bangles +1 (male)', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 27983, 'Maxixi Bangles +1 (female)', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28129, 'Maxixi Tights +1 (male)', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28130, 'Maxixi Tights +1 (female)', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28262, 'Maxixi Toe Shoes +1 (male)', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 28263, 'Maxixi Toe Shoes +1 (female)', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27704, 'Academic\'s Mortarboard +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27848, 'Academic\'s Gown +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27984, 'Academic\'s Bracers +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28131, 'Academic\'s Pants +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28264, 'Academic\'s Loafers +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27705, 'Geomancy Galero +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27849, 'Geomancy Tunic +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27985, 'Geomancy Mitaines +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28132, 'Geomancy Pants +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28265, 'Geomancy Sandals +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 27706, 'Runeist Bandeau +1', 'Artifact Armor +1', 'Head', 'cards', 150, 'reforge' },
    { 27850, 'Runeist Coat +1', 'Artifact Armor +1', 'Body', 'cards', 200, 'reforge' },
    { 27986, 'Runeist Mitons +1', 'Artifact Armor +1', 'Hands', 'cards', 100, 'reforge' },
    { 28133, 'Runeist Trousers +1', 'Artifact Armor +1', 'Legs', 'cards', 150, 'reforge' },
    { 28266, 'Runeist Bottes +1', 'Artifact Armor +1', 'Feet', 'cards', 100, 'reforge' },
    { 26625, 'Agoge Mask +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26801, 'Agoge Lorica +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26977, 'Agoge Mufflers +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27153, 'Agoge Cuisses +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27329, 'Agoge Calligae +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26627, 'Hesychast\'s Crown +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26803, 'Hesychast\'s Cyclas +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26979, 'Hesychast\'s Gloves +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27155, 'Hesychast\'s Hose +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27331, 'Hesychast\'s Gaiters +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26629, 'Piety Cap +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26805, 'Piety Bliaut +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26981, 'Piety Mitts +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27157, 'Piety Pantaloons +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27333, 'Piety Duckbills +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26631, 'Archmage\'s Petasos +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26807, 'Archmage\'s Coat +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26983, 'Archmage\'s Gloves +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27159, 'Archmage\'s Tonban +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27335, 'Archmage\'s Sabots +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26633, 'Vitiation Chapeau +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26809, 'Vitiation Tabard +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26985, 'Vitiation Gloves +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27161, 'Vitiation Tights +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27337, 'Vitiation Boots +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26635, 'Plunderer\'s Bonnet +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26811, 'Plunderer\'s Vest +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26987, 'Plunderer\'s Armlets +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27163, 'Plunderer\'s Culottes +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27339, 'Plunderer\'s Poulaines +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26637, 'Caballarius Coronet +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26813, 'Caballarius Surcoat +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26989, 'Caballarius Gauntlets +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27165, 'Caballarius Breeches +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27341, 'Caballarius Leggings +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26639, 'Fallen\'s Burgeonet +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26815, 'Fallen\'s Cuirass +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26991, 'Fallen\'s Finger Gauntlets +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27167, 'Fallen\'s Flanchard +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27343, 'Fallen\'s Sollerets +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26641, 'Ankusa Helm +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26817, 'Ankusa Jackcoat +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26993, 'Ankusa Gloves +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27169, 'Ankusa Trousers +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27345, 'Ankusa Gaiters +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26643, 'Bihu Roundlet +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26819, 'Bihu Justaucorps +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26995, 'Bihu Cuffs +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27171, 'Bihu Cannions +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27347, 'Bihu Slippers +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26645, 'Arcadian Beret +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26821, 'Arcadian Jerkin +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26997, 'Arcadian Bracers +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27173, 'Arcadian Braccae +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27349, 'Arcadian Socks +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26647, 'Sakonji Kabuto +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26823, 'Sakonji Domaru +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 26999, 'Sakonji Kote +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27175, 'Sakonji Haidate +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27351, 'Sakonji Sune-Ate +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26649, 'Mochizuki Hatsuburi +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26825, 'Mochizuki Chainmail +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27001, 'Mochizuki Tekko +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27177, 'Mochizuki Hakama +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27353, 'Mochizuki Kyahan +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26651, 'Pteroslaver Armet +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26827, 'Pteroslaver Mail +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27003, 'Pteroslaver Finger Gauntlets +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27179, 'Pteroslaver Brais +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27355, 'Pteroslaver Greaves +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26653, 'Glyphic Horn +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26829, 'Glyphic Doublet +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27005, 'Glyphic Bracers +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27181, 'Glyphic Spats +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27357, 'Glyphic Pigaches +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26655, 'Luhlaza Keffiyeh +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26831, 'Luhlaza Jubbah +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27007, 'Luhlaza Bazubands +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27183, 'Luhlaza Shalwar +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27359, 'Luhlaza Charuqs +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26657, 'Lanun Tricorne +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26833, 'Lanun Frac +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27009, 'Lanun Gants +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27185, 'Lanun Trews +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27361, 'Lanun Bottes +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26659, 'Pitre Taj +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26835, 'Pitre Tobe +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27011, 'Pitre Dastanas +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27187, 'Pitre Churidars +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27363, 'Pitre Babouches +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26661, 'Horos Tiara +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26837, 'Horos Casaque +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27013, 'Horos Bangles +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27189, 'Horos Tights +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27365, 'Horos Toe Shoes +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26663, 'Pedagogy Mortarboard +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26839, 'Pedagogy Gown +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27015, 'Pedagogy Bracers +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27191, 'Pedagogy Pants +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27367, 'Pedagogy Loafers +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26665, 'Bagua Galero +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26841, 'Bagua Tunic +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27017, 'Bagua Mitaines +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27193, 'Bagua Pants +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27369, 'Bagua Sandals +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26667, 'Futhark Bandeau +1', 'Relic Armor +1', 'Head', 'shards', 150, 'reforge' },
    { 26843, 'Futhark Coat +1', 'Relic Armor +1', 'Body', 'shards', 200, 'reforge' },
    { 27019, 'Futhark Mitons +1', 'Relic Armor +1', 'Hands', 'shards', 100, 'reforge' },
    { 27195, 'Futhark Trousers +1', 'Relic Armor +1', 'Legs', 'shards', 150, 'reforge' },
    { 27371, 'Futhark Boots +1', 'Relic Armor +1', 'Feet', 'shards', 100, 'reforge' },
    { 26741, 'Boii Mask +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26899, 'Boii Lorica +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27053, 'Boii Mufflers +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27238, 'Boii Cuisses +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27412, 'Boii Calligae +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26743, 'Bhikku Crown +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26901, 'Bhikku Cyclas +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27055, 'Bhikku Gloves +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27240, 'Bhikku Hose +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27414, 'Bhikku Gaiters +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26745, 'Ebers Cap +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26903, 'Ebers Bliaut +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27057, 'Ebers Mitts +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27242, 'Ebers Pantaloons +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27416, 'Ebers Duckbills +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26747, 'Wicce Petasos +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26905, 'Wicce Coat +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27059, 'Wicce Gloves +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27244, 'Wicce Chausses +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27418, 'Wicce Sabots +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26749, 'Lethargy Chappel +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26907, 'Lethargy Sayon +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27061, 'Lethargy Gantherots +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27246, 'Lethargy Fuseau +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27420, 'Lethargy Houseaux +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26751, 'Skulker\'s Bonnet +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26909, 'Skulker\'s Vest +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27063, 'Skulker\'s Armlets +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27248, 'Skulker\'s Culottes +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27422, 'Skulker\'s Poulaines +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26753, 'Chevalier\'s Armet +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26911, 'Chevalier\'s Cuirass +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27065, 'Chevalier\'s Gauntlets +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27250, 'Chevalier\'s Cuisses +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27424, 'Chevalier\'s Sabatons +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26755, 'Heathen\'s Burgeonet +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26913, 'Heathen\'s Cuirass +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27067, 'Heathen\'s Gauntlets +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27252, 'Heathen\'s Flanchard +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27426, 'Heathen\'s Sollerets +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26757, 'Nukumi Cabasset +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26915, 'Nukumi Gausape +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27069, 'Nukumi Manoplas +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27254, 'Nukumi Quijotes +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27428, 'Nukumi Ocreae +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26759, 'Fili Calot +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26917, 'Fili Hongreline +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27071, 'Fili Manchettes +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27256, 'Fili Rhingrave +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27430, 'Fili Cothurnes +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26761, 'Amini Gapette +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26919, 'Amini Caban +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27073, 'Amini Glovelettes +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27258, 'Amini Bragues +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27432, 'Amini Bottillons +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26763, 'Kasuga Kabuto +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26921, 'Kasuga Domaru +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27075, 'Kasuga Kote +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27260, 'Kasuga Haidate +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27434, 'Kasuga Sune-Ate +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26765, 'Hattori Zukin +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26923, 'Hattori Ningi +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27077, 'Hattori Tekko +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27262, 'Hattori Hakama +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27436, 'Hattori Kyahan +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26767, 'Peltast\'s Mezail +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26925, 'Peltast\'s Plackart +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27079, 'Peltast\'s Vambraces +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27264, 'Peltast\'s Cuissots +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27438, 'Peltast\'s Schynbalds +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26769, 'Beckoner\'s Horn +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26927, 'Beckoner\'s Doublet +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27081, 'Beckoner\'s Bracers +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27266, 'Beckoner\'s Spats +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27440, 'Beckoner\'s Pigaches +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26771, 'Hashishin Kavuk +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26929, 'Hashishin Mintan +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27083, 'Hashishin Bazubands +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27268, 'Hashishin Tayt +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27442, 'Hashishin Basmak +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26773, 'Chasseur\'s Tricorne +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26931, 'Chasseur\'s Frac +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27085, 'Chasseur\'s Gants +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27270, 'Chasseur\'s Culottes +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27444, 'Chasseur\'s Bottes +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26775, 'Karagoz Cappello +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26933, 'Karagoz Farsetto +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27087, 'Karagoz Guanti +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27272, 'Karagoz Pantaloni +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27446, 'Karagoz Scarpe +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26777, 'Maculele Tiara +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26935, 'Maculele Casaque +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27089, 'Maculele Bangles +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27274, 'Maculele Tights +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27448, 'Maculele Toe Shoes +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26779, 'Arbatel Bonnet +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26937, 'Arbatel Gown +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27091, 'Arbatel Bracers +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27276, 'Arbatel Pants +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27450, 'Arbatel Loafers +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26781, 'Azimuth Hood +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26939, 'Azimuth Coat +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27093, 'Azimuth Gloves +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27278, 'Azimuth Tights +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27452, 'Azimuth Gaiters +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 26783, 'Erilaz Galea +1', 'Empyrean Armor +1', 'Head', 'seals', 150, 'reforge' },
    { 26941, 'Erilaz Surcoat +1', 'Empyrean Armor +1', 'Body', 'seals', 200, 'reforge' },
    { 27095, 'Erilaz Gauntlets +1', 'Empyrean Armor +1', 'Hands', 'seals', 100, 'reforge' },
    { 27280, 'Erilaz Leg Guards +1', 'Empyrean Armor +1', 'Legs', 'seals', 150, 'reforge' },
    { 27454, 'Erilaz Greaves +1', 'Empyrean Armor +1', 'Feet', 'seals', 100, 'reforge' },
    { 23895, 'Pummeler\'s Mask +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23940, 'Pummeler\'s Lorica +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23985, 'Pummeler\'s Mufflers +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24030, 'Pummeler\'s Cuisses +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24075, 'Pummeler\'s Calligae +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23896, 'Anchorite\'s Crown +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23941, 'Anchorite\'s Cyclas +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23986, 'Anchorite\'s Gloves +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24031, 'Anchorite\'s Hose +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24076, 'Anchorite\'s Gaiters +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23897, 'Theophany Cap +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23942, 'Theophany Bliaut +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23987, 'Theophany Mitts +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24032, 'Theophany Pantaloons +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24077, 'Theophany Duckbills +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23898, 'Spaekona\'s Petasos +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23943, 'Spaekona\'s Coat +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23988, 'Spaekona\'s Gloves +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24033, 'Spaekona\'s Tonban +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24078, 'Spaekona\'s Sabots +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23899, 'Atrophy Chapeau +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23944, 'Atrophy Tabard +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23989, 'Atrophy Gloves +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24034, 'Atrophy Tights +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24079, 'Atrophy Boots +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23900, 'Pillager\'s Bonnet +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23945, 'Pillager\'s Vest +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23990, 'Pillager\'s Armlets +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24035, 'Pillager\'s Culottes +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24080, 'Pillager\'s Poulaines +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23901, 'Reverence Coronet +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23946, 'Reverence Surcoat +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23991, 'Reverence Gauntlets +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24036, 'Reverence Breeches +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24081, 'Reverence Leggings +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23902, 'Ignominy Burgeonet +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23947, 'Ignominy Cuirass +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23992, 'Ignominy Finger Gauntlets +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24037, 'Ignominy Flanchard +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24082, 'Ignominy Sollerets +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23903, 'Totemic Helm +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23948, 'Totemic Jackcoat +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23993, 'Totemic Gloves +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24038, 'Totemic Trousers +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24083, 'Totemic Gaiters +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23904, 'Brioso Roundlet +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23949, 'Brioso Justaucorps +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23994, 'Brioso Cuffs +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24039, 'Brioso Cannions +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24084, 'Brioso Slippers +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23905, 'Orion Beret +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23950, 'Orion Jerkin +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23995, 'Orion Bracers +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24040, 'Orion Braccae +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24085, 'Orion Socks +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23906, 'Wakido Kabuto +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23951, 'Wakido Domaru +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23996, 'Wakido Kote +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24041, 'Wakido Haidate +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24086, 'Wakido Sune-Ate +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23907, 'Hachiya Hatsuburi +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23952, 'Hachiya Chainmail +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23997, 'Hachiya Tekko +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24042, 'Hachiya Hakama +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24087, 'Hachiya Kyahan +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23908, 'Vishap Armet +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23953, 'Vishap Mail +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23998, 'Vishap Finger Gauntlets +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24043, 'Vishap Brais +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24088, 'Vishap Greaves +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23909, 'Convoker\'s Horn +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23954, 'Convoker\'s Doublet +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23999, 'Convoker\'s Bracers +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24044, 'Convoker\'s Spats +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24089, 'Convoker\'s Pigaches +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23910, 'Assimilator\'s Keffiyeh +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23955, 'Assimilator\'s Jubbah +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24000, 'Assimilator\'s Bazubands +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24045, 'Assimilator\'s Shalwar +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24090, 'Assimilator\'s Charuqs +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23911, 'Laksamana\'s Tricorne +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23956, 'Laksamana\'s Frac +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24001, 'Laksamana\'s Gants +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24046, 'Laksamana\'s Trews +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24091, 'Laksamana\'s Bottes +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23912, 'Foire Taj +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23957, 'Foire Tobe +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24002, 'Foire Dastanas +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24047, 'Foire Churidars +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24092, 'Foire Babouches +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23913, 'Maxixi Tiara +4 (male)', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23914, 'Maxixi Tiara +4 (female)', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23958, 'Maxixi Casaque +4 (male)', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 23959, 'Maxixi Casaque +4 (female)', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24003, 'Maxixi Bangles +4 (male)', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24004, 'Maxixi Bangles +4 (female)', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24048, 'Maxixi Tights +4 (male)', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24049, 'Maxixi Tights +4 (female)', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24093, 'Maxixi Toe Shoes +4 (male)', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 24094, 'Maxixi Toe Shoes +4 (female)', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23915, 'Academic\'s Mortarboard +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23960, 'Academic\'s Gown +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24005, 'Academic\'s Bracers +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24050, 'Academic\'s Pants +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24095, 'Academic\'s Loafers +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23916, 'Geomancy Galero +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23961, 'Geomancy Tunic +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24006, 'Geomancy Mitaines +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24051, 'Geomancy Pants +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24096, 'Geomancy Sandals +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23918, 'Agoge Mask +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23963, 'Agoge Lorica +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24008, 'Agoge Mufflers +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24053, 'Agoge Cuisses +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24098, 'Agoge Calligae +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23919, 'Hesychast\'s Crown +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23964, 'Hesychast\'s Cyclas +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24009, 'Hesychast\'s Gloves +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24054, 'Hesychast\'s Hose +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24099, 'Hesychast\'s Gaiters +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23920, 'Piety Cap +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23965, 'Piety Bliaut +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24010, 'Piety Mitts +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24055, 'Piety Pantaloons +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24100, 'Piety Duckbills +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23921, 'Archmage\'s Petasos +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23966, 'Archmage\'s Coat +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24011, 'Archmage\'s Gloves +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24056, 'Archmage\'s Tonban +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24101, 'Archmage\'s Sabots +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23922, 'Vitiation Chapeau +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23967, 'Vitiation Tabard +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24012, 'Vitiation Gloves +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24057, 'Vitiation Tights +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24102, 'Vitiation Boots +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23923, 'Plunderer\'s Bonnet +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23968, 'Plunderer\'s Vest +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24013, 'Plunderer\'s Armlets +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24058, 'Plunderer\'s Culottes +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24103, 'Plunderer\'s Poulaines +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23924, 'Caballarius Coronet +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23969, 'Caballarius Surcoat +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24014, 'Caballarius Gauntlets +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24059, 'Caballarius Breeches +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24104, 'Caballarius Leggings +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23925, 'Fallen\'s Burgeonet +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23970, 'Fallen\'s Cuirass +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24015, 'Fallen\'s Finger Gauntlets +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24060, 'Fallen\'s Flanchard +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24105, 'Fallen\'s Sollerets +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23926, 'Ankusa Helm +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23971, 'Ankusa Jackcoat +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24016, 'Ankusa Gloves +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24061, 'Ankusa Trousers +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24106, 'Ankusa Gaiters +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23927, 'Bihu Roundlet +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23972, 'Bihu Justaucorps +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24017, 'Bihu Cuffs +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24062, 'Bihu Cannions +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24107, 'Bihu Slippers +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23928, 'Arcadian Beret +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23973, 'Arcadian Jerkin +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24018, 'Arcadian Bracers +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24063, 'Arcadian Braccae +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24108, 'Arcadian Socks +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23929, 'Sakonji Kabuto +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23974, 'Sakonji Domaru +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24019, 'Sakonji Kote +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24064, 'Sakonji Haidate +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24109, 'Sakonji Sune-Ate +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23930, 'Mochizuki Hatsuburi +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23975, 'Mochizuki Chainmail +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24020, 'Mochizuki Tekko +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24065, 'Mochizuki Hakama +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24110, 'Mochizuki Kyahan +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23931, 'Pteroslaver Armet +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23976, 'Pteroslaver Mail +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24021, 'Pteroslaver Finger Gauntlets +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24066, 'Pteroslaver Brais +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24111, 'Pteroslaver Greaves +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23932, 'Glyphic Horn +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23977, 'Glyphic Doublet +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24022, 'Glyphic Bracers +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24067, 'Glyphic Spats +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24112, 'Glyphic Pigaches +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23933, 'Luhlaza Keffiyeh +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23978, 'Luhlaza Jubbah +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24023, 'Luhlaza Bazubands +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24068, 'Luhlaza Shalwar +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24113, 'Luhlaza Charuqs +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23934, 'Lanun Tricorne +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23979, 'Lanun Frac +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24024, 'Lanun Gants +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24069, 'Lanun Trews +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24114, 'Lanun Bottes +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23935, 'Pitre Taj +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23980, 'Pitre Tobe +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24025, 'Pitre Dastanas +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24070, 'Pitre Churidars +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24115, 'Pitre Babouches +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23936, 'Horos Tiara +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23981, 'Horos Casaque +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24026, 'Horos Bangles +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24071, 'Horos Tights +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24116, 'Horos Toe Shoes +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23937, 'Pedagogy Mortarboard +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23982, 'Pedagogy Gown +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24027, 'Pedagogy Bracers +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24072, 'Pedagogy Pants +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24117, 'Pedagogy Loafers +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23938, 'Bagua Galero +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23983, 'Bagua Tunic +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24028, 'Bagua Mitaines +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24073, 'Bagua Pants +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24118, 'Bagua Sandals +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23420, 'Boii Mask +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23487, 'Boii Lorica +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23554, 'Boii Mufflers +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23621, 'Boii Cuisses +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23688, 'Boii Calligae +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23421, 'Bhikku Crown +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23488, 'Bhikku Cyclas +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23555, 'Bhikku Gloves +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23622, 'Bhikku Hose +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23689, 'Bhikku Gaiters +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23422, 'Ebers Cap +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23489, 'Ebers Bliaut +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23556, 'Ebers Mitts +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23623, 'Ebers Pantaloons +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23690, 'Ebers Duckbills +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23423, 'Wicce Petasos +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23490, 'Wicce Coat +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23557, 'Wicce Gloves +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23624, 'Wicce Chausses +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23691, 'Wicce Sabots +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23424, 'Lethargy Chappel +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23491, 'Lethargy Sayon +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23558, 'Lethargy Gantherots +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23625, 'Lethargy Fuseau +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23692, 'Lethargy Houseaux +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23425, 'Skulker\'s Bonnet +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23492, 'Skulker\'s Vest +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23559, 'Skulker\'s Armlets +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23626, 'Skulker\'s Culottes +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23693, 'Skulker\'s Poulaines +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23426, 'Chevalier\'s Armet +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23493, 'Chevalier\'s Cuirass +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23560, 'Chevalier\'s Gauntlets +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23627, 'Chevalier\'s Cuisses +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23694, 'Chevalier\'s Sabatons +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23427, 'Heathen\'s Burgeonet +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23494, 'Heathen\'s Cuirass +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23561, 'Heathen\'s Gauntlets +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23628, 'Heathen\'s Flanchard +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23695, 'Heathen\'s Sollerets +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23428, 'Nukumi Cabasset +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23495, 'Nukumi Gausape +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23562, 'Nukumi Manoplas +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23629, 'Nukumi Quijotes +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23696, 'Nukumi Ocreae +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23429, 'Fili Calot +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23496, 'Fili Hongreline +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23563, 'Fili Manchettes +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23630, 'Fili Rhingrave +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23697, 'Fili Cothurnes +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23430, 'Amini Gapette +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23497, 'Amini Caban +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23564, 'Amini Glovelettes +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23631, 'Amini Bragues +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23698, 'Amini Bottillons +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23431, 'Kasuga Kabuto +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23498, 'Kasuga Domaru +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23565, 'Kasuga Kote +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23632, 'Kasuga Haidate +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23699, 'Kasuga Sune-Ate +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23432, 'Hattori Zukin +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23499, 'Hattori Ningi +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23566, 'Hattori Tekko +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23633, 'Hattori Hakama +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23700, 'Hattori Kyahan +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23433, 'Peltast\'s Mezail +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23500, 'Peltast\'s Plackart +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23567, 'Peltast\'s Vambraces +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23634, 'Peltast\'s Cuissots +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23701, 'Peltast\'s Schynbalds +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23434, 'Beckoner\'s Horn +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23501, 'Beckoner\'s Doublet +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23568, 'Beckoner\'s Bracers +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23635, 'Beckoner\'s Spats +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23702, 'Beckoner\'s Pigaches +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23435, 'Hashishin Kavuk +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23502, 'Hashishin Mintan +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23569, 'Hashishin Bazubands +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23636, 'Hashishin Tayt +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23703, 'Hashishin Basmak +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23436, 'Chasseur\'s Tricorne +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23503, 'Chasseur\'s Frac +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23570, 'Chasseur\'s Gants +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23637, 'Chasseur\'s Culottes +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23704, 'Chasseur\'s Bottes +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23437, 'Karagoz Cappello +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23504, 'Karagoz Farsetto +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23571, 'Karagoz Guanti +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23638, 'Karagoz Pantaloni +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23705, 'Karagoz Scarpe +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23438, 'Maculele Tiara +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23505, 'Maculele Casaque +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23572, 'Maculele Bangles +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23639, 'Maculele Tights +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23706, 'Maculele Toe Shoes +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23439, 'Arbatel Bonnet +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23506, 'Arbatel Gown +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23573, 'Arbatel Bracers +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23640, 'Arbatel Pants +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23707, 'Arbatel Loafers +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23440, 'Azimuth Hood +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23507, 'Azimuth Coat +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23574, 'Azimuth Gloves +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23641, 'Azimuth Tights +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23708, 'Azimuth Gaiters +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 23917, 'Runeist Bandeau +4', 'Artifact Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23962, 'Runeist Coat +4', 'Artifact Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24007, 'Runeist Mitons +4', 'Artifact Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24052, 'Runeist Trousers +4', 'Artifact Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24097, 'Runeist Bottes +4', 'Artifact Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23939, 'Futhark Bandeau +4', 'Relic Armor +4', 'Head', 'units', 150, 'limbus' },
    { 23984, 'Futhark Coat +4', 'Relic Armor +4', 'Body', 'units', 200, 'limbus' },
    { 24029, 'Futhark Mitons +4', 'Relic Armor +4', 'Hands', 'units', 100, 'limbus' },
    { 24074, 'Futhark Trousers +4', 'Relic Armor +4', 'Legs', 'units', 150, 'limbus' },
    { 24119, 'Futhark Boots +4', 'Relic Armor +4', 'Feet', 'units', 100, 'limbus' },
    { 23441, 'Erilaz Galea +3', 'Empyrean Armor +3', 'Head', 'galli', 150, 'sortie' },
    { 23508, 'Erilaz Surcoat +3', 'Empyrean Armor +3', 'Body', 'galli', 200, 'sortie' },
    { 23575, 'Erilaz Gauntlets +3', 'Empyrean Armor +3', 'Hands', 'galli', 100, 'sortie' },
    { 23642, 'Erilaz Leg Guards +3', 'Empyrean Armor +3', 'Legs', 'galli', 150, 'sortie' },
    { 23709, 'Erilaz Greaves +3', 'Empyrean Armor +3', 'Feet', 'galli', 100, 'sortie' },
    { 27785, 'Karieyh Morion', 'Starter Armor', 'Head', 'impri', 30, 'reive' },
    { 27925, 'Karieyh Haubert', 'Starter Armor', 'Body', 'impri', 40, 'reive' },
    { 28065, 'Karieyh Moufles', 'Starter Armor', 'Hands', 'impri', 20, 'reive' },
    { 28205, 'Karieyh Brayettes', 'Starter Armor', 'Legs', 'impri', 30, 'reive' },
    { 28345, 'Karieyh Sollerets', 'Starter Armor', 'Feet', 'impri', 20, 'reive' },
    { 27784, 'Thurandaut Chapeau', 'Starter Armor', 'Head', 'impri', 30, 'reive' },
    { 27924, 'Thurandaut Tabard', 'Starter Armor', 'Body', 'impri', 40, 'reive' },
    { 28064, 'Thurandaut Gloves', 'Starter Armor', 'Hands', 'impri', 20, 'reive' },
    { 28204, 'Thurandaut Tights', 'Starter Armor', 'Legs', 'impri', 30, 'reive' },
    { 28344, 'Thurandaut Boots', 'Starter Armor', 'Feet', 'impri', 20, 'reive' },
    { 27782, 'Orvail Corona', 'Starter Armor', 'Head', 'impri', 30, 'reive' },
    { 27922, 'Orvail Robe', 'Starter Armor', 'Body', 'impri', 40, 'reive' },
    { 28061, 'Orvail Cuffs', 'Starter Armor', 'Hands', 'impri', 20, 'reive' },
    { 28203, 'Orvail Pants', 'Starter Armor', 'Legs', 'impri', 30, 'reive' },
    { 28342, 'Orvail Souliers', 'Starter Armor', 'Feet', 'impri', 20, 'reive' },
    { 27761, 'Gorney Morion', 'Starter Armor', 'Head', 'impri', 30, 'reive' },
    { 27907, 'Gorney Haubert', 'Starter Armor', 'Body', 'impri', 40, 'reive' },
    { 28046, 'Gorney Moufles', 'Starter Armor', 'Hands', 'impri', 20, 'reive' },
    { 28188, 'Gorney Brayettes', 'Starter Armor', 'Legs', 'impri', 30, 'reive' },
    { 28327, 'Gorney Sollerets', 'Starter Armor', 'Feet', 'impri', 20, 'reive' },
    { 27762, 'Shneddick Chapeau', 'Starter Armor', 'Head', 'impri', 30, 'reive' },
    { 27908, 'Shneddick Tabard', 'Starter Armor', 'Body', 'impri', 40, 'reive' },
    { 28047, 'Shneddick Gloves', 'Starter Armor', 'Hands', 'impri', 20, 'reive' },
    { 28189, 'Shneddick Tights', 'Starter Armor', 'Legs', 'impri', 30, 'reive' },
    { 28328, 'Shneddick Boots', 'Starter Armor', 'Feet', 'impri', 20, 'reive' },
    { 27763, 'Weatherspoon Corona', 'Starter Armor', 'Head', 'impri', 30, 'reive' },
    { 27909, 'Weatherspoon Robe', 'Starter Armor', 'Body', 'impri', 40, 'reive' },
    { 28048, 'Weatherspoon Cuffs', 'Starter Armor', 'Hands', 'impri', 20, 'reive' },
    { 28190, 'Weatherspoon Pants', 'Starter Armor', 'Legs', 'impri', 30, 'reive' },
    { 28329, 'Weatherspoon Souliers', 'Starter Armor', 'Feet', 'impri', 20, 'reive' },
    { 27752, 'Karieyh Morion +1', 'Starter Armor +1', 'Head', 'impri', 50, 'reive' },
    { 27895, 'Karieyh Haubert +1', 'Starter Armor +1', 'Body', 'impri', 65, 'reive' },
    { 28042, 'Karieyh Moufles +1', 'Starter Armor +1', 'Hands', 'impri', 30, 'reive' },
    { 28182, 'Karieyh Brayettes +1', 'Starter Armor +1', 'Legs', 'impri', 50, 'reive' },
    { 28320, 'Karieyh Sollerets +1', 'Starter Armor +1', 'Feet', 'impri', 30, 'reive' },
    { 27753, 'Thurandaut Chapeau +1', 'Starter Armor +1', 'Head', 'impri', 50, 'reive' },
    { 27896, 'Thurandaut Tabard +1', 'Starter Armor +1', 'Body', 'impri', 65, 'reive' },
    { 28043, 'Thurandaut Gloves +1', 'Starter Armor +1', 'Hands', 'impri', 30, 'reive' },
    { 28183, 'Thurandaut Tights +1', 'Starter Armor +1', 'Legs', 'impri', 50, 'reive' },
    { 28321, 'Thurandaut Boots +1', 'Starter Armor +1', 'Feet', 'impri', 30, 'reive' },
    { 27754, 'Orvail Corona +1', 'Starter Armor +1', 'Head', 'impri', 50, 'reive' },
    { 27897, 'Orvail Robe +1', 'Starter Armor +1', 'Body', 'impri', 65, 'reive' },
    { 28044, 'Orvail Cuffs +1', 'Starter Armor +1', 'Hands', 'impri', 30, 'reive' },
    { 28184, 'Orvail Pants +1', 'Starter Armor +1', 'Legs', 'impri', 50, 'reive' },
    { 28322, 'Orvail Souliers +1', 'Starter Armor +1', 'Feet', 'impri', 30, 'reive' },
    { 27711, 'Gorney Morion +1', 'Starter Armor +1', 'Head', 'impri', 50, 'reive' },
    { 27863, 'Gorney Haubert +1', 'Starter Armor +1', 'Body', 'impri', 65, 'reive' },
    { 28010, 'Gorney Moufles +1', 'Starter Armor +1', 'Hands', 'impri', 30, 'reive' },
    { 28152, 'Gorney Brayettes +1', 'Starter Armor +1', 'Legs', 'impri', 50, 'reive' },
    { 28289, 'Gorney Sollerets +1', 'Starter Armor +1', 'Feet', 'impri', 30, 'reive' },
    { 27712, 'Shneddick Chapeau +1', 'Starter Armor +1', 'Head', 'impri', 50, 'reive' },
    { 27864, 'Shneddick Tabard +1', 'Starter Armor +1', 'Body', 'impri', 65, 'reive' },
    { 28011, 'Shneddick Gloves +1', 'Starter Armor +1', 'Hands', 'impri', 30, 'reive' },
    { 28153, 'Shneddick Tights +1', 'Starter Armor +1', 'Legs', 'impri', 50, 'reive' },
    { 28290, 'Shneddick Boots +1', 'Starter Armor +1', 'Feet', 'impri', 30, 'reive' },
    { 27713, 'Weatherspoon Corona +1', 'Starter Armor +1', 'Head', 'impri', 50, 'reive' },
    { 27865, 'Weatherspoon Robe +1', 'Starter Armor +1', 'Body', 'impri', 65, 'reive' },
    { 28012, 'Weatherspoon Cuffs +1', 'Starter Armor +1', 'Hands', 'impri', 30, 'reive' },
    { 28154, 'Weatherspoon Pants +1', 'Starter Armor +1', 'Legs', 'impri', 50, 'reive' },
    { 28291, 'Weatherspoon Souliers +1', 'Starter Armor +1', 'Feet', 'impri', 30, 'reive' },
    { 20531, 'Homestead Cesti', 'Starter Weapons', 'Hand-to-Hand', 'impri', 25, 'reive' },
    { 20617, 'Homestead Dagger', 'Starter Weapons', 'Dagger', 'impri', 25, 'reive' },
    { 20719, 'Homestead Blade', 'Starter Weapons', 'Sword', 'impri', 25, 'reive' },
    { 20810, 'Homestead Axe', 'Starter Weapons', 'Axe', 'impri', 25, 'reive' },
    { 20947, 'Homestead Lance', 'Starter Weapons', 'Polearm', 'impri', 25, 'reive' },
    { 21109, 'Homestead Wand', 'Starter Weapons', 'Club', 'impri', 25, 'reive' },
    { 21171, 'Homestead Staff', 'Starter Weapons', 'Staff', 'impri', 25, 'reive' },
    { 21226, 'Homestead Bow', 'Starter Weapons', 'Archery', 'impri', 25, 'reive' },
    { 21275, 'Homestead Gun', 'Starter Weapons', 'Marksmanship', 'impri', 25, 'reive' },
    { 27624, 'Homestead Shield', 'Starter Weapons', 'Shield', 'impri', 25, 'reive' },
    { 25574, 'Sulevia\'s Mask +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25790, 'Sulevia\'s Platemail +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25828, 'Sulevia\'s Gauntlets +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25879, 'Sulevia\'s Cuisses +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25946, 'Sulevia\'s Leggings +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 25569, 'Flamma Zucchetto +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25797, 'Flamma Korazin +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25835, 'Flamma Manopolas +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25886, 'Flamma Dirs +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25953, 'Flamma Gambieras +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 25576, 'Hizamaru Somen +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25792, 'Hizamaru Haramaki +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25830, 'Hizamaru Kote +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25881, 'Hizamaru Hizayoroi +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25948, 'Hizamaru Sune-Ate +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 25570, 'Mummu Bonnet +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25798, 'Mummu Jacket +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25836, 'Mummu Wrists +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25887, 'Mummu Kecks +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25954, 'Mummu Gamashes +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 25575, 'Meghanada Visor +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25791, 'Meghanada Cuirie +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25829, 'Meghanada Gloves +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25880, 'Meghanada Chausses +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25947, 'Meghanada Jambeaux +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 25573, 'Tali\'ah Turban +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25796, 'Tali\'ah Manteel +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25834, 'Tali\'ah Gages +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25885, 'Tali\'ah Seraweels +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25952, 'Tali\'ah Crackows +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 25572, 'Ayanmo Zucchetto +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25795, 'Ayanmo Corazza +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25833, 'Ayanmo Manopolas +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25884, 'Ayanmo Cosciales +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25951, 'Ayanmo Gambieras +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 25571, 'Mallquis Chapeau +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25799, 'Mallquis Saio +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25837, 'Mallquis Cuffs +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25888, 'Mallquis Trews +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25955, 'Mallquis Clogs +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 25578, 'Jhakri Coronal +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25794, 'Jhakri Robe +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25832, 'Jhakri Cuffs +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25883, 'Jhakri Slops +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25950, 'Jhakri Pigaches +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 25577, 'Inyanga Tiara +2', 'Armor', 'Head', 'gallant', 75, 'hard' },
    { 25793, 'Inyanga Jubbah +2', 'Armor', 'Body', 'gallant', 100, 'hard' },
    { 25831, 'Inyanga Dastanas +2', 'Armor', 'Hands', 'gallant', 50, 'hard' },
    { 25882, 'Inyanga Shalwar +2', 'Armor', 'Legs', 'gallant', 75, 'hard' },
    { 25949, 'Inyanga Crackows +2', 'Armor', 'Feet', 'gallant', 50, 'hard' },
    { 21519, 'Karambit', 'Weapons', 'Hand-to-Hand', 'hall', 300, 'ambuscade' },
    { 21565, 'Tauret', 'Weapons', 'Dagger', 'hall', 300, 'ambuscade' },
    { 21621, 'Naegling', 'Weapons', 'Sword', 'hall', 300, 'ambuscade' },
    { 21674, 'Nandaka', 'Weapons', 'Great Sword', 'hall', 300, 'ambuscade' },
    { 21722, 'Dolichenus', 'Weapons', 'Axe', 'hall', 300, 'ambuscade' },
    { 21779, 'Lycurgos', 'Weapons', 'Great Axe', 'hall', 300, 'ambuscade' },
    { 21830, 'Drepanum', 'Weapons', 'Scythe', 'hall', 300, 'ambuscade' },
    { 21883, 'Shining One', 'Weapons', 'Polearm', 'hall', 300, 'ambuscade' },
    { 21922, 'Gokotai', 'Weapons', 'Katana', 'hall', 300, 'ambuscade' },
    { 21975, 'Hachimonji', 'Weapons', 'Great Katana', 'hall', 300, 'ambuscade' },
    { 22031, 'Maxentius', 'Weapons', 'Club', 'hall', 300, 'ambuscade' },
    { 22086, 'Xoanon', 'Weapons', 'Staff', 'hall', 300, 'ambuscade' },
    { 22107, 'Ullr', 'Weapons', 'Archery', 'hall', 300, 'ambuscade' },
    { 22218, 'Khonsu', 'Weapons', 'Grip', 'hall', 300, 'ambuscade' },
    { 26246, 'Cichol\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26247, 'Segomo\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26248, 'Alaunus\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26249, 'Taranus\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26250, 'Sucellos\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26251, 'Toutatis\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26252, 'Rudianos\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26253, 'Ankou\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26254, 'Artio\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26255, 'Intarabus\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26256, 'Belenus\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26257, 'Smertrios\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26258, 'Andartia\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26259, 'Brigantia\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26260, 'Campestres\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26261, 'Rosmerta\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26262, 'Camulus\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26263, 'Visucius\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26264, 'Senuna\'s Mantle', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26265, 'Lugh\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26266, 'Nantosuelta\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 26267, 'Ogma\'s Cape', 'Capes', 'Back', 'hall', 100, 'ambuscade' },
    { 25614, 'Adhemar Bonnet +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 25687, 'Adhemar Jacket +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27118, 'Adhemar Wristbands +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27303, 'Adhemar Kecks +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27474, 'Adhemar Gamashes +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 25616, 'Amalric Coif +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 25689, 'Amalric Doublet +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27120, 'Amalric Gages +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27305, 'Amalric Slops +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27476, 'Amalric Nails +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 26677, 'Apogee Crown +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 26853, 'Apogee Dalmatica +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27029, 'Apogee Mitts +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27205, 'Apogee Slacks +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27381, 'Apogee Pumps +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 26673, 'Argosy Celata +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 26849, 'Argosy Hauberk +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27025, 'Argosy Mufflers +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27201, 'Argosy Breeches +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27377, 'Argosy Sollerets +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 26679, 'Carmine Mask +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 26855, 'Carmine Scale Mail +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27031, 'Carmine Finger Gauntlets +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27207, 'Carmine Cuisses +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27383, 'Carmine Greaves +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 25610, 'Emicho Coronet +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 25683, 'Emicho Haubert +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27114, 'Emicho Gauntlets +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27299, 'Emicho Hose +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27470, 'Emicho Gambieras +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 25618, 'Kaykaus Mitra +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 25691, 'Kaykaus Bliaut +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27122, 'Kaykaus Cuffs +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27307, 'Kaykaus Tights +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27478, 'Kaykaus Boots +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 26669, 'Lustratio Cap +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 26845, 'Lustratio Harness +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27021, 'Lustratio Mittens +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27197, 'Lustratio Subligar +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27373, 'Lustratio Leggings +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 26675, 'Rao Kabuto +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 26851, 'Rao Togi +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27027, 'Rao Kote +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27203, 'Rao Haidate +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27379, 'Rao Sune-Ate +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 25612, 'Ryuo Somen +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 25685, 'Ryuo Domaru +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27116, 'Ryuo Tekko +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27301, 'Ryuo Hakama +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27472, 'Ryuo Sune-Ate +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 26671, 'Souveran Schaller +1', 'Abjuration Armor', 'Head', 'silt', 200, 'escha' },
    { 26847, 'Souveran Cuirass +1', 'Abjuration Armor', 'Body', 'silt', 300, 'escha' },
    { 27023, 'Souveran Handschuhs +1', 'Abjuration Armor', 'Hands', 'silt', 150, 'escha' },
    { 27199, 'Souveran Diechlings +1', 'Abjuration Armor', 'Legs', 'silt', 200, 'escha' },
    { 27375, 'Souveran Schuhs +1', 'Abjuration Armor', 'Feet', 'silt', 150, 'escha' },
    { 25640, 'Odyssean Helm', 'Reisenjima Armor', 'Head', 'silt', 100, 'escha' },
    { 25716, 'Odyssean Chestplate', 'Reisenjima Armor', 'Body', 'silt', 150, 'escha' },
    { 25840, 'Odyssean Cuisses', 'Reisenjima Armor', 'Legs', 'silt', 100, 'escha' },
    { 27138, 'Odyssean Gauntlets', 'Reisenjima Armor', 'Hands', 'silt', 75, 'escha' },
    { 27494, 'Odyssean Greaves', 'Reisenjima Armor', 'Feet', 'silt', 75, 'escha' },
    { 25641, 'Valorous Mask', 'Reisenjima Armor', 'Head', 'silt', 100, 'escha' },
    { 25717, 'Valorous Mail', 'Reisenjima Armor', 'Body', 'silt', 150, 'escha' },
    { 25841, 'Valorous Hose', 'Reisenjima Armor', 'Legs', 'silt', 100, 'escha' },
    { 27139, 'Valorous Mitts', 'Reisenjima Armor', 'Hands', 'silt', 75, 'escha' },
    { 27495, 'Valorous Greaves', 'Reisenjima Armor', 'Feet', 'silt', 75, 'escha' },
    { 25642, 'Herculean Helm', 'Reisenjima Armor', 'Head', 'silt', 100, 'escha' },
    { 25718, 'Herculean Vest', 'Reisenjima Armor', 'Body', 'silt', 150, 'escha' },
    { 25842, 'Herculean Trousers', 'Reisenjima Armor', 'Legs', 'silt', 100, 'escha' },
    { 27140, 'Herculean Gloves', 'Reisenjima Armor', 'Hands', 'silt', 75, 'escha' },
    { 27496, 'Herculean Boots', 'Reisenjima Armor', 'Feet', 'silt', 75, 'escha' },
    { 25643, 'Merlinic Hood', 'Reisenjima Armor', 'Head', 'silt', 100, 'escha' },
    { 25719, 'Merlinic Jubbah', 'Reisenjima Armor', 'Body', 'silt', 150, 'escha' },
    { 25843, 'Merlinic Shalwar', 'Reisenjima Armor', 'Legs', 'silt', 100, 'escha' },
    { 27141, 'Merlinic Dastanas', 'Reisenjima Armor', 'Hands', 'silt', 75, 'escha' },
    { 27497, 'Merlinic Crackows', 'Reisenjima Armor', 'Feet', 'silt', 75, 'escha' },
    { 25644, 'Chironic Hat', 'Reisenjima Armor', 'Head', 'silt', 100, 'escha' },
    { 25720, 'Chironic Doublet', 'Reisenjima Armor', 'Body', 'silt', 150, 'escha' },
    { 25844, 'Chironic Hose', 'Reisenjima Armor', 'Legs', 'silt', 100, 'escha' },
    { 27142, 'Chironic Gloves', 'Reisenjima Armor', 'Hands', 'silt', 75, 'escha' },
    { 27498, 'Chironic Slippers', 'Reisenjima Armor', 'Feet', 'silt', 75, 'escha' },
    { 23710, 'Volte Beret', 'Volte Armor', 'Head', 'bills', 200, 'dynamis' },
    { 23711, 'Volte Tiara', 'Volte Armor', 'Head', 'bills', 200, 'dynamis' },
    { 23712, 'Volte Salade', 'Volte Armor', 'Head', 'bills', 200, 'dynamis' },
    { 23713, 'Volte Cap', 'Volte Armor', 'Head', 'bills', 200, 'dynamis' },
    { 23714, 'Volte Doublet', 'Volte Armor', 'Body', 'bills', 300, 'dynamis' },
    { 23715, 'Volte Harness', 'Volte Armor', 'Body', 'bills', 300, 'dynamis' },
    { 23716, 'Volte Haubert', 'Volte Armor', 'Body', 'bills', 300, 'dynamis' },
    { 23717, 'Volte Jupon', 'Volte Armor', 'Body', 'bills', 300, 'dynamis' },
    { 23718, 'Volte Gloves', 'Volte Armor', 'Hands', 'bills', 150, 'dynamis' },
    { 23719, 'Volte Mittens', 'Volte Armor', 'Hands', 'bills', 150, 'dynamis' },
    { 23720, 'Volte Moufles', 'Volte Armor', 'Hands', 'bills', 150, 'dynamis' },
    { 23721, 'Volte Bracers', 'Volte Armor', 'Hands', 'bills', 150, 'dynamis' },
    { 23722, 'Volte Brais', 'Volte Armor', 'Legs', 'bills', 200, 'dynamis' },
    { 23723, 'Volte Tights', 'Volte Armor', 'Legs', 'bills', 200, 'dynamis' },
    { 23724, 'Volte Brayettes', 'Volte Armor', 'Legs', 'bills', 200, 'dynamis' },
    { 23725, 'Volte Hose', 'Volte Armor', 'Legs', 'bills', 200, 'dynamis' },
    { 23726, 'Volte Gaiters', 'Volte Armor', 'Feet', 'bills', 150, 'dynamis' },
    { 23727, 'Volte Spats', 'Volte Armor', 'Feet', 'bills', 150, 'dynamis' },
    { 23728, 'Volte Sollerets', 'Volte Armor', 'Feet', 'bills', 150, 'dynamis' },
    { 23729, 'Volte Boots', 'Volte Armor', 'Feet', 'bills', 150, 'dynamis' },
    { 25552, 'Kendatsuba Jinpachi +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26528, 'Kendatsuba Samue +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25979, 'Kendatsuba Tekko +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25892, 'Kendatsuba Hakama +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25959, 'Kendatsuba Sune-Ate +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 25550, 'Oshosi Mask +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26526, 'Oshosi Vest +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25977, 'Oshosi Gloves +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25890, 'Oshosi Trousers +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25957, 'Oshosi Leggings +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 25556, 'Ratri Sallet +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26532, 'Ratri Breastplate +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25983, 'Ratri Gadlings +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25896, 'Ratri Cuisses +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25963, 'Ratri Sollerets +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 25554, 'Ea Hat +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26530, 'Ea Houppelande +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25981, 'Ea Cuffs +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25894, 'Ea Slops +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25961, 'Ea Pigaches +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 25568, 'Turms Cap +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26544, 'Turms Harness +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25995, 'Turms Mittens +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25908, 'Turms Subligar +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25975, 'Turms Leggings +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 25562, 'Mousai Turban +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26538, 'Mousai Manteel +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25989, 'Mousai Gages +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25902, 'Mousai Seraweels +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25969, 'Mousai Crackows +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 25566, 'Baayami Hat +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26542, 'Baayami Robe +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25993, 'Baayami Cuffs +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25906, 'Baayami Slops +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25973, 'Baayami Sabots +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 25558, 'Arke Zuchetto +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26534, 'Arke Corazza +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25985, 'Arke Manopolas +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25898, 'Arke Cosciales +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25965, 'Arke Gambieras +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 25564, 'Heyoka Cap +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26540, 'Heyoka Harness +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25991, 'Heyoka Mittens +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25904, 'Heyoka Subligar +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25971, 'Heyoka Leggings +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 25560, 'Pinga Crown +1', 'Crafted Armor', 'Head', 'omen', 200, 'omen' },
    { 26536, 'Pinga Tunic +1', 'Crafted Armor', 'Body', 'omen', 300, 'omen' },
    { 25987, 'Pinga Mittens +1', 'Crafted Armor', 'Hands', 'omen', 150, 'omen' },
    { 25900, 'Pinga Pants +1', 'Crafted Armor', 'Legs', 'omen', 200, 'omen' },
    { 25967, 'Pinga Pumps +1', 'Crafted Armor', 'Feet', 'omen', 150, 'omen' },
    { 26791, 'Eschite Helm', 'Zi\'Tah Armor', 'Head', 'silt', 100, 'escha' },
    { 26947, 'Eschite Breastplate', 'Zi\'Tah Armor', 'Body', 'silt', 150, 'escha' },
    { 27097, 'Eschite Gauntlets', 'Zi\'Tah Armor', 'Hands', 'silt', 75, 'escha' },
    { 27282, 'Eschite Cuisses', 'Zi\'Tah Armor', 'Legs', 'silt', 100, 'escha' },
    { 27457, 'Eschite Greaves', 'Zi\'Tah Armor', 'Feet', 'silt', 75, 'escha' },
    { 26792, 'Despair Helm', 'Zi\'Tah Armor', 'Head', 'silt', 100, 'escha' },
    { 26948, 'Despair Mail', 'Zi\'Tah Armor', 'Body', 'silt', 150, 'escha' },
    { 27098, 'Despair Finger Gauntlets', 'Zi\'Tah Armor', 'Hands', 'silt', 75, 'escha' },
    { 27283, 'Despair Cuisses', 'Zi\'Tah Armor', 'Legs', 'silt', 100, 'escha' },
    { 27458, 'Despair Greaves', 'Zi\'Tah Armor', 'Feet', 'silt', 75, 'escha' },
    { 26793, 'Naga Somen', 'Zi\'Tah Armor', 'Head', 'silt', 100, 'escha' },
    { 26949, 'Naga Samue', 'Zi\'Tah Armor', 'Body', 'silt', 150, 'escha' },
    { 27099, 'Naga Tekko', 'Zi\'Tah Armor', 'Hands', 'silt', 75, 'escha' },
    { 27284, 'Naga Hakama', 'Zi\'Tah Armor', 'Legs', 'silt', 100, 'escha' },
    { 27459, 'Naga Kyahan', 'Zi\'Tah Armor', 'Feet', 'silt', 75, 'escha' },
    { 26794, 'Rawhide Mask', 'Zi\'Tah Armor', 'Head', 'silt', 100, 'escha' },
    { 26950, 'Rawhide Vest', 'Zi\'Tah Armor', 'Body', 'silt', 150, 'escha' },
    { 27100, 'Rawhide Gloves', 'Zi\'Tah Armor', 'Hands', 'silt', 75, 'escha' },
    { 27285, 'Rawhide Trousers', 'Zi\'Tah Armor', 'Legs', 'silt', 100, 'escha' },
    { 27460, 'Rawhide Boots', 'Zi\'Tah Armor', 'Feet', 'silt', 75, 'escha' },
    { 26795, 'Pursuer\'s Beret', 'Zi\'Tah Armor', 'Head', 'silt', 100, 'escha' },
    { 26951, 'Pursuer\'s Doublet', 'Zi\'Tah Armor', 'Body', 'silt', 150, 'escha' },
    { 27101, 'Pursuer\'s Cuffs', 'Zi\'Tah Armor', 'Hands', 'silt', 75, 'escha' },
    { 27286, 'Pursuer\'s Pants', 'Zi\'Tah Armor', 'Legs', 'silt', 100, 'escha' },
    { 27461, 'Pursuer\'s Gaiters', 'Zi\'Tah Armor', 'Feet', 'silt', 75, 'escha' },
    { 26796, 'Psycloth Tiara', 'Zi\'Tah Armor', 'Head', 'silt', 100, 'escha' },
    { 26952, 'Psycloth Vest', 'Zi\'Tah Armor', 'Body', 'silt', 150, 'escha' },
    { 27102, 'Psycloth Manillas', 'Zi\'Tah Armor', 'Hands', 'silt', 75, 'escha' },
    { 27287, 'Psycloth Lappas', 'Zi\'Tah Armor', 'Legs', 'silt', 100, 'escha' },
    { 27462, 'Psycloth Boots', 'Zi\'Tah Armor', 'Feet', 'silt', 75, 'escha' },
    { 26797, 'Vanya Hood', 'Zi\'Tah Armor', 'Head', 'silt', 100, 'escha' },
    { 26953, 'Vanya Robe', 'Zi\'Tah Armor', 'Body', 'silt', 150, 'escha' },
    { 27103, 'Vanya Cuffs', 'Zi\'Tah Armor', 'Hands', 'silt', 75, 'escha' },
    { 27288, 'Vanya Slops', 'Zi\'Tah Armor', 'Legs', 'silt', 100, 'escha' },
    { 27463, 'Vanya Clogs', 'Zi\'Tah Armor', 'Feet', 'silt', 75, 'escha' },
    { 23732, 'Malignance Chapeau', 'Malignance Armor', 'Head', 'medals', 250, 'battle' },
    { 23733, 'Malignance Tabard', 'Malignance Armor', 'Body', 'medals', 350, 'battle' },
    { 23734, 'Malignance Gloves', 'Malignance Armor', 'Hands', 'medals', 200, 'battle' },
    { 23735, 'Malignance Tights', 'Malignance Armor', 'Legs', 'medals', 250, 'battle' },
    { 23736, 'Malignance Boots', 'Malignance Armor', 'Feet', 'medals', 200, 'battle' },
    { 27764, 'Founder\'s Corona', 'Founder\'s Armor', 'Head', 'medals', 100, 'battle' },
    { 27910, 'Founder\'s Breastplate', 'Founder\'s Armor', 'Body', 'medals', 150, 'battle' },
    { 28049, 'Founder\'s Gauntlets', 'Founder\'s Armor', 'Hands', 'medals', 75, 'battle' },
    { 28191, 'Founder\'s Hose', 'Founder\'s Armor', 'Legs', 'medals', 100, 'battle' },
    { 28330, 'Founder\'s Greaves', 'Founder\'s Armor', 'Feet', 'medals', 75, 'battle' },
    { 26734, 'Acro Helm', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 26892, 'Acro Surcoat', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 27046, 'Acro Gauntlets', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 27233, 'Acro Breeches', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 27403, 'Acro Leggings', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 26735, 'Taeon Chapeau', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 26893, 'Taeon Tabard', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 27047, 'Taeon Gloves', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 27234, 'Taeon Tights', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 27404, 'Taeon Boots', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 26736, 'Telchine Cap', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 26894, 'Telchine Chasuble', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 27048, 'Telchine Gloves', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 27235, 'Telchine Braconi', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 27405, 'Telchine Pigaches', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 26737, 'Helios Band', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 26895, 'Helios Jacket', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 27049, 'Helios Gloves', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 27236, 'Helios Spats', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 27406, 'Helios Boots', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 26733, 'Yorium Barbuta', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 26891, 'Yorium Cuirass', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 27045, 'Yorium Gauntlets', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 27232, 'Yorium Cuisses', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 27402, 'Yorium Sabatons', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 27728, 'Cizin Helm +1', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 27874, 'Cizin Mail +1', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 28018, 'Cizin Mufflers +1', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 28160, 'Cizin Breeches +1', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 28297, 'Cizin Greaves +1', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 27729, 'Otronif Mask +1', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 27875, 'Otronif Harness +1', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 28019, 'Otronif Gloves +1', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 28161, 'Otronif Brais +1', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 28298, 'Otronif Boots +1', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 27730, 'Iuitl Headgear +1', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 27876, 'Iuitl Vest +1', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 28020, 'Iuitl Wristbands +1', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 28162, 'Iuitl Tights +1', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 28299, 'Iuitl Gaiters +1', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 27731, 'Gendewitha Caubeen +1', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 27877, 'Gendewitha Bliaut +1', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 28021, 'Gendewitha Gages +1', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 28163, 'Gendewitha Spats +1', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 28300, 'Gendewitha Galoshes +1', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 27732, 'Hagondes Hat +1', 'Armor', 'Head', 'stones', 60, 'skirmish' },
    { 27878, 'Hagondes Coat +1', 'Armor', 'Body', 'stones', 80, 'skirmish' },
    { 28022, 'Hagondes Cuffs +1', 'Armor', 'Hands', 'stones', 40, 'skirmish' },
    { 28164, 'Hagondes Pants +1', 'Armor', 'Legs', 'stones', 60, 'skirmish' },
    { 28301, 'Hagondes Sabots +1', 'Armor', 'Feet', 'stones', 40, 'skirmish' },
    { 23797, 'Crepuscular Helm', 'Crepuscular Armor', 'Head', 'plates', 250, 'abyssea' },
    { 23798, 'Crepuscular Mail', 'Crepuscular Armor', 'Body', 'plates', 350, 'abyssea' },
    { 23799, 'Crepuscular Cloak', 'Crepuscular Armor', 'Body', 'plates', 350, 'abyssea' },
    { 24120, 'Hope Masque', 'Tier 1 Armor', 'Head', 'units', 100, 'limbus' },
    { 24123, 'Hope Platemail', 'Tier 1 Armor', 'Body', 'units', 150, 'limbus' },
    { 24126, 'Hope Gauntlets', 'Tier 1 Armor', 'Hands', 'units', 75, 'limbus' },
    { 24129, 'Hope Brais', 'Tier 1 Armor', 'Legs', 'units', 100, 'limbus' },
    { 24132, 'Hope Sabatons', 'Tier 1 Armor', 'Feet', 'units', 75, 'limbus' },
    { 24135, 'Trust Crown', 'Tier 1 Armor', 'Head', 'units', 100, 'limbus' },
    { 24138, 'Trust Platemail', 'Tier 1 Armor', 'Body', 'units', 150, 'limbus' },
    { 24141, 'Trust Gauntlets', 'Tier 1 Armor', 'Hands', 'units', 75, 'limbus' },
    { 24144, 'Trust Brais', 'Tier 1 Armor', 'Legs', 'units', 100, 'limbus' },
    { 24147, 'Trust Sabatons', 'Tier 1 Armor', 'Feet', 'units', 75, 'limbus' },
    { 24150, 'Bravery Petasos', 'Tier 1 Armor', 'Head', 'units', 100, 'limbus' },
    { 24153, 'Bravery Coat', 'Tier 1 Armor', 'Body', 'units', 150, 'limbus' },
    { 24156, 'Bravery Gloves', 'Tier 1 Armor', 'Hands', 'units', 75, 'limbus' },
    { 24159, 'Bravery Tonban', 'Tier 1 Armor', 'Legs', 'units', 100, 'limbus' },
    { 24162, 'Bravery Sabots', 'Tier 1 Armor', 'Feet', 'units', 75, 'limbus' },
    { 24165, 'Justice Crown', 'Tier 1 Armor', 'Head', 'units', 100, 'limbus' },
    { 24168, 'Justice Cyclas', 'Tier 1 Armor', 'Body', 'units', 150, 'limbus' },
    { 24171, 'Justice Gauntlets', 'Tier 1 Armor', 'Hands', 'units', 75, 'limbus' },
    { 24174, 'Justice Flanchard', 'Tier 1 Armor', 'Legs', 'units', 100, 'limbus' },
    { 24177, 'Justice Sollerets', 'Tier 1 Armor', 'Feet', 'units', 75, 'limbus' },
    { 24180, 'Mercy Somen', 'Tier 1 Armor', 'Head', 'units', 100, 'limbus' },
    { 24183, 'Mercy Haramaki', 'Tier 1 Armor', 'Body', 'units', 150, 'limbus' },
    { 24186, 'Mercy Kote', 'Tier 1 Armor', 'Hands', 'units', 75, 'limbus' },
    { 24189, 'Mercy Haidate', 'Tier 1 Armor', 'Legs', 'units', 100, 'limbus' },
    { 24192, 'Mercy Sune-Ate', 'Tier 1 Armor', 'Feet', 'units', 75, 'limbus' },
    { 24121, 'Perfection Masque', 'Tier 2 Armor', 'Head', 'units', 200, 'limbus' },
    { 24124, 'Perfection Platemail', 'Tier 2 Armor', 'Body', 'units', 300, 'limbus' },
    { 24127, 'Perfection Gauntlets', 'Tier 2 Armor', 'Hands', 'units', 150, 'limbus' },
    { 24130, 'Perfection Brais', 'Tier 2 Armor', 'Legs', 'units', 200, 'limbus' },
    { 24133, 'Perfection Sabatons', 'Tier 2 Armor', 'Feet', 'units', 150, 'limbus' },
    { 24136, 'Prestige Crown', 'Tier 2 Armor', 'Head', 'units', 200, 'limbus' },
    { 24139, 'Prestige Platemail', 'Tier 2 Armor', 'Body', 'units', 300, 'limbus' },
    { 24142, 'Prestige Gauntlets', 'Tier 2 Armor', 'Hands', 'units', 150, 'limbus' },
    { 24145, 'Prestige Brais', 'Tier 2 Armor', 'Legs', 'units', 200, 'limbus' },
    { 24148, 'Prestige Sabatons', 'Tier 2 Armor', 'Feet', 'units', 150, 'limbus' },
    { 24151, 'Intrepid Petasos', 'Tier 2 Armor', 'Head', 'units', 200, 'limbus' },
    { 24154, 'Intrepid Coat', 'Tier 2 Armor', 'Body', 'units', 300, 'limbus' },
    { 24157, 'Intrepid Gloves', 'Tier 2 Armor', 'Hands', 'units', 150, 'limbus' },
    { 24160, 'Intrepid Tonban', 'Tier 2 Armor', 'Legs', 'units', 200, 'limbus' },
    { 24163, 'Intrepid Sabots', 'Tier 2 Armor', 'Feet', 'units', 150, 'limbus' },
    { 24166, 'Magnificent Crown', 'Tier 2 Armor', 'Head', 'units', 200, 'limbus' },
    { 24169, 'Magnificent Cyclas', 'Tier 2 Armor', 'Body', 'units', 300, 'limbus' },
    { 24172, 'Magnificent Gauntlets', 'Tier 2 Armor', 'Hands', 'units', 150, 'limbus' },
    { 24175, 'Magnificent Flanchard', 'Tier 2 Armor', 'Legs', 'units', 200, 'limbus' },
    { 24178, 'Magnificent Sollerets', 'Tier 2 Armor', 'Feet', 'units', 150, 'limbus' },
    { 24181, 'Grace Somen', 'Tier 2 Armor', 'Head', 'units', 200, 'limbus' },
    { 24184, 'Grace Haramaki', 'Tier 2 Armor', 'Body', 'units', 300, 'limbus' },
    { 24187, 'Grace Kote', 'Tier 2 Armor', 'Hands', 'units', 150, 'limbus' },
    { 24190, 'Grace Haidate', 'Tier 2 Armor', 'Legs', 'units', 200, 'limbus' },
    { 24193, 'Grace Sune-Ate', 'Tier 2 Armor', 'Feet', 'units', 150, 'limbus' },
    { 24122, 'Revelation Masque', 'Tier 3 Armor', 'Head', 'units', 250, 'limbus' },
    { 24125, 'Revelation Platemail', 'Tier 3 Armor', 'Body', 'units', 350, 'limbus' },
    { 24128, 'Revelation Gauntlets', 'Tier 3 Armor', 'Hands', 'units', 200, 'limbus' },
    { 24131, 'Revelation Brais', 'Tier 3 Armor', 'Legs', 'units', 250, 'limbus' },
    { 24134, 'Revelation Sabatons', 'Tier 3 Armor', 'Feet', 'units', 200, 'limbus' },
    { 24137, 'Sworn Crown', 'Tier 3 Armor', 'Head', 'units', 250, 'limbus' },
    { 24140, 'Sworn Platemail', 'Tier 3 Armor', 'Body', 'units', 350, 'limbus' },
    { 24143, 'Sworn Gauntlets', 'Tier 3 Armor', 'Hands', 'units', 200, 'limbus' },
    { 24146, 'Sworn Brais', 'Tier 3 Armor', 'Legs', 'units', 250, 'limbus' },
    { 24149, 'Sworn Sabatons', 'Tier 3 Armor', 'Feet', 'units', 200, 'limbus' },
    { 24152, 'Indomitable Petasos', 'Tier 3 Armor', 'Head', 'units', 250, 'limbus' },
    { 24155, 'Indomitable Coat', 'Tier 3 Armor', 'Body', 'units', 350, 'limbus' },
    { 24158, 'Indomitable Gloves', 'Tier 3 Armor', 'Hands', 'units', 200, 'limbus' },
    { 24161, 'Indomitable Tonban', 'Tier 3 Armor', 'Legs', 'units', 250, 'limbus' },
    { 24164, 'Indomitable Sabots', 'Tier 3 Armor', 'Feet', 'units', 200, 'limbus' },
    { 24167, 'Duty Crown', 'Tier 3 Armor', 'Head', 'units', 250, 'limbus' },
    { 24170, 'Duty Cyclas', 'Tier 3 Armor', 'Body', 'units', 350, 'limbus' },
    { 24173, 'Duty Gauntlets', 'Tier 3 Armor', 'Hands', 'units', 200, 'limbus' },
    { 24176, 'Duty Flanchard', 'Tier 3 Armor', 'Legs', 'units', 250, 'limbus' },
    { 24179, 'Duty Sollerets', 'Tier 3 Armor', 'Feet', 'units', 200, 'limbus' },
    { 24182, 'Clemency Somen', 'Tier 3 Armor', 'Head', 'units', 250, 'limbus' },
    { 24185, 'Clemency Haramaki', 'Tier 3 Armor', 'Body', 'units', 350, 'limbus' },
    { 24188, 'Clemency Kote', 'Tier 3 Armor', 'Hands', 'units', 200, 'limbus' },
    { 24191, 'Clemency Haidate', 'Tier 3 Armor', 'Legs', 'units', 250, 'limbus' },
    { 24194, 'Clemency Sune-Ate', 'Tier 3 Armor', 'Feet', 'units', 200, 'limbus' },
    { 21757, 'Conqueror', 'Mythic Weapons', 'Great Axe', 'alex', 1200, 'trials' },
    { 20510, 'Glanzfaust', 'Mythic Weapons', 'Hand-to-Hand', 'alex', 1200, 'trials' },
    { 21078, 'Yagrush', 'Mythic Weapons', 'Club', 'alex', 1200, 'trials' },
    { 22062, 'Laevateinn', 'Mythic Weapons', 'Staff', 'alex', 1200, 'trials' },
    { 20686, 'Murgleis', 'Mythic Weapons', 'Sword', 'alex', 1200, 'trials' },
    { 20585, 'Vajra', 'Mythic Weapons', 'Dagger', 'alex', 1200, 'trials' },
    { 20687, 'Burtgang', 'Mythic Weapons', 'Sword', 'alex', 1200, 'trials' },
    { 21809, 'Liberator', 'Mythic Weapons', 'Scythe', 'alex', 1200, 'trials' },
    { 21751, 'Aymur', 'Mythic Weapons', 'Axe', 'alex', 1200, 'trials' },
    { 20586, 'Carnwenhan', 'Mythic Weapons', 'Dagger', 'alex', 1200, 'trials' },
    { 22139, 'Gastraphetes', 'Mythic Weapons', 'Marksmanship', 'alex', 1200, 'trials' },
    { 21955, 'Kogarasumaru', 'Mythic Weapons', 'Great Katana', 'alex', 1200, 'trials' },
    { 21907, 'Nagi', 'Mythic Weapons', 'Katana', 'alex', 1200, 'trials' },
    { 21858, 'Ryunohige', 'Mythic Weapons', 'Polearm', 'alex', 1200, 'trials' },
    { 22063, 'Nirvana', 'Mythic Weapons', 'Staff', 'alex', 1200, 'trials' },
    { 20688, 'Tizona', 'Mythic Weapons', 'Sword', 'alex', 1200, 'trials' },
    { 22141, 'Death Penalty', 'Mythic Weapons', 'Marksmanship', 'alex', 1200, 'trials' },
    { 20511, 'Kenkonken', 'Mythic Weapons', 'Hand-to-Hand', 'alex', 1200, 'trials' },
    { 20584, 'Terpsichore', 'Mythic Weapons', 'Dagger', 'alex', 1200, 'trials' },
    { 22061, 'Tupsimati', 'Mythic Weapons', 'Staff', 'alex', 1200, 'trials' },
    { 20515, 'Godhands', 'Aeonic Weapons', 'Hand-to-Hand', 'beads', 1200, 'geas' },
    { 20594, 'Aeneas', 'Aeonic Weapons', 'Dagger', 'beads', 1200, 'geas' },
    { 20695, 'Sequence', 'Aeonic Weapons', 'Sword', 'beads', 1200, 'geas' },
    { 21694, 'Lionheart', 'Aeonic Weapons', 'Great Sword', 'beads', 1200, 'geas' },
    { 21753, 'Tri-edge', 'Aeonic Weapons', 'Axe', 'beads', 1200, 'geas' },
    { 20843, 'Chango', 'Aeonic Weapons', 'Great Axe', 'beads', 1200, 'geas' },
    { 20890, 'Anguta', 'Aeonic Weapons', 'Scythe', 'beads', 1200, 'geas' },
    { 20935, 'Trishula', 'Aeonic Weapons', 'Polearm', 'beads', 1200, 'geas' },
    { 20977, 'Heishi Shorinken', 'Aeonic Weapons', 'Katana', 'beads', 1200, 'geas' },
    { 21025, 'Dojikiri Yasutsuna', 'Aeonic Weapons', 'Great Katana', 'beads', 1200, 'geas' },
    { 21082, 'Tishtrya', 'Aeonic Weapons', 'Club', 'beads', 1200, 'geas' },
    { 21147, 'Khatvanga', 'Aeonic Weapons', 'Staff', 'beads', 1200, 'geas' },
    { 22131, 'Fail-Not', 'Aeonic Weapons', 'Archery', 'beads', 1200, 'geas' },
    { 22143, 'Fomalhaut', 'Aeonic Weapons', 'Marksmanship', 'beads', 1200, 'geas' },
    { 21398, 'Marsyas', 'Aeonic Weapons', 'Wind', 'beads', 1200, 'geas' },
    { 26403, 'Srivatsa', 'Aeonic Weapons', 'Shield', 'beads', 1200, 'geas' },
    { 21080, 'Idris', 'Ergon Weapons', 'Club', 'bayld', 1200, 'delve' },
    { 21685, 'Epeolatry', 'Ergon Weapons', 'Great Sword', 'bayld', 1200, 'delve' },
    { 15174, 'Frenzy Sallet', 'Accessories', 'Head', 'impri', 50, 'reive' },
    { 15530, 'Berserker\'s Torque', 'Accessories', 'Neck', 'impri', 50, 'reive' },
    { 26204, 'Sulevia\'s Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 26205, 'Meghanada Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 26206, 'Hizamaru Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 26207, 'Inyanga Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 26208, 'Jhakri Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 26209, 'Ayanmo Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 26210, 'Tali\'ah Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 26211, 'Flamma Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 26212, 'Mummu Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 26213, 'Mallquis Ring', 'Accessories', 'Ring', 'hall', 75, 'ambuscade' },
    { 28473, 'Cath Palug Ring', 'Accessories', 'Ring', 'gallant', 150, 'hard' },
    { 26087, 'Cath Palug Earring', 'Accessories', 'Earring', 'gallant', 150, 'hard' },
    { 27541, 'Cessance Earring', 'Accessories', 'Earring', 'silt', 150, 'escha' },
    { 27544, 'Dedition Earring', 'Accessories', 'Earring', 'silt', 150, 'escha' },
    { 27545, 'Telos Earring', 'Accessories', 'Earring', 'silt', 150, 'escha' },
    { 27549, 'Odnowa Earring +1', 'Accessories', 'Earring', 'silt', 150, 'escha' },
    { 10769, 'Gelatinous Ring +1', 'Accessories', 'Ring', 'silt', 150, 'escha' },
    { 26184, 'Stikini Ring +1', 'Accessories', 'Ring', 'silt', 150, 'escha' },
    { 28472, 'Freke Ring', 'Accessories', 'Ring', 'silt', 150, 'escha' },
    { 28428, 'Sailfi Belt +1', 'Accessories', 'Belt', 'silt', 150, 'escha' },
    { 26003, 'Baetyl Pendant', 'Accessories', 'Neck', 'silt', 150, 'escha' },
    { 25418, 'Warrior\'s Beads +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25424, 'Monk\'s Nodowa +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25430, 'Cleric\'s Torque +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25436, 'Sorcerer\'s Stole +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25442, 'Duelist\'s Torque +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25448, 'Assassin\'s Gorget +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25454, 'Knight\'s Beads +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25460, 'Abyssal Beads +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25466, 'Beastmaster Collar +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25472, 'Bard\'s Charm +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25478, 'Scout\'s Gorget +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25484, 'Samurai\'s Nodowa +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25490, 'Ninja Nodowa +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25496, 'Dragoon\'s Collar +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25502, 'Summoner\'s Collar +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25508, 'Mirage Stole +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25514, 'Commodore Charm +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25520, 'Puppetmaster\'s Collar +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25526, 'Etoile Gorget +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25532, 'Argute Stole +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25538, 'Bagua Charm +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25544, 'Futhark Torque +1', 'Accessories', 'Neck', 'bills', 300, 'dynamis' },
    { 25419, 'Warrior\'s Beads +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25425, 'Monk\'s Nodowa +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25431, 'Cleric\'s Torque +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25437, 'Sorcerer\'s Stole +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25443, 'Duelist\'s Torque +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25449, 'Assassin\'s Gorget +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25455, 'Knight\'s Beads +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25461, 'Abyssal Beads +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25467, 'Beastmaster Collar +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25473, 'Bard\'s Charm +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25479, 'Scout\'s Gorget +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25485, 'Samurai\'s Nodowa +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25491, 'Ninja Nodowa +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25497, 'Dragoon\'s Collar +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25503, 'Summoner\'s Collar +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25509, 'Mirage Stole +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25515, 'Commodore Charm +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25521, 'Puppetmaster\'s Collar +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25527, 'Etoile Gorget +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25533, 'Argute Stole +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25539, 'Bagua Charm +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 25545, 'Futhark Torque +2', 'Accessories', 'Neck', 'bills', 600, 'dynamis' },
    { 11651, 'Epona\'s Ring', 'Accessories', 'Ring', 'plates', 150, 'abyssea' },
    { 27575, 'Shiva Ring +1', 'Accessories', 'Ring', 'plates', 150, 'abyssea' },
    { 27510, 'Fotia Gorget', 'Accessories', 'Neck', 'plates', 150, 'abyssea' },
    { 28420, 'Fotia Belt', 'Accessories', 'Belt', 'plates', 150, 'abyssea' },
    { 26362, 'Tellen Belt', 'Accessories', 'Belt', 'beads', 150, 'geas' },
    { 26363, 'Obstinate Sash', 'Accessories', 'Belt', 'beads', 150, 'geas' },
    { 26341, 'Moonbow Belt +1', 'Accessories', 'Belt', 'medals', 200, 'battle' },
    { 26366, 'Platinum Moogle Belt', 'Accessories', 'Belt', 'medals', 200, 'battle' },
    { 26112, 'Tuisto Earring', 'Accessories', 'Earring', 'medals', 200, 'battle' },
    { 26229, 'Lehko\'s Ring', 'Accessories', 'Ring', 'units', 250, 'limbus' },
    { 26231, 'Ephramad\'s Ring', 'Accessories', 'Ring', 'units', 250, 'limbus' },
    { 26234, 'Murky Ring', 'Accessories', 'Ring', 'units', 250, 'limbus' },
    { 26119, 'Alabaster Earring', 'Accessories', 'Earring', 'units', 250, 'limbus' },
    { 26218, 'Beithir Ring', 'Accessories', 'Ring', 'lustre', 120, 'odyssey' },
    { 25416, 'Sibyl Scarf', 'Accessories', 'Neck', 'lustre', 180, 'odyssey' },
    { 26042, 'Null Loop', 'Accessories', 'Neck', 'galli', 300, 'sortie' },
    { 26367, 'Null Belt', 'Accessories', 'Belt', 'galli', 300, 'sortie' },
    { 26274, 'Null Shawl', 'Accessories', 'Back', 'galli', 300, 'sortie' },
    { 20522, 'Emeici +1', 'Weapons', 'Hand-to-Hand', 'accol', 150, 'unity' },
    { 20528, 'Fists of Fury +1', 'Weapons', 'Hand-to-Hand', 'accol', 200, 'unity' },
    { 20508, 'Comeuppances +1', 'Weapons', 'Hand-to-Hand', 'accol', 250, 'unity' },
    { 20604, 'Ternion Dagger +1', 'Weapons', 'Dagger', 'accol', 175, 'unity' },
    { 20607, 'Anathema Harpe +1', 'Weapons', 'Dagger', 'accol', 175, 'unity' },
    { 20581, 'Kustawi +1', 'Weapons', 'Dagger', 'accol', 200, 'unity' },
    { 20609, 'Jugo Kukri +1', 'Weapons', 'Dagger', 'accol', 200, 'unity' },
    { 20614, 'Pukulatmuj +1', 'Weapons', 'Sword', 'accol', 175, 'unity' },
    { 20612, 'Sangarius +1', 'Weapons', 'Sword', 'accol', 175, 'unity' },
    { 20697, 'Combuster +1', 'Weapons', 'Sword', 'accol', 250, 'unity' },
    { 20680, 'Tanmogayi +1', 'Weapons', 'Sword', 'accol', 250, 'unity' },
    { 20682, 'Flyssa +1', 'Weapons', 'Sword', 'accol', 250, 'unity' },
    { 21703, 'Kladenets +1', 'Weapons', 'Great Sword', 'accol', 175, 'unity' },
    { 21691, 'Ushenzi +1', 'Weapons', 'Great Sword', 'accol', 200, 'unity' },
    { 21696, 'Nullis +1', 'Weapons', 'Great Sword', 'accol', 250, 'unity' },
    { 21689, 'Montante +1', 'Weapons', 'Great Sword', 'accol', 250, 'unity' },
    { 20805, 'Perun +1', 'Weapons', 'Axe', 'accol', 175, 'unity' },
    { 21749, 'Habilitator +1', 'Weapons', 'Axe', 'accol', 250, 'unity' },
    { 20852, 'Aizkora +1', 'Weapons', 'Great Axe', 'accol', 200, 'unity' },
    { 20854, 'Beheader +1', 'Weapons', 'Great Axe', 'accol', 200, 'unity' },
    { 20899, 'Triska Scythe +1', 'Weapons', 'Scythe', 'accol', 200, 'unity' },
    { 21806, 'Pixquizpan +1', 'Weapons', 'Scythe', 'accol', 200, 'unity' },
    { 20943, 'Gae Derg +1', 'Weapons', 'Polearm', 'accol', 175, 'unity' },
    { 20988, 'Tancho +1', 'Weapons', 'Katana', 'accol', 125, 'unity' },
    { 20981, 'Raicho +1', 'Weapons', 'Katana', 'accol', 200, 'unity' },
    { 21030, 'Norifusa +1', 'Weapons', 'Great Katana', 'accol', 200, 'unity' },
    { 21100, 'Magesmasher +1', 'Weapons', 'Club', 'accol', 175, 'unity' },
    { 21091, 'Loxotic Mace +1', 'Weapons', 'Club', 'accol', 200, 'unity' },
    { 21076, 'Septoptic +1', 'Weapons', 'Club', 'accol', 250, 'unity' },
    { 21163, 'Pouwhenua +1', 'Weapons', 'Staff', 'accol', 150, 'unity' },
    { 21165, 'Ababinili +1', 'Weapons', 'Staff', 'accol', 175, 'unity' },
    { 21160, 'Marin Staff +1', 'Weapons', 'Staff', 'accol', 200, 'unity' },
    { 22058, 'Contemplator +1', 'Weapons', 'Staff', 'accol', 250, 'unity' },
    { 21223, 'Mengado +1', 'Weapons', 'Archery', 'accol', 150, 'unity' },
    { 21220, 'Paloma Bow +1', 'Weapons', 'Archery', 'accol', 200, 'unity' },
    { 22121, 'Imati +1', 'Weapons', 'Marksmanship', 'accol', 200, 'unity' },
    { 21484, 'Malison +1', 'Weapons', 'Marksmanship', 'accol', 250, 'unity' },
    { 21350, 'Wingcutter +1', 'Weapons', 'Throwing', 'accol', 125, 'unity' },
    { 22267, 'Antitail +1', 'Weapons', 'Throwing', 'accol', 250, 'unity' },
    { 21403, 'Damani Horn +1', 'Weapons', 'Wind', 'accol', 125, 'unity' },
    { 27634, 'Thorfinn Shield +1', 'Off-hand and Ammo', 'Shield', 'accol', 75, 'unity' },
    { 27637, 'Evalach +1', 'Off-hand and Ammo', 'Shield', 'accol', 75, 'unity' },
    { 27639, 'Ajax +1', 'Off-hand and Ammo', 'Shield', 'accol', 125, 'unity' },
    { 27641, 'Deliverance +1', 'Off-hand and Ammo', 'Shield', 'accol', 150, 'unity' },
    { 26402, 'Forfend +1', 'Off-hand and Ammo', 'Shield', 'accol', 200, 'unity' },
    { 21417, 'Refined Grip +1', 'Off-hand and Ammo', 'Grip', 'accol', 100, 'unity' },
    { 21419, 'Rigorous Grip +1', 'Off-hand and Ammo', 'Grip', 'accol', 125, 'unity' },
    { 22255, 'Seething Bomblet +1', 'Off-hand and Ammo', 'Ammo', 'accol', 150, 'unity' },
    { 26710, 'Imperial Wing Hairpin +1', 'Armor', 'Head', 'accol', 75, 'unity' },
    { 26785, 'Hike Khat +1', 'Armor', 'Head', 'accol', 125, 'unity' },
    { 26715, 'Adorned Helm +1', 'Armor', 'Head', 'accol', 125, 'unity' },
    { 26732, 'Stinger Helm +1', 'Armor', 'Head', 'accol', 125, 'unity' },
    { 25602, 'Blistering Sallet +1', 'Armor', 'Head', 'accol', 125, 'unity' },
    { 26787, 'Alhazen Hat +1', 'Armor', 'Head', 'accol', 150, 'unity' },
    { 25636, 'Loess Barbuta +1', 'Armor', 'Head', 'accol', 200, 'unity' },
    { 26897, 'Lugra Cloak +1', 'Armor', 'Body', 'accol', 100, 'unity' },
    { 26943, 'Agony Jerkin +1', 'Armor', 'Body', 'accol', 100, 'unity' },
    { 26869, 'Rosette Jaseran +1', 'Armor', 'Body', 'accol', 100, 'unity' },
    { 26873, 'Hime Domaru +1', 'Armor', 'Body', 'accol', 125, 'unity' },
    { 25681, 'Cohort Cloak +1', 'Armor', 'Body', 'accol', 125, 'unity' },
    { 26888, 'Shomonjijoe +1', 'Armor', 'Body', 'accol', 125, 'unity' },
    { 26871, 'Emet Harness +1', 'Armor', 'Body', 'accol', 125, 'unity' },
    { 25710, 'Obviation Cuirass +1', 'Armor', 'Body', 'accol', 200, 'unity' },
    { 25733, 'Tatenashi Haramaki +1', 'Armor', 'Body', 'accol', 200, 'unity' },
    { 27994, 'Macabre Gauntlets +1', 'Armor', 'Hands', 'accol', 75, 'unity' },
    { 27996, 'Shigure Tekko +1', 'Armor', 'Hands', 'accol', 100, 'unity' },
    { 27107, 'Asteria Mitts +1', 'Armor', 'Hands', 'accol', 125, 'unity' },
    { 27109, 'Lamassu Mitts +1', 'Armor', 'Hands', 'accol', 125, 'unity' },
    { 27051, 'Kachimusha Kote +1', 'Armor', 'Hands', 'accol', 125, 'unity' },
    { 27149, 'Tatenashi Gote +1', 'Armor', 'Hands', 'accol', 200, 'unity' },
    { 28135, 'Assiduity Pants +1', 'Armor', 'Legs', 'accol', 75, 'unity' },
    { 28137, 'Augury Cuisses +1', 'Armor', 'Legs', 'accol', 100, 'unity' },
    { 27231, 'Zoar Subligar +1', 'Armor', 'Legs', 'accol', 100, 'unity' },
    { 25856, 'Tatenashi Haidate +1', 'Armor', 'Legs', 'accol', 200, 'unity' },
    { 27410, 'Hippomenes Socks +1', 'Armor', 'Feet', 'accol', 75, 'unity' },
    { 28274, 'Regal Pumps +1', 'Armor', 'Feet', 'accol', 75, 'unity' },
    { 28276, 'Jute Boots +1', 'Armor', 'Feet', 'accol', 125, 'unity' },
    { 27408, 'Hygieia Clogs +1', 'Armor', 'Feet', 'accol', 150, 'unity' },
    { 25924, 'Tatenashi Sune-Ate +1', 'Armor', 'Feet', 'accol', 200, 'unity' },
    { 28351, 'Cloud Hairpin +1', 'Accessories', 'Neck', 'accol', 75, 'unity' },
    { 27509, 'Unmoving Collar +1', 'Accessories', 'Neck', 'accol', 75, 'unity' },
    { 28353, 'Canto Necklace +1', 'Accessories', 'Neck', 'accol', 100, 'unity' },
    { 27518, 'Bathy Choker +1', 'Accessories', 'Neck', 'accol', 125, 'unity' },
    { 26002, 'Loricate Torque +1', 'Accessories', 'Neck', 'accol', 200, 'unity' },
    { 26022, 'Vim Torque +1', 'Accessories', 'Neck', 'accol', 200, 'unity' },
    { 28424, 'Shinjutsu-no-Obi +1', 'Accessories', 'Belt', 'accol', 75, 'unity' },
    { 28430, 'Acuity Belt +1', 'Accessories', 'Belt', 'accol', 100, 'unity' },
    { 28485, 'Nourishing Earring +1', 'Accessories', 'Earring', 'accol', 75, 'unity' },
    { 28487, 'Arete del Luna +1', 'Accessories', 'Earring', 'accol', 100, 'unity' },
    { 28491, 'Handler\'s Earring +1', 'Accessories', 'Earring', 'accol', 100, 'unity' },
    { 27533, 'Zwazo Earring +1', 'Accessories', 'Earring', 'accol', 125, 'unity' },
    { 27543, 'Dominance Earring +1', 'Accessories', 'Earring', 'accol', 200, 'unity' },
    { 27563, 'Metamorph Ring +1', 'Accessories', 'Ring', 'accol', 75, 'unity' },
    { 27559, 'Mephitas\'s Ring +1', 'Accessories', 'Ring', 'accol', 125, 'unity' },
    { 10771, 'Cacoethic Ring +1', 'Accessories', 'Ring', 'accol', 125, 'unity' },
    { 27602, 'Grounded Mantle +1', 'Accessories', 'Back', 'accol', 125, 'unity' },
    { 27610, 'Fi Follet Cape +1', 'Accessories', 'Back', 'accol', 150, 'unity' },
    { 27620, 'Aurist\'s Cape +1', 'Accessories', 'Back', 'accol', 150, 'unity' },
    { 21568, 'Acrontica', 'Weapons', 'Dagger', 'segs', 500, 'gaol' },
    { 21585, 'Crepuscular Knife', 'Weapons', 'Dagger', 'segs', 500, 'gaol' },
    { 21925, 'Kunimitsu', 'Weapons', 'Katana', 'segs', 500, 'gaol' },
    { 21926, 'Tsuru', 'Weapons', 'Katana', 'segs', 500, 'gaol' },
    { 21979, 'Gekkei', 'Weapons', 'Great Katana', 'segs', 500, 'gaol' },
    { 22042, 'Wizard\'s Rod', 'Weapons', 'Club', 'segs', 500, 'gaol' },
    { 22040, 'Daybreak', 'Weapons', 'Club', 'segs', 500, 'gaol' },
    { 22087, 'Malignance Pole', 'Weapons', 'Staff', 'segs', 500, 'gaol' },
    { 21433, 'Neo Animator', 'Off-hand and Ammo', 'Animator', 'segs', 200, 'gaol' },
    { 21431, 'Coiste Bodhar', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 21432, 'Epitaph', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 21430, 'Hesperiidae', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 22302, 'Oshasha\'s Treatise', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 22300, 'Crepuscular Pebble', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 22279, 'Staunch Tathlum +1', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 22296, 'Voluspa Tathlum', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 22298, 'Aurgelmir Orb +1', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 22286, 'Cath Palug Stone', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 22271, 'Pemphredo Tathlum', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 22301, 'Sroda Tathlum', 'Off-hand and Ammo', 'Ammo', 'segs', 200, 'gaol' },
    { 26357, 'Skrymir Cord +1', 'Accessories', 'Belt', 'segs', 200, 'gaol' },
    { 26081, 'Mache Earring +1', 'Accessories', 'Earring', 'segs', 200, 'gaol' },
    { 26220, 'Crepuscular Ring', 'Accessories', 'Ring', 'segs', 200, 'gaol' },
    { 26225, 'Medada\'s Ring', 'Accessories', 'Ring', 'segs', 200, 'gaol' },
    { 22292, 'Date Shuriken', 'Off-hand and Ammo', 'Ammo', 'dompt', 50, 'domain' },
    { 22293, 'Hauksbok Arrow', 'Off-hand and Ammo', 'Ammo', 'dompt', 75, 'domain' },
    { 22294, 'Hauksbok Bolt', 'Off-hand and Ammo', 'Ammo', 'dompt', 75, 'domain' },
    { 22295, 'Hauksbok Bullet', 'Off-hand and Ammo', 'Ammo', 'dompt', 75, 'domain' },
    { 23738, 'Hervor Galea', 'Armor', 'Head', 'dompt', 125, 'domain' },
    { 23739, 'Heidrek Mask', 'Armor', 'Head', 'dompt', 125, 'domain' },
    { 23740, 'Angantyr Beret', 'Armor', 'Head', 'dompt', 125, 'domain' },
    { 23741, 'Hervor Haubert', 'Armor', 'Body', 'dompt', 175, 'domain' },
    { 23742, 'Heidrek Harness', 'Armor', 'Body', 'dompt', 175, 'domain' },
    { 23743, 'Angantyr Robe', 'Armor', 'Body', 'dompt', 175, 'domain' },
    { 23744, 'Hervor Mouffles', 'Armor', 'Hands', 'dompt', 100, 'domain' },
    { 23745, 'Heidrek Gloves', 'Armor', 'Hands', 'dompt', 100, 'domain' },
    { 23746, 'Angantyr Mittens', 'Armor', 'Hands', 'dompt', 100, 'domain' },
    { 23747, 'Hervor Brayettes', 'Armor', 'Legs', 'dompt', 125, 'domain' },
    { 23748, 'Heidrek Brais', 'Armor', 'Legs', 'dompt', 125, 'domain' },
    { 23749, 'Angantyr Tights', 'Armor', 'Legs', 'dompt', 125, 'domain' },
    { 23750, 'Hervor Sollerets', 'Armor', 'Feet', 'dompt', 100, 'domain' },
    { 23751, 'Heidrek Boots', 'Armor', 'Feet', 'dompt', 100, 'domain' },
    { 23752, 'Angantyr Boots', 'Armor', 'Feet', 'dompt', 100, 'domain' },
    { 26040, 'Yngvi Choker', 'Accessories', 'Neck', 'dompt', 50, 'domain' },
    { 26354, 'Embla Sash', 'Accessories', 'Belt', 'dompt', 50, 'domain' },
    { 26323, 'Gishdubar Sash', 'Accessories', 'Belt', 'dompt', 75, 'domain' },
    { 26113, 'Nehalennia Earring', 'Accessories', 'Earring', 'dompt', 50, 'domain' },
    { 27540, 'Eabani Earring', 'Accessories', 'Earring', 'dompt', 75, 'domain' },
    { 26108, 'Odr Earring', 'Accessories', 'Earring', 'dompt', 100, 'domain' },
    { 26109, 'Snotra Earring', 'Accessories', 'Earring', 'dompt', 100, 'domain' },
    { 26111, 'Beyla Earring', 'Accessories', 'Earring', 'dompt', 100, 'domain' },
    { 26163, 'Etana Ring', 'Accessories', 'Ring', 'dompt', 75, 'domain' },
    { 26216, 'Dreki Ring', 'Accessories', 'Ring', 'dompt', 75, 'domain' },
    { 27616, 'Izdubar Mantle', 'Accessories', 'Back', 'dompt', 75, 'domain' },
    { 20610, 'Rhadamanthus', 'Weapons', 'Dagger', 'souls', 200, 'vagary' },
    { 20605, 'Odium', 'Weapons', 'Dagger', 'souls', 200, 'vagary' },
    { 20715, 'Acclimator', 'Weapons', 'Sword', 'souls', 200, 'vagary' },
    { 20756, 'Soulcleaver', 'Weapons', 'Great Sword', 'souls', 200, 'vagary' },
    { 20855, 'Devivifier', 'Weapons', 'Great Axe', 'souls', 200, 'vagary' },
    { 20900, 'Meekculler', 'Weapons', 'Scythe', 'souls', 200, 'vagary' },
    { 20986, 'Achiuchikapu', 'Weapons', 'Katana', 'souls', 200, 'vagary' },
    { 21161, 'Mindmelter', 'Weapons', 'Staff', 'souls', 200, 'vagary' },
    { 21221, 'Brahmastra', 'Weapons', 'Archery', 'souls', 200, 'vagary' },
    { 26721, 'Rabid Visor', 'Armor', 'Head', 'souls', 150, 'vagary' },
    { 26790, 'Befouled Crown', 'Armor', 'Head', 'souls', 150, 'vagary' },
    { 26945, 'Count\'s Garb', 'Armor', 'Body', 'souls', 200, 'vagary' },
    { 26944, 'Tartarus Platemail', 'Armor', 'Body', 'souls', 250, 'vagary' },
    { 27044, 'Crusher\'s Gauntlets', 'Armor', 'Hands', 'souls', 150, 'vagary' },
    { 27096, 'Count\'s Cuffs', 'Armor', 'Hands', 'souls', 150, 'vagary' },
    { 27220, 'Miasmic Pants', 'Armor', 'Legs', 'souls', 150, 'vagary' },
    { 28323, 'Punchinellos', 'Armor', 'Feet', 'souls', 150, 'vagary' },
    { 27506, 'Defiant Collar', 'Accessories', 'Neck', 'souls', 100, 'vagary' },
    { 27507, 'Deviant Necklace', 'Accessories', 'Neck', 'souls', 100, 'vagary' },
    { 28421, 'Rumination Sash', 'Accessories', 'Belt', 'souls', 100, 'vagary' },
    { 28483, 'Cryptic Earring', 'Accessories', 'Earring', 'souls', 100, 'vagary' },
    { 28479, 'Enervating Earring', 'Accessories', 'Earring', 'souls', 100, 'vagary' },
    { 28478, 'Etiolation Earring', 'Accessories', 'Earring', 'souls', 100, 'vagary' },
    { 20505, 'Condemners', 'Weapons', 'Hand-to-Hand', 'lens', 250, 'reisen' },
    { 20506, 'Suwaiyas', 'Weapons', 'Hand-to-Hand', 'lens', 300, 'reisen' },
    { 20579, 'Skinflayer', 'Weapons', 'Dagger', 'lens', 250, 'reisen' },
    { 20592, 'Sangoma', 'Weapons', 'Dagger', 'lens', 300, 'reisen' },
    { 20677, 'Colada', 'Weapons', 'Sword', 'lens', 250, 'reisen' },
    { 20678, 'Firangi', 'Weapons', 'Sword', 'lens', 300, 'reisen' },
    { 21686, 'Zulfiqar', 'Weapons', 'Great Sword', 'lens', 250, 'reisen' },
    { 21687, 'Takoba', 'Weapons', 'Great Sword', 'lens', 300, 'reisen' },
    { 21746, 'Digirbalag', 'Weapons', 'Axe', 'lens', 250, 'reisen' },
    { 21747, 'Freydis', 'Weapons', 'Axe', 'lens', 300, 'reisen' },
    { 21754, 'Aganoshe', 'Weapons', 'Great Axe', 'lens', 250, 'reisen' },
    { 21755, 'Hodadenon', 'Weapons', 'Great Axe', 'lens', 300, 'reisen' },
    { 21804, 'Obschine', 'Weapons', 'Scythe', 'lens', 250, 'reisen' },
    { 20889, 'Misanthropy', 'Weapons', 'Scythe', 'lens', 300, 'reisen' },
    { 21854, 'Reienkyo', 'Weapons', 'Polearm', 'lens', 250, 'reisen' },
    { 21855, 'Lembing', 'Weapons', 'Polearm', 'lens', 300, 'reisen' },
    { 21904, 'Kanaria', 'Weapons', 'Katana', 'lens', 250, 'reisen' },
    { 21905, 'Taka', 'Weapons', 'Katana', 'lens', 300, 'reisen' },
    { 21021, 'Umaru', 'Weapons', 'Great Katana', 'lens', 250, 'reisen' },
    { 21022, 'Shishio', 'Weapons', 'Great Katana', 'lens', 300, 'reisen' },
    { 21072, 'Gada', 'Weapons', 'Club', 'lens', 250, 'reisen' },
    { 21073, 'Izcalli', 'Weapons', 'Club', 'lens', 300, 'reisen' },
    { 22054, 'Grioavolr', 'Weapons', 'Staff', 'lens', 250, 'reisen' },
    { 22056, 'Gozuki Mezuki', 'Weapons', 'Staff', 'lens', 300, 'reisen' },
    { 22055, 'Oranyan', 'Weapons', 'Staff', 'lens', 300, 'reisen' },
    { 22113, 'Teller', 'Weapons', 'Archery', 'lens', 250, 'reisen' },
    { 22114, 'Steinthor', 'Weapons', 'Archery', 'lens', 300, 'reisen' },
    { 22134, 'Holliday', 'Weapons', 'Marksmanship', 'lens', 250, 'reisen' },
    { 22119, 'Wochowsen', 'Weapons', 'Marksmanship', 'lens', 300, 'reisen' },
    { 22197, 'Niobid Strap', 'Off-hand and Ammo', 'Shield', 'lens', 100, 'reisen' },
    { 22199, 'Thrace Strap', 'Off-hand and Ammo', 'Shield', 'lens', 125, 'reisen' },
    { 22198, 'Potent Grip', 'Off-hand and Ammo', 'Grip', 'lens', 100, 'reisen' },
    { 22270, 'Expeditious Pinion', 'Off-hand and Ammo', 'Ammo', 'lens', 100, 'reisen' },
    { 25656, 'Ynglinga Sallet', 'Armor', 'Head', 'lens', 150, 'reisen' },
    { 25655, 'Ipoca Beret', 'Armor', 'Head', 'lens', 150, 'reisen' },
    { 25731, 'Sayadio\'s Kaftan', 'Armor', 'Body', 'lens', 200, 'reisen' },
    { 25730, 'Nzingha Cuirass', 'Armor', 'Body', 'lens', 200, 'reisen' },
    { 25721, 'Vedic Coat', 'Armor', 'Body', 'lens', 200, 'reisen' },
    { 25761, 'Iktomi Dastanas', 'Armor', 'Hands', 'lens', 150, 'reisen' },
    { 27143, 'Composer\'s Mitts', 'Armor', 'Hands', 'lens', 150, 'reisen' },
    { 25760, 'Mrigavyadha Gloves', 'Armor', 'Hands', 'lens', 150, 'reisen' },
    { 25854, 'Arjuna Breeches', 'Armor', 'Legs', 'lens', 200, 'reisen' },
    { 25921, 'Skaoi Boots', 'Armor', 'Feet', 'lens', 150, 'reisen' },
    { 25922, 'Navon Crackows', 'Armor', 'Feet', 'lens', 150, 'reisen' },
    { 25920, 'Ahosi Leggings', 'Armor', 'Feet', 'lens', 150, 'reisen' },
    { 27499, 'Composer\'s Sabots', 'Armor', 'Feet', 'lens', 150, 'reisen' },
    { 26017, 'Clotharius Torque', 'Accessories', 'Neck', 'lens', 100, 'reisen' },
    { 26019, 'Homeric Gorget', 'Accessories', 'Neck', 'lens', 100, 'reisen' },
    { 26020, 'Ainia Collar', 'Accessories', 'Neck', 'lens', 125, 'reisen' },
    { 26326, 'Channeler\'s Stone', 'Accessories', 'Belt', 'lens', 100, 'reisen' },
    { 26327, 'Asklepian Belt', 'Accessories', 'Belt', 'lens', 100, 'reisen' },
    { 26329, 'Luminary Sash', 'Accessories', 'Belt', 'lens', 125, 'reisen' },
    { 26328, 'Sarissaphoroi Belt', 'Accessories', 'Belt', 'lens', 125, 'reisen' },
    { 27546, 'Thureous Earring', 'Accessories', 'Earring', 'lens', 100, 'reisen' },
    { 27547, 'Dignitary\'s Earring', 'Accessories', 'Earring', 'lens', 125, 'reisen' },
    { 26173, 'Apate Ring', 'Accessories', 'Ring', 'lens', 100, 'reisen' },
    { 26174, 'Persis Ring', 'Accessories', 'Ring', 'lens', 100, 'reisen' },
    { 26175, 'Hetairoi Ring', 'Accessories', 'Ring', 'lens', 100, 'reisen' },
    { 26172, 'Begrudging Ring', 'Accessories', 'Ring', 'lens', 100, 'reisen' },
    { 26240, 'Tantalic Cape', 'Accessories', 'Back', 'lens', 100, 'reisen' },
    { 26242, 'Phalangite Mantle', 'Accessories', 'Back', 'lens', 100, 'reisen' },
    { 26244, 'Agema Cape', 'Accessories', 'Back', 'lens', 125, 'reisen' },
    { 27648, 'Ares\' Mask +1', 'Salvage Armor +1', 'Head', 'cells', 125, 'salvage' },
    { 27649, 'Skadi\'s Visor +1', 'Salvage Armor +1', 'Head', 'cells', 125, 'salvage' },
    { 27650, 'Usukane Somen +1', 'Salvage Armor +1', 'Head', 'cells', 125, 'salvage' },
    { 27651, 'Marduk\'s Tiara +1', 'Salvage Armor +1', 'Head', 'cells', 125, 'salvage' },
    { 27652, 'Morrigan\'s Coronal +1', 'Salvage Armor +1', 'Head', 'cells', 125, 'salvage' },
    { 27653, 'Ker\'s Mask', 'Salvage II Armor', 'Head', 'cells', 125, 'salvage' },
    { 27654, 'Sigyn\'s Visor', 'Salvage II Armor', 'Head', 'cells', 125, 'salvage' },
    { 27655, 'Omodaka Somen', 'Salvage II Armor', 'Head', 'cells', 125, 'salvage' },
    { 27656, 'Nabu\'s Tiara', 'Salvage II Armor', 'Head', 'cells', 125, 'salvage' },
    { 27657, 'Fea\'s Coronal', 'Salvage II Armor', 'Head', 'cells', 125, 'salvage' },
    { 27788, 'Ares\' Cuirass +1', 'Salvage Armor +1', 'Body', 'cells', 150, 'salvage' },
    { 27789, 'Skadi\'s Cuirie +1', 'Salvage Armor +1', 'Body', 'cells', 150, 'salvage' },
    { 27790, 'Usukane Haramaki +1', 'Salvage Armor +1', 'Body', 'cells', 150, 'salvage' },
    { 27791, 'Marduk\'s Jubbah +1', 'Salvage Armor +1', 'Body', 'cells', 150, 'salvage' },
    { 27792, 'Morrigan\'s Robe +1', 'Salvage Armor +1', 'Body', 'cells', 150, 'salvage' },
    { 27793, 'Ker\'s Cuirass', 'Salvage II Armor', 'Body', 'cells', 150, 'salvage' },
    { 27794, 'Sigyn\'s Cuirie', 'Salvage II Armor', 'Body', 'cells', 150, 'salvage' },
    { 27795, 'Omodaka Haramaki', 'Salvage II Armor', 'Body', 'cells', 150, 'salvage' },
    { 27796, 'Nabu\'s Jubbah', 'Salvage II Armor', 'Body', 'cells', 150, 'salvage' },
    { 27797, 'Fea\'s Robe', 'Salvage II Armor', 'Body', 'cells', 150, 'salvage' },
    { 27928, 'Ares\' Gauntlets +1', 'Salvage Armor +1', 'Hands', 'cells', 100, 'salvage' },
    { 27929, 'Skadi\'s Bazubands +1', 'Salvage Armor +1', 'Hands', 'cells', 100, 'salvage' },
    { 27930, 'Usukane Gote +1', 'Salvage Armor +1', 'Hands', 'cells', 100, 'salvage' },
    { 27931, 'Marduk\'s Dastanas +1', 'Salvage Armor +1', 'Hands', 'cells', 100, 'salvage' },
    { 27932, 'Morrigan\'s Cuffs +1', 'Salvage Armor +1', 'Hands', 'cells', 100, 'salvage' },
    { 27933, 'Ker\'s Gauntlets', 'Salvage II Armor', 'Hands', 'cells', 100, 'salvage' },
    { 27934, 'Sigyn\'s Bazubands', 'Salvage II Armor', 'Hands', 'cells', 100, 'salvage' },
    { 27935, 'Omodaka Gote', 'Salvage II Armor', 'Hands', 'cells', 100, 'salvage' },
    { 27936, 'Nabu\'s Dastanas', 'Salvage II Armor', 'Hands', 'cells', 100, 'salvage' },
    { 27937, 'Fea\'s Cuffs', 'Salvage II Armor', 'Hands', 'cells', 100, 'salvage' },
    { 28071, 'Ares\' Flanchard +1', 'Salvage Armor +1', 'Legs', 'cells', 125, 'salvage' },
    { 28072, 'Skadi\'s Chausses +1', 'Salvage Armor +1', 'Legs', 'cells', 125, 'salvage' },
    { 28073, 'Usukane Hizayoroi +1', 'Salvage Armor +1', 'Legs', 'cells', 125, 'salvage' },
    { 28074, 'Marduk\'s Shalwar +1', 'Salvage Armor +1', 'Legs', 'cells', 125, 'salvage' },
    { 28075, 'Morrigan\'s Slops +1', 'Salvage Armor +1', 'Legs', 'cells', 125, 'salvage' },
    { 28076, 'Ker\'s Flanchard', 'Salvage II Armor', 'Legs', 'cells', 125, 'salvage' },
    { 28077, 'Sigyn\'s Chausses', 'Salvage II Armor', 'Legs', 'cells', 125, 'salvage' },
    { 28078, 'Omodaka Hizayoroi', 'Salvage II Armor', 'Legs', 'cells', 125, 'salvage' },
    { 28079, 'Nabu\'s Shalwar', 'Salvage II Armor', 'Legs', 'cells', 125, 'salvage' },
    { 28080, 'Fea\'s Slops', 'Salvage II Armor', 'Legs', 'cells', 125, 'salvage' },
    { 28208, 'Ares\' Sollerets +1', 'Salvage Armor +1', 'Feet', 'cells', 100, 'salvage' },
    { 28209, 'Skadi\'s Jambeaux +1', 'Salvage Armor +1', 'Feet', 'cells', 100, 'salvage' },
    { 28210, 'Usukane Sune-Ate +1', 'Salvage Armor +1', 'Feet', 'cells', 100, 'salvage' },
    { 28211, 'Marduk\'s Crackows +1', 'Salvage Armor +1', 'Feet', 'cells', 100, 'salvage' },
    { 28212, 'Morrigan\'s Pigaches +1', 'Salvage Armor +1', 'Feet', 'cells', 100, 'salvage' },
    { 28213, 'Ker\'s Sollerets', 'Salvage II Armor', 'Feet', 'cells', 100, 'salvage' },
    { 28214, 'Sigyn\'s Jambeaux', 'Salvage II Armor', 'Feet', 'cells', 100, 'salvage' },
    { 28215, 'Omodaka Sune-Ate', 'Salvage II Armor', 'Feet', 'cells', 100, 'salvage' },
    { 28216, 'Nabu\'s Crackows', 'Salvage II Armor', 'Feet', 'cells', 100, 'salvage' },
    { 28217, 'Fea\'s Pigaches', 'Salvage II Armor', 'Feet', 'cells', 100, 'salvage' },
    { 22514, 'Living Clock Staff', 'Time Mage', 'Staff', 'hall', 300, 'ambuscade', 'TMG' },
    { 24436, 'Living Clock Hat', 'Time Mage', 'Head', 'hall', 75, 'ambuscade', 'TMG' },
    { 24437, 'Living Clock Garb', 'Time Mage', 'Body', 'hall', 100, 'ambuscade', 'TMG' },
    { 24438, 'Living Clock Cuffs', 'Time Mage', 'Hands', 'hall', 50, 'ambuscade', 'TMG' },
    { 24439, 'Living Clock Pants', 'Time Mage', 'Legs', 'hall', 75, 'ambuscade', 'TMG' },
    { 24440, 'Living Clock Boots', 'Time Mage', 'Feet', 'hall', 50, 'ambuscade', 'TMG' },
    { 24441, 'Stole of Hours', 'Time Mage', 'Neck', 'hall', 100, 'ambuscade', 'TMG' },
    { 24442, 'Sandglass Sash', 'Time Mage', 'Belt', 'hall', 100, 'ambuscade', 'TMG' },
    { 24443, 'Hourglass Mantle', 'Time Mage', 'Back', 'hall', 100, 'ambuscade', 'TMG' },
    { 22515, 'Night Watch Staff', 'Time Mage', 'Staff', 'stones', 200, 'skirmish', 'TMG' },
    { 24444, 'Night Watch Hat', 'Time Mage', 'Head', 'stones', 60, 'skirmish', 'TMG' },
    { 24445, 'Night Watch Coat', 'Time Mage', 'Body', 'stones', 80, 'skirmish', 'TMG' },
    { 24446, 'Night Watch Gloves', 'Time Mage', 'Hands', 'stones', 40, 'skirmish', 'TMG' },
    { 24447, 'Night Watch Slacks', 'Time Mage', 'Legs', 'stones', 60, 'skirmish', 'TMG' },
    { 24448, 'Night Watch Boots', 'Time Mage', 'Feet', 'stones', 40, 'skirmish', 'TMG' },
    { 22519, 'Astral Staff', 'Time Mage', 'Staff', 'silt', 300, 'escha', 'TMG' },
    { 24464, 'Astral Hat', 'Time Mage', 'Head', 'silt', 100, 'escha', 'TMG' },
    { 24465, 'Astral Coat', 'Time Mage', 'Body', 'silt', 150, 'escha', 'TMG' },
    { 24466, 'Astral Gloves', 'Time Mage', 'Hands', 'silt', 75, 'escha', 'TMG' },
    { 24467, 'Astral Slacks', 'Time Mage', 'Legs', 'silt', 100, 'escha', 'TMG' },
    { 24468, 'Astral Boots', 'Time Mage', 'Feet', 'silt', 75, 'escha', 'TMG' },
    { 22517, 'Dusk Staff', 'Time Mage', 'Staff', 'bills', 500, 'dynamis', 'TMG' },
    { 24454, 'Dusk Hat', 'Time Mage', 'Head', 'bills', 200, 'dynamis', 'TMG' },
    { 24455, 'Dusk Coat', 'Time Mage', 'Body', 'bills', 300, 'dynamis', 'TMG' },
    { 24456, 'Dusk Gloves', 'Time Mage', 'Hands', 'bills', 150, 'dynamis', 'TMG' },
    { 24457, 'Dusk Slacks', 'Time Mage', 'Legs', 'bills', 200, 'dynamis', 'TMG' },
    { 24458, 'Dusk Boots', 'Time Mage', 'Feet', 'bills', 150, 'dynamis', 'TMG' },
    { 22518, 'Moonlit Staff', 'Time Mage', 'Staff', 'omen', 500, 'omen', 'TMG' },
    { 24459, 'Moonlit Hat', 'Time Mage', 'Head', 'omen', 200, 'omen', 'TMG' },
    { 24460, 'Moonlit Coat', 'Time Mage', 'Body', 'omen', 300, 'omen', 'TMG' },
    { 24461, 'Moonlit Gloves', 'Time Mage', 'Hands', 'omen', 150, 'omen', 'TMG' },
    { 24462, 'Moonlit Slacks', 'Time Mage', 'Legs', 'omen', 200, 'omen', 'TMG' },
    { 24463, 'Moonlit Boots', 'Time Mage', 'Feet', 'omen', 150, 'omen', 'TMG' },
    { 22520, 'Stargazer Staff', 'Time Mage', 'Staff', 'ember', 150, 'odyssey', 'TMG' },
    { 24469, 'Stargazer Crown', 'Time Mage', 'Head', 'aegis', 150, 'odyssey', 'TMG' },
    { 24470, 'Stargazer Coat', 'Time Mage', 'Body', 'aegis', 150, 'odyssey', 'TMG' },
    { 24471, 'Stargazer Gloves', 'Time Mage', 'Hands', 'aegis', 150, 'odyssey', 'TMG' },
    { 24472, 'Stargazer Slacks', 'Time Mage', 'Legs', 'aegis', 150, 'odyssey', 'TMG' },
    { 24473, 'Stargazer Boots', 'Time Mage', 'Feet', 'aegis', 150, 'odyssey', 'TMG' },
    { 22516, 'Eclipse Staff', 'Time Mage', 'Staff', 'galli', 350, 'sortie', 'TMG' },
    { 24449, 'Eclipse Hat', 'Time Mage', 'Head', 'galli', 150, 'sortie', 'TMG' },
    { 24450, 'Eclipse Coat', 'Time Mage', 'Body', 'galli', 200, 'sortie', 'TMG' },
    { 24451, 'Eclipse Gloves', 'Time Mage', 'Hands', 'galli', 100, 'sortie', 'TMG' },
    { 24452, 'Eclipse Slacks', 'Time Mage', 'Legs', 'galli', 150, 'sortie', 'TMG' },
    { 24453, 'Eclipse Boots', 'Time Mage', 'Feet', 'galli', 100, 'sortie', 'TMG' },
    { 22803, 'Foundry Cannon', 'Machinist', 'Marksmanship', 'hall', 300, 'ambuscade', 'MCH' },
    { 25015, 'Foundry Goggles', 'Machinist', 'Head', 'hall', 75, 'ambuscade', 'MCH' },
    { 25016, 'Foundry Harness', 'Machinist', 'Body', 'hall', 100, 'ambuscade', 'MCH' },
    { 25017, 'Foundry Mitts', 'Machinist', 'Hands', 'hall', 50, 'ambuscade', 'MCH' },
    { 25018, 'Foundry Breeches', 'Machinist', 'Legs', 'hall', 75, 'ambuscade', 'MCH' },
    { 25019, 'Foundry Boots', 'Machinist', 'Feet', 'hall', 50, 'ambuscade', 'MCH' },
    { 25033, 'Master Gauge', 'Machinist', 'Neck', 'hall', 100, 'ambuscade', 'MCH' },
    { 25035, 'Revolver Belt', 'Machinist', 'Belt', 'hall', 100, 'ambuscade', 'MCH' },
    { 25031, 'Fanwheel Mantle', 'Machinist', 'Back', 'hall', 100, 'ambuscade', 'MCH' },
    { 22804, 'Siege Repeater', 'Machinist', 'Marksmanship', 'stones', 200, 'skirmish', 'MCH' },
    { 25020, 'Siege Helm', 'Machinist', 'Head', 'stones', 60, 'skirmish', 'MCH' },
    { 25021, 'Siege Mail', 'Machinist', 'Body', 'stones', 80, 'skirmish', 'MCH' },
    { 25022, 'Siege Gauntlets', 'Machinist', 'Hands', 'stones', 40, 'skirmish', 'MCH' },
    { 25023, 'Siege Cuisses', 'Machinist', 'Legs', 'stones', 60, 'skirmish', 'MCH' },
    { 25024, 'Siege Greaves', 'Machinist', 'Feet', 'stones', 40, 'skirmish', 'MCH' },
    { 22805, 'Storm Coil Gun', 'Machinist', 'Marksmanship', 'silt', 300, 'escha', 'MCH' },
    { 25025, 'Storm Coil Visor', 'Machinist', 'Head', 'silt', 100, 'escha', 'MCH' },
    { 25026, 'Storm Coil Coat', 'Machinist', 'Body', 'silt', 150, 'escha', 'MCH' },
    { 25027, 'Storm Coil Gloves', 'Machinist', 'Hands', 'silt', 75, 'escha', 'MCH' },
    { 25028, 'Storm Coil Cuisses', 'Machinist', 'Legs', 'silt', 100, 'escha', 'MCH' },
    { 25029, 'Storm Coil Greaves', 'Machinist', 'Feet', 'silt', 75, 'escha', 'MCH' },
    { 22809, 'Fathom Harpoon', 'Machinist', 'Marksmanship', 'bills', 500, 'dynamis', 'MCH' },
    { 25036, 'Fathom Helm', 'Machinist', 'Head', 'bills', 200, 'dynamis', 'MCH' },
    { 25037, 'Fathom Mail', 'Machinist', 'Body', 'bills', 300, 'dynamis', 'MCH' },
    { 25038, 'Fathom Gauntlets', 'Machinist', 'Hands', 'bills', 150, 'dynamis', 'MCH' },
    { 25039, 'Fathom Cuisses', 'Machinist', 'Legs', 'bills', 200, 'dynamis', 'MCH' },
    { 25040, 'Fathom Boots', 'Machinist', 'Feet', 'bills', 150, 'dynamis', 'MCH' },
    { 22810, 'Aeronaut Repeater', 'Machinist', 'Marksmanship', 'omen', 500, 'omen', 'MCH' },
    { 25041, 'Aeronaut Goggles', 'Machinist', 'Head', 'omen', 200, 'omen', 'MCH' },
    { 25042, 'Aeronaut Coat', 'Machinist', 'Body', 'omen', 300, 'omen', 'MCH' },
    { 25043, 'Aeronaut Gloves', 'Machinist', 'Hands', 'omen', 150, 'omen', 'MCH' },
    { 25044, 'Aeronaut Breeches', 'Machinist', 'Legs', 'omen', 200, 'omen', 'MCH' },
    { 25045, 'Aeronaut Boots', 'Machinist', 'Feet', 'omen', 150, 'omen', 'MCH' },
    { 22811, 'Reactor Rifle', 'Machinist', 'Marksmanship', 'ember', 150, 'odyssey', 'MCH' },
    { 25046, 'Reactor Visor', 'Machinist', 'Head', 'aegis', 150, 'odyssey', 'MCH' },
    { 25047, 'Reactor Harness', 'Machinist', 'Body', 'aegis', 150, 'odyssey', 'MCH' },
    { 25048, 'Reactor Gauntlets', 'Machinist', 'Hands', 'aegis', 150, 'odyssey', 'MCH' },
    { 25049, 'Reactor Cuisses', 'Machinist', 'Legs', 'aegis', 150, 'odyssey', 'MCH' },
    { 25050, 'Reactor Greaves', 'Machinist', 'Feet', 'aegis', 150, 'odyssey', 'MCH' },
    { 22812, 'Firebird Cannon', 'Machinist', 'Marksmanship', 'galli', 350, 'sortie', 'MCH' },
    { 25051, 'Firebird Crown', 'Machinist', 'Head', 'galli', 150, 'sortie', 'MCH' },
    { 25052, 'Firebird Coat', 'Machinist', 'Body', 'galli', 200, 'sortie', 'MCH' },
    { 25053, 'Firebird Claws', 'Machinist', 'Hands', 'galli', 100, 'sortie', 'MCH' },
    { 25054, 'Firebird Hose', 'Machinist', 'Legs', 'galli', 150, 'sortie', 'MCH' },
    { 25055, 'Firebird Boots', 'Machinist', 'Feet', 'galli', 100, 'sortie', 'MCH' },
}
local CURRENCIES =
{
    { 'ember', '[EGZ]ember', 'Ember Shards', 'Shards' },
    { 'aegis', '[EGZ]aegis', 'Aegis Plates', 'Plates' },
    { 'lustre', '[EGZ]lustre', 'Lustre Beads', 'Beads' },
    { 'omen', '[EGZ]omen', 'Omen Marks', 'Marks' },
    { 'crown', '[EGZ]crown', 'Ou\'s Crowns', 'Crowns' },
    { 'galli', '[EGZ]galli', 'Gallimaufry', 'Galli' },
    { 'bills', '[EGZ]bills', 'Dynamis Bills', 'Bills' },
    { 'plates', '[EGZ]plates', 'Heavy Metal Plates', 'Plates' },
    { 'cards', '[EGZ]cards', 'Artifact Cards', 'Cards' },
    { 'shards', '[EGZ]shards', 'Relic Shards', 'Shards' },
    { 'seals', '[EGZ]seals', 'Empyrean Seals', 'Seals' },
    { 'hall', '[EGZ]hall', 'Hallmarks', 'Hallmarks' },
    { 'silt', '[EGZ]silt', 'Escha Silt', 'Silt' },
    { 'medals', '[EGZ]medals', 'Battle Medals', 'Medals' },
    { 'stones', '[EGZ]stones', 'Skirmish Stones', 'Stones' },
    { 'units', '[EGZ]units', 'Limbus Units', 'Units' },
    { 'alex', '[EGZ]alex', 'Alexandrite', 'Alexandrite' },
    { 'beads', '[EGZ]beads', 'Escha Beads', 'Beads' },
    { 'bayld', '[EGZ]bayld', 'Bayld', 'Bayld' },
    { 'gallant', '[EGZ]gallant', 'Badges of Gallantry', 'Badges' },
    { 'impri', '[EGZ]impri', 'Imprimaturs', 'Imprimaturs' },
    { 'accol', '[EGZ]accol', 'Unity Accolades', 'Accolades' },
    { 'segs', '[EGZ]segs', 'Mog Segments', 'Segments' },
    { 'dompt', '[EGZ]dompt', 'Domain Points', 'Domain' },
    { 'souls', '[EGZ]souls', 'Tartarian Souls', 'Souls' },
    { 'lens', '[EGZ]lens', 'Tribulens', 'Tribulens' },
    { 'cells', '[EGZ]cells', 'Salvage Cells', 'Cells' },
}
local EXTRA =
{
}
local AUGMENTS =
{
    [20509] = { { 45, 6 } },
    [20510] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [20511] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [20512] = { { 45, 6 }, { 512, 10 }, { 513, 10 } },
    [20515] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [20843] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [20890] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [20935] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [21025] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [21147] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [21683] = { { 45, 6 } },
    [21684] = { { 45, 6 }, { 512, 10 }, { 514, 11 } },
    [21685] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [21694] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [21756] = { { 45, 6 } },
    [21757] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [21758] = { { 45, 6 }, { 512, 10 }, { 513, 10 } },
    [21808] = { { 45, 6 }, { 343, 7 } },
    [21809] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [21810] = { { 45, 6 }, { 512, 10 }, { 513, 10 }, { 516, 10 }, { 517, 10 } },
    [21857] = { { 45, 6 } },
    [21858] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [21859] = { { 45, 6 }, { 512, 10 }, { 514, 11 } },
    [21954] = { { 45, 6 }, { 332, 3 } },
    [21955] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [21956] = { { 45, 6 }, { 512, 10 }, { 515, 10 } },
    [22060] = { { 45, 6 }, { 40, 4 } },
    [22061] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [22062] = { { 45, 6 }, { 23, 14 }, { 35, 9 } },
    [22063] = { { 45, 6 } },
    [22064] = { { 45, 6 } },
    [22129] = { { 45, 6 }, { 41, 3 } },
    [22130] = { { 45, 6 }, { 512, 10 }, { 513, 10 } },
    [22131] = { { 45, 6 }, { 27, 9 }, { 35, 9 } },
    [22139] = { { 45, 4 }, { 27, 9 }, { 35, 9 } },
    [22140] = { { 45, 6 }, { 142, 4 } },
    [22141] = { { 45, 5 }, { 27, 9 }, { 35, 9 } },
    [22142] = { { 45, 6 }, { 512, 10 }, { 515, 10 } },
    [22143] = { { 45, 6 }, { 27, 9 }, { 35, 9 } },
}
local STACK = { [22292] = 99 }
local CURRENCY_CAP = 99999
local CAPES =
{
    names =
    {
        [26246] = 'Cichol\'s Mantle',
        [26247] = 'Segomo\'s Mantle',
        [26248] = 'Alaunus\'s Cape',
        [26249] = 'Taranus\'s Cape',
        [26250] = 'Sucellos\'s Cape',
        [26251] = 'Toutatis\'s Cape',
        [26252] = 'Rudianos\'s Mantle',
        [26253] = 'Ankou\'s Mantle',
        [26254] = 'Artio\'s Mantle',
        [26255] = 'Intarabus\'s Cape',
        [26256] = 'Belenus\'s Cape',
        [26257] = 'Smertrios\'s Mantle',
        [26258] = 'Andartia\'s Mantle',
        [26259] = 'Brigantia\'s Mantle',
        [26260] = 'Campestres\'s Cape',
        [26261] = 'Rosmerta\'s Cape',
        [26262] = 'Camulus\'s Mantle',
        [26263] = 'Visucius\'s Mantle',
        [26264] = 'Senuna\'s Mantle',
        [26265] = 'Lugh\'s Cape',
        [26266] = 'Nantosuelta\'s Cape',
        [26267] = 'Ogma\'s Cape',
    },
    kinds =
    {
        { name = 'Thread', price = 60, options =
        {
            { 'STR +11', 512, 10 },
            { 'DEX +11', 513, 10 },
            { 'VIT +11', 514, 10 },
            { 'AGI +11', 515, 10 },
            { 'INT +11', 516, 10 },
            { 'MND +11', 517, 10 },
            { 'CHR +8', 518, 7 },
            { 'HP +39', 79, 12 },
            { 'MP +60', 83, 19 },
            { 'Pet: Accuracy, Attack and ranged +12', 124, 11 },
            { 'Pet: Magic Accuracy, Magic Damage +10', 125, 9 },
        } },
        { name = 'Dust', price = 60, options =
        {
            { 'Accuracy, Attack +10', 68, 9 },
            { 'Ranged Accuracy, Ranged Attack +9', 69, 8 },
            { 'Magic Accuracy, Magic Damage +10', 80, 9 },
            { 'Evasion +10', 31, 9 },
            { 'Magic Evasion +10', 37, 9 },
        } },
        { name = 'Sap', price = 100, options =
        {
            { 'Weapon skill damage +3%', 327, 2 },
            { 'Critical hit rate +4%', 41, 3 },
            { 'Store TP +8', 142, 7 },
            { 'Double Attack +6%', 143, 5 },
            { 'Haste +5%', 49, 4 },
            { 'Dual Wield +5', 146, 4 },
            { 'Enmity +8', 39, 7 },
            { 'Enmity -5', 40, 4 },
            { 'Snapshot +3', 211, 2 },
            { 'Magic Attack Bonus +10', 133, 9 },
            { 'Fast Cast +5%', 140, 4 },
            { 'Cure potency +10%', 329, 9 },
            { 'Waltz potency +5%', 330, 4 },
            { 'Pet: Regen +5', 110, 4 },
            { 'Pet: Haste +5%', 111, 4 },
        } },
        { name = 'Dye', price = 40, options =
        {
            { 'STR +6', 512, 5 },
            { 'DEX +6', 513, 5 },
            { 'VIT +6', 514, 5 },
            { 'AGI +6', 515, 5 },
            { 'INT +6', 516, 5 },
            { 'MND +6', 517, 5 },
            { 'CHR +4', 518, 3 },
            { 'HP +20', 78, 9 },
            { 'MP +20', 82, 9 },
            { 'Accuracy +8', 23, 7 },
            { 'Attack +6', 25, 5 },
            { 'Ranged Accuracy +5', 27, 4 },
            { 'Ranged Attack +5', 29, 4 },
            { 'Magic Accuracy +5', 35, 4 },
            { 'Magic Damage +5', 362, 4 },
            { 'Evasion +5', 31, 4 },
            { 'Magic Evasion +5', 37, 4 },
            { 'Pet: Accuracy, Ranged Accuracy +8', 96, 7 },
            { 'Pet: Attack, Ranged Attack +6', 97, 5 },
            { 'Pet: Magic Accuracy +5', 100, 4 },
            { 'Pet: Magic Damage +5', 126, 4 },
        } },
        { name = 'Resin', price = 60, options =
        {
            { 'DEF +10', 33, 9 },
            { 'Evasion +9', 1153, 2 },
            { 'Magic Evasion +9', 1154, 2 },
            { 'Physical damage taken -5%', 54, 4 },
            { 'Magic damage taken -5%', 55, 4 },
            { 'Damage taken -3%', 71, 2 },
            { 'Regen +3', 137, 2 },
            { 'Counter +6', 145, 5 },
            { 'Shield block rate +5%', 363, 4 },
            { 'Parrying rate +5%', 1472, 4 },
            { 'Status ailment resistance +5', 61, 4 },
            { 'Spell interruption rate -10%', 53, 9 },
            { 'Pet: Physical damage taken -5%', 118, 4 },
            { 'Pet: Magic damage taken -5%', 127, 4 },
            { 'Pet: Damage taken -3%', 112, 2 },
            { 'Pet: Regen +3', 110, 2 },
        } },
    },
}
-- CATALOG END

local ZONE_ID   = 291                             -- Reisenjima
local ZONE_NAME = 'Reisenjima'
local LEVEL     = { 91, 91 }                      -- normal monsters
local NM_LEVEL  = { 91, 91 }
-- Endgame grind: every camp monster is tougher than a plain level 91 of its family; NMs much more so.
local MOB_HPP   = 150                             -- camp monster: +150% HP
local MOB_ATTP  = 15                              -- +15% attack
local MOB_DEFP  = 0
local NM_HPP    = 1700                            -- notorious monster: +1700% HP (18 times a plain one)
local NM_ATTP   = 30
local NM_DEFP   = 0
local NM_EVERY  = { 18 * 60, 22 * 60 }            -- seconds between a notorious monster's fall (or the opening) and the next
local DROP      = { 1, 3 }
local NM_DROP   = { 15, 25 }
local PER_CAMP  = 12                              -- normal monsters in each camp
local RESPAWN_MS = 90000
local FIRST_MS  = 3000
local MOOGLE    = 2430                            -- Camp Moogle look
local AGAIN_S   = 10                              -- second talk within this many seconds = go
local RANGE     = 20                              -- party members this close to the leader go along
local PULL_MS   = 4000
local PULL_WAIT = 20
local PULL_MAX  = 55                              -- the zone sends only monsters this close to the leader (his camp)
local SETTLE_S  = 20                              -- no pulls until the leader has been at the camp this long
local STUCK_S   = 20
local SKIP_S    = 120
local READY_HP  = 50
local SPREAD    = 5                               -- yalms between monsters that share a spot

-- The three camps. base = { monster, zone }: an existing monster in that zone's data/zones/<zone>/mobs.yaml (server v0.5.9+
-- picks it by name, v0.22.2; before, by group number); spare = taken instead when the server cannot find base. look and
-- skills are Reisenjima's own for that family. spots = points inside the zone's own spawn areas for that family
-- (data/zones/Reisenjima regions.yaml), three monsters at each; arrive = where travellers land and the Camp Moogle
-- stands, 25-31 yalms from the nearest monster. No camp links: the zone sends one monster at a time.
local CAMPS =
{
    {
        key = 'ember', name = 'Fangwood Ridge', family = 'Tiger', base = { 'Wajaom_Tiger', 73 }, look = 308, skills = 242,
        mob = 'Ridge Tiger', nm = 'Cinderfang Sovereign', link = false,
        arrive = { -569.881, -31.070, -353.180, 224 },
        spots  = { { -547.112, -29.500, -374.220 }, { -552.612, -31.110, -379.720 }, { -537.212, -27.940, -374.220 },
                   { -552.612, -31.830, -391.820 } },
    },
    {
        key = 'aegis', name = 'Carapace Hollow', family = 'Beetle', base = { 'Fungus_Beetle', 77 }, look = 410, skills = 49,
        mob = 'Bulwark Beetle', nm = 'Ironhorn Colossus', link = false,
        arrive = { 183.215, -91.400, 445.769, 64 },
        spots  = { { 190.750, -99.740, 469.750 }, { 185.250, -99.810, 477.450 }, { 190.750, -102.070, 480.750 },
                   { 185.250, -100.010, 484.050 } },
    },
    {
        key = 'lustre', name = 'Scythegrass Lea', family = 'Mantis', base = { 'Mired_Mantis', 287 }, look = 2945, skills = 340,
        spare = { 'Territorial_Mantis', 291 },     -- same family, Reisenjima's own
        mob = 'Gleaming Mantis', nm = 'Prismblade Matriarch', link = false,
        arrive = { -419.768, -41.400, 91.436, 32 },
        spots  = { { -403.101, -52.890, 112.689 }, { -405.944, -53.060, 118.563 }, { -395.401, -52.900, 113.789 },
                   { -406.401, -51.720, 125.916 } },
    },
}

-- The entry NPC: Lower Jeuno, beside Home Point #1 (-98.588, 0, -183.416), a little south of it; Alrauverat stands
-- 3.5 yalms west of the Home Point and the Outpost Warper (when on) two yalms east.
local GATE = { zone = 245, zoneName = 'Lower_Jeuno', x = -100.2, y = 0.0, z = -186.2, rot = 32, name = 'Endgame Warden' }

local CUR = {}           -- key -> { var, name, short }
for _, c in ipairs(CURRENCIES) do
    CUR[c[1]] = { var = c[2], name = c[3], short = c[4] }
end

local BY_ID = {}         -- item id -> catalog row
local OFFERS = {}        -- item id -> its rows in the catalog's order: a few pieces are sold in two shops, each at its own price
for _, r in ipairs(CATALOG) do
    BY_ID[r[1]] = { id = r[1], name = r[2], group = r[3], slot = r[4], cur = r[5], price = r[6], own = r[8] }
    OFFERS[r[1]] = OFFERS[r[1]] or {}
    table.insert(OFFERS[r[1]], BY_ID[r[1]])
end

-- slots[c][i] = { x, y, z, spot = spot index, round = 0 on the spot, 1+ beside it }
for _, c in ipairs(CAMPS) do
    c.slots = {}
    for i = 1, PER_CAMP do
        local si = (i - 1) % #c.spots + 1
        local s  = c.spots[si]
        c.slots[i] = { s[1], s[2], s[3], spot = si, round = math.floor((i - 1) / #c.spots) }
    end
end

local function say(p, text)
    p:printToPlayer(text, 29)
end

local function call(p, f, ...)   -- a method that may not exist on this server: nil instead of an error
    local ok, v = pcall(function(...)
        return p[f](p, ...)
    end, ...)
    return ok and v
end

-- a chat line holds about 150 characters: a longer body goes out in parts, '+part' for each but the last and '.part' for the
-- last, cut at spaces (the addon's C.join puts them together again)
local PART = 110
local function reply(p, rid, body)
    if #body <= PART then
        p:printToPlayer('#egz1 ' .. rid .. ' ' .. body, 29)
        return
    end
    while #body > PART do
        local cut = PART
        while cut > 1 and body:sub(cut, cut) ~= ' ' do
            cut = cut - 1
        end
        if cut == 1 then
            break
        end
        p:printToPlayer('#egz1 ' .. rid .. ' +' .. body:sub(1, cut - 1), 29)
        body = body:sub(cut + 1)
    end
    p:printToPlayer('#egz1 ' .. rid .. ' .' .. body, 29)
end

-- Currencies -------------------------------------------------------------------------------------------------------
local function balance(p, key)
    return math.max(0, p:getCharVar(CUR[key].var))
end

-- Boss activities (Omen, Sortie, ...): each has its own zone, bosses, currency and shop section. ACTS is filled below.
local ACTS = {}

-- at the camps: in their zone, and not there for a boss of an activity that shares it (Reisenjima)
local function inside(p)
    if p:getZoneID() ~= ZONE_ID then
        return false
    end
    local a = ACTS[p:getCharVar('[EGZ]act')]
    return not (a and a.zones[ZONE_ID])
end

-- The Road to Sortie (v0.8.0): nine steps, each a bit harder than the one before. HP sets how long a fight lasts (estimates): steps
-- 1-4 for a squad in the step before's gear (1 minute, 1.5-2, 2-3, 2.5-3.5), steps 5-9 for one already in full Odyssey gear
-- (3-4, 3.5-4.5, 4-5, 4.5-5, 7-8; Aminon 9-10), so they stay fights later; weaker gear takes longer. The levels stay at
-- 92 or below on purpose: every level over 75 costs a level 75 player 4 accuracy and 0.05 of the damage ratio on this server, so
-- at 95-99 a third of all swings would miss. hpp and attp are bonuses in percent; top = an activity's hardest boss. Step 8 is the
-- Odyssey camps (LEVEL, MOB_HPP, NM_HPP above; a test checks they agree). Nothing is locked: every step is open from the start.
ACTS.steps =
{
    { level = 79, hpp =  400, top =  400, attp =  0 },   -- 1 Reives (the Adoulin starter sets)
    { level = 80, hpp =  600, top =  600, attp =  0 },   -- 2 Ambuscade
    { level = 84, hpp =  850, top =  850, attp =  5 },   -- 3 Reforge; Skirmish (82, 800, 0) and Salvage (85, 875, 5) with numbers of their own
    { level = 86, hpp =  900, top = 1100, attp = 10 },   -- 4 Escha, hard Ambuscade
    { level = 88, hpp = 1500, top = 1900, attp = 15 },   -- 5 Dynamis, Trials, Abyssea, Geas Fete, Delve
    { level = 89, hpp = 1550, top = 1950, attp = 20 },   -- 6 Omen, Battlefields
    { level = 90, hpp = 1650, top = 2100, attp = 25 },   -- 7 Limbus
    { level = 91, hpp = 1700, top = 2200, attp = 30 },   -- 8 Odyssey (the camps' notorious monsters, and the Gaol; top: Gogmagog)
    { level = 92, hpp = 2500, top = 3300, attp = 40 },   -- 9 Sortie (top: Aminon)
}

-- the activity whose zone the player is in, and its index; when two share the zone, the one the player travelled for ([EGZ]act)
local function actOf(p)
    local z = p:getZoneID()
    local first, k = nil, 0
    for i, a in ipairs(ACTS) do
        if a.zones[z] and (z ~= ZONE_ID or p:getCharVar('[EGZ]act') == i) then
            if not first then
                first, k = a, i
            elseif p:getCharVar('[EGZ]act') == i then
                return a, i
            end
        end
    end
    return first, k
end

local function isActZone(z)
    for _, a in ipairs(ACTS) do
        if a.zones[z] then
            return true
        end
    end
    return false
end

local function inAny(p)                          -- the camps or an activity's arenas
    return inside(p) or actOf(p) ~= nil
end

local actMask -- forward: which bosses of an activity are up (bit i-1 for boss i)

-- ST <each currency, in CURRENCIES order> <where: 0 outside, 1 camps, 1+k activity k> <camp or boss> <mask of each activity>
local function statusBody(p)
    local where, at = 0, 0
    if inside(p) then
        where, at = 1, p:getCharVar('[EGZ]camp')
    else
        local a, k = actOf(p)
        if a then
            where, at = 1 + k, p:getCharVar('[EGZ]boss')
        end
    end
    local parts = { 'ST' }
    for _, c in ipairs(CURRENCIES) do
        parts[#parts + 1] = tostring(balance(p, c[1]))
    end
    parts[#parts + 1] = tostring(where)
    parts[#parts + 1] = tostring(at)
    for _, a in ipairs(ACTS) do
        parts[#parts + 1] = tostring(actMask and actMask(a) or 0)
    end
    return table.concat(parts, ' ')
end

local function pushStatus(p)   -- unasked: the addon and the Desk keep their totals current
    reply(p, '0', statusBody(p))
end

local function credit(p, key, n)
    local now = balance(p, key)
    local new = math.min(CURRENCY_CAP, now + n)
    p:setCharVar(CUR[key].var, new)
    return new - now, new
end

-- Party helpers ----------------------------------------------------------------------------------------------------
local function isLeader(p)
    local party = call(p, 'getParty') or {}
    if #party <= 1 then
        return true
    end

    local lid = call(p, 'getLeaderID')
    return not lid or lid == 0 or lid == p:getID()
end

local function blocked(p)
    if xi.hardcore and xi.hardcore.noFastTravel and xi.hardcore.noFastTravel(p) then return 'HARDCORE_NO_FAST_TRAVEL' end
    if p:isDead() then return 'NOT_IDLE' end
    if call(p, 'isInEvent') then return 'NOT_IDLE' end
    if call(p, 'isEngaged') or call(p, 'hasEnmity') then return 'IN_COMBAT' end
    if p:getInstance() ~= nil then return 'NOT_FROM_HERE' end
    if xi.effect and xi.effect.BATTLEFIELD and p:hasStatusEffect(xi.effect.BATTLEFIELD) then return 'NOT_FROM_HERE' end
    return nil
end

local function keepOrigin(p)
    if inAny(p) then
        return   -- moving between the camps and the activities' arenas: the way home stays the first one
    end
    local pos = p:getPos()
    p:setCharVar('[EGZ]zone', p:getZoneID())
    p:setCharVar('[EGZ]x', math.floor(pos.x * 1000 + 0.5))
    p:setCharVar('[EGZ]y', math.floor(pos.y * 1000 + 0.5))
    p:setCharVar('[EGZ]z', math.floor(pos.z * 1000 + 0.5))
    p:setCharVar('[EGZ]rot', pos.rot or 0)
end

local function sendBack(player)
    local zone = player:getCharVar('[EGZ]zone')
    player:setCharVar('[EGZ]zone', 0)
    player:setCharVar('[EGZ]camp', 0)
    player:setCharVar('[EGZ]boss', 0)
    player:setCharVar('[EGZ]act', 0)
    if zone > 0 and zone ~= ZONE_ID and not isActZone(zone) then
        player:setPos(player:getCharVar('[EGZ]x') / 1000, player:getCharVar('[EGZ]y') / 1000,
            player:getCharVar('[EGZ]z') / 1000, player:getCharVar('[EGZ]rot'), zone)
    else
        player:warp()
    end
end

local function campOk(n)
    return type(n) == 'number' and CAMPS[n] ~= nil
end

local Pull                                          -- forward: the squad's puller here (below)
local settled = {}   -- player id -> os.time() of arriving at a camp (zoning in or moving camp)

local function moveIn(p, n)   -- from another zone
    local a = CAMPS[n].arrive
    p:setCharVar('[EGZ]camp', n)
    p:setCharVar('[EGZ]boss', 0)
    p:setCharVar('[EGZ]act', 0)
    Pull.moved(p)
    if p:getZoneID() == ZONE_ID then      -- from a boss in the same zone
        settled[p:getID()] = os.time()
        p:setPos(a[1], a[2], a[3], a[4])
    else
        p:setPos(a[1], a[2], a[3], a[4], ZONE_ID)
    end
end

-- Entry ------------------------------------------------------------------------------------------------------------
local function plan(p)
    local why = blocked(p)
    if why then
        return nil, why
    end

    local party = call(p, 'getParty') or { p }
    for _, mate in ipairs(party) do
        if mate:getID() ~= p:getID() and inside(mate) then
            return { join = true, camp = math.max(1, mate:getCharVar('[EGZ]camp')) }
        end
    end

    if not isLeader(p) then
        return nil, 'ONLY_THE_PARTY_LEADER_OPENS_IT'
    end

    local members = { p }
    for _, mate in ipairs(party) do
        if mate:getID() ~= p:getID() and mate:getZoneID() == p:getZoneID() and not blocked(mate)
            and mate:checkDistance(p) <= RANGE
        then
            members[#members + 1] = mate
        end
    end

    return { open = members }
end

local function go(p, pl, n)
    if pl.join then
        keepOrigin(p)
        moveIn(p, campOk(pl.camp) and pl.camp or n)
        return 1
    end

    for _, mate in ipairs(pl.open) do
        keepOrigin(mate)
        if mate:getID() ~= p:getID() then
            say(mate, string.format('Endgame Zone: %s is taking the party to %s.', p:getName(), CAMPS[n].name))
        end
    end
    for _, mate in ipairs(pl.open) do
        moveIn(mate, n)
    end
    return #pl.open
end

local WHY =
{
    TIME_MAGE_ONLY                 = 'Only a Time Mage can buy that.',
    MACHINIST_ONLY                 = 'Only a Machinist can buy that.',
    NO_SUCH_CAPE                   = 'That cape is not in your main inventory any more.',
    TAKE_IT_OFF                    = 'Take the cape off first.',
    OTHER_AUGMENTS                 = 'That cape has other augments (Augment Artisan); it is left alone.',
    SAME_AUGMENT                   = 'The cape has that one already.',
    AUGMENT_FAILED                 = 'The cape could not be changed; it is as it was and nothing was taken.',
    HARDCORE_NO_FAST_TRAVEL        = 'Hardcore characters cannot use fast travel.',
    NOT_IDLE                       = 'Not now (you are busy or knocked out).',
    IN_COMBAT                      = 'Not while you are fighting.',
    NOT_FROM_HERE                  = 'Not from here (leave the instance or battlefield first).',
    ONLY_THE_PARTY_LEADER_OPENS_IT = 'Only the party leader can take the party in (or join when the party is already there).',
    NOT_INSIDE                     = 'You are not in the Endgame Zone.',
    BAD_BOSS                       = 'There is no such boss.',
    BAD_CAMP                       = 'There is no such camp.',
    NO_SUCH_ITEM                   = 'That item is not sold here.',
    PRICE_CHANGED                  = 'The price changed; refresh the list.',
    NOT_ENOUGH                     = 'Not enough currency.',
    INVENTORY_FULL                 = 'Your inventory is full.',
    CANNOT_CARRY                   = 'You cannot carry that item (a rare item you already have?). Nothing was taken.',
}

local function campList()
    local t = {}
    for i, c in ipairs(CAMPS) do
        t[#t + 1] = string.format('%d %s (%s, %s)', i, c.name, c.family, CUR[c.key].name)
    end
    return table.concat(t, '; ')
end

-- The zone: monsters, notorious monsters and the Camp Moogles ----------------------------------------------------------
-- One box for the zone, made when Reisenjima starts.
local box = nil

local function later(ms, fn)
    if box and box.timer then
        box.timer:timer(ms, fn)
    end
end

local function players()
    local list = {}
    if box and box.zone then
        for _, v in pairs(box.zone:getPlayers() or {}) do
            list[#list + 1] = v
        end
    end
    return list
end

local function placeSlot(s, spot)
    if s.round == 0 then
        return s[1], s[2], s[3]
    end

    local zone = box.zone
    if not (zone and zone.isNavigablePoint) then
        return s[1], s[2], s[3]
    end

    local start = (spot * 53 + (s.round - 1) * 150) % 360
    for _, d in ipairs({ SPREAD, SPREAD / 2 }) do
        for k = 0, 7 do
            local a  = math.rad(start + k * 45)
            local pt = { x = s[1] + d * math.cos(a), y = s[2], z = s[3] + d * math.sin(a) }
            local ok, good = pcall(zone.isNavigablePoint, zone, pt)
            if ok and good then
                return pt.x, pt.y, pt.z
            end
        end
    end

    return s[1], s[2], s[3]
end

local function payOut(c, lo, hi, what)
    for _, v in ipairs(players()) do
        local n = math.random(lo, hi)
        local got, total = credit(v, c.key, n)
        if got > 0 then
            say(v, string.format('Endgame Zone: %s - you obtain %d %s (%d).', what, got, CUR[c.key].name, total))
        else
            say(v, string.format('Endgame Zone: you already hold the most %s (%d).', CUR[c.key].name, total))
        end
        pushStatus(v)
    end
end

local function makeMob(c, base, name, packetName, x, y, z, lv)
    return box.zone:insertDynamicEntity({
        objtype              = xi.objType.MOB,
        name                 = name,
        packetName           = packetName,
        x                    = x,
        y                    = y,
        z                    = z,
        rotation             = math.random(0, 255),
        look                 = c.look,
        template             = base[1],
        templateZone         = base[2],
        minLevel             = lv[1],
        maxLevel             = lv[2],
        skillList            = c.skills,
        spellList            = c.spells,
        releaseIdOnDisappear = true,
    })
end

local function newMob(c, ...)
    local mob = makeMob(c, c.base, ...)
    if not mob and c.spare then
        mob = makeMob(c, c.spare, ...)
        if mob then
            print(string.format('[egz_endgame] %s: base monster %s not found, %s is used', c.name, c.base[1], c.spare[1]))
            c.base, c.spare = c.spare, nil      -- from now on, without asking for the missing one again
        end
    end
    return mob
end

local function prepare(mob, c, x, y, z)
    mob:setSpawn(x, y, z, 0)
    if not c.link then
        mob:setMobMod(xi.mobMod.NO_LINK, 1)
    end
    if xi.mobMod.NO_DROPS then
        mob:setMobMod(xi.mobMod.NO_DROPS, 1)   -- the camp's currency is the reward; no drops from the borrowed monsters
    end
end

local levelNoted = false

-- A safety check: the level is set again right after spawn if it is not the camp's (setMobLevel works the stats out).
-- The 121-126 seen in game in v0.2.2 was the mobdb addon's retail list, not the server; the installer fixes that.
local function holdLevel(mob, lv)
    local want = math.random(lv[1], lv[2])
    local got = mob:getMainLvl()
    if got ~= want then
        mob:setMobLevel(want)
        if not levelNoted then
            levelNoted = true
            print(string.format('[egz_endgame] spawn level %d set to %d (now %d)', got, want, mob:getMainLvl()))
        end
    end
end

local spawnSlot -- forward

spawnSlot = function(ci, i)
    local c = CAMPS[ci]
    local s = c.slots[i]
    local key = ci * 100 + i
    if not box or box.alive[key] then
        return nil
    end

    box.at[key] = box.at[key] or { placeSlot(s, s.spot) }
    local x, y, z = box.at[key][1], box.at[key][2], box.at[key][3]
    local mob = newMob(c, 'EGZ_' .. c.family, c.mob, x, y, z, LEVEL)
    if not mob then
        later(RESPAWN_MS, function() spawnSlot(ci, i) end)
        return nil
    end

    prepare(mob, c, x, y, z)
    mob:spawn()
    holdLevel(mob, LEVEL)
    mob:addMod(xi.mod.HPP, MOB_HPP)     -- after spawn: spawning works the monster's stats out again
    mob:addMod(xi.mod.ATTP, MOB_ATTP)
    mob:addMod(xi.mod.DEFP, MOB_DEFP)
    mob:setAggressive(false)
    if c.spells then
        mob:setSpellList(c.spells)
    end
    mob:updateHealth()
    mob:setHP(mob:getMaxHP())
    box.alive[key] = mob:getID()
    box.live[key]  = mob
    box.campOf[mob:getID()] = ci

    mob:addListener('DEATH', 'EGZ_DEATH', function(mb)
        if box.alive[key] ~= mb:getID() then
            return
        end

        box.alive[key] = nil
        box.live[key]  = nil
        local ok, err = pcall(payOut, c, DROP[1], DROP[2], c.mob)
        if not ok then
            print('[egz_endgame] pay: ' .. tostring(err))
        end
        later(RESPAWN_MS, function() spawnSlot(ci, i) end)
    end)
    return mob
end

local function nmDelay()
    return math.random(NM_EVERY[1], NM_EVERY[2]) * 1000
end

-- times a fight: 10 s without a tick = the party gave up, a new fight. Returns a function: the fight's seconds, or nil
ACTS.fightClock = function(mob, name)
    local from, last = nil, 0
    mob:addListener('COMBAT_TICK', name, function()
        local now = os.time()
        if not from or now - last > 10 then
            from = now
        end
        last = now
    end)
    return function()
        return from and os.time() - last <= 10 and math.max(1, os.time() - from) or nil
    end
end

local spawnNM -- forward

spawnNM = function(ci)
    local c   = CAMPS[ci]
    local key = ci * 100 + 99
    if not box or box.alive[key] then
        return nil
    end

    local s = c.spots[1]
    local mob = newMob(c, 'EGZ_NM_' .. c.family, c.nm, s[1], s[2], s[3], NM_LEVEL)
    if not mob then
        later(60000, function() spawnNM(ci) end)
        return nil
    end

    prepare(mob, c, s[1], s[2], s[3])
    mob:spawn()
    holdLevel(mob, NM_LEVEL)
    mob:addMod(xi.mod.HPP, NM_HPP)      -- after spawn: spawning works the monster's stats out again
    mob:addMod(xi.mod.ATTP, NM_ATTP)
    mob:addMod(xi.mod.DEFP, NM_DEFP)
    mob:setAggressive(false)
    if c.spells then
        mob:setSpellList(c.spells)
    end
    mob:updateHealth()
    mob:setHP(mob:getMaxHP())
    box.alive[key] = mob:getID()
    box.live[key]  = mob
    box.campOf[mob:getID()] = ci
    box.nmUp[ci] = true
    for _, v in ipairs(players()) do
        say(v, string.format('Endgame Zone: %s has appeared at %s!', c.nm, c.name))
    end

    local tick = ACTS.fightClock(mob, 'EGZ_NM_TICK')
    mob:addListener('DEATH', 'EGZ_NM_DEATH', function(mb)
        if box.alive[key] ~= mb:getID() then
            return
        end

        box.alive[key] = nil
        box.live[key]  = nil
        box.nmUp[ci]   = nil
        local ok, err = pcall(payOut, c, NM_DROP[1], NM_DROP[2], c.nm)
        if not ok then
            print('[egz_endgame] pay: ' .. tostring(err))
        end
        ok, err = pcall(ACTS.nmWin, ci, mb, tick())
        if not ok then
            print('[egz_endgame] camp log: ' .. tostring(err))
        end
        box.nmAt[ci] = os.time() + math.floor(nmDelay() / 1000)
        later((box.nmAt[ci] - os.time()) * 1000, function() spawnNM(ci) end)
    end)
    return mob
end

local function partyInside(player)
    local out = { player }
    if isLeader(player) then
        for _, mate in ipairs(call(player, 'getParty') or {}) do
            if mate:getID() ~= player:getID() and mate:getZoneID() == player:getZoneID() then
                out[#out + 1] = mate
            end
        end
    end
    return out
end

local function toCamp(player, n)   -- the leader takes the party in the zone along; others go alone
    local a = CAMPS[n].arrive
    local list = partyInside(player)
    for _, v in ipairs(list) do
        v:setCharVar('[EGZ]camp', n)
        Pull.moved(v)
        settled[v:getID()] = os.time()
        v:setPos(a[1], a[2], a[3], a[4])
        say(v, string.format('Endgame Zone: %s (%s, %s).', CAMPS[n].name, CAMPS[n].family, CUR[CAMPS[n].key].name))
        pushStatus(v)
    end
    return #list
end

local function leave(player)
    local list = partyInside(player)
    for _, v in ipairs(list) do
        say(v, 'Camp Moogle: Back you go, kupo!')
        sendBack(v)
    end
    return #list
end

local function campStatus()
    local t = {}
    for ci, c in ipairs(CAMPS) do
        local n = 0
        for i = 1, PER_CAMP do
            if box.alive[ci * 100 + i] then
                n = n + 1
            end
        end
        local nm = box.nmUp[ci] and 'up' or string.format('in about %d min', math.max(0, math.ceil(((box.nmAt[ci] or 0) - os.time()) / 60)))
        t[#t + 1] = string.format('%s %d/%d, %s %s', c.name, n, PER_CAMP, c.nm, nm)
    end
    return table.concat(t, '; ')
end

-- Camp Moogle: talk = the camps' state and the window (/egz: other camps, the shop); talk again within 10 s = back.
local function onMoogle(player, ci)
    local id, now = player:getID(), os.time()
    if box.asked[id] and now - box.asked[id] <= AGAIN_S then
        box.asked[id] = nil
        leave(player)
        return
    end

    box.asked[id] = now
    if player:getCharVar('[EGZ]camp') ~= ci then
        player:setCharVar('[EGZ]camp', ci)
    end
    if player:getCharVar('[EGZ]act') ~= 0 then   -- walked over from a boss in the same zone
        player:setCharVar('[EGZ]act', 0)
        player:setCharVar('[EGZ]boss', 0)
    end
    reply(player, '0', 'OPEN')
    pushStatus(player)
    say(player, 'Camp Moogle: ' .. campStatus() .. '.')
    say(player, string.format('Camp Moogle: The Endgame Zone window (/egz) moves you between camps and has the shop. ' ..
        'Talk to me again within %d seconds to go back to where you came from%s.', AGAIN_S,
        isLeader(player) and ' (the party in the zone comes along)' or ''))
end

-- Squad pulls (v0.20.0) -----------------------------------------------------------------------------------------------
-- The squad's own puller (squad.lua, camp) sees this module's monsters, but by itself it only takes monsters from 6 levels below
-- to 2 above the lowest in the party, and every boss here is higher: "nothing to pull" until you pick the kind by hand in every
-- zone. Here it goes for the boss you travelled to (or the camp's monsters) without picking. Kinds you did pick stay your choice.
-- With the switch on (char var [EGZ]sqpull = 1, the window's "Squad pulls"), the squad's camp is also set where you land, with
-- the puller you used last, and started. squad.lua is not changed: SQUAD_CAMPX.pick is wrapped while the server runs.
Pull = { first = {}, serial = {}, armed = {}, seen = {}, told = {}, RANGE = 60, NEAR = 45, FRESH = 180,
    -- who pulls when you never named a puller: the ones who can take a hit first, healers never
    JOBS = { 7, 22, 13, 1, 12, 8, 2, 14, 19, 6, 9, 11, 17, 18 } }

function Pull.moved(p)            -- a new landing: the squad's camp is set again
    Pull.serial[p:getID()] = (Pull.serial[p:getID()] or 0) + 1
end

function Pull.camp()
    local x = rawget(_G, 'SQUAD_CAMPX')
    return type(x) == 'table' and type(x.pick) == 'function' and type(x.state) == 'function' and x or nil
end

function Pull.on(p) return p:getCharVar('[EGZ]sqpull') == 1 end

-- the monsters the squad may fetch for this player, their name, and where he landed; nil when he is not at one of our places
function Pull.foes(p)
    if inside(p) then
        local c = CAMPS[p:getCharVar('[EGZ]camp')]
        if not c or not box then return nil end
        local list = {}
        for key, mob in pairs(box.live) do
            if box.alive[key] == mob:getID() and mob:isAlive() then list[#list + 1] = mob end
        end
        return list, c.family .. 's', c.arrive
    end
    local act = actOf(p)
    local i = act and p:getCharVar('[EGZ]boss') or 0
    local b = act and act.bosses[i]
    if not b or b.zone ~= p:getZoneID() then return nil end
    local list, up = {}, act.alive[i] or {}
    for spot, mob in pairs(act.live and act.live[i] or {}) do
        if up[spot] == mob:getID() and mob:isAlive() then list[#list + 1] = mob end
    end
    return list, b.name, b.arrive
end

-- the bosses of any activity in this zone that stand near the camp c; nil when no arena is near it
function Pull.near(p, c)
    local zid, list, any = p:getZoneID(), {}, false
    for _, act in ipairs(ACTS) do
        for i, b in ipairs(act.bosses) do
            if b.zone == zid and (b.arena[1] - c.x) ^ 2 + (b.arena[3] - c.z) ^ 2 <= Pull.RANGE ^ 2 then
                any = true
                for spot, mob in pairs(act.live and act.live[i] or {}) do
                    if (act.alive[i] or {})[spot] == mob:getID() and mob:isAlive() then list[#list + 1] = mob end
                end
            end
        end
    end
    return any and list or nil
end

-- what the squad's camp c pulls next: true when it is ours to say, the monster or nil, and why there is none
function Pull.pick(p, c, now)
    if (c.want and c.want ~= '') or p:getCharVar('[EGZ]nopull') == 1 then return false end
    local list, name, land = Pull.foes(p)
    if not inside(p) and (not list or (land[1] - c.x) ^ 2 + (land[3] - c.z) ^ 2 > Pull.RANGE ^ 2) then
        local others = Pull.near(p, c)      -- he walked on to another boss, or came on foot: the one at his camp
        if others then list, name = others, 'the boss' end
    end
    if not list then return false end
    local best, bestD, far = nil, nil, false
    for _, mob in ipairs(list) do
        if not mob:isEngaged() and not (c.skip and (c.skip[mob:getID()] or 0) > now) then
            local at = mob:getPos()
            local d = math.sqrt((at.x - c.x) ^ 2 + (at.z - c.z) ^ 2)
            if d > Pull.RANGE then far = true
            elseif not bestD or d < bestD then best, bestD = mob, d end
        end
    end
    return true, best, not best and (far and string.format('%s: too far from the camp. Set it closer (!squad camp move).', name)
        or string.format('waiting for %s to come back', name)) or nil
end

function Pull.wrap(p, c, now)
    pcall(Pull.hookOpen)
    local ok, ours, mob, why = pcall(Pull.pick, p, c, now)
    if not ok then print('[egz_endgame] squad pull: ' .. tostring(ours)) end
    if not ok or not ours then return Pull.orig(p, c, now) end
    local id = p:getID()
    Pull.seen[id] = now
    local who = (c.puller or 0) ~= 0 and c.puller or (c.pullerCard and c.pullerCard.mate) or 0
    if who ~= 0 and p:getCharVar('[EGZ]sqmate') ~= who then p:setCharVar('[EGZ]sqmate', who) end
    local x = Pull.camp()
    if mob then
        pcall(x.notWaiting, p, c)
        return mob
    end
    c.nextPull = now + 5
    pcall(x.wait, p, c, nil, 'egz', why)
    return nil
end

-- The squad's puller (bots.lua) walks up to a monster and swings once it is 3 yalms away, but it stops at the monster's hitbox + 0.8:
-- at a wide one (the Lapinion) that is more than 3, so it stood there and gave up. Where its opener has nothing to do and its
-- swing reaches, it swings from here. After SWINGS tries that brought nothing, the squad's own give-up takes over.
Pull.SWINGS = 8

function Pull.swing(bot, leader, mob, p)
    if Pull.openOrig(bot, leader, mob, p) then return true end
    if mob:isEngaged() or (p.egzSwings or 0) >= Pull.SWINGS then return false end
    local d, reach = bot:checkDistance(mob), bot:getMeleeRange(mob)
    if d <= 3 or d > reach then return false end      -- 3 and nearer: its own swing
    p.egzSwings = (p.egzSwings or 0) + 1
    bot:lookAt(mob:getPos())
    local sent = BotAttack(bot:getID(), mob)
    if p.egzSwings == 1 or p.egzSwings == Pull.SWINGS then
        print(string.format('[egz_endgame] squad pull: %s swings at %s from %.1f yalms (reach %.1f, try %d, sent %s)', bot:getName(), mob:getName(), d, reach,
            p.egzSwings, tostring(sent)))
    end
    return true
end

function Pull.open(bot, leader, mob, p)
    local ok, done = pcall(Pull.swing, bot, leader, mob, p)
    if ok then return done end
    if not Pull.openTold then
        Pull.openTold = true
        print('[egz_endgame] squad pull: ' .. tostring(done))
    end
    return false
end

function Pull.hookOpen()          -- for every camp, not only this module's zones
    local b = type(package) == 'table' and package.loaded and package.loaded['modules/custom/lua/bots_party']
    if type(b) == 'table' and type(b.pullOpen) == 'function' and b.pullOpen ~= Pull.open and type(rawget(_G, 'BotAttack')) == 'function' then
        Pull.openOrig, b.pullOpen = b.pullOpen, Pull.open
    end
end

function Pull.hook()              -- again after a reload of the squad's file, which brings its own pick back
    Pull.hookOpen()
    local x = Pull.camp()
    if x and x.pick ~= Pull.wrap then
        Pull.orig, x.pick = x.pick, Pull.wrap
    end
end

-- the squad's puller is at work here: the zone does not send monsters as well
function Pull.busy(p)
    local x = Pull.camp()
    if not x or not Pull.seen[p:getID()] then return false end
    local ok, state = pcall(x.state, p)
    if not ok or state == 'off' or state == 'paused' then return false end
    return state == 'pulling' or os.time() - Pull.seen[p:getID()] < Pull.FRESH
end

-- the slot of the mate that pulls: the one who pulled last, else by job; nil when nobody fitting is out
function Pull.mate(p)
    if type(rawget(_G, 'GetSquad')) ~= 'function' then return nil end
    local out = {}
    for _, m in pairs(call(p, 'getPartyWithTrusts') or {}) do
        if m:getID() ~= p:getID() and m:getZoneID() == p:getZoneID() then
            out[string.lower(m:getName())] = m
            local fine, shown = pcall(function() return m:getPacketName() end)
            if fine and type(shown) == 'string' then out[string.lower(shown)] = m end
        end
    end
    local best, rank = nil, nil
    for _, e in ipairs(GetSquad(p:getID()) or {}) do
        local m = out[string.lower(tostring(e.name))]
        if m then
            if e.id == p:getCharVar('[EGZ]sqmate') then return e.slot, e.name end
            for r, job in ipairs(Pull.JOBS) do
                if m:getMainJob() == job and (not rank or r < rank) then best, rank = e, r end
            end
        end
    end
    if best then return best.slot, best.name end
    return nil
end

function Pull.start(p)
    local x = Pull.camp()
    if not x or not (xi.squad and type(xi.squad.command) == 'function') then return false end
    local slot, name = Pull.mate(p)
    if not slot then return false end
    xi.squad.command(p, 'camp')
    xi.squad.command(p, 'pull', tostring(slot))
    xi.squad.command(p, 'camp', 'want', 'any')
    xi.squad.command(p, 'camp', 'start')
    Pull.seen[p:getID()] = os.time()
    print(string.format('[egz_endgame] squad pull: camp set for %s, %s pulls', p:getName(), tostring(name)))
    return true
end

-- every few seconds for each player at one of our places
function Pull.tick(p)
    Pull.hook()
    local id, now = p:getID(), os.time()
    if not Pull.on(p) or not isLeader(p) then return end
    local key = p:getZoneID() .. ':' .. (Pull.serial[id] or 0)
    if Pull.armed[id] == key then return end
    if not Pull.first[id] or Pull.first[id].key ~= key then
        Pull.first[id] = { key = key, at = now }
    end
    if now - Pull.first[id].at < SETTLE_S or p:getCharVar('[EGZ]nopull') == 1 or p:isDead() or call(p, 'isInEvent') or call(p, 'isEngaged') then return end
    local list, name, land = Pull.foes(p)
    if not list then return end
    local at = p:getPos()
    if (at.x - land[1]) ^ 2 + (at.z - land[3]) ^ 2 > Pull.NEAR ^ 2 then return end
    if Pull.start(p) then
        Pull.armed[id], Pull.told[id] = key, nil
        say(p, string.format('Endgame Zone: the squad pulls %s to this spot when everyone is ready. The switch is in /egz, Fight.', name))
    elseif Pull.told[id] ~= key then
        Pull.told[id] = key
        say(p, 'Endgame Zone: "Squad pulls" is on, but no squad mate who can pull is out. It starts when one is.')
    end
end

function Pull.switch(p, want)     -- PULL (ask) | PULL 1 | PULL 0
    local id = p:getID()
    if want == '1' then
        p:setCharVar('[EGZ]sqpull', 1)
        Pull.armed[id] = nil
        Pull.first[id] = { key = p:getZoneID() .. ':' .. (Pull.serial[id] or 0), at = 0 }     -- already here: no wait
    elseif want == '0' then
        p:setCharVar('[EGZ]sqpull', 0)
        local x = Pull.camp()
        if x and Pull.armed[id] == p:getZoneID() .. ':' .. (Pull.serial[id] or 0) and x.state(p) ~= 'off' then
            xi.squad.command(p, 'camp', 'off')
        end
        Pull.armed[id], Pull.seen[id] = nil, nil
    elseif want ~= '' then
        return 'ERR BAD_REQUEST'
    end
    return 'OK PULL ' .. (Pull.on(p) and 1 or 0)
end

-- Pulling for the party (as in the merit zone) ---------------------------------------------------------------------
local function leaderIn()
    for _, p in ipairs(players()) do
        if isLeader(p) and not p:isDead() then
            return p
        end
    end
    return nil
end

local function partyWaits(leader)
    for _, member in ipairs(call(leader, 'getParty') or { leader }) do
        local ok, waits = pcall(function()
            if type(squadCampWaitsFor) == 'function' then
                return squadCampWaitsFor(leader, member)
            end
            return member:getMaxHP() > 0 and member:getHP() * 100 < member:getMaxHP() * READY_HP
        end)
        if ok and waits then
            return true
        end
    end
    return false
end

local function upMobs()
    local list = {}
    for key, mob in pairs(box.live) do
        if box.alive[key] == mob:getID() and mob:isAlive() then
            list[#list + 1] = mob
            box.keyOf[mob:getID()] = key
        end
    end
    return list
end

local function watch(mob, leader, now)
    local w, hpp = box.watch, mob:getHPP()
    if not w or w.id ~= mob:getID() then
        box.watch = { id = mob:getID(), since = now, hpp = hpp, stage = 0 }
        return 'FIGHTING'
    end
    if hpp < w.hpp then
        w.hpp, w.since, w.stage = hpp, now, 0
        return 'FIGHTING'
    end
    if now - w.since < STUCK_S then
        return 'FIGHTING'
    end
    if w.stage == 0 then
        local p = leader:getPos()
        mob:setPos(p.x + 1.5, p.y, p.z + 1.5, p.rot or 0)
        w.stage, w.since = 1, now
        return 'STUCK_MOVED'
    end

    mob:disengage()
    local key = box.keyOf[mob:getID()]
    local at  = key and box.at[key]
    if at then
        mob:setPos(at[1], at[2], at[3], 0)
    end
    box.skip[mob:getID()] = now + SKIP_S
    box.watch = nil
    return 'STUCK_SENT_BACK'
end

local function nextPull()
    local leader = leaderIn()
    if not leader then
        return nil, 'NO_LEADER'
    end
    if leader:getCharVar('[EGZ]nopull') == 1 then
        return nil, 'OFF'
    end
    if Pull.busy(leader) then
        return nil, 'THE_SQUAD_PULLS'
    end
    if call(leader, 'isInEvent') then
        return nil, 'IN_EVENT'
    end
    if os.time() - (settled[leader:getID()] or 0) < SETTLE_S then
        return nil, 'JUST_ARRIVED'
    end

    local mobs = upMobs()
    local now  = os.time()
    for _, mob in ipairs(mobs) do
        if mob:isEngaged() and not ((box.skip[mob:getID()] or 0) > now) then
            return nil, watch(mob, leader, now)
        end
        if box.sent and box.sent.id == mob:getID() and now - box.sent.at < PULL_WAIT then
            return nil, 'ON_ITS_WAY'
        end
    end

    if partyWaits(leader) then
        return nil, 'PARTY_NOT_READY'
    end

    local best, bestD = nil, nil
    for _, mob in ipairs(mobs) do
        local d = leader:checkDistance(mob)
        if (box.skip[mob:getID()] or 0) > now or d > PULL_MAX then
            d = nil
        end
        if d and (not bestD or d < bestD) then
            best, bestD = mob, d
        end
    end
    if not best then
        return nil, 'NONE_UP_NEARBY'
    end
    return best, leader
end

local function pullTick()
    local ok, err = pcall(function()
        if #players() == 0 then
            box.sent, box.watch = nil, nil
            return
        end
        for _, p in ipairs(players()) do
            if inside(p) then
                Pull.tick(p)
            end
        end
        local mob, leader = nextPull()
        local why = mob and 'SENT' or leader
        if mob then
            box.sent = { id = mob:getID(), at = os.time() }
            mob:updateEnmity(leader)
        end
        if mob or (why ~= box.lastWhy and why ~= 'ON_ITS_WAY') then
            box.lastWhy = why
            print(string.format('[egz_endgame] pull: %s%s', why,
                mob and string.format(' %s to %s', mob:getName(), leader:getName()) or ''))
        end
    end)
    if not ok then
        print('[egz_endgame] pull: ' .. tostring(err))
    end
    later(PULL_MS, pullTick)
end

-- Reisenjima starts: the Camp Moogles, then the monsters --------------------------------------------------------------
local Z = { version = VERSION, camps = CAMPS, catalog = CATALOG, byId = BY_ID, zoneId = ZONE_ID, gate = GATE,
            why = WHY, nextPull = nextPull, level = LEVEL, nmLevel = NM_LEVEL, steps = ACTS.steps, mobHpp = MOB_HPP, nmHpp = NM_HPP, drop = DROP, nmDrop = NM_DROP,
            nmEvery = NM_EVERY, perCamp = PER_CAMP, respawn = RESPAWN_MS, pullMax = PULL_MAX, settle = SETTLE_S,
            settled = settled, pull = Pull }

Z.box = function()
    return box
end

-- Reisenjima's own monsters (the server's data/zones/Reisenjima/mobs.yaml: 729 spawns, level 121-126, many aggressive)
-- would roam the camps and kill a level 75 party. While this module runs the zone, they stay off: no spawn, no respawn.
-- Taking the module out (ROLLBACK) gives the zone back to them at the next server start.
-- arenas (optional): only monsters whose spawn point is within dist of one of these points; none given: the whole zone
local function quietNatives(zone, arenas, dist)
    local ok, mobs = pcall(function() return zone:getMobs() end)
    if not ok or type(mobs) ~= 'table' then
        print('[egz_endgame] natives: zone:getMobs() not available: ' .. tostring(mobs))
        return 0
    end
    local n = 0
    for _, mob in pairs(mobs) do
        local name = mob:getName() or ''
        local hit = not arenas
        if arenas then
            local okPos, pos = pcall(function() return mob:getSpawnPos() end)
            if okPos and pos then
                for _, a in ipairs(arenas) do
                    hit = hit or ((pos.x - a[1]) ^ 2 + (pos.z - a[3]) ^ 2 <= dist ^ 2 and math.abs(pos.y - a[2]) <= 40)
                end
            end
        end
        if hit and not string.find(name, 'EGZ_', 1, true) then
            local id = mob:getID()
            DisallowRespawn(id, true)
            if mob:isSpawned() then
                DespawnMob(id)
            end
            n = n + 1
        end
    end
    return n
end

Z.setup = function(zone)
    local quiet = quietNatives(zone)
    box = { zone = zone, alive = {}, live = {}, at = {}, campOf = {}, keyOf = {}, skip = {}, asked = {},
            nmUp = {}, nmAt = {}, moogles = {} }
    for ci, c in ipairs(CAMPS) do
        local a = c.arrive
        local npc = zone:insertDynamicEntity({
            objtype    = xi.objType.NPC,
            name       = 'EGZ_Moogle' .. ci,
            packetName = 'Camp Moogle',
            look       = MOOGLE,
            x          = a[1] + 1.5,
            y          = a[2],
            z          = a[3] + 1.5,
            rotation   = 0,
            widescan   = 1,
            onTrigger  = function(player, n)
                local ok, err = pcall(onMoogle, player, ci)
                if not ok then
                    print('[egz_endgame] moogle: ' .. tostring(err))
                end
            end,
        })
        if npc then
            box.moogles[ci] = npc
            box.timer = box.timer or npc
        end
    end

    if not box.timer then
        print('[egz_endgame] could not place the Camp Moogles in ' .. ZONE_NAME .. '; no monsters')
        box = nil
        return
    end

    later(FIRST_MS, function()
        quiet = math.max(quiet, quietNatives(zone))   -- again, for any the zone spawned after its start
        local n = 0
        for ci = 1, #CAMPS do
            for i = 1, PER_CAMP do
                if spawnSlot(ci, i) then
                    n = n + 1
                end
            end
            box.nmAt[ci] = os.time() + math.floor(nmDelay() / 1000)
            later((box.nmAt[ci] - os.time()) * 1000, function() spawnNM(ci) end)
        end
        print(string.format('[egz_endgame] v%s: %d monsters in %d camps on %s; %d of the zone\'s own monsters kept off',
            VERSION, n, #CAMPS, ZONE_NAME, quiet))
        later(PULL_MS, pullTick)
    end)
end

-- Omen: the six floor-5 bosses of Reisenjima Henge, one teleport each from /egz ---------------------------------------
-- The zone exists on this server (with its map) but has no Omen bosses of its own, so this module puts them in. Each
-- boss stands in its own walkable area of the zone, alone; you land about 20-25 yalms away. Level 89, about 2-3 times as
-- tough as a camp notorious monster (Ou more). They keep the shared Caturae moves (skill list 450) and a set of spells;
-- the retail moves that kill outright or are too strong for the level 75 era are left out (agreed with the user):
--   Ebullient Nullification (Fu, Ou), Unfaltering Bravado (Kyou, Ou), Dancing Fullers (Kei, Ou), Death Sentence (Kin)
--   and Prophylaxis (Ou's full heal and reset). Long Terror is cut to seconds.
-- Kept specials (made here, at HP marks): the two-hour abilities, Gin's and Ou's Zero Hour (hate reset, TP to 0 and
-- Inhibit TP), Kei's and Gin's magic wards (magic does nothing for 15 s), Kin's and Ou's short Terror, Ou's Gardez.
-- The chess-piece look of retail is not on this server; each boss wears a stand-in look of a Sea jailer.
-- Every kill pays Omen Marks to everyone in the zone (Ou also one Ou's Crown); the Omen shop section sells the Omen gear.
-- Reisenjima Henge's own monsters (level 127) stay off while this module runs.
local OMEN_ZONE     = 292
local OMEN =
{
    {
        key = 'fu', name = 'Fu', title = 'Black Pawn', look = 526, spells = 560,
        arena = { -219, -372.0, -938 }, arrive = { -256.1, -379.3, -915.5, 22 }, pay = { omen = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'kyou', name = 'Kyou', title = 'Black Bishop', look = 1152, spells = 20,
        arena = { 1067, 0.4, 777 }, arrive = { 1088, 0.4, 785, 113 }, pay = { omen = { 40, 60 } },
        acts = { { hp = 25, kind = 'ability', id = 690, text = 'Hundred Fists' } },
    },
    {
        key = 'kei', name = 'Kei', title = 'Black Knight', look = 529, spells = 3,
        arena = { 1095, 0.4, 661 }, arrive = { 1116, 0.3, 653, 143 }, pay = { omen = { 40, 60 } },
        acts = { { hp = 80, kind = 'ability', id = 689, text = 'Benediction' },
                 { hp = 75, kind = 'ward' }, { hp = 50, kind = 'ward' }, { hp = 25, kind = 'ward' }, { hp = 10, kind = 'ward' } },
    },
    {
        key = 'gin', name = 'Gin', title = 'Black Rook', look = 1158, spells = 4,
        arena = { 615, 1.0, -1064 }, arrive = { 634, 0.4, -1053, 107 }, pay = { omen = { 40, 60 } },
        acts = { { hp = 75, kind = 'zero' }, { hp = 60, kind = 'ability', id = 693, text = 'Perfect Dodge' },
                 { hp = 50, kind = 'zero' }, { hp = 45, kind = 'ward' }, { hp = 25, kind = 'zero' }, { hp = 10, kind = 'zero' } },
    },
    {
        key = 'kin', name = 'Kin', title = 'Black Queen', look = 1148, spells = 560,
        arena = { -738, -439.9, -789 }, arrive = { -734, -440.1, -767, 71 }, pay = { omen = { 40, 60 } },
        acts = { { hp = 75, kind = 'terror' }, { hp = 50, kind = 'ability', id = 691, text = 'Manafont' },
                 { hp = 50, kind = 'terror' }, { hp = 25, kind = 'terror' }, { hp = 10, kind = 'terror' } },
    },
    {
        key = 'ou', name = 'Ou', title = 'Black King', look = 1378, spells = 296, top = true,
        arena = { 1063, 0.0, -263 }, arrive = { 1085, 0.3, -259, 121 }, pay = { omen = { 80, 120 }, crown = { 1, 1 } },
        acts = { { hp = 65, kind = 'ability', id = 692, text = 'Chainspell' }, { hp = 45, kind = 'zero' },
                 { hp = 30, kind = 'terror' }, { hp = 15, kind = 'gardez' } },
    },
}


-- Sortie (v0.3.1): Sortie's eight sector bosses and Aminon, each alone in its own walkable area of Outer Ra'Kaznar (the
-- open zone; the Sortie zones of this server work only as instances and their bosses are empty placeholders). Level 92,
-- toned down like Omen. Sortie's own looks and moves are not on this server, so each boss wears a stand-in look (great
-- monsters of this server: Cerberus, Khimaira, Hydra, King Behemoth, Aspidochelone, a dragon, two Sea jailers and the
-- Pandemonium Warden) with that monster's move list, none of which kills outright. Specials at HP marks as in Omen.
-- Every kill pays Gallimaufry to everyone in the zone; the Sortie shop section sells the Prime weapons.
local SORTIE =
{
    {
        key = 'ghatjot', name = 'Ghatjot', title = 'Sector A', look = 1793, skills = 62,
        arena = { -465, -150.1, -140 }, arrive = { -443, -150.5, -140, 128 }, pay = { galli = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'leshonn', name = 'Leshonn', title = 'Sector B', look = 1805, skills = 168,
        arena = { -79, -190.9, -408 }, arrive = { -101, -191.1, -412, 249 }, pay = { galli = { 40, 60 } },
        acts = { { hp = 60, kind = 'ability', id = 693, text = 'Perfect Dodge' } },
    },
    {
        key = 'skomora', name = 'Skomora', title = 'Sector C', look = 1796, skills = 164,
        arena = { 559, 113.1, -182 }, arrive = { 559, 109.9, -200, 192 }, pay = { galli = { 40, 60 } },
        acts = { { hp = 75, kind = 'ward' }, { hp = 40, kind = 'ward' } },
    },
    {
        key = 'degei', name = 'Degei', title = 'Sector D', look = 404, skills = 479,
        arena = { 719, 113.1, -22 }, arrive = { 735, 116.2, -13, 107 }, pay = { galli = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' }, { hp = 25, kind = 'zero' } },
    },
    {
        key = 'dhartok', name = 'Dhartok', title = 'Sector E', look = 401, skills = 2,
        arena = { -494, -182.2, 388 }, arrive = { -473, -180.7, 396, 113 }, pay = { galli = { 40, 60 } },
        acts = { { hp = 80, kind = 'ability', id = 689, text = 'Benediction' }, { hp = 50, kind = 'ward' } },
    },
    {
        key = 'gartell', name = 'Gartell', title = 'Sector F', look = 420, skills = 87,
        arena = { 398, 98.9, -161 }, arrive = { 412, 98.9, -144, 92 }, pay = { galli = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 691, text = 'Manafont' }, { hp = 30, kind = 'terror' } },
    },
    {
        key = 'triboulex', name = 'Triboulex', title = 'Sector G', look = 529, skills = 450,
        arena = { 732, 98.9, 107 }, arrive = { 732, 99.0, 129, 64 }, pay = { galli = { 40, 60 } },
        acts = { { hp = 60, kind = 'zero' }, { hp = 30, kind = 'ability', id = 690, text = 'Hundred Fists' } },
    },
    {
        key = 'aita', name = 'Aita', title = 'Sector H', look = 1158, skills = 450,
        arena = { 399, 113.1, -22 }, arrive = { 415, 116.2, -13, 107 }, pay = { galli = { 40, 60 } },
        acts = { { hp = 75, kind = 'ward' }, { hp = 50, kind = 'zero' }, { hp = 25, kind = 'terror' } },
    },
    {
        key = 'aminon', name = 'Aminon', title = 'Master of Sortie', look = 1840, skills = 450, top = true,
        arena = { -78, -180.0, -28 }, arrive = { -96, -179.2, -13, 28 }, pay = { galli = { 100, 150 } },
        acts = { { hp = 70, kind = 'ability', id = 692, text = 'Chainspell' }, { hp = 50, kind = 'zero' }, { hp = 35, kind = 'ward' }, { hp = 20, kind = 'gardez' } },
    },
}

local SORTIE_ZONE = 274   -- Outer Ra'Kaznar

local function makeAct(t)
    local st  = ACTS.steps[t.step]                 -- its place on the Road to Sortie: level, HP, attack
    t.level   = { t.lv or st.level, t.lv or st.level }   -- lv, hpp, att: numbers of its own
    t.respawn = t.respawn or 120000                -- ms after a boss falls
    t.base    = t.base or { 'Wajaom_Tiger', 73 }   -- an existing monster, by name (stats family); look and moves are set
    t.attp    = t.att or st.attp
    t.defp    = 0                                  -- longer fights come from HP: defence hurts weaker gear most
    t.boxes   = {}                                 -- zone id -> { zone, timer }, made when that zone starts
    t.alive   = {}                                 -- boss index -> { spot -> mob id while it is up }; spot 1 is the arena, 2.. its group
    t.zones   = {}                                 -- the zones of its bosses (a boss may name its own zone)
    t.names   = {}                                 -- zone id -> zone name
    for _, b in ipairs(t.bosses) do
        b.hpp = t.hpp or (b.top and st.top or st.hpp)   -- t.hpp: a lighter activity than its step
        b.zone, b.zoneName = b.zone or t.zone, b.zoneName or t.zoneName
        t.zones[b.zone] = true
        t.names[b.zone] = b.zoneName
    end
    ACTS[#ACTS + 1] = t
    return t
end

local OMEN_ACT = makeAct({
    step = 6, key = 'omen', op = 'OMEN', title = 'Omen', zone = OMEN_ZONE, zoneName = 'Reisenjima_Henge', bosses = OMEN,
    skills = 450, moogle = 'Omen Moogle', prefix = 'EGZ_Omen_',
})
local SORTIE_ACT = makeAct({
    step = 9, key = 'sortie', op = 'SORTIE', title = 'Sortie', zone = SORTIE_ZONE, zoneName = 'Outer_RaKaznar', bosses = SORTIE,
    moogle = 'Sortie Moogle', prefix = 'EGZ_Sortie_',
})

-- Dynamis (v0.3.2): the megabosses of eight Dynamis zones, each in its own zone with its own look and moves. Level 88,
-- toned down like Omen; moves that kill outright or are far too strong for the level 75 era are switched off for the
-- module's bosses (see BANNED_MOVES), and Dynamis Lord's Death spell is not in his spell list here. The Dynamis zones
-- normally send out anyone without Dynamis time: a player the module brought in stays (see the onZoneIn override).
-- Every kill pays Dynamis Bills to everyone in that zone; the Dynamis shop section sells the Relic weapons.
local DYNAMIS =
{
    {
        key = 'tombstone', name = 'Overlord\'s Tombstone', title = 'Dynamis - San d\'Oria', zone = 185, zoneName = 'Dynamis-San_dOria', look = 1057, skills = 93, spells = 3,
        arena = { -86, 0.8, -45 }, arrive = { -103, 2.3, -31, 28 }, pay = { bills = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'effigy', name = 'Gu\'Dha Effigy', title = 'Dynamis - Bastok', zone = 186, zoneName = 'Dynamis-Bastok', look = 1059, skills = 94, spells = 560,
        arena = { -12, -1.2, -102 }, arrive = { -26, -0.2, -85, 36 }, pay = { bills = { 40, 60 } },
        acts = { { hp = 60, kind = 'ward' }, { hp = 30, kind = 'ward' } },
    },
    {
        key = 'idol', name = 'Tzee Xicu Idol', title = 'Dynamis - Windurst', zone = 187, zoneName = 'Dynamis-Windurst', look = 1061, skills = 95, spells = 296,
        arena = { 140, -6.0, -167 }, arrive = { 136, -5.9, -189, 199 }, pay = { bills = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 691, text = 'Manafont' }, { hp = 25, kind = 'zero' } },
    },
    {
        key = 'golem', name = 'Goblin Golem', title = 'Dynamis - Jeuno', zone = 188, zoneName = 'Dynamis-Jeuno', look = 1063, skills = 92, spells = 20,
        arena = { -62, 5.7, -5 }, arrive = { -73, 5.6, -24, 213 }, pay = { bills = { 40, 60 } },
        acts = { { hp = 40, kind = 'ability', id = 689, text = 'Benediction' } },
    },
    {
        key = 'angra', name = 'Angra Mainyu', title = 'Dynamis - Beaucedine', zone = 134, zoneName = 'Dynamis-Beaucedine', look = 265, skills = 2110, spells = 560,
        arena = { 49, -19.4, -389 }, arrive = { 57, -20.3, -410, 177 }, pay = { bills = { 40, 60 } },
        acts = { { hp = 75, kind = 'ward' }, { hp = 50, kind = 'terror' }, { hp = 25, kind = 'ward' } },
    },
    {
        key = 'beast', name = 'Apocalyptic Beast', title = 'Dynamis - Buburimu', zone = 40, zoneName = 'Dynamis-Buburimu', look = 420, skills = 87,
        arena = { 100, -19.4, 150 }, arrive = { 104, -17.0, 128, 185 }, pay = { bills = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' }, { hp = 25, kind = 'zero' } },
    },
    {
        key = 'antaeus', name = 'Antaeus', title = 'Dynamis - Qufim', zone = 41, zoneName = 'Dynamis-Qufim', look = 643, skills = 127,
        arena = { -229, -20.0, 239 }, arrive = { -250, -20.3, 247, 15 }, pay = { bills = { 40, 60 } },
        acts = { { hp = 60, kind = 'ability', id = 688, text = 'Mighty Strikes' }, { hp = 30, kind = 'zero' } },
    },
    {
        key = 'lord', name = 'Dynamis Lord', title = 'Dynamis - Xarcabard', zone = 135, zoneName = 'Dynamis-Xarcabard', look = 760, skills = 361, spells = 5, top = true,
        arena = { 154, -20.8, -128 }, arrive = { 158, -19.3, -106, 71 }, pay = { bills = { 100, 150 } },
        acts = { { hp = 75, kind = 'zero' }, { hp = 50, kind = 'ward' }, { hp = 35, kind = 'terror' }, { hp = 20, kind = 'gardez' } },
    },
}
local DYNAMIS_ACT = makeAct({
    step = 5, key = 'dynamis', op = 'DYNAMIS', title = 'Dynamis', bosses = DYNAMIS, moogle = 'Dynamis Moogle', prefix = 'EGZ_Dyna_',
})

-- Abyssea (v0.3.3): eighteen Abyssea bosses (two in each of nine Abyssea zones), seven Voidwatch bosses (in Provenance) and
-- Shinryu (Empyreal Paradox), level 88, toned down like the others. Monsters whose own moves have no script on this server
-- use a related monster's moves. The zones keep their normal life: only monsters within natives = 60 yalms of an arena are
-- kept off. A visitor the module brought in gets no Visitant status, so no timer sends them out (afterZoneIn override).
-- Every kill pays Heavy Metal Plates to everyone in that zone; the Abyssea shop section sells the Empyrean weapons.
local ABYSSEA =
{
    {
        key = 'briareus', name = 'Briareus', title = 'Abyssea - La Theine', zone = 132, zoneName = 'Abyssea-La_Theine', look = 739, skills = 128,
        arena = { 639, 23.5, 188 }, arrive = { 647, 24.2, 167, 177 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'carabosse', name = 'Carabosse', title = 'Abyssea - La Theine', zone = 132, zoneName = 'Abyssea-La_Theine', look = 2031, skills = 812, spells = 3,
        arena = { 226, 25.4, -499 }, arrive = { 248, 22.0, -495, 121 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 60, kind = 'ward' }, { hp = 30, kind = 'ability', id = 689, text = 'Benediction' } },
    },
    {
        key = 'glavoid', name = 'Glavoid', title = 'Abyssea - Tahrongi', zone = 45, zoneName = 'Abyssea-Tahrongi', look = 2028, skills = 258,
        arena = { 346, 22.6, 282 }, arrive = { 338, 23.6, 261, 207 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' }, { hp = 25, kind = 'zero' } },
    },
    {
        key = 'chloris', name = 'Chloris', title = 'Abyssea - Tahrongi', zone = 45, zoneName = 'Abyssea-Tahrongi', look = 2101, skills = 178, spells = 3,
        arena = { 197, 40.4, 243 }, arrive = { 216, 39.0, 254, 107 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 40, kind = 'ability', id = 690, text = 'Hundred Fists' } },
    },
    {
        key = 'kukulkan', name = 'Kukulkan', title = 'Abyssea - Konschtat', zone = 15, zoneName = 'Abyssea-Konschtat', look = 2016, skills = 803,
        arena = { -200, 39.4, 351 }, arrive = { -179, 35.3, 359, 113 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'fistule', name = 'Fistule', title = 'Abyssea - Konschtat', zone = 15, zoneName = 'Abyssea-Konschtat', look = 293, skills = 66,
        arena = { -470, 0.5, -96 }, arrive = { -489, 1.1, -85, 21 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 60, kind = 'ward' }, { hp = 30, kind = 'zero' } },
    },
    {
        key = 'itzpapalotl', name = 'Itzpapalotl', title = 'Abyssea - Attohwa', zone = 215, zoneName = 'Abyssea-Attohwa', look = 1808, skills = 253, spells = 560,
        arena = { 239.1, 20.0, 66.8 }, arrive = { 236.6, 19.4, 90.1, 60 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 691, text = 'Manafont' } },
    },
    {
        key = 'ulhuadshi', name = 'Ulhuadshi', title = 'Abyssea - Attohwa', zone = 215, zoneName = 'Abyssea-Attohwa', look = 2029, skills = 258,
        arena = { 328, 19.1, 172 }, arrive = { 342, 20.9, 155, 164 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 40, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'cirein_croin', name = 'Cirein-croin', title = 'Abyssea - Misareaux', zone = 216, zoneName = 'Abyssea-Misareaux', look = 1730, skills = 889,
        arena = { -33, -24.0, 524 }, arrive = { -33, -24.9, 546, 64 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'sobek', name = 'Sobek', title = 'Abyssea - Misareaux', zone = 216, zoneName = 'Abyssea-Misareaux', look = 1352, skills = 58,
        arena = { 414, -28.1, 298 }, arrive = { 414, -32.5, 276, 192 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'bukhis', name = 'Bukhis', title = 'Abyssea - Vunkerl', zone = 217, zoneName = 'Abyssea-Vunkerl', look = 2390, skills = 240,
        arena = { -216, 0.8, 64 }, arrive = { -194, 0.8, 68, 121 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' }, { hp = 25, kind = 'zero' } },
    },
    {
        key = 'sedna', name = 'Sedna', title = 'Abyssea - Vunkerl', zone = 217, zoneName = 'Abyssea-Vunkerl', look = 2206, skills = 211,
        arena = { -245, -25.0, 482 }, arrive = { -231, -23.7, 494, 99 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'orthrus', name = 'Orthrus', title = 'Abyssea - Altepa', zone = 218, zoneName = 'Abyssea-Altepa', look = 1794, skills = 62,
        arena = { -729, -1.7, -354 }, arrive = { -715, 1.5, -366, 157 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'dragua', name = 'Dragua', title = 'Abyssea - Altepa', zone = 218, zoneName = 'Abyssea-Altepa', look = 610, skills = 259,
        arena = { -791, -7.0, -446 }, arrive = { -791, -7.7, -424, 64 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'terror' }, { hp = 25, kind = 'zero' } },
    },
    {
        key = 'apademak', name = 'Apademak', title = 'Abyssea - Uleguerand', zone = 253, zoneName = 'Abyssea-Uleguerand', look = 1807, skills = 168,
        arena = { 157, -110.8, 528 }, arrive = { 157, -111.4, 506, 192 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'isgebind', name = 'Isgebind', title = 'Abyssea - Uleguerand', zone = 253, zoneName = 'Abyssea-Uleguerand', look = 609, skills = 392,
        arena = { 539, -40.0, 113 }, arrive = { 543, -43.7, 135, 71 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'terror' }, { hp = 25, kind = 'ward' } },
    },
    {
        key = 'alfard', name = 'Alfard', title = 'Abyssea - Grauberg', zone = 254, zoneName = 'Abyssea-Grauberg', look = 1797, skills = 164,
        arena = { -348, 23.6, -557 }, arrive = { -326, 22.1, -553, 121 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'azdaja', name = 'Azdaja', title = 'Abyssea - Grauberg', zone = 254, zoneName = 'Abyssea-Grauberg', look = 611, skills = 391,
        arena = { -218, 36.6, -707 }, arrive = { -197, 40.1, -715, 143 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'terror' }, { hp = 25, kind = 'zero' } },
    },
    {
        key = 'kaggen', name = 'Kaggen', title = 'Provenance', zone = 222, zoneName = 'Provenance', look = 2104, skills = 236,
        arena = { 624, 20.2, -706 }, arrive = { 632, 19.5, -727, 177 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'akvan', name = 'Akvan', title = 'Provenance', zone = 222, zoneName = 'Provenance', look = 2109, skills = 4, spells = 560,
        arena = { -173, 0.2, -704 }, arrive = { -152, 2.8, -696, 113 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 691, text = 'Manafont' } },
    },
    {
        key = 'pil', name = 'Pil', title = 'Provenance', zone = 222, zoneName = 'Provenance', look = 2102, skills = 450, spells = 296,
        arena = { 527, 11.9, 539 }, arrive = { 549, 11.9, 539, 128 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 691, text = 'Manafont' }, { hp = 25, kind = 'ward' } },
    },
    {
        key = 'bismarck', name = 'Bismarck', title = 'Provenance', zone = 222, zoneName = 'Provenance', look = 2092, skills = 191,
        arena = { -631, -19.4, -472 }, arrive = { -651, -19.6, -469, 6 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'botulus_rex', name = 'Botulus Rex', title = 'Provenance', zone = 222, zoneName = 'Provenance', look = 2060, skills = 112, spells = 560,
        arena = { 489, 28.3, -472 }, arrive = { 489, 28.2, -494, 192 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 60, kind = 'ward' }, { hp = 30, kind = 'ward' } },
    },
    {
        key = 'ig_alima', name = 'Ig-Alima', title = 'Provenance', zone = 222, zoneName = 'Provenance', look = 2059, skills = 169,
        arena = { 656, 20.2, -774 }, arrive = { 677, 20.7, -766, 113 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'morta', name = 'Morta', title = 'Provenance', zone = 222, zoneName = 'Provenance', look = 2091, skills = 186,
        arena = { 181, 32.0, -704 }, arrive = { 202, 32.7, -712, 143 }, pay = { plates = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'shinryu', name = 'Shinryu', title = 'Abyssea - Empyreal Paradox', zone = 255, zoneName = 'Abyssea-Empyreal_Paradox', look = 2367, skills = 263, top = true,
        arena = { 504, -500.1, 520 }, arrive = { 526, -500.1, 520, 128 }, pay = { plates = { 100, 150 } },
        acts = { { hp = 75, kind = 'zero' }, { hp = 50, kind = 'ward' }, { hp = 35, kind = 'terror' }, { hp = 20, kind = 'gardez' } },
    },
}
local ABYSSEA_ACT = makeAct({
    step = 5, key = 'abyssea', op = 'ABYSSEA', title = 'Abyssea', bosses = ABYSSEA, moogle = 'Abyssea Moogle', prefix = 'EGZ_Aby_',
    natives = 60,
})

-- Reforge (v0.4.0): nine easy bosses in Apollyon, three for each reforged armor set. The user's rule (2026-12-23): this armor
-- must be easier to get than better gear and its bosses never harder than the Odyssey monsters. So: step 3 of the Road to Sortie (ACTS.steps),
-- no spells and
-- no specials at HP marks. A kill pays the set's own currency to everyone in the zone: Artifact Cards, Relic Shards or
-- Empyrean Seals; the Reforge shop section sells the armor. Limbus itself is left alone: its monsters only come up inside it.
local REFORGE =
{
    {
        key = 'omega', name = 'Proto-Omega', title = 'Limbus', look = 1079, skills = 54,
        arena = { -148, -0.4, -556 }, arrive = { -146, 0.6, -533, 68 }, pay = { cards = { 40, 60 } }, acts = {},
    },
    {
        key = 'ultima', name = 'Proto-Ultima', title = 'Limbus', look = 1075, skills = 728,
        arena = { 426, -0.2, -521 }, arrive = { 446, -0.2, -517, 120 }, pay = { cards = { 40, 60 } }, acts = {},
    },
    {
        key = 'tortoise', name = 'Apollyon Adamantoise', title = 'Limbus', look = 400, skills = 2,
        arena = { 12, -0.2, -140 }, arrive = { -9, -0.2, -141, 254 }, pay = { cards = { 40, 60 } }, acts = {},
    },
    {
        key = 'grokdok', name = 'Elvaanlopper Grokdok', title = 'Dynamis orc', look = 1047, skills = 189,
        arena = { 335, 0.0, -321 }, arrive = { 358, -0.2, -320, 126 }, pay = { shards = { 40, 60 } }, acts = {},
    },
    {
        key = 'kodho', name = 'Ko\'Dho Cannonball', title = 'Dynamis quadav', look = 1054, skills = 200,
        arena = { 10, -0.4, 143 }, arrive = { 2, -0.1, 121, 206 }, pay = { shards = { 40, 60 } }, acts = {},
    },
    {
        key = 'foopeku', name = 'Foo Peku the Bloodcloak', title = 'Dynamis yagudo', look = 1082, skills = 270,
        arena = { 329, -0.2, 286 }, arrive = { 317, -0.2, 306, 42 }, pay = { shards = { 40, 60 } }, acts = {},
    },
    {
        key = 'adamastor', name = 'Adamastor', title = 'Abyssea gigas', look = 708, skills = 127,
        arena = { -145, 0.0, -441 }, arrive = { -133, -0.2, -456, 165 }, pay = { seals = { 40, 60 } }, acts = {},
    },
    {
        key = 'liege', name = 'La Theine Liege', title = 'Abyssea fly', look = 448, skills = 113,
        arena = { 199, -0.2, -522 }, arrive = { 182, -0.2, -512, 22 }, pay = { seals = { 40, 60 } }, acts = {},
    },
    {
        key = 'tefenet', name = 'Tefenet', title = 'Abyssea coeurl', look = 367, skills = 162,
        arena = { -360, -0.4, 536 }, arrive = { -342, -0.2, 531, 139 }, pay = { seals = { 40, 60 } }, acts = {},
    },
}
local REFORGE_ACT = makeAct({
    natives = 1,
    step = 3, key = 'reforge', op = 'REFORGE', title = 'Reforge', zone = 38, zoneName = 'Apollyon', bosses = REFORGE,
    moogle = 'Reforge Moogle', prefix = 'EGZ_Ref_',
})

-- Ambuscade (v0.4.0): six easy bosses on Abdhaljs Isle-Purgonorgo, level 80, for the starter weapons, capes and rings. The retail arena
-- (Maquette Abdhaljs-Legion) only takes parties that hold an instance and sends everyone else to Mhaura, so the bosses stand on
-- the island instead: nothing else lives there. The second step, still doable in 75-era gear. No spells, no
-- specials at HP marks. A kill pays 40-60 Hallmarks to everyone in the zone.
local AMBUSCADE =
{
    {
        key = 'rambukk', name = 'Rambukk', title = 'Ram', look = 344, skills = 208,
        arena = { 403, -2.5, 378 }, arrive = { 399, -3.4, 355, 199 }, pay = { hall = { 40, 60 } }, acts = {},
    },
    {
        key = 'audumbla', name = 'Audumbla', title = 'Buffalo', look = 1357, skills = 57,
        arena = { 439, -3.2, 243 }, arrive = { 435, -4.4, 266, 57 }, pay = { hall = { 40, 60 } }, acts = {},
    },
    {
        key = 'vulpangue', name = 'Vulpangue', title = 'Puk', look = 1744, skills = 198,
        arena = { -481, -2.6, -717 }, arrive = { -484, -3.4, -694, 59 }, pay = { hall = { 40, 60 } }, acts = {},
    },
    {
        key = 'hedjedjet', name = 'Hedjedjet', title = 'Scorpion', look = 284, skills = 217,
        arena = { 765, -3.4, 334 }, arrive = { 784, -0.6, 344, 108 }, pay = { hall = { 40, 60 } }, acts = {},
    },
    {
        key = 'erawan', name = 'Erawan', title = 'Marid', look = 1738, skills = 180,
        arena = { -354, -1.4, -902 }, arrive = { -335, -1.4, -903, 130 }, pay = { hall = { 40, 60 } }, acts = {},
    },
    {
        key = 'bune', name = 'Bune', title = 'Wyvern', look = 398, skills = 266,
        arena = { 568, -3.6, 504 }, arrive = { 567, -3.0, 482, 194 }, pay = { hall = { 40, 60 } }, acts = {},
    },
}
local AMBUSCADE_ACT = makeAct({
    natives = 1,
    step = 2, key = 'ambuscade', op = 'AMBUSCADE', title = 'Ambuscade', zone = 44, zoneName = 'Abdhaljs_Isle-Purgonorgo', bosses = AMBUSCADE,
    moogle = 'Ambuscade Moogle', prefix = 'EGZ_Amb_',
})

-- Escha (v0.4.0): the four sky gods, three Escha notorious monsters and Kirin in Escha - Ru'Aun, step 4 of the Road to
-- Sortie (ACTS.steps). No spells, no specials
-- at HP marks. Only monsters within 60 yalms of an arena are kept away; the rest of the zone keeps its normal life. A kill
-- pays 40-60 Escha Silt (Kirin 100-150) to everyone in the zone.
local ESCHA =
{
    {
        key = 'genbu', name = 'Genbu', title = 'Black Tortoise', look = 407, skills = 277,
        arena = { 440, -40.1, 1 }, arrive = { 440, -40.2, 20, 64 }, pay = { silt = { 40, 60 } }, acts = {},
    },
    {
        key = 'seiryu', name = 'Seiryu', title = 'Azure Dragon', look = 399, skills = 278,
        arena = { 361, -39.9, -261 }, arrive = { 379, -40.2, -267, 141 }, pay = { silt = { 40, 60 } }, acts = {},
    },
    {
        key = 'byakko', name = 'Byakko', title = 'White Tiger', look = 309, skills = 279,
        arena = { -349, -40.2, -260 }, arrive = { -356, -40.2, -278, 207 }, pay = { silt = { 40, 60 } }, acts = {},
    },
    {
        key = 'suzaku', name = 'Suzaku', title = 'Vermilion Bird', look = 337, skills = 280,
        arena = { -363, -40.2, 251 }, arrive = { -348, -40.0, 240, 154 }, pay = { silt = { 40, 60 } }, acts = {},
    },
    {
        key = 'wepwawet', name = 'Wepwawet', title = 'Cerberus', look = 1793, skills = 62,
        arena = { -504, -69.5, -265 }, arrive = { -505, -70.4, -284, 194 }, pay = { silt = { 40, 60 } }, acts = {},
    },
    {
        key = 'urmahlullu', name = 'Urmahlullu', title = 'Behemoth', look = 2866, skills = 51,
        arena = { -411, -70.2, 397 }, arrive = { -397, -70.2, 410, 98 }, pay = { silt = { 40, 60 } }, acts = {},
    },
    {
        key = 'amymone', name = 'Amymone', title = 'Hydra', look = 1797, skills = 164,
        arena = { 262, -70.2, 509 }, arrive = { 247, -70.2, 521, 27 }, pay = { silt = { 40, 60 } }, acts = {},
    },
    {
        key = 'kirin', name = 'Kirin', title = 'Ruler of the sky gods', look = 403, skills = 281, top = true,
        arena = { 124, -39.8, 419 }, arrive = { 135, -40.2, 435, 89 }, pay = { silt = { 100, 150 } }, acts = {},
    },
}
local ESCHA_ACT = makeAct({
    natives = 60,
    step = 4, key = 'escha', op = 'ESCHA', title = 'Escha', zone = 289, zoneName = 'Escha_RuAun', bosses = ESCHA,
    moogle = 'Escha Moogle', prefix = 'EGZ_Esc_',
})

-- Battlefields (v0.4.0): Lilith's two forms (Malignance armor) and three Sinister Reign foes (Founder's armor) in Ra'Kaznar Inner
-- Court, level 89. Their own moves have no scripts on this server, so they use working ones.
-- A kill pays 40-60 Battle Medals to everyone in the zone (Lilith Ascendant 100-150).
local BATTLE =
{
    {
        key = 'lilith', name = 'Lady Lilith', title = 'Maiden of the Dusk', look = 2189, skills = 354,
        arena = { 680, 130.1, 242 }, arrive = { 664, 129.5, 256, 29 }, pay = { medals = { 40, 60 } }, acts = {},
    },
    {
        key = 'darrcuiln', name = 'Darrcuiln', title = 'Sinister Reign', look = 2662, skills = 242,
        arena = { 520, 99.9, 197 }, arrive = { 502, 99.7, 182, 228 }, pay = { medals = { 40, 60 } }, acts = {},
    },
    {
        key = 'morimar', name = 'Morimar', title = 'Sinister Reign', look = 2671, skills = 355,
        arena = { 1041, 99.7, 317 }, arrive = { 1023, 99.7, 303, 229 }, pay = { medals = { 40, 60 } }, acts = {},
    },
    {
        key = 'august', name = 'August', title = 'Sinister Reign', look = 3100, skills = 354,
        arena = { 923, 99.9, 197 }, arrive = { 939, 99.7, 181, 160 }, pay = { medals = { 40, 60 } }, acts = {},
    },
    {
        key = 'ascendant', name = 'Lilith Ascendant', title = 'Maiden of the Dusk', look = 2190, skills = 354, top = true,
        arena = { 763, 110.4, -163 }, arrive = { 777, 109.7, -177, 160 }, pay = { medals = { 100, 150 } }, acts = {},
    },
}
local BATTLE_ACT = makeAct({
    natives = 60,
    step = 6, key = 'battle', op = 'BATTLE', title = 'Battlefields', zone = 276, zoneName = 'RaKaznar_Inner_Court', bosses = BATTLE,
    moogle = 'Battle Moogle', prefix = 'EGZ_Bat_',
})

-- Skirmish (v0.4.0): four light bosses in Yorcia Weald, level 82, for the oldest and cheapest sets. 
-- no attack or defence bonus. A kill pays 40-60 Skirmish Stones to everyone in the zone.
local SKIRMISH =
{
    {
        key = 'wivre', name = 'Weald Wivre', title = 'Wivre', look = 2233, skills = 257,
        arena = { 129, -0.1, 62 }, arrive = { 140, 0.2, 46, 167 }, pay = { stones = { 40, 60 } }, acts = {},
    },
    {
        key = 'morbol', name = 'Weald Morbol', title = 'Morbol', look = 378, skills = 186,
        arena = { 418, 1.0, -226 }, arrive = { 426, 0.4, -209, 82 }, pay = { stones = { 40, 60 } }, acts = {},
    },
    {
        key = 'twitherym', name = 'Weald Twitherym', title = 'Twitherym', look = 2536, skills = 338,
        arena = { -503, 0.8, -72 }, arrive = { -480, -0.5, -71, 126 }, pay = { stones = { 40, 60 } }, acts = {},
    },
    {
        key = 'ladybug', name = 'Weald Ladybug', title = 'Ladybug', look = 2019, skills = 390,
        arena = { 259, 0.8, 415 }, arrive = { 235, 2.3, 415, 0 }, pay = { stones = { 40, 60 } }, acts = {},
    },
}
local SKIRMISH_ACT = makeAct({
    natives = 60,
    lv = 82, hpp = 800, att = 0,
    step = 3, key = 'skirmish', op = 'SKIRMISH', title = 'Skirmish', zone = 263, zoneName = 'Yorcia_Weald', bosses = SKIRMISH,
    moogle = 'Skirmish Moogle', prefix = 'EGZ_Ski_',
})

-- Limbus (v0.4.1): five bosses in Apollyon, in arenas the Reforge bosses do not use (the two activities share the zone), level 90,
-- as strong as the Escha bosses. A kill pays 40-60 Limbus Units to everyone in the zone (Omega Forerunner 100-150).
local LIMBUS =
{
    {
        key = 'yovra', name = 'Luminian Yovra', title = 'Yovra', look = 1148, skills = 271,
        arena = { -550, -1.0, 523 }, arrive = { -569, -0.6, 520, 250 }, pay = { units = { 40, 60 } }, acts = {},
    },
    {
        key = 'euvhi', name = 'Luminian Euvhi', title = 'Euvhi', look = 526, skills = 109,
        arena = { 592, -0.2, 569 }, arrive = { 603, -0.2, 554, 166 }, pay = { units = { 40, 60 } }, acts = {},
    },
    {
        key = 'hpemde', name = 'Luminian Hpemde', title = 'Hpemde', look = 1152, skills = 144,
        arena = { 602, -0.2, 291 }, arrive = { 603, -0.2, 272, 190 }, pay = { units = { 40, 60 } }, acts = {},
    },
    {
        key = 'aern', name = 'Luminian Aern', title = 'Aern', look = 1378, skills = 441,
        arena = { -583, -0.2, -365 }, arrive = { -566, -0.3, -357, 110 }, pay = { units = { 40, 60 } }, acts = {},
    },
    {
        key = 'forerunner', name = 'Omega Forerunner', title = 'Omega', look = 50, skills = 54, top = true,
        arena = { 315, -0.2, 553 }, arrive = { 299, -0.2, 543, 233 }, pay = { units = { 100, 150 } }, acts = {},
    },
}
local LIMBUS_ACT = makeAct({
    natives = 1,
    step = 7, key = 'limbus', op = 'LIMBUS', title = 'Limbus', zone = 38, zoneName = 'Apollyon', bosses = LIMBUS,
    moogle = 'Limbus Moogle', prefix = 'EGZ_Lim_',
})

-- Isle of Trials (v0.5.0): the Mythic weapons' activity. Three beasts of Aht Urhgan, Alexander and Odin, each in its own zone,
-- level 88, as strong as the Dynamis bosses. A kill pays 40-60 Alexandrite to everyone in that zone (Alexander and Odin 100-150).
-- Odin has no moves of his own on this server: he fights with Dynamis Lord's and dark magic. His chamber is not used by Einherjar.
Z.trials = makeAct({
    natives = 60,
    step = 5, key = 'trials', op = 'TRIALS', title = 'Trials', moogle = 'Trials Moogle', prefix = 'EGZ_Tri_', bosses =
{
    {
        key = 'cerberus', name = 'Cerberus', title = 'Mount Zhayolm', zone = 61, zoneName = 'Mount_Zhayolm', look = 1793, skills = 62,
        arena = { 321, -14.4, -335 }, arrive = { 304, -14.0, -345, 234 }, pay = { alex = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'hydra', name = 'Hydra', title = 'Wajaom Woodlands', zone = 51, zoneName = 'Wajaom_Woodlands', look = 1796, skills = 164,
        arena = { -715, -7.7, -131 }, arrive = { -717, -8.0, -150, 196 }, pay = { alex = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' }, { hp = 25, kind = 'zero' } },
    },
    {
        key = 'khimaira', name = 'Khimaira', title = 'Caedarva Mire', zone = 79, zoneName = 'Caedarva_Mire', look = 1805, skills = 168,
        arena = { 485, -24.5, 2 }, arrive = { 489, -24.4, 25, 71 }, pay = { alex = { 40, 60 } },
        acts = { { hp = 60, kind = 'ward' }, { hp = 30, kind = 'zero' } },
    },
    {
        key = 'alexander', name = 'Alexander', title = 'Alzadaal Undersea Ruins', zone = 72, zoneName = 'Alzadaal_Undersea_Ruins', look = 1834, skills = 784, spells = 214, top = true,
        arena = { 180, -0.1, 18 }, arrive = { 156, -0.3, 18, 0 }, pay = { alex = { 100, 150 } },
        acts = { { hp = 75, kind = 'ward' }, { hp = 50, kind = 'gardez' }, { hp = 25, kind = 'ward' } },
    },
    {
        key = 'odin', name = 'Odin', title = 'Hazhalm Testing Grounds', zone = 78, zoneName = 'Hazhalm_Testing_Grounds', look = 1829, skills = 361, spells = 5, top = true,
        arena = { -275, 34.5, -37 }, arrive = { -262, 34.6, -51, 162 }, pay = { alex = { 100, 150 } },
        acts = { { hp = 75, kind = 'zero' }, { hp = 50, kind = 'terror' }, { hp = 25, kind = 'gardez' } },
    },
}, }).bosses

-- Geas Fete (v0.5.0): the Aeonic weapons' activity. Seven notorious monsters and an Animated Weapon in Escha - Zi'Tah, level 88,
-- as strong as the Dynamis bosses. A kill pays 40-60 Escha Beads to everyone in the zone (Animated Claymore 100-150).
Z.geas = makeAct({
    natives = 60, zone = 288, zoneName = 'Escha_ZiTah',
    step = 5, key = 'geas', op = 'GEAS', title = 'Geas Fete', moogle = 'Geas Fete Moogle', prefix = 'EGZ_Gea_', bosses =
{
    {
        key = 'vyala', name = 'Vyala', title = 'Coeurl', look = 2108, skills = 71,
        arena = { -8, 0.4, 34 }, arrive = { 2, 0.2, 50, 87 }, pay = { beads = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'gulltop', name = 'Gulltop', title = 'Beetle', look = 410, skills = 49,
        arena = { -46, -0.7, -377 }, arrive = { -35, -4.6, -394, 169 }, pay = { beads = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'cunnast', name = 'Cunnast', title = 'Wyvern', look = 1935, skills = 266,
        arena = { 443, 1.6, -446 }, arrive = { 464, 0.6, -438, 113 }, pay = { beads = { 40, 60 } },
        acts = { { hp = 50, kind = 'terror' } },
    },
    {
        key = 'ferrodon', name = 'Ferrodon', title = 'Wivre', look = 1788, skills = 257,
        arena = { 436, 1.7, -260 }, arrive = { 430, 0.9, -280, 204 }, pay = { beads = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'aglaophotis', name = 'Aglaophotis', title = 'Rafflesia', look = 2026, skills = 207,
        arena = { 313, 0.3, -125 }, arrive = { 295, 0.2, -110, 28 }, pay = { beads = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'angrboda', name = 'Angrboda', title = 'Golem', look = 433, skills = 135,
        arena = { -327, 0.1, 441 }, arrive = { -320, 2.0, 419, 179 }, pay = { beads = { 40, 60 } },
        acts = { { hp = 60, kind = 'ward' }, { hp = 30, kind = 'zero' } },
    },
    {
        key = 'alpluachra', name = 'Alpluachra', title = 'Pixie', look = 2064, skills = 195,
        arena = { -387, -0.2, -417 }, arrive = { -398, -0.6, -401, 39 }, pay = { beads = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 691, text = 'Manafont' } },
    },
    {
        key = 'claymore', name = 'Animated Claymore', title = 'Animated Weapon', look = 459, skills = 14, top = true,
        arena = { -237, -0.1, -1 }, arrive = { -236, -0.0, 20, 66 }, pay = { beads = { 100, 150 } },
        acts = { { hp = 75, kind = 'zero' }, { hp = 50, kind = 'ward' }, { hp = 25, kind = 'gardez' } },
    },
}, }).bosses

-- Delve (v0.5.0): the Ergon weapons' activity. The six great beasts of Adoulin, each in its own zone, level 88. Their own moves have
-- no scripts on this server, so they use a related monster's. A kill pays 40-60 Bayld to everyone in that zone (Kumhau 100-150).
Z.delve = makeAct({
    natives = 60,
    step = 5, key = 'delve', op = 'DELVE', title = 'Delve', moogle = 'Delve Moogle', prefix = 'EGZ_Del_', bosses =
{
    {
        key = 'colkhab', name = 'Colkhab', title = 'Ceizak Battlegrounds', zone = 261, zoneName = 'Ceizak_Battlegrounds', look = 2500, skills = 253,
        arena = { 375, 0.2, 184 }, arrive = { 397, 1.5, 187, 122 }, pay = { bayld = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'tchakka', name = 'Tchakka', title = 'Foret de Hennetiel', zone = 262, zoneName = 'Foret_de_Hennetiel', look = 2505, skills = 2,
        arena = { 467, 0.2, -397 }, arrive = { 462, -1.0, -377, 54 }, pay = { bayld = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'achuka', name = 'Achuka', title = 'Morimar Basalt Fields', zone = 265, zoneName = 'Morimar_Basalt_Fields', look = 2515, skills = 135,
        arena = { 15, -15.7, -469 }, arrive = { 33, -15.4, -475, 141 }, pay = { bayld = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'yumcax', name = 'Yumcax', title = 'Yorcia Weald', zone = 263, zoneName = 'Yorcia_Weald', look = 2510, skills = 245,
        arena = { -100, -0.2, 195 }, arrive = { -97, 0.2, 172, 187 }, pay = { bayld = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'hurkan', name = 'Hurkan', title = 'Marjami Ravine', zone = 266, zoneName = 'Marjami_Ravine', look = 2580, skills = 6,
        arena = { -195, -20.9, -213 }, arrive = { -172, -19.6, -212, 126 }, pay = { bayld = { 40, 60 } },
        acts = { { hp = 50, kind = 'terror' } },
    },
    {
        key = 'kumhau', name = 'Kumhau', title = 'Kamihr Drifts', zone = 267, zoneName = 'Kamihr_Drifts', look = 2585, skills = 57, top = true,
        arena = { 10, 19.4, 58 }, arrive = { 6, 20.2, 81, 57 }, pay = { bayld = { 100, 150 } },
        acts = { { hp = 75, kind = 'zero' }, { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' }, { hp = 25, kind = 'gardez' } },
    },
}, }).bosses

-- Hard Ambuscade (v0.7.0): the six Ambuscade bosses again, step 4 of the Road to Sortie, with one special each, in arenas of their
-- own on the same island. The Ambuscade armor (+2) is sold here. A kill pays 40-60 Badges of Gallantry to everyone in the zone.
Z.hard = makeAct({
    natives = 1,
    step = 4, key = 'hard', op = 'HARD', title = 'Hard Ambuscade', zone = 44, zoneName = 'Abdhaljs_Isle-Purgonorgo',
    moogle = 'Fierce Moogle', prefix = 'EGZ_Har_', bosses =
{
    {
        key = 'rambukk', name = 'Rambukk the Fierce', title = 'Ram', look = 344, skills = 208,
        arena = { 597, -1.2, 61 }, arrive = { 574, -2.8, 60, 254 }, pay = { gallant = { 40, 60 } }, acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'audumbla', name = 'Audumbla the Fierce', title = 'Buffalo', look = 1357, skills = 57,
        arena = { -395, -3.1, -482 }, arrive = { -373, -3.2, -485, 134 }, pay = { gallant = { 40, 60 } }, acts = { { hp = 40, kind = 'ability', id = 690, text = 'Hundred Fists' } },
    },
    {
        key = 'vulpangue', name = 'Vulpangue the Fierce', title = 'Puk', look = 1744, skills = 198,
        arena = { -267, -3.1, -526 }, arrive = { -257, -3.1, -510, 87 }, pay = { gallant = { 40, 60 } }, acts = { { hp = 50, kind = 'ability', id = 693, text = 'Perfect Dodge' } },
    },
    {
        key = 'hedjedjet', name = 'Hedjedjet the Fierce', title = 'Scorpion', look = 284, skills = 217,
        arena = { -420, -2.3, -835 }, arrive = { -439, -2.9, -847, 233 }, pay = { gallant = { 40, 60 } }, acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'erawan', name = 'Erawan the Fierce', title = 'Marid', look = 1738, skills = 180,
        arena = { -517, -3.9, -583 }, arrive = { -525, -2.1, -605, 206 }, pay = { gallant = { 40, 60 } }, acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'bune', name = 'Bune the Fierce', title = 'Wyvern', look = 398, skills = 266,
        arena = { 444, -3.2, 121 }, arrive = { 463, -3.2, 131, 108 }, pay = { gallant = { 40, 60 } }, acts = { { hp = 50, kind = 'ward' } },
    },
}, }).bosses

-- Reives (v0.7.0): the Adoulin starter sets' activity, step 1: four light bosses in Ceizak Battlegrounds. Colkhab (Delve) has the zone's fifth arena. A kill pays 40-60 Imprimaturs to everyone in the zone.
-- Since v0.8.1 five of the same enemy stand at each arena (arena + group), 14 yalms or more apart and from the landing: each has
-- its own life, pay and return, 150 s after it fell, so a party can stay: four more kills at about 40 seconds each fill that time.
Z.reive = makeAct({
    natives = 60, respawn = 150000,
    step = 1, key = 'reive', op = 'REIVE', title = 'Reives', zone = 261, zoneName = 'Ceizak_Battlegrounds',
    moogle = 'Reive Moogle', prefix = 'EGZ_Rei_', bosses =
{
    {
        key = 'lapinion', name = 'Ceizak Lapinion', title = 'Rabbit', look = 1937, skills = 206,
        group = { { 37, -0.1, -282 }, { 19, 0.3, -279 }, { 19, 0.3, -306 }, { 12, 0.2, -292 } },
        arena = { 26, 0.1, -293 }, arrive = { 33, 0.3, -311, 177 }, pay = { impri = { 40, 60 } }, acts = {},
    },
    {
        key = 'sheep', name = 'Ceizak Sheep', title = 'Sheep', look = 340, skills = 226,
        group = { { 317, 2.7, -272 }, { 291, 0.5, -262 }, { 319, 2.9, -254 }, { 300, 0.9, -275 } },
        arena = { 306, 1.5, -262 }, arrive = { 309, 0.9, -239, 69 }, pay = { impri = { 40, 60 } }, acts = {},
    },
    {
        key = 'raptor', name = 'Ceizak Raptor', title = 'Raptor', look = 317, skills = 210,
        group = { { 325, 3.5, -104 }, { 305, 1.4, -91 }, { 302, 1.1, -115 }, { 318, 2.8, -117 } },
        arena = { 311, 2.0, -104 }, arrive = { 319, 3.2, -82, 78 }, pay = { impri = { 40, 60 } }, acts = {},
    },
    {
        key = 'uragnite', name = 'Ceizak Uragnite', title = 'Uragnite', look = 1361, skills = 251,
        group = { { 46, 1.7, 104 }, { 42, -0.1, 79 }, { 63, 2.1, 99 }, { 62, 0.4, 79 } },
        arena = { 52, 1.0, 89 }, arrive = { 75, -0.6, 86, 133 }, pay = { impri = { 40, 60 } }, acts = {},
    },
}, }).bosses

-- Unity (v0.11.0): the Unity gear's activity, step 3, between Skirmish and Reforge. Seven notorious monsters of the old lands, each in
-- its own zone, level 83, no specials; the arenas are 75 yalms or more from the zones' own notorious monsters, which stay. A kill pays 40-60 Unity Accolades to everyone in that zone.
Z.unity = makeAct({
    natives = 60,
    lv = 83, hpp = 825, att = 3,
    step = 3, key = 'unity', op = 'UNITY', title = 'Unity', moogle = 'Unity Moogle', prefix = 'EGZ_Uni_', bosses =
{
    {
        key = 'baldurno', name = 'Ironhorn Baldurno', title = 'La Theine Plateau', zone = 102, zoneName = 'La_Theine_Plateau', look = 344, skills = 208,
        arena = { 239, 24.1, 18 }, arrive = { 244, 23.9, -1, 182 }, pay = { accol = { 40, 60 } },
        acts = {},
    },
    {
        key = 'ninlil', name = 'Serpopard Ninlil', title = 'Tahrongi Canyon', zone = 117, zoneName = 'Tahrongi_Canyon', look = 332, skills = 80,
        arena = { 50, 39.6, 525 }, arrive = { 69, 38.9, 521, 136 }, pay = { accol = { 40, 60 } },
        acts = {},
    },
    {
        key = 'arthro', name = 'Emperor Arthro', title = 'Jugner Forest', zone = 104, zoneName = 'Jugner_Forest', look = 357, skills = 77,
        arena = { -110, -8.5, -253 }, arrive = { -93, -7.8, -263, 150 }, pay = { accol = { 40, 60 } },
        acts = {},
    },
    {
        key = 'green', name = 'Joyous Green', title = 'Pashhow Marshlands', zone = 109, zoneName = 'Pashhow_Marshlands', look = 296, skills = 136,
        arena = { 52, 24.8, 252 }, arrive = { 58, 24.5, 274, 75 }, pay = { accol = { 40, 60 } },
        acts = {},
    },
    {
        key = 'uropygid', name = 'King Uropygid', title = 'Western Altepa Desert', zone = 125, zoneName = 'Western_Altepa_Desert', look = 284, skills = 217,
        arena = { 63, 0.1, 186 }, arrive = { 40, -0.3, 192, 10 }, pay = { accol = { 40, 60 } },
        acts = {},
    },
    {
        key = 'strix', name = 'Strix', title = 'Rolanberry Fields', zone = 110, zoneName = 'Rolanberry_Fields', look = 336, skills = 125,
        arena = { 187, 16.2, 203 }, arrive = { 204, 14.1, 195, 146 }, pay = { accol = { 40, 60 } },
        acts = {},
    },
    {
        key = 'warblade', name = 'Warblade Beak', title = 'Meriphataud Mountains', zone = 119, zoneName = 'Meriphataud_Mountains', look = 288, skills = 70,
        arena = { 396, -16.2, 191 }, arrive = { 377, -16.1, 193, 4 }, pay = { accol = { 40, 60 } },
        acts = {},
    },
}, }).bosses

-- Odyssey Gaol (v0.11.0): step 8, with the Odyssey camps: eight Gaol prisoners in Cirdas Caverns, level 91. The retail arenas (Walk of
-- Echoes) are empty shells on this server, so each prisoner has the look of its family and a related monster's moves.
-- A kill pays 40-60 Mog Segments to everyone in the zone (Gogmagog 100-150).
Z.gaol = makeAct({
    natives = 60,
    step = 8, key = 'gaol', op = 'GAOL', title = 'Odyssey Gaol', zone = 270, zoneName = 'Cirdas_Caverns',
    moogle = 'Gaol Moogle', prefix = 'EGZ_Gao_', bosses =
{
    {
        key = 'dealan_dhe', name = 'Dealan-dhe', title = 'Twitherym', look = 2535, skills = 2017,
        arena = { -443, 29.6, -360 }, arrive = { -463, 31.3, -347, 23 }, pay = { segs = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 693, text = 'Perfect Dodge' } },
    },
    {
        key = 'sgili', name = 'Sgili', title = 'Umbril', look = 2565, skills = 121,
        arena = { 228, 18.0, 281 }, arrive = { 246, 18.5, 286, 117 }, pay = { segs = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'u_bnai', name = 'U Bnai', title = 'Acuex', look = 2570, skills = 231,
        arena = { -398, 28.5, -480 }, arrive = { -388, 29.8, -496, 169 }, pay = { segs = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'aristaeus', name = 'Aristaeus', title = 'Chapuli', look = 2545, skills = 131,
        arena = { -565, 27.9, -553 }, arrive = { -557, 25.5, -536, 82 }, pay = { segs = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 690, text = 'Hundred Fists' } },
    },
    {
        key = 'raskovniche', name = 'Raskovniche', title = 'Snapweed', look = 2550, skills = 114,
        arena = { -565, 31.4, -423 }, arrive = { -546, 28.0, -419, 120 }, pay = { segs = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'marmorkrebs', name = 'Marmorkrebs', title = 'Craklaw', look = 2555, skills = 77,
        arena = { -59, 30.8, 312 }, arrive = { -36, 31.3, 317, 119 }, pay = { segs = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'henwen', name = 'Henwen', title = 'Raaz', look = 2600, skills = 58,
        arena = { 460, 27.8, 353 }, arrive = { 482, 31.7, 356, 122 }, pay = { segs = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'gogmagog', name = 'Gogmagog', title = 'Dullahan', look = 2605, skills = 359, top = true,
        arena = { 518, 27.0, -67 }, arrive = { 520, 28.9, -86, 188 }, pay = { segs = { 100, 150 } },
        acts = { { hp = 75, kind = 'zero' }, { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' }, { hp = 25, kind = 'gardez' } },
    },
}, }).bosses

-- Domain Invasion (v0.12.0): step 4, with Escha: four dragons on the open platforms of Escha - Ru'Aun, level 86. In retail they come to
-- three zones in turn; here each has a place of its own. A kill pays 40-60 Domain Points to everyone in the zone (Mireu 100-150).
Z.domain = makeAct({
    natives = 60,
    step = 4, key = 'domain', op = 'DOMAIN', title = 'Domain Invasion', zone = 289, zoneName = 'Escha_RuAun',
    moogle = 'Domain Moogle', prefix = 'EGZ_Dom_', bosses =
{
    {
        key = 'azi_dahaka', name = 'Azi Dahaka', title = 'Dahak', look = 421, skills = 2007,
        arena = { -149, 3.0, -393 }, arrive = { -129, 3.0, -400, 142 }, pay = { dompt = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'naga_raja', name = 'Naga Raja', title = 'Black Dragon', look = 611, skills = 391,
        arena = { 387, 3.0, -92 }, arrive = { 398, 3.0, -71, 84 }, pay = { dompt = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'quetzalcoatl', name = 'Quetzalcoatl', title = 'Sky Dragon', look = 610, skills = 259,
        arena = { -64, 3.0, 461 }, arrive = { -78, 3.0, 443, 219 }, pay = { dompt = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'mireu', name = 'Mireu', title = 'White Dragon', look = 609, skills = 392, top = true,
        arena = { 574, -53.6, -42 }, arrive = { 572, -53.6, -65, 196 }, pay = { dompt = { 100, 150 } },
        acts = { { hp = 60, kind = 'zero' }, { hp = 30, kind = 'gardez' } },
    },
}, }).bosses

-- Vagary (v0.12.0): step 5: five bosses in Outer Ra'Kaznar, away from Sortie's, level 88. The retail Vagary needs an instance and its
-- bosses are not in this server's data, so each has the look and the moves of a related monster.
-- A kill pays 40-60 Tartarian Souls to everyone in the zone (Plouton 100-150).
Z.vagary = makeAct({
    natives = 60,
    step = 5, key = 'vagary', op = 'VAGARY', title = 'Vagary', zone = SORTIE_ZONE, zoneName = 'Outer_RaKaznar',
    moogle = 'Vagary Moogle', prefix = 'EGZ_Vag_', bosses =
{
    {
        key = 'palloritus', name = 'Palloritus', title = 'Draugar', look = 1762, skills = 227,
        arena = { -218, -170.3, 34 }, arrive = { -237, -169.9, 34, 0 }, pay = { souls = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'putraxia', name = 'Putraxia', title = 'Umbril', look = 2565, skills = 121,
        arena = { -403, -170.1, -251 }, arrive = { -398, -169.3, -233, 75 }, pay = { souls = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'rancibus', name = 'Rancibus', title = 'Leech', look = 277, skills = 172,
        arena = { -78, -189.6, 350 }, arrive = { -76, -189.5, 331, 188 }, pay = { souls = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 690, text = 'Hundred Fists' } },
    },
    {
        key = 'perfidien', name = 'Perfidien', title = 'Dullahan', look = 2605, skills = 359,
        arena = { -841, -190.1, 357 }, arrive = { -844, -190.2, 334, 197 }, pay = { souls = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'plouton', name = 'Plouton', title = 'Lord of the Dead', look = 2630, skills = 492, top = true,
        arena = { 886, 69.7, -2 }, arrive = { 888, 69.7, -21, 188 }, pay = { souls = { 100, 150 } },
        acts = { { hp = 70, kind = 'zero' }, { hp = 50, kind = 'ward' }, { hp = 25, kind = 'gardez' } },
    },
}, }).bosses

-- Reisenjima (v0.13.0): step 6: ten Geas Fete monsters of Reisenjima, level 89, in the camps' own zone, 125 yalms or more from every
-- camp. [EGZ]act tells a visitor of a boss from one of the camps (inside). Look and moves of the family or a related monster.
-- A kill pays 40-60 Tribulens to everyone in the zone (Schah 100-150).
Z.reisen = makeAct({
    natives = 60,
    step = 6, key = 'reisen', op = 'REISEN', title = 'Reisenjima', zone = ZONE_ID, zoneName = ZONE_NAME,
    moogle = 'Reisenjima Moogle', prefix = 'EGZ_Rei_', bosses =
{
    {
        key = 'bashmu', name = 'Bashmu', title = 'Hydra', look = 1796, skills = 164,
        arena = { -537, -75.1, -585 }, arrive = { -551, -71.7, -599, 224 }, pay = { lens = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'gajasimha', name = 'Gajasimha', title = 'Khimaira', look = 1805, skills = 168,
        arena = { -457, -117.9, -184 }, arrive = { -480, -114.4, -184, 0 }, pay = { lens = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'old_shuck', name = 'Old Shuck', title = 'Orthrus', look = 1794, skills = 62,
        arena = { -579, -57.4, -191 }, arrive = { -562, -59.9, -182, 108 }, pay = { lens = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'sarsaok', name = 'Sarsaok', title = 'Elasmoth', look = 405, skills = 51,
        arena = { -553, -160.0, 228 }, arrive = { -574, -156.5, 232, 8 }, pay = { lens = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'strophadia', name = 'Strophadia', title = 'Harpeia', look = 2106, skills = 125,
        arena = { -524, -61.1, 43 }, arrive = { -545, -57.6, 40, 250 }, pay = { lens = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 690, text = 'Hundred Fists' } },
    },
    {
        key = 'yakshi', name = 'Yakshi', title = 'Treant', look = 389, skills = 245,
        arena = { -495, -66.5, 522 }, arrive = { -518, -65.3, 520, 252 }, pay = { lens = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'neak', name = 'Neak', title = 'Dragon', look = 420, skills = 2069,
        arena = { -359, -67.9, 489 }, arrive = { -336, -66.3, 486, 133 }, pay = { lens = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
    {
        key = 'erinys', name = 'Erinys', title = 'Amphiptere', look = 2222, skills = 6,
        arena = { 55, -84.0, 582 }, arrive = { 36, -85.8, 585, 6 }, pay = { lens = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 690, text = 'Hundred Fists' } },
    },
    {
        key = 'zerde', name = 'Zerde', title = 'Botulus', look = 2060, skills = 112,
        arena = { -351, -447.6, -889 }, arrive = { -332, -450.5, -891, 132 }, pay = { lens = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'schah', name = 'Schah', title = 'Caturae', look = 2102, skills = 450, top = true,
        arena = { 832, -489.2, 677 }, arrive = { 813, -492.6, 676, 254 }, pay = { lens = { 100, 150 } },
        acts = { { hp = 75, kind = 'zero' }, { hp = 50, kind = 'ward' }, { hp = 25, kind = 'gardez' } },
    },
}, }).bosses

-- Salvage (v0.16.0): step 3: the chariots of the four Remnants, level 85, each in an outer hall of the Alzadaal Undersea Ruins, away from
-- the porters and from Alexander (Trials). The Remnants themselves need an instance. The chariots have their own looks and moves, but
-- not Homing Missile (nine tenths of the target's HP) or Discoid. A kill pays 40-60 Salvage Cells to everyone in the zone.
Z.salvage = makeAct({
    natives = 60, lv = 85, hpp = 875,
    step = 3, key = 'salvage', op = 'SALVAGE', title = 'Salvage', zone = 72, zoneName = 'Alzadaal_Undersea_Ruins',
    moogle = 'Salvage Moogle', prefix = 'EGZ_Sal_', bosses =
{
    {
        key = 'battleclad', name = 'Battleclad Chariot', title = 'Zhayolm Remnants', look = 1824, skills = 63,
        arena = { 493, 0.0, 457 }, arrive = { 513, 0.0, 455, 132 }, pay = { cells = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 688, text = 'Mighty Strikes' } },
    },
    {
        key = 'armored', name = 'Armored Chariot', title = 'Arrapago Remnants', look = 1822, skills = 1002,
        arena = { -669, 0.0, -143 }, arrive = { -647, 0.0, -147, 135 }, pay = { cells = { 40, 60 } },
        acts = { { hp = 50, kind = 'ward' } },
    },
    {
        key = 'long_bowed', name = 'Long-Bowed Chariot', title = 'Bhaflau Remnants', look = 1823, skills = 63,
        arena = { -493, 0.0, -417 }, arrive = { -513, 0.0, -415, 4 }, pay = { cells = { 40, 60 } },
        acts = { { hp = 50, kind = 'ability', id = 690, text = 'Hundred Fists' } },
    },
    {
        key = 'long_armed', name = 'Long-Armed Chariot', title = 'Silver Sea Remnants', look = 1825, skills = 63,
        arena = { 707, 0.0, 423 }, arrive = { 687, 0.0, 427, 8 }, pay = { cells = { 40, 60 } },
        acts = { { hp = 50, kind = 'zero' } },
    },
}, }).bosses

-- moves switched off for the module's bosses (any monster named EGZ_...): one-shots, near one-shots, long petrify or Terror.
-- The rest of each boss's kit stays. Other monsters of the server are not touched.
local BANNED_MOVES =
{
    'gates_of_hades', 'thunderstrike', 'dreadstorm', 'fulmination', 'fossilizing_breath', 'petro_eyes',
    'luminous_drape',                                   -- yovra: charms the whole party
    'petribreath',                                      -- ram: two minutes of petrify
    'baleful_gaze_cockatrice',                          -- cockatrice: two minutes of petrify
    'petro_gaze',                                       -- Plouton: petrify
    'feral_peck',                                       -- amphiptere: takes nine tenths of the target's HP
    'pile_pitch',                                       -- Omega: takes all but a sliver of the target's HP
    'absolute_terror', 'spike_flail', 'mortal_ray', 'frozen_mist',
    'divine_spear', 'mega_holy',                        -- Alexander: 850-1150 light damage in one hit
    'void_of_repentance',                               -- Alexander: 30 seconds of Terror
    'floral_bouquet',                                   -- rafflesia: charm
    'level_5_petrify', 'tera_slash', 'tera_slash_2', 'oblivion_smash_2', 'dynamic_implosion',
}

local function banMoves()
    local n = 0
    local list = xi.actions and xi.actions.mobskills
    if type(list) ~= 'table' then
        return 0
    end
    for _, name in ipairs(BANNED_MOVES) do
        local t = list[name]
        if type(t) == 'table' and type(t.onMobSkillCheck) == 'function' and not t.egzBanned then
            local orig = t.onMobSkillCheck
            t.onMobSkillCheck = function(target, mob, skill)
                local ok, nm = pcall(function() return mob:getName() end)
                if ok and type(nm) == 'string' and nm:find('EGZ_', 1, true) then   -- the server names them DE_EGZ_...
                    return 1
                end
                return orig(target, mob, skill)
            end
            t.egzBanned = true
            n = n + 1
        end
    end
    if n > 0 then
        print(string.format('[egz_endgame] %d of %d too-strong moves switched off for the module\'s bosses', n, #BANNED_MOVES))
    end
    return n
end
local OMEN_NAME, OMEN_LEVEL = OMEN_ACT.zoneName, OMEN_ACT.level

local WARD_S, TERROR_S, GARDEZ_S, INHIBIT_S = 15, 10, 4, 60

local function alater(act, zid, ms, fn)
    local box = act.boxes[zid]
    if box and box.timer then
        box.timer:timer(ms, fn)
    end
end

local function actPlayers(act, zid)   -- the players in that zone of the activity
    local list = {}
    local box = act.boxes[zid]
    if box and box.zone then
        for _, v in pairs(box.zone:getPlayers() or {}) do
            list[#list + 1] = v
        end
    end
    return list
end

actMask = function(act)
    local m = 0
    for i = 1, #act.bosses do
        if next(act.alive[i] or {}) then   -- a group counts while any of it stands
            m = m + 2 ^ (i - 1)
        end
    end
    return math.floor(m)
end

local function actSay(act, zid, text)
    for _, v in ipairs(actPlayers(act, zid)) do
        say(v, text)
    end
end

local function near(act, mob, dist, zid)
    local out = {}
    for _, v in ipairs(actPlayers(act, zid)) do
        if not v:isDead() and v:checkDistance(mob) <= dist then
            out[#out + 1] = v
        end
    end
    return out
end

-- one special at an HP mark
local function bossAct(act, mob, b, a)
    if a.kind == 'ability' then
        actSay(act, b.zone, string.format('Endgame Zone: %s uses %s!', b.name, a.text))
        mob:useMobAbility(a.id)
    elseif a.kind == 'zero' then
        actSay(act, b.zone, string.format('Endgame Zone: %s uses Zero Hour! (hate reset, TP gone, TP gain slowed for %d s)', b.name, INHIBIT_S))
        for _, v in ipairs(near(act, mob, 25, b.zone)) do
            v:setTP(0)
            v:addStatusEffect(xi.effect.INHIBIT_TP, 50, 0, INHIBIT_S)
            pcall(function() mob:resetEnmity(v) end)
        end
    elseif a.kind == 'ward' then
        actSay(act, b.zone, string.format('Endgame Zone: %s raises a ward: magic does nothing for %d seconds!', b.name, WARD_S))
        mob:addMod(xi.mod.UDMGMAGIC, -10000)
        mob:timer(WARD_S * 1000, function(mb)
            mb:delMod(xi.mod.UDMGMAGIC, -10000)
            actSay(act, b.zone, string.format('Endgame Zone: %s\'s ward fades.', b.name))
        end)
    elseif a.kind == 'terror' then
        local t = mob:getTarget()
        if t and t.isPC and t:isPC() then
            actSay(act, b.zone, string.format('Endgame Zone: %s marks %s: Terror for %d seconds!', b.name, t:getName(), TERROR_S))
            t:addStatusEffect(xi.effect.TERROR, 1, 0, TERROR_S)
        end
    elseif a.kind == 'gardez' then
        actSay(act, b.zone, string.format('Endgame Zone: %s uses Gardez! (Terror %d s nearby)', b.name, GARDEZ_S))
        for _, v in ipairs(near(act, mob, 20, b.zone)) do
            v:addStatusEffect(xi.effect.TERROR, 1, 0, GARDEZ_S)
        end
    end
end

-- The Boss Log (v0.9.0): each character's wins over each boss and the best time, in one character variable:
-- wins * 10000 + best seconds (0 = no time yet). The first win pays the boss's (first) currency twice; the win that completes an
-- activity's list pays LOG_ALL more. Only who is within LOG_RANGE yalms of the boss gets the win; the pay goes to the whole zone.
Z.LOG_ALL, Z.LOG_RANGE = 100, 60
Z.logVar = function(act, b) return '[EGZ]w' .. act.key .. '.' .. b.key end
Z.logGet = function(p, act, b)
    local v = p:getCharVar(Z.logVar(act, b))
    return math.floor(v / 10000), v % 10000
end

-- one more win; returns wins, best seconds, first win?, did it complete the activity?
Z.logWin = function(p, act, b, secs)
    local wins, best = Z.logGet(p, act, b)
    wins = math.min(200000, wins + 1)
    if secs and (best == 0 or secs < best) then
        best = math.max(1, math.min(9999, secs))
    end
    p:setCharVar(Z.logVar(act, b), wins * 10000 + best)
    local all = wins == 1
    if all then
        for _, o in ipairs(act.bosses) do
            all = all and Z.logGet(p, act, o) > 0
        end
    end
    return wins, best, wins == 1, all
end

-- The camps' notorious monsters are in the log too (v0.10.0), after the activities: number #ACTS + 1, one "boss" a camp.
Z.campLog = { key = 'odyssey', title = 'the Odyssey camps', bosses = {} }
for i, c in ipairs(CAMPS) do
    Z.campLog.bosses[i] = { key = c.key, name = c.nm }
end

Z.nmWin = function(ci, mob, secs)
    local b, c = Z.campLog.bosses[ci], CUR[CAMPS[ci].key]
    for _, v in ipairs(players()) do
        if v:checkDistance(mob) <= Z.LOG_RANGE then
            local wins, best, new, all = Z.logWin(v, Z.campLog, b, secs)
            if new then
                local got, total = credit(v, CAMPS[ci].key, math.random(NM_DROP[1], NM_DROP[2]))
                say(v, string.format('Endgame Zone: first win over %s: %d %s more (%d)!', b.name, got, c.name, total))
            end
            if all then
                local got, total = credit(v, CAMPS[ci].key, Z.LOG_ALL)
                say(v, string.format('Endgame Zone: you have beaten all three camps\' notorious monsters: %d %s more (%d)!', got, c.name, total))
            end
            reply(v, '0', string.format('WIN %d %d %d %d %d', #ACTS + 1, ci, wins, best, secs or 0))
            pushStatus(v)
        end
    end
end

ACTS.nmWin = Z.nmWin

-- Daily bounties (v0.10.0): three bosses a day, one from the Road's steps 1-3, one from 4-6, one from 7-9. The first win over
-- each that day pays the boss's (first) currency three times. They change at midnight by the PC's clock, are the same for every
-- character, and every boss of a tier has its turn before one comes back. Kept: [EGZ]bounty<tier> = the day it was paid.
Z.TIERS = { { 1, 3 }, { 4, 6 }, { 7, 9 } }
Z.bountyPool = function(tier)
    local pool = {}
    for k, a in ipairs(ACTS) do
        if a.step >= Z.TIERS[tier][1] and a.step <= Z.TIERS[tier][2] then
            for i in ipairs(a.bosses) do
                pool[#pool + 1] = { k, i }
            end
        end
    end
    return pool
end

-- today's number (days since 1970 on the PC's calendar), and the seconds left of it
Z.today = function()
    local d = os.date('*t', os.time())
    local y, mo = d.year, d.month
    if mo <= 2 then
        y, mo = y - 1, mo + 12
    end
    return 365 * y + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400) + math.floor((153 * (mo - 3) + 2) / 5) + d.day - 719469,
        86400 - d.hour * 3600 - d.min * 60 - math.min(59, d.sec)
end

-- the tier's bounty of that day: activity number, boss number. The step through the pool shares no divisor with its size.
Z.bountyOf = function(tier, day)
    local pool = Z.bountyPool(tier)
    local n, step = #pool, 5
    local function gcd(a, b)
        return b == 0 and a or gcd(b, a % b)
    end
    while gcd(step, n) ~= 1 do
        step = step + 1
    end
    local p = pool[day * step % n + 1]
    return p[1], p[2]
end

-- the open bounty tier that this boss is today for this player, or nil
Z.bountyTier = function(p, act, i)
    local day = Z.today()
    for t = 1, #Z.TIERS do
        local k, n = Z.bountyOf(t, day)
        if ACTS[k] == act and n == i and p:getCharVar('[EGZ]bounty' .. t) ~= day then
            return t, day
        end
    end
    return nil
end

-- BOUNTY: activity, boss and paid (0 or 1) of each tier, then the seconds until they change
Z.bountyBody = function(p)
    local day, left = Z.today()
    local out = { 'OK BOUNTY' }
    for t = 1, #Z.TIERS do
        local k, n = Z.bountyOf(t, day)
        out[#out + 1] = string.format('%d %d %d', k, n, p:getCharVar('[EGZ]bounty' .. t) == day and 1 or 0)
    end
    out[#out + 1] = tostring(left)
    return table.concat(out, ' ')
end

-- LOG: every boss of every activity, in order, as its variable's number; then the camps'
Z.logBody = function(p)
    local out = { 'OK LOG' }
    for _, a in ipairs(ACTS) do
        for _, b in ipairs(a.bosses) do
            out[#out + 1] = tostring(p:getCharVar(Z.logVar(a, b)))
        end
    end
    for _, b in ipairs(Z.campLog.bosses) do
        out[#out + 1] = tostring(p:getCharVar(Z.logVar(Z.campLog, b)))
    end
    return table.concat(out, ' ')
end

-- one line in the map server log per fight: real times to set the steps by (no names)
Z.logFight = function(act, b, secs, list)
    local v = list[1]
    if not v or not secs then
        return
    end
    local gear = {}
    for slot = 0, 15 do
        local ok, id = pcall(function() return v:getEquipID(slot) end)
        gear[#gear + 1] = ok and tostring(id) or '?'
    end
    local mates = call(v, 'getPartyWithTrusts') or {}
    print(string.format('[egz_endgame] fight: %s.%s step %d level %d hp +%d%% fell in %d s; players %d, party with trusts %d, job %s, gear %s',
        act.key, b.key, act.step, act.level[1], b.hpp, secs, #list, #mates, tostring(call(v, 'getMainJob')), table.concat(gear, ' ')))
end

local function bossPay(act, b, i, mob, secs)
    local close = {}
    for _, v in ipairs(actPlayers(act, b.zone)) do
        local first = true
        local wins, best, new, all = nil, nil, false, false
        local tier, day = nil, nil
        if v:checkDistance(mob) <= Z.LOG_RANGE then
            close[#close + 1] = v
            wins, best, new, all = Z.logWin(v, act, b, secs)
            tier, day = Z.bountyTier(v, act, i)
        end
        for _, c in ipairs(CURRENCIES) do
            local r = b.pay[c[1]]
            if r then
                local roll = math.random(r[1], r[2])
                local extra = (first and new and roll or 0) + (first and all and Z.LOG_ALL or 0) + (first and tier and roll * 2 or 0)
                local got, total = credit(v, c[1], roll + extra)
                if first then
                    local log = ''
                    if wins then
                        log = string.format(' Win %d%s.', wins, secs and string.format(', %d s%s', secs,
                            wins > 1 and (best == secs and ' (your best)' or best > 0 and string.format(' (best %d s)', best)) or '') or '')
                    end
                    say(v, string.format('Endgame Zone: %s falls - you obtain %d %s (%d).%s', b.name, got, c[3], total, log))
                    if new then
                        say(v, 'Endgame Zone: first win over ' .. b.name .. ': double pay!')
                    end
                    if tier then
                        v:setCharVar('[EGZ]bounty' .. tier, day)
                        say(v, string.format('Endgame Zone: today\'s bounty is done: %d %s more!', roll * 2, c[3]))
                    end
                    if all then
                        say(v, string.format('Endgame Zone: you have beaten every boss of %s: %d %s more!', act.title, Z.LOG_ALL, c[3]))
                    end
                    first = false
                else
                    say(v, string.format('Endgame Zone: you obtain %d %s (%d).', got, c[3], total))
                end
            end
        end
        if tier then
            reply(v, '0', Z.bountyBody(v))
        end
        if wins then
            for k, a in ipairs(ACTS) do
                if a == act then
                    reply(v, '0', string.format('WIN %d %d %d %d %d', k, i, wins, best, secs or 0))
                end
            end
        end
        pushStatus(v)
    end
    pcall(Z.logFight, act, b, secs, close)
end

local spawnBoss -- forward

-- spot: 1 the arena itself, 2 and up the places of b.group (a boss that stands as a group; every one is on its own)
spawnBoss = function(act, i, spot)
    spot = spot or 1
    local b = act.bosses[i]
    local up = act.alive[i] or {}
    act.alive[i] = up
    local box = act.boxes[b.zone]
    if not box or up[spot] then
        return nil
    end

    local a = spot == 1 and b.arena or b.group[spot - 1]
    local mob = box.zone:insertDynamicEntity({
        objtype              = xi.objType.MOB,
        name                 = act.prefix .. (b.name:gsub('[^%w]', '_')),
        packetName           = b.name,
        x                    = a[1],
        y                    = a[2],
        z                    = a[3],
        rotation             = 0,
        look                 = b.look,
        template             = act.base[1],
        templateZone         = act.base[2],
        minLevel             = act.level[1],
        maxLevel             = act.level[2],
        skillList            = b.skills or act.skills,
        spellList            = b.spells,
        releaseIdOnDisappear = true,
    })
    if not mob then
        alater(act, b.zone, 60000, function() spawnBoss(act, i, spot) end)
        return nil
    end

    mob:setSpawn(a[1], a[2], a[3], 0)
    mob:setMobMod(xi.mobMod.NO_LINK, 1)
    if xi.mobMod.NO_DROPS then
        mob:setMobMod(xi.mobMod.NO_DROPS, 1)
    end
    mob:spawn()
    if xi.mobMod.ROAM_DISTANCE then
        mob:setMobMod(xi.mobMod.ROAM_DISTANCE, 0)      -- a boss waits in the middle of its arena
    end
    holdLevel(mob, act.level)
    mob:addMod(xi.mod.HPP, b.hpp)        -- after spawn: spawning works the monster's stats out again
    mob:addMod(xi.mod.ATTP, act.attp)
    mob:addMod(xi.mod.DEFP, act.defp)
    mob:setAggressive(false)
    if b.spells then
        if xi.mobMod.MAGIC_COOL then
            mob:setMobMod(xi.mobMod.MAGIC_COOL, 35)   -- seconds between spells
        end
        mob:setSpellList(b.spells)
    end
    mob:updateHealth()
    mob:setHP(mob:getMaxHP())
    up[spot] = mob:getID()
    act.live = act.live or {}
    act.live[i] = act.live[i] or {}
    act.live[i][spot] = mob

    local done = {}
    local from, last = nil, 0            -- when this fight began, its latest tick: 10 s without one = the party gave up, a new fight
    mob:addListener('COMBAT_TICK', 'EGZ_BOSS_TICK', function(mb)
        local now = os.time()
        if not from or now - last > 10 then
            from = now
        end
        last = now
        local hpp = mb:getHPP()
        for k, sp in ipairs(b.acts) do
            if not done[k] and hpp <= sp.hp then
                done[k] = true
                local ok, err = pcall(bossAct, act, mb, b, sp)
                if not ok then
                    print('[egz_endgame] ' .. act.key .. ' act: ' .. tostring(err))
                end
                break   -- one a tick
            end
        end
    end)

    mob:addListener('DEATH', 'EGZ_BOSS_DEATH', function(mb)
        if up[spot] ~= mb:getID() then
            return
        end

        up[spot] = nil
        act.live[i][spot] = nil
        local secs = from and os.time() - last <= 10 and math.max(1, os.time() - from) or nil
        local ok, err = pcall(bossPay, act, b, i, mb, secs)
        if not ok then
            print('[egz_endgame] ' .. act.key .. ' pay: ' .. tostring(err))
        end
        if not b.group then
            actSay(act, b.zone, string.format('Endgame Zone: %s returns in %d minutes.', b.name, act.respawn / 60000))
        elseif not next(up) then   -- a group: one line, only when none of it is left
            actSay(act, b.zone, string.format('Endgame Zone: all %d are down; each %s returns %d seconds after it fell.', #b.group + 1, b.name, act.respawn / 1000))
        end
        alater(act, b.zone, act.respawn, function() spawnBoss(act, i, spot) end)
    end)
    return mob
end

local function moveIn(act, v, n)
    Z.pull.moved(v)
    local b = act.bosses[n]
    local r = b.arrive
    v:setCharVar('[EGZ]boss', n)
    for i, a in ipairs(ACTS) do
        if a == act then
            v:setCharVar('[EGZ]act', i)
        end
    end
    v:setCharVar('[EGZ]camp', 0)
    if v:getZoneID() == b.zone then
        v:setPos(r[1], r[2], r[3], r[4])
    else
        v:setPos(r[1], r[2], r[3], r[4], b.zone)
    end
end

-- <OP> n: the leader takes the party (members in the same zone within 20 yalms, or anywhere in that activity's zone) to boss n
local function bossGo(act, p, n)
    if not act or type(n) ~= 'number' or not act.bosses[n] then
        return 'ERR BAD_BOSS'
    end
    local why = blocked(p)
    if why then
        return 'ERR ' .. why
    end

    local here = act.zones[p:getZoneID()] == true
    local party = call(p, 'getParty') or { p }
    if #party > 1 and not isLeader(p) then
        -- a member alone may join the leader's boss when the party is already there
        for _, mate in ipairs(party) do
            if mate:getID() ~= p:getID() and (actOf(mate)) == act then
                keepOrigin(p)
                moveIn(act, p, mate:getCharVar('[EGZ]boss') > 0 and mate:getCharVar('[EGZ]boss') or n)
                return 'OK ' .. act.op .. ' ' .. n .. ' 1'
            end
        end
        return 'ERR ONLY_THE_PARTY_LEADER_OPENS_IT'
    end

    local list = { p }
    for _, mate in ipairs(party) do
        if mate:getID() ~= p:getID() and mate:getZoneID() == p:getZoneID() and not blocked(mate)
            and (here or mate:checkDistance(p) <= RANGE)
        then
            list[#list + 1] = mate
        end
    end
    local b = act.bosses[n]
    for _, v in ipairs(list) do
        keepOrigin(v)
        if v:getID() ~= p:getID() then
            say(v, string.format('Endgame Zone: %s is taking the party to %s (%s).', p:getName(), b.name, b.title))
        end
    end
    for _, v in ipairs(list) do
        moveIn(act, v, n)
    end
    return 'OK ' .. act.op .. ' ' .. n .. ' ' .. #list
end

local function actSetup(act, zone)
    local zid = zone:getID()
    local first = nil
    for _, b in ipairs(act.bosses) do
        if b.zone == zid and not first then
            first = b
        end
    end
    if not first then
        return
    end

    local arenas = nil
    if act.natives then
        arenas = {}
        for _, b in ipairs(act.bosses) do
            if b.zone == zid then
                arenas[#arenas + 1] = b.arena
            end
        end
    end
    local quiet = quietNatives(zone, arenas, act.natives)
    local box = { zone = zone }
    act.boxes[zid] = box
    local function placeMoogle(a, tag)
        return zone:insertDynamicEntity({
        objtype    = xi.objType.NPC,
        name       = 'EGZ_' .. act.title:gsub('%W', '') .. 'Moogle' .. tag,
        packetName = act.moogle,
        look       = MOOGLE,
        x          = a[1] + 1.5,
        y          = a[2],
        z          = a[3] + 1.5,
        rotation   = 0,
        widescan   = 1,
        onTrigger  = function(player)
            reply(player, '0', 'OPEN')
            pushStatus(player)
            say(player, act.moogle .. ': Use the ' .. act.title .. ' page of the window (/egz) to go to another boss or to leave, kupo!')
        end,
    })
    end
    box.timer = placeMoogle(first.arrive, '')   -- its timer runs the zone's bosses
    if not box.timer then
        print('[egz_endgame] could not place the ' .. act.moogle .. ' in ' .. tostring(act.names[zid]) .. '; no bosses')
        act.boxes[zid] = nil
        return
    end
    for i, b in ipairs(act.bosses) do
        if b.zone == zid and b ~= first then
            placeMoogle(b.arrive, tostring(i))   -- one at every landing
        end
    end

    local function squadTick()
        for _, p in ipairs(actPlayers(act, zid)) do
            local fine, why = pcall(function()
                if actOf(p) == act then
                    Z.pull.tick(p)
                end
            end)
            if not fine then
                print('[egz_endgame] squad pull: ' .. tostring(why))
            end
        end
        alater(act, zid, PULL_MS, squadTick)
    end
    alater(act, zid, PULL_MS, squadTick)

    alater(act, zid, FIRST_MS, function()
        quiet = math.max(quiet, quietNatives(zone, arenas, act.natives))
        local n = 0
        for i, b in ipairs(act.bosses) do
            for spot = 1, b.zone == zid and 1 + #(b.group or {}) or 0 do
                if spawnBoss(act, i, spot) then
                    n = n + 1
                end
            end
        end
        print(string.format('[egz_endgame] v%s: %d %s bosses in %s; %d of the zone\'s own monsters kept off',
            VERSION, n, act.title, tostring(act.names[zid]), quiet))
    end)
end

local function omenGo(p, n) return bossGo(OMEN_ACT, p, n) end
local function omenSetup(zone) return actSetup(OMEN_ACT, zone) end

-- The Caturae moves. This server lists them (skill list 450, mob_skills 2566-2573 and 2634) but has no scripts for them.
-- Only a missing one is made here; none of them kills outright.
local function caturae()
    xi.actions = xi.actions or {}
    xi.actions.mobskills = xi.actions.mobskills or {}
    local S = xi.actions.mobskills
    local function check() return 0 end

    local function magical(mob, target, skill, action, ftp, element, after)
        local params = {
            baseDamage     = mob:getMainLvl() + 2,
            fTP            = { ftp, ftp, ftp },
            element        = element,
            attackType     = xi.attackType.MAGICAL,
            damageType     = (element == xi.element.LIGHT and xi.damageType.LIGHT) or xi.damageType.DARK,
            shadowBehavior = xi.mobskills.shadowBehavior.IGNORE_SHADOWS,
        }
        local info = xi.mobskills.mobMagicalMove(mob, target, skill, action, params)
        if xi.mobskills.processDamage(mob, target, skill, action, info) then
            target:takeDamage(info.damage, mob, info.attackType, info.damageType)
            if after then after(mob, target) end
        end
        return info.damage
    end

    local function status(effect, power, duration)
        return function(mob, target)
            xi.mobskills.mobStatusEffectMove(mob, target, effect, power, 0, duration)
        end
    end

    local made = {}
    local function def(name, fn)
        if S[name] == nil then
            S[name] = { onMobSkillCheck = check, onMobWeaponSkill = fn }
            made[#made + 1] = name
        end
    end

    def('diabolic_claw', function(mob, target, skill, action)   -- three hits, Magic Defense Down
        local params = {
            baseDamage     = mob:getWeaponDmg(),
            numHits        = 3,
            fTP            = { 1.25, 1.25, 1.25 },
            attackType     = xi.attackType.PHYSICAL,
            damageType     = xi.damageType.SLASHING,
            shadowBehavior = xi.mobskills.shadowBehavior.NUMSHADOWS_3,
        }
        local info = xi.mobskills.mobPhysicalMove(mob, target, skill, action, params)
        if xi.mobskills.processDamage(mob, target, skill, action, info) then
            target:takeDamage(info.damage, mob, info.attackType, info.damageType)
            xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.MAGIC_DEF_DOWN, 20, 0, 60)
        end
        return info.damage
    end)
    def('stygian_cyclone', function(mob, target, skill, action)
        return magical(mob, target, skill, action, 2.5, xi.element.DARK, status(xi.effect.SILENCE, 1, 30))
    end)
    def('deathly_diminuendo', function(mob, target, skill, action)   -- dark, Bio and Curse (no death)
        return magical(mob, target, skill, action, 2.5, xi.element.DARK, function(m, t)
            xi.mobskills.mobStatusEffectMove(m, t, xi.effect.BIO, 10, 3, 60)
            xi.mobskills.mobStatusEffectMove(m, t, xi.effect.CURSE_I, 25, 0, 60)
        end)
    end)
    def('hellish_crescendo', function(mob, target, skill, action)
        return magical(mob, target, skill, action, 2.5, xi.element.DARK, status(xi.effect.PARALYSIS, 20, 60))
    end)
    def('afflicting_gaze', function(mob, target, skill, action)
        skill:setMsg(xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.PARALYSIS, 25, 0, 60))
        return xi.effect.PARALYSIS
    end)
    def('stygian_sphere', function(mob, target, skill, action)   -- heals itself and sheds an ailment
        local heal = math.floor(mob:getMaxHP() * 0.03)
        mob:addHP(heal)
        pcall(function() mob:eraseStatusEffect() end)
        skill:setMsg(xi.msg.basic.SKILL_RECOVERS_HP)
        return heal
    end)
    def('malign_invocation', function(mob, target, skill, action)
        return magical(mob, target, skill, action, 2.5, xi.element.DARK, status(xi.effect.AMNESIA, 1, 30))
    end)
    def('shadow_wreck', function(mob, target, skill, action)
        return magical(mob, target, skill, action, 3.0, xi.element.DARK, nil)
    end)
    def('interference', function(mob, target, skill, action)   -- heavy dark, takes one buff
        return magical(mob, target, skill, action, 3.5, xi.element.DARK, function(m, t)
            t:dispelStatusEffect()
        end)
    end)
    return made
end

Z.omenGo    = omenGo
Z.omen      = OMEN
Z.omenSetup = omenSetup
Z.omenLevel = OMEN_LEVEL
Z.obox      = function() return OMEN_ACT.boxes[OMEN_ZONE] end
Z.caturae   = caturae
Z.spawnBoss = function(i) return spawnBoss(OMEN_ACT, i) end
Z.acts      = ACTS
Z.sortie    = SORTIE
Z.bossGo    = bossGo
Z.dynamis   = DYNAMIS
Z.abyssea   = ABYSSEA
Z.reforge   = REFORGE
Z.ambuscade = AMBUSCADE
Z.escha     = ESCHA
Z.battle    = BATTLE
Z.skirmish  = SKIRMISH
Z.limbus    = LIMBUS
Z.banMoves  = banMoves
Z.banned    = BANNED_MOVES
Z.actSetup  = actSetup
local okCat, madeCat = pcall(caturae)
if not okCat then print('[egz_endgame] caturae: ' .. tostring(madeCat)) end
local okBan, madeBan = pcall(banMoves)
if not okBan then print('[egz_endgame] moves: ' .. tostring(madeBan)) end

-- Shop ---------------------------------------------------------------------------------------------------------------
-- an item, with GearSync+'s rank 15 (Oboro path A) augments built in when it has some (AUGMENTS: { { id, stored }, ... })
local function giveItem(p, id, n)      -- n: only for the pieces that stack
    local aug = AUGMENTS and AUGMENTS[id]
    if n and n > 1 then
        return p:addItem({ id = id, quantity = n })
    end
    if not aug or not xi.augment or not xi.augment.kind then
        return p:addItem(id)
    end
    local list = {}
    for _, a in ipairs(aug) do
        list[#list + 1] = { id = a[1], value = a[2] }
    end
    local ok, got = pcall(function()
        return p:addItem({
            id     = id,
            exdata =
            {
                augmentKind    = xi.augment.kind.HAS_AUGMENTS,
                augmentSubKind = xi.augment.subKind.STANDARD,
                augments       = list,
            },
        })
    end)
    if ok and got then
        return true
    end
    print('[egz_endgame] augmented item ' .. id .. ' not given (' .. tostring(got) .. '); giving it plain')
    return p:addItem(id)
end

-- jobs with a kit of their own: these players get its sets in the shop ('TM 1', 'MC 1' tell the window; a 0 only after a 1).
-- Machinist: asked of its own kit, so nothing here knows which job carries it.
Z.OWN =
{
    TMG = { word = 'TM', err = 'TIME_MAGE_ONLY', has = function() return true end, is = function(p)
        return p:getCharVar('[TimeMage]On') == 1 and call(p, 'getMainJob') == 4      -- 4 = Black Mage
    end },
    MCH = { word = 'MC', err = 'MACHINIST_ONLY', is = function(p)
        local ok, yes = pcall(function() return xi.machinist.is(p) end)
        return ok and yes == true
    end, has = function(id) return xi.machinist.GEAR ~= nil and xi.machinist.GEAR[id] ~= nil end },
}

-- those kits take these sets out of their own gil shops when they see this
xi.timemage = xi.timemage or {}
xi.timemage.ENDGAME_SHOP = true
xi.machinist = xi.machinist or {}
xi.machinist.ENDGAME_SHOP = true

function Z.sayOwn(p)
    Z.ownSaid = Z.ownSaid or {}
    for tag, job in pairs(Z.OWN) do
        local key, on = tag .. p:getID(), job.is(p)
        if on or Z.ownSaid[key] then
            reply(p, '0', job.word .. (on and ' 1' or ' 0'))
        end
        Z.ownSaid[key] = on or nil
    end
end

local function buy(p, id, price)
    if not OFFERS[id] then return 'ERR NO_SUCH_ITEM' end
    local r = nil
    for _, o in ipairs(OFFERS[id]) do
        if o.price == price then r = o end
    end
    if not r then return 'ERR PRICE_CHANGED' end
    if r.own and not Z.OWN[r.own].is(p) then return 'ERR ' .. Z.OWN[r.own].err end
    if r.own and not Z.OWN[r.own].has(id) then return 'ERR NO_SUCH_ITEM' end      -- that kit does not bring it yet
    local have = balance(p, r.cur)
    if have < r.price then return 'ERR NOT_ENOUGH' end
    if p:getFreeSlotsCount() < 1 then return 'ERR INVENTORY_FULL' end
    if not giveItem(p, id) then return 'ERR CANNOT_CARRY' end
    p:setCharVar(CUR[r.cur].var, have - r.price)
    say(p, string.format('Endgame Zone: you buy %s for %d %s (%d left).', r.name, r.price, CUR[r.cur].name, have - r.price))
    print(string.format('[egz_endgame] %s bought %s (%d) for %d %s', p:getName(), r.name, id, r.price, r.cur))
    return string.format('OK BUY %d %s %d', id, r.cur, have - r.price)
end

-- The cart (v0.18.0): CART <part><parts><all prices added up> <eight digits a line: id (5), which of its offers (1), how many (2)>,
-- eight lines a message at most (a chat line is short), so a cart comes in up to five. Nothing is bought before the last part is
-- here and the whole cart passed every check; then each piece is paid only once it is in the bag, and the first one that fails
-- ends it. Answers: OK CART PART n | OK CART NO <what is in the way> | OK CART DONE <pieces> <of> <currency>:<left> ...
local Cart = { by = {}, LINES = 40 }

function Cart.rare(id)
    local ok, v = pcall(function()
        return bit.band(GetReadOnlyItem(id):getFlag(), xi.itemFlag.RARE) ~= 0
    end)
    return ok and v
end

function Cart.count(p, id)       -- nil when this server cannot tell
    local ok, n = pcall(function() return p:getItemCount(id) end)
    return ok and tonumber(n) or nil
end

-- what is in the way: 'c:ember:120' (short by 120), 'b:3' (three more free places needed), 'r:26191' (Rare, and owned or twice in it)
function Cart.problems(p, lines)
    local need, order, seen, out, pieces = {}, {}, {}, {}, 0
    for _, l in ipairs(lines) do
        if not need[l.r.cur] then
            need[l.r.cur] = 0
            order[#order + 1] = l.r.cur
        end
        need[l.r.cur] = need[l.r.cur] + l.r.price * l.n
        pieces = pieces + math.ceil(l.n / (STACK[l.r.id] or 1))       -- bag places
        seen[l.r.id] = (seen[l.r.id] or 0) + l.n
    end
    for _, cur in ipairs(order) do
        local short = need[cur] - balance(p, cur)
        if short > 0 then out[#out + 1] = 'c:' .. cur .. ':' .. short end
    end
    local free = p:getFreeSlotsCount()
    if pieces > free then out[#out + 1] = 'b:' .. (pieces - free) end
    for _, l in ipairs(lines) do
        local id = l.r.id
        if seen[id] and Cart.rare(id) and (seen[id] > 1 or p:hasItem(id)) then out[#out + 1] = 'r:' .. id end
        seen[id] = nil
    end
    return out
end

function Cart.buy(p, lines)
    local of, done, names, curs, used = 0, 0, {}, {}, {}
    for _, l in ipairs(lines) do of = of + l.n end
    for _, l in ipairs(lines) do
        local r, got = l.r, 0
        while got < l.n do
            local n = math.min(STACK[r.id] or 1, l.n - got)
            local have, before = balance(p, r.cur), Cart.count(p, r.id)
            if have < r.price * n or p:getFreeSlotsCount() < 1 then break end
            local ok, given = pcall(giveItem, p, r.id, n)
            local after = Cart.count(p, r.id)
            if before and after then given = after > before else given = ok and given end      -- the bag itself says whether it came
            if not given then break end
            p:setCharVar(CUR[r.cur].var, have - r.price * n)
            got = got + n
        end
        if got > 0 then
            done = done + got
            names[#names + 1] = r.name .. (got > 1 and ' x' .. got or '')
            if not used[r.cur] then
                used[r.cur] = true
                curs[#curs + 1] = r.cur
            end
            print(string.format('[egz_endgame] %s bought %s (%d) x%d for %d %s (cart)', p:getName(), r.name, r.id, got, r.price * got, r.cur))
        end
        if got < l.n then break end
    end
    local line = string.format('Endgame Zone: %d of %d bought: ', done, of)
    for i, n in ipairs(names) do
        if #line + #n > 105 then
            say(p, line)
            line = 'Endgame Zone: '
        end
        line = line .. n .. (i < #names and ', ' or '.')
    end
    if done > 0 then say(p, line) end
    if done < of then say(p, 'Endgame Zone: the rest could not be given. It was not paid for.') end
    local left = {}
    for _, cur in ipairs(curs) do left[#left + 1] = ' ' .. cur .. ':' .. balance(p, cur) end
    return string.format('OK CART DONE %d %d%s', done, of, table.concat(left))
end

function Cart.take(p, args)
    local part, parts, total, text = args:match('^(%d)(%d)(%d+) (%d+)$')
    part, parts, total = tonumber(part), tonumber(parts), tonumber(total)
    if not part or #text % 8 ~= 0 or #text > 64 or part < 1 or part > parts or parts > Cart.LINES / 8 then return 'ERR BAD_REQUEST' end
    local id, c = p:getID(), nil
    if part == 1 then Cart.by[id] = { n = 0, parts = parts, total = total, lines = {} } end
    c = Cart.by[id]
    if not c or c.n ~= part - 1 or c.parts ~= parts or c.total ~= total then
        Cart.by[id] = nil
        return 'ERR BAD_REQUEST'
    end
    c.n = part
    for item, offer, n in text:gmatch('(%d%d%d%d%d)(%d)(%d%d)') do
        local offers = OFFERS[tonumber(item)]
        local r = offers and offers[tonumber(offer)]
        if not r or tonumber(n) < 1 then
            Cart.by[id] = nil
            return r and 'ERR BAD_REQUEST' or 'ERR NO_SUCH_ITEM'
        end
        if r.own and not Z.OWN[r.own].is(p) then
            Cart.by[id] = nil
            return 'ERR ' .. Z.OWN[r.own].err
        end
        if r.own and not Z.OWN[r.own].has(r.id) then
            Cart.by[id] = nil
            return 'ERR NO_SUCH_ITEM'
        end
        c.lines[#c.lines + 1] = { r = r, n = tonumber(n) }
    end
    if part < parts then return 'OK CART PART ' .. part end
    Cart.by[id] = nil
    local sum = 0
    for _, l in ipairs(c.lines) do sum = sum + l.r.price * l.n end
    if sum ~= total then return 'ERR PRICE_CHANGED' end
    local why = Cart.problems(p, c.lines)
    if #why > 0 then return 'OK CART NO ' .. table.concat(why, ' ') end
    return Cart.buy(p, c.lines)
end

-- Ambuscade capes (v0.4.2): five kinds of augment, one of each on a cape, paid in Hallmarks. CAPES comes from tool/egz_augment.py.
-- The item stores its augments one after the other in the order of the kinds; which kind each one is follows from its id and
-- amount (no two options share both). A cape with any other augment is never touched.
local Cape = { byAug = {} }
for k, kind in ipairs(CAPES.kinds) do
    for o, opt in ipairs(kind.options) do
        Cape.byAug[opt[2] * 32 + opt[3]] = { k, o }
    end
end

-- the options on the cape, { [kind] = option }, or nil when it carries something else
function Cape.read(it)
    local blank = true
    for _, v in pairs(it:getExDataRaw() or {}) do
        if v ~= 0 then blank = false end
    end
    if blank then return {} end
    local ex = it:getExData()
    if not ex or ex.augmentKind ~= xi.augment.kind.HAS_AUGMENTS or ex.augmentSubKind ~= xi.augment.subKind.STANDARD
        or it:getTrialNumber() ~= 0
    then
        return nil
    end
    local on = {}
    for _, a in pairs(ex.augments or {}) do
        if a.id and a.id ~= 0 then
            local w = Cape.byAug[a.id * 32 + (a.value or 0)]
            if not w or on[w[1]] then return nil end
            on[w[1]] = w[2]
        end
    end
    return on
end

function Cape.worn(p, it)
    for s = 0, 15 do
        local w = p:getEquippedItem(s)
        if w and w:getLocationID() == it:getLocationID() and w:getSlotID() == it:getSlotID() then return true end
    end
    return false
end

-- 'OK CAPES <id>:<bag>:<place>:<flag>:<option of each kind, 0 = none> ...'; flag 0 ready, 1 worn, 2 has other augments
function Cape.list(p)
    local ids, out = {}, {}
    for id in pairs(CAPES.names) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        for _, it in pairs(p:findItems(id) or {}) do
            if #out < 24 then
                local on = Cape.read(it)
                local o = {}
                for k = 1, #CAPES.kinds do o[k] = on and on[k] or 0 end
                out[#out + 1] = string.format('%d:%d:%d:%d:%s', id, it:getLocationID(), it:getSlotID(),
                    not on and 2 or (Cape.worn(p, it) and 1 or 0), table.concat(o, '.'))
            end
        end
    end
    return 'OK CAPES ' .. (#out > 0 and table.concat(out, ' ') or '0')
end

local function sameBytes(a, b)
    for k, v in pairs(a) do if b[k] ~= v then return false end end
    for k, v in pairs(b) do if a[k] ~= v then return false end end
    return true
end

-- put option o of kind k on the cape in place `slot` of the main inventory
function Cape.put(p, id, slot, k, o, price)
    local kind = CAPES.kinds[k]
    local opt = kind and kind.options[o]
    if not opt or not CAPES.names[id] then return 'ERR BAD_REQUEST' end
    if price ~= kind.price then return 'ERR PRICE_CHANGED' end
    if p:isDead() or p:isInEvent() then return 'ERR NOT_IDLE' end
    if p:isEngaged() then return 'ERR IN_COMBAT' end
    local it = nil
    for _, x in pairs(p:findItems(id) or {}) do
        if x:getLocationID() == 0 and x:getSlotID() == slot then it = x end
    end
    if not it then return 'ERR NO_SUCH_CAPE' end
    if Cape.worn(p, it) then return 'ERR TAKE_IT_OFF' end
    local on = Cape.read(it)
    if not on then return 'ERR OTHER_AUGMENTS' end
    if on[k] == o then return 'ERR SAME_AUGMENT' end
    local have = balance(p, 'hall')
    if have < price then return 'ERR NOT_ENOUGH' end

    on[k] = o
    local list, want = {}, 0
    for i = 1, #CAPES.kinds do
        if on[i] then
            local w = CAPES.kinds[i].options[on[i]]
            list[#list + 1] = { id = w[2], value = w[3] }
            want = want + 1
        end
    end
    while #list < 5 do list[#list + 1] = { id = 0, value = 0 } end
    local raw = {}
    for i, v in pairs(it:getExDataRaw() or {}) do raw[i] = v end
    local ok, err = pcall(function()
        local old = it:getExData()
        it:setExData({ augmentKind = xi.augment.kind.HAS_AUGMENTS, augmentSubKind = xi.augment.subKind.STANDARD,
            augments = list, signature = old and old.signature })
        local now, n = Cape.read(it), 0
        assert(now, 'not readable after writing')
        for i, v in pairs(now) do
            assert(on[i] == v, 'another augment than asked')
            n = n + 1
        end
        assert(n == want, 'augment count')
    end)
    if not ok then
        local back = pcall(function()
            it:setExDataRaw(raw)
            assert(sameBytes(raw, it:getExDataRaw()))
        end)
        print('[egz_endgame] cape augment: ' .. tostring(err) .. (back and ' (put back)' or ' (NOT PUT BACK)'))
        return 'ERR ' .. (back and 'AUGMENT_FAILED' or 'SERVER_ERROR_CHECK_LOG')
    end
    p:setCharVar(CUR.hall.var, have - price)
    say(p, string.format('Endgame Zone: %s now has %s (%d %s, %d left).', CAPES.names[id], opt[1], price, CUR.hall.name, have - price))
    print(string.format('[egz_endgame] %s put %s %s on %d for %d hall', p:getName(), kind.name, opt[1], id, price))
    return string.format('OK AUG %d %d %d %d', id, k, o, have - price)
end
Z.cape = Cape
Z.capes = CAPES

-- The window and the Desk: !egz <rid> <OP> [args] -----------------------------------------------------------------
local recent = {}   -- char id -> { [rid] = body }: a repeated request gets the same answer, it is not done twice

Z.actMask = actMask
Z.actByOp = function(op)
    for _, a in ipairs(ACTS) do
        if a.op == op then return a end
    end
    return nil
end

local function handle(p, line)
    line = tostring(line or '')
    local rid, op, args = line:match('^(%x+) (%u+) ?(.*)$')
    if not rid or #rid < 4 or #rid > 12 then
        say(p, 'Endgame Zone: use the window (/egz in Ashita) or talk to the Endgame Warden in Lower Jeuno.')
        return
    end

    local mine = recent[p:getID()] or {}
    recent[p:getID()] = mine
    if mine[rid] and op ~= 'STATUS' then
        reply(p, rid, mine[rid])
        return
    end

    local body
    local here = inside(p)
    pcall(Pull.hook)
    if op == 'STATUS' then
        Z.sayOwn(p)
        body = statusBody(p)
    elseif op == 'GO' then
        local n = tonumber(args)
        if not campOk(n) then
            body = 'ERR BAD_CAMP'
        elseif here then
            toCamp(p, n)
            body = 'OK CAMP ' .. n
        else
            local pl, why = plan(p)
            if not pl then
                body = 'ERR ' .. why
            else
                local count = go(p, pl, n)
                body = 'OK GO ' .. n .. ' ' .. count
            end
        end
    elseif op == 'LEAVE' then
        if not inAny(p) then
            body = 'ERR NOT_INSIDE'
        else
            body = 'OK LEAVE ' .. leave(p)
        end
    elseif Z.actByOp(op) then
        body = bossGo(Z.actByOp(op), p, tonumber(args))
    elseif op == 'LOG' then
        body = Z.logBody(p)
    elseif op == 'BOUNTY' then
        body = Z.bountyBody(p)
    elseif op == 'PULL' then
        body = Z.pull.switch(p, args)
    elseif op == 'CAPES' then
        body = Cape.list(p)
    elseif op == 'AUG' then   -- AUG <id> <place, kind (1 digit), option (2), price (4)>: the command takes four words at most
        local id, slot, k, o, price = args:match('^(%d+) (%d%d?)(%d)(%d%d)(%d%d%d%d)$')
        body = id and Cape.put(p, tonumber(id), tonumber(slot), tonumber(k), tonumber(o), tonumber(price)) or 'ERR BAD_REQUEST'
    elseif op == 'CART' then
        body = Cart.take(p, args)
    elseif op == 'BUY' then
        local id, price = args:match('^(%d+) (%d+)$')
        body = id and buy(p, tonumber(id), tonumber(price)) or 'ERR BAD_REQUEST'
    else
        body = 'ERR BAD_REQUEST'
    end

    -- keep the last 20 answers per character
    mine[rid] = body
    mine.order = mine.order or {}
    table.insert(mine.order, rid)
    if #mine.order > 20 then
        mine[table.remove(mine.order, 1)] = nil
    end
    reply(p, rid, body)
    if body:sub(1, 3) == 'ERR' then
        local code = body:match('^ERR (%S+)')
        if WHY[code] then
            say(p, 'Endgame Zone: ' .. WHY[code])
        end
    end
end

local command =
{
    -- four words at most (rid OP id price); joined again here, whether the server hands over words or the rest of the line
    cmdprops  = { permission = 0, parameters = 'ssss' },
    onTrigger = function(p, ...)
        local words = {}
        for _, w in ipairs({ ... }) do
            if type(w) == 'string' and w ~= '' then
                words[#words + 1] = w
            end
        end
        local line = table.concat(words, ' ')
        local ok, err = pcall(handle, p, line)
        if not ok then
            print('[egz_endgame] ' .. tostring(err))
            local rid = type(line) == 'string' and line:match('^(%x+) ')
            if rid then
                reply(p, rid, 'ERR SERVER_ERROR_CHECK_LOG')
            else
                say(p, 'Endgame Zone: server error; see the map server log.')
            end
        end
    end,
}

if xi.module and type(xi.module.registerCommand) == 'function' then
    xi.module.registerCommand('egz', command)
else
    xi.commands = xi.commands or {}
    xi.commands.egz = command
end

-- The Endgame Warden in Lower Jeuno -----------------------------------------------------------------------------------
local asked = {}

local function onGate(player, npc)
    local id, now = player:getID(), os.time()
    local pl, why = plan(player)
    reply(player, '0', 'OPEN')
    pushStatus(player)
    if asked[id] and now - asked[id] <= AGAIN_S then
        asked[id] = nil
        if not pl then
            say(player, 'Endgame Warden: ' .. (WHY[why] or why))
            return
        end
        local ok, err = pcall(go, player, pl, 1)
        if not ok then
            print('[egz_endgame] ' .. tostring(err))
            say(player, 'Endgame Warden: The way in did not open (see the map server log).')
        end
        return
    end

    asked[id] = now
    say(player, string.format('Endgame Warden: Reisenjima, level %d. Camps: %s. Normal monsters give 1-3, each camp\'s notorious monster (about every 20 min) 15-25.',
        LEVEL[1], campList()))
    say(player, string.format('Endgame Warden: You hold %d Ember Shards, %d Aegis Plates, %d Lustre Beads. The window (/egz) has the shop and lets the leader pick the camp.',
        balance(player, 'ember'), balance(player, 'aegis'), balance(player, 'lustre')))
    if not pl then
        say(player, 'Endgame Warden: ' .. (WHY[why] or why))
    elseif pl.join then
        say(player, string.format('Endgame Warden: Your party is there. Talk to me again within %d seconds to join them.', AGAIN_S))
    else
        say(player, string.format('Endgame Warden: Talk to me again within %d seconds to go to %s with %d party member(s) within %d yalms.',
            AGAIN_S, CAMPS[1].name, #pl.open - 1, RANGE))
    end
end

local function placeGate(zone)
    local npc = zone:insertDynamicEntity({
        objtype    = xi.objType.NPC,
        name       = 'EGZ_Warden',
        packetName = GATE.name,
        look       = MOOGLE,
        x          = GATE.x,
        y          = GATE.y,
        z          = GATE.z,
        rotation   = GATE.rot,
        widescan   = 1,
        onTrigger  = function(player, n)
            local ok, err = pcall(onGate, player, n)
            if not ok then
                print('[egz_endgame] warden: ' .. tostring(err))
            end
        end,
    })
    print(npc and ('[egz_endgame] v' .. VERSION .. ': Endgame Warden placed in ' .. GATE.zoneName)
        or '[egz_endgame] could not place the Endgame Warden')
end

Z.plan       = plan
Z.go         = go
Z.buy        = buy
Z.cart       = Cart
Z.handle     = handle
Z.sendBack   = sendBack
Z.toCamp     = toCamp
Z.leave      = leave
Z.onGate     = onGate
Z.onMoogle   = onMoogle
Z.placeGate  = placeGate
Z.statusBody = statusBody
Z.spawnNM    = spawnNM

m:addOverride('xi.zones.' .. GATE.zoneName .. '.Zone.onInitialize', function(zone)
    super(zone)
    local ok, err = pcall(placeGate, zone)
    if not ok then
        print('[egz_endgame] ' .. tostring(err))
    end
end)

m:addOverride('xi.zones.' .. ZONE_NAME .. '.Zone.onZoneIn', function(player, prevZone)
    local cs = super(player, prevZone)
    settled[player:getID()] = os.time()   -- the party is still loading: no pulls for a while
    return cs
end)

-- every activity zone: its bosses (and the Caturae moves and the switched-off moves) when the zone starts
-- (one override a zone: it sets up every activity there)
do
    local done = {}
    for _, act in ipairs(ACTS) do for _, b in ipairs(act.bosses) do
        if not done[b.zoneName] then
            done[b.zoneName] = true
            m:addOverride('xi.zones.' .. b.zoneName .. '.Zone.onInitialize', function(zone)
                super(zone)
                if b.zoneName == ZONE_NAME then      -- the camps share it (Reisenjima): they come first
                    local fine, why = pcall(Z.setup, zone)
                    if not fine then print('[egz_endgame] ' .. tostring(why)) end
                end
                local ok, err = pcall(caturae)
                if not ok then print('[egz_endgame] caturae: ' .. tostring(err)) end
                ok, err = pcall(banMoves)
                if not ok then print('[egz_endgame] moves: ' .. tostring(err)) end
                for _, a in ipairs(ACTS) do   -- actSetup leaves a zone without bosses of that activity alone
                    ok, err = pcall(actSetup, a, zone)
                    if not ok then
                        print('[egz_endgame] ' .. tostring(err))
                    end
                end
            end)
        end
    end end
end

-- Dynamis zones send out anyone without Dynamis time; the module's visitors stay (they came for a boss)
for _, b in ipairs(DYNAMIS) do
    m:addOverride('xi.zones.' .. b.zoneName .. '.Zone.onZoneIn', function(player, prevZone)
        if player:getCharVar('[EGZ]boss') > 0 then
            return -1
        end
        return super(player, prevZone)
    end)
end

-- Hazhalm sends out anyone past its gate without an Einherjar reservation; the module's visitors stay
m:addOverride('xi.zones.Hazhalm_Testing_Grounds.Zone.onZoneIn', function(player, prevZone)
    if player:getCharVar('[EGZ]boss') > 0 then
        return -1
    end
    return super(player, prevZone)
end)

-- Abyssea gives everyone a 5 minute Visitant status and sends them out when it ends; the module's visitors do not get it
do
    local done = {}
    for _, b in ipairs(ABYSSEA) do
        if b.zoneName:find('^Abyssea') and not done[b.zoneName] then
            done[b.zoneName] = true
            m:addOverride('xi.zones.' .. b.zoneName .. '.Zone.afterZoneIn', function(player)
                if player:getCharVar('[EGZ]boss') > 0 then
                    return
                end
                return super(player)
            end)
        end
    end
end

xi = xi or {}
xi.egzEndgame = Z

return m
