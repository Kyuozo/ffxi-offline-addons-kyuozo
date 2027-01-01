-----------------------------------
-- Curio Merchant: Merit camps (CatsEyeXI-style), vc_merit_camps.lua v0.1.2
--
-- v0.1.2: server v0.5.9+ picks the base monster by name (template / templateZone, from data/zones/<zone>/mobs.yaml)
--         instead of by group number, so no monster appeared any more ("has no mob template" in the map server log).
--         Same base monsters as before, now by name. The log line counts the monsters that really came up.
-- v0.1.1: every monster of one kind has the same name (Locus_Ghost_Crab ...), so the squad's camp menu and puller
--         see 8 kinds instead of 74 one-of-a-kind 'MeritCamp<n>' names (they group and pick by name).
--
-- Rhapsodies-era "Locus" monsters live in Bibiki Bay and King Ranperre's Tomb in retail at level 131-139 (tagged rov,
-- so this level-75 server never spawns them). CatsEyeXI brought them down to level 80-83 as merit camps. This module
-- does the same: at zone start it spawns them (server-made, zone:insertDynamicEntity) at level 80-83 on spots picked
-- inside the retail Locus spawn regions (regions.yaml), and puts each one back 60 seconds after it is defeated.
-- Normal monsters otherwise: normal EXP (so merits at 75 with limit points), normal HP for their level.
-- Curio Merchant teleports to each camp (vc_curio.lua, Merit camps page). A Camp Moogle stands at each arrival spot.
-- No core scripts or server data files are changed; removing this file removes the camps.
-----------------------------------
require('modules/module_utils')

local m = Module:new('vc_merit_camps')

local LEVEL      = { 80, 83 }
local RESPAWN_MS = 60000
local FIRST_MS   = 5000   -- after the zone's own monsters
local MOOGLE     = 2430   -- Camp Moogle look

-- base = { template, zone }: an existing normal monster of the same kind (that zone's mobs.yaml); look and skills = the
-- retail Locus template's model and skill list; aggro / link = the retail template's behaviour
local KIND =
{
    Ghost_Crab       = { label = 'Locus Ghost Crab',       base = { 'Kelp_Crab', 55 },              look = 2965, skills = 77,  aggro = false, link = false },
    Camelopard       = { label = 'Locus Camelopard',       base = { 'Garm', 76 },                   look = 332,  skills = 80,  aggro = false, link = true  },
    Bight_Rarab      = { label = 'Locus Bight Rarab',      base = { 'Garm', 76 },                   look = 269,  skills = 206, aggro = false, link = true  },
    Hypnos_Eft       = { label = 'Locus Hypnos Eft',       base = { 'Night_Eft', 76 },              look = 1349, skills = 98,  aggro = false, link = true  },
    Dire_Bat         = { label = 'Locus Dire Bat',         base = { 'Trained_Bat', 86 },            look = 256,  skills = 46,  aggro = true,  link = true  },
    Spartoi_Warrior  = { label = 'Locus Spartoi Warrior',  base = { 'Guard_Skeleton_war_SSR', 76 }, look = 572,  skills = 227, aggro = true,  link = false },
    Spartoi_Sorcerer = { label = 'Locus Spartoi Sorcerer', base = { 'Guard_Skeleton_blm_SSR', 76 }, look = 564,  skills = 227, spells = 28, aggro = true, link = false },
    Hati             = { label = 'Locus Hati',             base = { 'Garm', 76 },                   look = 364,  skills = 143, aggro = true,  link = false },
}

local CAMPS =
{
    {
        key    = 'bibiki_peninsula',
        zone   = xi.zone.BIBIKI_BAY,
        name   = "Bibiki Bay - Eastern Peninsula",
        arrive = { 241.701, -20.842, 204.119 },
        slots  =
        {
            { 'Ghost_Crab', 178.444, -20.337, 248.718 },
            { 'Ghost_Crab', 190.020, -21.317, 257.151 },
            { 'Camelopard', 212.125, -19.875, 308.527 },
            { 'Camelopard', 205.038, -19.550, 302.889 },
            { 'Ghost_Crab', 337.116, -17.251, 248.386 },
            { 'Ghost_Crab', 331.523, -18.340, 244.403 },
            { 'Ghost_Crab', 329.030, -17.053, 254.140 },
            { 'Ghost_Crab', 200.655, -20.000, 237.148 },
            { 'Ghost_Crab', 213.102, -21.813, 229.025 },
            { 'Ghost_Crab', 231.939, -20.960, 207.184 },
            { 'Ghost_Crab', 234.691, -20.894, 207.128 },
            { 'Ghost_Crab', 286.671, -18.651, 161.050 },
            { 'Ghost_Crab', 284.489, -19.873, 156.161 },
            { 'Ghost_Crab', 295.057, -16.003, 156.969 },
            { 'Ghost_Crab', 295.252, -13.911, 183.869 },
            { 'Ghost_Crab', 308.566, -5.517, 216.717 },
            { 'Ghost_Crab', 311.817, -1.951, 208.538 },
            { 'Ghost_Crab', 315.009, -1.839, 203.582 },
            { 'Ghost_Crab', 307.584, -2.674, 177.166 },
            { 'Ghost_Crab', 261.539, -0.443, 177.811 },
            { 'Ghost_Crab', 272.962, -2.131, 169.442 },
            { 'Ghost_Crab', 262.562, -0.553, 174.592 },
            { 'Camelopard', 236.862, -24.689, 341.112 },
            { 'Camelopard', 225.099, -27.337, 348.831 },
            { 'Ghost_Crab', 337.796, -18.146, 304.276 },
            { 'Ghost_Crab', 325.233, -19.832, 312.016 },
            { 'Ghost_Crab', 318.287, -20.064, 319.826 },
        },
    },
    {
        key    = 'bibiki_north',
        zone   = xi.zone.BIBIKI_BAY,
        name   = "Bibiki Bay - North Shore",
        arrive = { 133.011, -28.706, 493.737 },
        slots  =
        {
            { 'Bight_Rarab', 119.744, -36.668, 595.509 },
            { 'Bight_Rarab', 85.224, -36.207, 554.767 },
            { 'Bight_Rarab', 84.378, -36.947, 565.112 },
            { 'Camelopard', 78.424, -33.930, 544.028 },
            { 'Bight_Rarab', 90.478, -29.006, 511.707 },
            { 'Bight_Rarab', 85.336, -28.465, 520.959 },
            { 'Camelopard', 116.395, -27.882, 513.479 },
            { 'Camelopard', 112.052, -27.928, 515.177 },
            { 'Bight_Rarab', 140.091, -27.516, 471.823 },
            { 'Bight_Rarab', 117.019, -27.176, 502.602 },
            { 'Bight_Rarab', 117.212, -27.985, 477.060 },
            { 'Bight_Rarab', 128.530, -27.631, 479.266 },
            { 'Bight_Rarab', 142.598, -28.862, 428.788 },
            { 'Camelopard', 156.098, -27.590, 472.333 },
            { 'Camelopard', 163.264, -27.793, 478.764 },
            { 'Camelopard', 162.774, -27.262, 416.698 },
            { 'Camelopard', 178.115, -27.915, 396.407 },
            { 'Bight_Rarab', 200.412, -27.522, 386.318 },
            { 'Bight_Rarab', 206.772, -28.405, 387.276 },
            { 'Hypnos_Eft', 199.135, -27.413, 504.537 },
            { 'Hypnos_Eft', 212.773, -26.178, 542.662 },
            { 'Hypnos_Eft', 204.856, -27.429, 546.330 },
            { 'Hypnos_Eft', 212.749, -25.504, 548.253 },
            { 'Hypnos_Eft', 228.463, -24.568, 539.974 },
            { 'Hypnos_Eft', 220.080, -27.441, 512.129 },
        },
    },
    {
        key    = 'krt_bats',
        zone   = xi.zone.KING_RANPERRES_TOMB,
        name   = "King Ranperre's Tomb - Underground",
        arrive = { -125.654, 7.113, -140.893 },
        slots  =
        {
            { 'Dire_Bat', -184.787, 7.444, -289.822 },
            { 'Dire_Bat', -181.325, 7.363, -280.840 },
            { 'Dire_Bat', -141.359, 7.340, -157.216 },
            { 'Dire_Bat', -136.556, 7.401, -154.779 },
            { 'Dire_Bat', -124.150, 7.447, -177.246 },
            { 'Dire_Bat', -135.524, 6.995, -168.760 },
            { 'Dire_Bat', -119.200, 6.713, -257.176 },
            { 'Dire_Bat', -121.571, 6.909, -260.053 },
            { 'Dire_Bat', -137.050, 6.924, -260.591 },
            { 'Dire_Bat', -151.287, 7.403, -259.478 },
            { 'Dire_Bat', -203.487, 7.167, -218.654 },
            { 'Dire_Bat', -188.916, 7.276, -224.603 },
            { 'Dire_Bat', -210.324, 8.013, -298.579 },
            { 'Dire_Bat', -206.204, 7.942, -298.626 },
        },
    },
    {
        key    = 'krt_spartoi',
        zone   = xi.zone.KING_RANPERRES_TOMB,
        name   = "King Ranperre's Tomb - Spartoi Hall",
        arrive = { -259.947, 7.126, -270.327 },
        slots  =
        {
            { 'Spartoi_Warrior', -242.451, 7.825, -222.680 },
            { 'Spartoi_Sorcerer', -234.250, 7.411, -219.566 },
            { 'Hati', -240.651, 7.504, -217.659 },
            { 'Spartoi_Warrior', -247.348, 8.209, -222.249 },
            { 'Spartoi_Sorcerer', -255.535, 8.353, -221.959 },
            { 'Spartoi_Warrior', -259.383, 6.958, -244.989 },
            { 'Spartoi_Sorcerer', -259.224, 8.468, -238.048 },
            { 'Hati', -262.582, 7.434, -244.471 },
        },
    },
}

local state  = { serial = 0, npc = {}, alive = {} }

local function say(p, text)
    p:printToPlayer(text, 29)
end

local spawnSlot -- forward

local function later(camp, ms, fn)
    local npc = state.npc[camp.key] and GetNPCByID(state.npc[camp.key])
    if npc then
        npc:timer(ms, fn)
    end
end

spawnSlot = function(zone, camp, i)
    local s = camp.slots[i]
    local k = KIND[s[1]]
    if not k or state.alive[camp.key .. i] then
        return nil
    end

    state.serial = state.serial + 1
    local x, y, z = s[2], s[3], s[4]
    local mob = zone:insertDynamicEntity({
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
        minLevel             = LEVEL[1],
        maxLevel             = LEVEL[2],
        skillList            = k.skills,
        spellList            = k.spells,
        releaseIdOnDisappear = true,
    })
    if not mob then   -- no free ID for a new monster right now: try this spot again later
        later(camp, RESPAWN_MS, function()
            spawnSlot(zone, camp, i)
        end)
        return nil
    end

    mob:setSpawn(x, y, z, 0)
    if not k.link then
        mob:setMobMod(xi.mobMod.NO_LINK, 1)
    end

    mob:spawn()
    DisallowRespawn(mob:getID(), true)
    mob:setAggressive(k.aggro)
    if k.spells then
        mob:setSpellList(k.spells)
    end

    mob:updateHealth()
    mob:setHP(mob:getMaxHP())
    state.alive[camp.key .. i] = mob:getID()

    mob:addListener('DEATH', 'VC_MERIT_CAMP_DEATH', function(mb)
        if state.alive[camp.key .. i] ~= mb:getID() then
            return
        end

        state.alive[camp.key .. i] = nil
        later(camp, RESPAWN_MS, function()
            spawnSlot(zone, camp, i)
        end)
    end)
    return mob
end

local function onMoogle(player, npc)
    for _, camp in ipairs(CAMPS) do
        if state.npc[camp.key] == npc:getID() then
            local n = 0
            for i = 1, #camp.slots do
                if state.alive[camp.key .. i] then
                    n = n + 1
                end
            end

            say(player, string.format('Camp Moogle: %s, level %d-%d merit camp. %d of %d monsters up; each comes back %d seconds after it falls.',
                camp.name, LEVEL[1], LEVEL[2], n, #camp.slots, RESPAWN_MS / 1000))
            return
        end
    end
end

local function initZone(zone)
    for _, camp in ipairs(CAMPS) do
        if camp.zone == zone:getID() then
            local a = camp.arrive
            local npc = zone:insertDynamicEntity({
                objtype    = xi.objType.NPC,
                name       = 'MeritCampMoogle_' .. camp.key,
                packetName = 'Camp Moogle',
                look       = MOOGLE,
                x          = a[1] + 1.5,
                y          = a[2],
                z          = a[3] + 1.5,
                rotation   = 0,
                widescan   = 1,
                onTrigger  = onMoogle,
            })
            if npc then
                state.npc[camp.key] = npc:getID()
                later(camp, FIRST_MS, function()
                    local up = 0
                    for i = 1, #camp.slots do
                        if spawnSlot(zone, camp, i) then
                            up = up + 1
                        end
                    end
                    print(string.format('[vc_merit_camps] %s: %d of %d monsters', camp.key, up, #camp.slots))
                end)
            else
                print('[vc_merit_camps] ' .. camp.key .. ': could not place the Camp Moogle; camp not started')
            end
        end
    end
end

m:addOverride('xi.zones.Bibiki_Bay.Zone.onInitialize', function(zone)
    super(zone)
    initZone(zone)
end)

m:addOverride('xi.zones.King_Ranperres_Tomb.Zone.onInitialize', function(zone)
    super(zone)
    initZone(zone)
end)

xi = xi or {}
xi.vcMeritCamps = { camps = CAMPS, kind = KIND, state = state, level = LEVEL }   -- for tests and !commands

return m
