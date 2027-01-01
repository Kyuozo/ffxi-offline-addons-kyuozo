-----------------------------------
-- Curio Merchant: merit zone, vc_merit_zone.lua v0.1.6
--
-- v0.1.6: for server v0.5.9+. An instance is now known by its zone and name, not by a number (the database table
--         instance_list is gone), and a base monster by its name (see vc_merit_camps.lua v0.1.2). Nothing else changed.
-- v0.1.5: a stuck monster no longer stops the pulling. A sent monster that fought for 20 s without losing any HP (it
--         hits the party from where nobody can reach or target it) is moved next to the party leader; still no HP lost
--         20 s later, it lets go, goes back to its spot and is left alone for 2 minutes, and the next one comes.
-- v0.1.4: the pulling now finds the monsters. v0.1.3 looked them up with GetMobByID(id, instance), which never finds a
--         monster added to an instance at run time (the log: "GetMobByID Mob doesn't exist" every 4 s), so it saw none
--         up and sent nothing. Now each monster is kept from the moment it spawns until it falls (its DEATH event), and
--         the zone logs each change in what it decides ([vc_merit_zone] pull: ...).
-- v0.1.3: the zone pulls for your party. The squad's own puller only looks at the open zone (zone:getMobs()), never
--         inside an instance, so it never saw these monsters. Now, whenever no monster here is fighting and the
--         party is ready (the squad camp's own rule: squadCampWaitsFor, its Ready HP / MP), the nearest monster
--         walks over and attacks the party leader; the squad takes it from there. One at a time. Nothing outside
--         this file changes. Off for a character with char var [VCMZ]nopull = 1.
-- v0.1.2: 50 Locus monsters, all level 84-86 (the level 80-83 ones are gone). The map's own monster spots in this
--         area are 19, so each holds 2-3 monsters a few yalms apart; before a monster is placed off its spot, the
--         server's navmesh checks the ground is walkable (else the spot itself is used).
-- v0.1.1: a standalone entry NPC (Merit Zone Moogle, Aht Urhgan Whitegate by the Runic Portal) that takes the whole
--         party in: the party leader talks to it twice; every party member (real players too) standing within 20
--         yalms in the same zone goes along. A party member who is outside can join the party's open zone again at
--         any time (talk to the NPC, or Curio). The Camp Moogle inside sends the whole party back when the leader asks
--         (anyone else: just themselves). Curio's Merit camps page and Battle Pilot Desk use the same rules.
-- v0.1.0: your own instance of Mamool Ja Training Grounds with 12 Locus monsters (6 at Lv80-83, 6 at Lv84-86), back
--         60 seconds after they fall, no time limit, Camp Moogle at the entry.
--
-- Why an instance: Mamool Ja Training Grounds is an instance-only map on this server (its zone type is "instanced",
-- and Assault uses it), so a player cannot simply stand in it. The merit zone is therefore a private instance of it
-- (vc_merit_zone), run like an open camp: no objective, no timer (the limit is pushed back while you are in), monsters respawn
-- 60 s after each kill. It closes only when nobody is left inside; the next visit opens a fresh one, full of monsters.
-- The instance itself is described in modules/curiomerchant/data/zones/mamool_ja_training_grounds/instances.yaml.
-- To use another map later: change MAP below, describe it in that map's instances.yaml and put the instance script
-- (scripts/zones/<Map>/instances/vc_merit_zone.lua, a 60-line hand-over file) in that map's folder.
-----------------------------------
require('modules/module_utils')

local m = Module:new('vc_merit_zone')

-- The map, in one place --------------------------------------------------------------------------------------------
local MAP =
{
    name     = 'Mamool Ja Training Grounds',
    zone     = 66,                            -- xi.zone.MAMOOL_JA_TRAINING_GROUNDS
    instance = 'vc_merit_zone',               -- its name in the kit's instances.yaml, and of its instance script
    entry    = { -60.35, -5.0, 27.67, 46 },   -- its start spot (the Preemptive Strike entry)
    count    = 50,                            -- monsters in the zone
    level    = { 84, 86 },
    kinds    = { 'Ghost_Crab', 'Camelopard', 'Bight_Rarab', 'Hypnos_Eft' },   -- vc_merit_camps KIND, taken in turn
    spread   = 6,                             -- yalms between monsters that share a spot
    -- { x, y, z }: where this map's own monsters stand (mobs.yaml), in the part of the map the entry opens onto
    spots    =
    {
        {  -99.835, -6.195,  -19.313 }, { -112.376,  2.299,  -43.035 }, { -120.098,  2.422,  -61.026 },
        { -103.257,  1.823, -103.601 }, { -157.840,  2.351,  -32.518 }, { -162.207,  2.274,  -39.739 },
        {  -95.577, -6.317, -139.842 }, { -157.942,  2.320, -114.860 }, { -157.849,  2.542, -129.114 },
        { -197.070,  2.314, -100.523 }, { -203.121,  2.363,  -98.561 }, { -205.366,  2.479,  -86.069 },
        { -207.081,  2.507,  -76.343 }, { -220.009, -6.254,  -19.412 }, { -221.142, -6.149, -135.125 },
        { -236.468,  2.155,  -79.495 }, { -251.788, -5.083,  -57.829 }, { -260.912, -5.261,  -60.171 },
        { -270.049,  2.495,  -89.884 },
    },
}

-- MAP.slots[i] = { kind, x, y, z, minLevel, maxLevel, spot = spot index, round = 0 on the spot, 1+ beside it }
MAP.slots = {}
for i = 1, MAP.count do
    local si    = (i - 1) % #MAP.spots + 1
    local round = math.floor((i - 1) / #MAP.spots)
    local s     = MAP.spots[si]
    local kind  = MAP.kinds[(i - 1) % #MAP.kinds + 1]
    MAP.slots[i] = { kind, s[1], s[2], s[3], MAP.level[1], MAP.level[2], spot = si, round = round }
end

-- Where slot i stands: on its spot (round 0), or `spread` yalms beside it on ground the navmesh says is walkable.
-- Tries 8 directions at full and at half distance; with no walkable one (or no navmesh) it uses the spot itself.
local function placeSlot(instance, s)
    if s.round == 0 then
        return s[2], s[3], s[4]
    end

    local zone = instance.getZone and instance:getZone()
    if not (zone and zone.isNavigablePoint) then
        return s[2], s[3], s[4]
    end

    local start = (s.spot * 47 + (s.round - 1) * 180) % 360
    for _, d in ipairs({ MAP.spread, MAP.spread / 2 }) do
        for k = 0, 7 do
            local a  = math.rad(start + k * 45)
            local pt = { x = s[2] + d * math.cos(a), y = s[3], z = s[4] + d * math.sin(a) }
            local ok, good = pcall(zone.isNavigablePoint, zone, pt)
            if ok and good then
                return pt.x, pt.y, pt.z
            end
        end
    end

    return s[2], s[3], s[4]
end
-- The entry NPC: next to the Runic Portal in Aht Urhgan Whitegate (zone 50, portal at 125.0, -4.213, 64.4)
local GATE       = { zone = 50, x = 121.5, y = -4.213, z = 61.0, rot = 32, zoneName = 'Aht_Urhgan_Whitegate' }

local RESPAWN_MS = 60000
local FIRST_MS   = 3000
local MOOGLE     = 2430                       -- Camp Moogle look (as in the merit camps)
local AGAIN_S    = 10                         -- second talk within this many seconds = go
local EXTEND_S   = 3600                       -- the time limit is pushed back by an hour when it gets close
local RANGE      = 20                         -- party members this close to the leader go along
local PULL_MS    = 4000                       -- how often the zone checks whether to send the next monster
local PULL_WAIT  = 20                         -- seconds a sent monster has to reach the party before another goes
local STUCK_S    = 20                         -- seconds a fighting monster may go without losing HP before it is moved
local SKIP_S     = 120                        -- a monster sent back as stuck is left alone this long
local READY_HP   = 50                         -- without the squad module: everyone needs this much HP (%)

local function say(p, text)
    p:printToPlayer(text, 29)
end

local function kinds()
    return xi.vcMeritCamps and xi.vcMeritCamps.kind
end

local function call(p, f, ...)   -- a player method that may not exist on this server: nil instead of an error
    local ok, v = pcall(function(...)
        return p[f](p, ...)
    end, ...)
    return ok and v
end

-- the merit zone instance the player is in, or nil
local function zoneOf(p)
    local inst = p:getInstance()
    if inst and inst:getName() == MAP.instance then
        return inst
    end

    return nil
end

local function isLeader(p)
    local party = call(p, 'getParty') or {}
    if #party <= 1 then
        return true
    end

    local lid = call(p, 'getLeaderID')
    return not lid or lid == 0 or lid == p:getID()
end

-- Same travel rules as Curio's camps (vc_curio.lua campBlock), for the NPC and the Desk.
local function blocked(p)
    if xi.settings and xi.settings.main and xi.settings.main.HOMEPOINT_TELEPORT ~= 1 then return 'FAST_TRAVEL_IS_OFF' end
    if xi.hardcore and xi.hardcore.noFastTravel and xi.hardcore.noFastTravel(p) then return 'HARDCORE_NO_FAST_TRAVEL' end
    if p:isDead() then return 'NOT_IDLE' end
    if call(p, 'isInEvent') then return 'NOT_IDLE' end
    if call(p, 'isEngaged') or call(p, 'hasEnmity') then return 'IN_COMBAT' end
    if p:getInstance() ~= nil then return 'NOT_FROM_HERE' end
    if xi.effect and xi.effect.BATTLEFIELD and p:hasStatusEffect(xi.effect.BATTLEFIELD) then return 'NOT_FROM_HERE' end
    return nil
end

-- where each traveller came from (char vars), for the way back
local function keepOrigin(p)
    local pos = p:getPos()
    p:setCharVar('[VCMZ]zone', p:getZoneID())
    p:setCharVar('[VCMZ]x', math.floor(pos.x * 1000 + 0.5))
    p:setCharVar('[VCMZ]y', math.floor(pos.y * 1000 + 0.5))
    p:setCharVar('[VCMZ]z', math.floor(pos.z * 1000 + 0.5))
    p:setCharVar('[VCMZ]rot', pos.rot or 0)
end

local function sendBack(player)
    local zone = player:getCharVar('[VCMZ]zone')
    player:setCharVar('[VCMZ]zone', 0)
    if zone > 0 then
        player:setPos(player:getCharVar('[VCMZ]x') / 1000, player:getCharVar('[VCMZ]y') / 1000,
            player:getCharVar('[VCMZ]z') / 1000, player:getCharVar('[VCMZ]rot'), zone)
    else
        player:warp()
    end
end

local function moveIn(p, inst)
    p:setInstance(inst)
    p:setPos(0, 0, 0, 0, inst:getZone():getID())
end

-- Entry ------------------------------------------------------------------------------------------------------------
-- leader id -> { ids of the members going along }; filled when the instance is asked for, used by the callback
local going = {}

-- What a trip would do, or why not: { join = instance } (the party's zone is open: go in), or { open = {members} }.
local function plan(p)
    local why = blocked(p)
    if why then
        return nil, why
    end

    local party = call(p, 'getParty') or { p }
    for _, mate in ipairs(party) do
        local inst = mate:getID() ~= p:getID() and zoneOf(mate)
        if inst then
            return { join = inst }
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

-- Carries a plan out. Returns how many go (the instance opens a moment later for a new trip).
local function go(p, pl)
    if pl.join then
        keepOrigin(p)
        moveIn(p, pl.join)
        return 1
    end

    local ids = {}
    for _, mate in ipairs(pl.open) do
        keepOrigin(mate)
        if mate:getID() ~= p:getID() then
            ids[#ids + 1] = mate:getID()
            say(mate, string.format('Merit zone: %s is taking the party in; stay close.', p:getName()))
        end
    end

    going[p:getID()] = ids
    p:createInstance(MAP.zone, MAP.instance)
    return #pl.open
end

local WHY =
{
    FAST_TRAVEL_IS_OFF             = 'Fast travel is off in the launcher.',
    HARDCORE_NO_FAST_TRAVEL        = 'Hardcore characters cannot use fast travel.',
    NOT_IDLE                       = 'Not now (you are busy or knocked out).',
    IN_COMBAT                      = 'Not while you are fighting.',
    NOT_FROM_HERE                  = 'Not from here.',
    ONLY_THE_PARTY_LEADER_OPENS_IT = 'Only the party leader can open the merit zone (or join when the party is already inside).',
}

-- Entry NPC: first talk = what it is and who would go; second talk within 10 s = go.
local asked = {}

local function onGate(player, npc)
    local id, now = player:getID(), os.time()
    local pl, why = plan(player)
    if asked[id] and now - asked[id] <= AGAIN_S then
        asked[id] = nil
        if not pl then
            say(player, 'Merit Zone Moogle: ' .. (WHY[why] or why))
            return
        end

        local ok, err = pcall(go, player, pl)
        if not ok then
            print('[vc_merit_zone] ' .. tostring(err))
            say(player, 'Merit Zone Moogle: The way in did not open (see the map server log).')
        elseif not pl.join then
            say(player, 'Merit Zone Moogle: Off you go, kupo!')
        end
        return
    end

    asked[id] = now
    say(player, string.format('Merit Zone Moogle: A private %s with %d Locus monsters (level %d-%d), back 60 s ' ..
        'after they fall, kupo. No timer; a Camp Moogle inside takes you back.', MAP.name, #MAP.slots, MAP.level[1], MAP.level[2]))
    if not pl then
        say(player, 'Merit Zone Moogle: ' .. (WHY[why] or why))
    elseif pl.join then
        say(player, string.format('Merit Zone Moogle: Your party is already inside. Talk to me again within %d seconds to join them.', AGAIN_S))
    else
        say(player, string.format('Merit Zone Moogle: Talk to me again within %d seconds to go in with %d party member(s) ' ..
            'standing within %d yalms of you.', AGAIN_S, #pl.open - 1, RANGE))
    end
end

-- Inside: monsters and the Camp Moogle --------------------------------------------------------------------------------
-- one table per open instance: { moogle = npc, alive = { [slot] = mobId }, asked = { [charId] = os.time() } }
local open = {}

local spawnSlot -- forward

local function later(box, ms, fn)
    if box.moogle then
        box.moogle:timer(ms, fn)
    end
end

spawnSlot = function(instance, box, i)
    local s = MAP.slots[i]
    local k = kinds() and kinds()[s[1]]
    if not k or box.alive[i] then
        return nil
    end

    box.at = box.at or {}
    if not box.at[i] then   -- placed once per instance: a monster that comes back stands where it stood
        box.at[i] = { placeSlot(instance, s) }
    end
    local x, y, z = box.at[i][1], box.at[i][2], box.at[i][3]

    local mob = instance:insertDynamicEntity({
        objtype              = xi.objType.MOB,
        name                 = 'Locus_' .. s[1],
        packetName           = k.label,
        x                    = x,
        y                    = y,
        z                    = z,
        rotation             = math.random(0, 255),
        look                 = k.look,
        template             = k.base[1],
        templateZone         = k.base[2],
        minLevel             = s[5],
        maxLevel             = s[6],
        skillList            = k.skills,
        spellList            = k.spells,
        releaseIdOnDisappear = true,
    })
    if not mob then   -- no free ID right now: try this spot again later
        later(box, RESPAWN_MS, function()
            spawnSlot(instance, box, i)
        end)
        return nil
    end

    mob:setSpawn(x, y, z, 0)
    if not k.link then
        mob:setMobMod(xi.mobMod.NO_LINK, 1)
    end

    mob:spawn()
    mob:setAggressive(false)
    if k.spells then
        mob:setSpellList(k.spells)
    end

    mob:updateHealth()
    mob:setHP(mob:getMaxHP())
    box.alive[i] = mob:getID()
    box.live = box.live or {}
    box.live[i] = mob

    mob:addListener('DEATH', 'VC_MERIT_ZONE_DEATH', function(mb)
        if box.alive[i] ~= mb:getID() then
            return
        end

        box.alive[i] = nil
        if box.live then
            box.live[i] = nil
        end
        later(box, RESPAWN_MS, function()
            spawnSlot(instance, box, i)
        end)
    end)
    return mob
end

-- Camp Moogle: first talk = status; second talk within 10 s = back (the leader takes the whole party inside along)
local function onMoogle(box, instance, player)
    local id  = player:getID()
    local now = os.time()
    if box.asked[id] and now - box.asked[id] <= AGAIN_S then
        box.asked[id] = nil
        local out = { player }
        if isLeader(player) then
            for _, mate in ipairs(call(player, 'getParty') or {}) do
                if mate:getID() ~= id and zoneOf(mate) == instance then
                    out[#out + 1] = mate
                end
            end
        end

        for _, v in ipairs(out) do
            say(v, 'Camp Moogle: Back you go, kupo!')
            sendBack(v)
        end
        return
    end

    box.asked[id] = now
    local n = 0
    for i = 1, #MAP.slots do
        if box.alive[i] then
            n = n + 1
        end
    end

    say(player, string.format('Camp Moogle: Your merit zone, kupo. %d of %d Locus monsters up (level %d-%d); ' ..
        'each comes back %d seconds after it falls. I send them to your party one at a time when everyone is ready.',
        n, #MAP.slots, MAP.level[1], MAP.level[2], RESPAWN_MS / 1000))
    say(player, string.format('Camp Moogle: Talk to me again within %d seconds to go back to where you came from%s.', AGAIN_S,
        isLeader(player) and ' (your whole party in here comes along)' or ''))
end

-- Pulling for the party -------------------------------------------------------------------------------------------
-- the leader inside (the party leader, or the only one in)
local function leaderIn(instance)
    for _, p in pairs(instance:getChars() or {}) do
        if isLeader(p) and not p:isDead() then
            return p
        end
    end

    return nil
end

-- true while someone in the party is not ready: the squad camp's own rule when the squad module is there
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

-- the monsters of this instance that are up: { mob, ... }
local function upMobs(instance, box)
    local list = {}
    for i, mob in pairs(box.live or {}) do   -- kept from spawn to its DEATH event (GetMobByID cannot find these)
        if box.alive[i] == mob:getID() and mob:isAlive() then
            list[#list + 1] = mob
            box.slotOf = box.slotOf or {}
            box.slotOf[mob:getID()] = i
        end
    end

    return list
end

-- a monster that is fighting: FIGHTING while it loses HP; moved to the leader, then sent back, when it does not
local function watch(box, mob, leader, now)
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
    local i  = box.slotOf and box.slotOf[mob:getID()]
    local at = i and box.at and box.at[i]
    if at then
        mob:setPos(at[1], at[2], at[3], 0)
    end

    box.skip = box.skip or {}
    box.skip[mob:getID()] = now + SKIP_S
    box.watch = nil
    return 'STUCK_SENT_BACK'
end

-- what the zone would do now: nil + why, or the monster to send
local function nextPull(instance, box)
    local leader = leaderIn(instance)
    if not leader then
        return nil, 'NO_LEADER'
    end

    if leader:getCharVar('[VCMZ]nopull') == 1 then
        return nil, 'OFF'
    end

    if call(leader, 'isInEvent') then
        return nil, 'IN_EVENT'
    end

    local mobs = upMobs(instance, box)
    local now  = os.time()
    for _, mob in ipairs(mobs) do
        if mob:isEngaged() and not (box.skip and (box.skip[mob:getID()] or 0) > now) then
            return nil, watch(box, mob, leader, now)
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
        if box.skip and (box.skip[mob:getID()] or 0) > now then
            d = nil
        end

        if d and (not bestD or d < bestD) then
            best, bestD = mob, d
        end
    end

    if not best then
        return nil, 'NONE_UP'
    end

    return best, leader
end

local function pullTick(instance, box)
    if box.closed then
        return
    end

    local ok, err = pcall(function()
        local mob, leader = nextPull(instance, box)
        local why = mob and 'SENT' or leader
        if mob then
            box.sent = { id = mob:getID(), at = os.time() }
            mob:updateEnmity(leader)
        end

        if mob or (why ~= box.lastWhy and why ~= 'ON_ITS_WAY') then   -- each send, and each change; never every 4 s
            box.lastWhy = why
            print(string.format('[vc_merit_zone] pull: %s%s', why,
                mob and string.format(' %s to %s', mob:getName(), leader:getName()) or ''))
        end
    end)
    if not ok then
        print('[vc_merit_zone] pull: ' .. tostring(err))
    end

    later(box, PULL_MS, function()
        pullTick(instance, box)
    end)
end

-- Called by the instance script ------------------------------------------------------------------------------------
local Z = { ok = true, map = MAP, gate = GATE, instance = MAP.instance, slots = MAP.slots, entry = MAP.entry,
            open = open, respawn = RESPAWN_MS, range = RANGE, going = going, nextPull = nextPull, pullTick = pullTick,
            stuck = STUCK_S }

Z.created = function(instance)
    local box = { alive = {}, asked = {}, instance = instance }
    if not kinds() then
        print('[vc_merit_zone] vc_merit_camps.lua is not loaded: no monsters')
    end

    local npc = instance:insertDynamicEntity({
        objtype    = xi.objType.NPC,
        name       = 'MeritZoneMoogle',
        packetName = 'Camp Moogle',
        look       = MOOGLE,
        x          = MAP.entry[1] + 1.5,
        y          = MAP.entry[2],
        z          = MAP.entry[3] + 1.5,
        rotation   = 0,
        widescan   = 1,
        onTrigger  = function(player, n)
            onMoogle(box, instance, player)
        end,
    })
    if not npc then
        print('[vc_merit_zone] could not place the Camp Moogle; no monsters')
        return
    end

    box.moogle = npc
    open[#open + 1] = box
    later(box, FIRST_MS, function()
        local up = 0
        for i = 1, #MAP.slots do
            if spawnSlot(instance, box, i) then
                up = up + 1
            end
        end
        print(string.format('[vc_merit_zone] instance opened: %d of %d monsters', up, #MAP.slots))
        later(box, PULL_MS, function()
            pullTick(instance, box)
        end)
    end)
end

Z.callback = function(player, instance)
    local ids = going[player:getID()] or {}
    going[player:getID()] = nil
    if not instance then
        say(player, '[Curio] The merit zone could not be opened (no free instance, or Curio\'s line in init.txt is missing: run the Curio installer\'s REPAIR).')
        return
    end

    local zone = player:getZoneID()
    moveIn(player, instance)
    for _, mid in ipairs(ids) do   -- the members who were standing with the leader, if they still are
        local mate = GetPlayerByID(mid)
        if mate and mate:getZoneID() == zone and not blocked(mate) then
            moveIn(mate, instance)
        end
    end
end

Z.registered = function(player)
    say(player, string.format('Merit zone: %d Locus monsters (level %d-%d), back 60 s after they fall. No time limit. ' ..
        'The Camp Moogle sends you back.', #MAP.slots, MAP.level[1], MAP.level[2]))
end

Z.timeUpdate = function(instance, elapsed)
    if instance:getTimeLimit() - elapsed < 900 then
        instance:setTimeLimit(instance:getTimeLimit() + EXTEND_S)
    end
end

Z.failure = function(instance)
    for _, box in ipairs(open) do
        if box.instance == instance then
            box.closed = true
        end
    end

    for _, v in pairs(instance:getChars()) do
        say(v, 'Merit zone closed.')
        sendBack(v)
    end
end

Z.sendBack = sendBack
Z.plan     = plan
Z.go       = go
Z.why      = WHY
Z.onGate   = onGate

-- The entry NPC in Aht Urhgan Whitegate
local function placeGate(zone)
    local npc = zone:insertDynamicEntity({
        objtype    = xi.objType.NPC,
        name       = 'MeritZoneGate',
        packetName = 'Merit Zone Moogle',
        look       = MOOGLE,
        x          = GATE.x,
        y          = GATE.y,
        z          = GATE.z,
        rotation   = GATE.rot,
        widescan   = 1,
        onTrigger  = onGate,
    })
    print(npc and '[vc_merit_zone] Merit Zone Moogle placed in ' .. GATE.zoneName
        or '[vc_merit_zone] could not place the Merit Zone Moogle')
end

Z.placeGate = placeGate

m:addOverride('xi.zones.' .. GATE.zoneName .. '.Zone.onInitialize', function(zone)
    super(zone)
    placeGate(zone)
end)

xi = xi or {}
xi.vcMeritZone = Z

return m
