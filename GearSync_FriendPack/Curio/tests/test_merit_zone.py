"""Curio Merchant v0.1.27: the private merit zone. Runs vc_merit_camps.lua + vc_merit_zone.lua + the instance script
under LuaJIT with a stub instance, monsters and timers: 50 Locus monsters, all Lv84-86, after the first
timer, a fallen one back after 60 s, the Camp Moogle sends you back on the second talk, the time limit never runs out.
With a server folder it also checks (read-only) that every spot is a spot this map's own monsters use, and that the
entry spot is the Preemptive Strike entry of the same map.
Usage: python -B tests/test_merit_zone.py <libluajit_64.dll> [server folder]"""
if __name__ != '__main__':   # a test script with arguments, not a unittest module: test discovery skips it
    import unittest
    raise unittest.SkipTest('Curio kit test script - run it as: python -B tests/test_merit_zone.py <arguments>')
import ctypes, re, sys
from pathlib import Path
KIT = Path(__file__).resolve().parent.parent
CAMPS = KIT / 'payload/server/modules/custom/late/vc_merit_camps.lua'
ZONE = KIT / 'payload/server/modules/custom/late/vc_merit_zone.lua'
INST = KIT / 'payload/server/scripts/zones/Mamool_Ja_Training_Grounds/instances/vc_merit_zone.lua'
SRV = Path(sys.argv[2]) if len(sys.argv) > 2 else None
results = []


def check(c, m):
    results.append((c, m)); print(('PASS  ' if c else 'FAIL  ') + m)


L = ctypes.CDLL(sys.argv[1])
L.luaL_newstate.restype = ctypes.c_void_p
L.luaL_openlibs.argtypes = [ctypes.c_void_p]
L.luaL_loadbuffer.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p]
L.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
L.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]; L.lua_tolstring.restype = ctypes.c_char_p
L.lua_close.argtypes = [ctypes.c_void_p]

code = r'''
package.preload['modules/module_utils'] = function() return true end
Module = { new = function() return setmetatable({}, {__index = {addOverride = function() end}}) end }
xi = { objType = { MOB = 2, NPC = 1 }, mobMod = { NO_LINK = 9 }, zone = { BIBIKI_BAY = 4, KING_RANPERRES_TOMB = 190 } }
function DisallowRespawn() end
function GetNPCByID() return nil end
local now = 5000
os.time = function() return now end
dofile('%(camps)s')
dofile('%(zone)s')
local inst = dofile('%(inst)s')
local out, log, timers, ents = {}, {}, {}, {}
local function put(k, v) out[#out+1] = k .. '=' .. tostring(v) end
local nextId = 0x700
local E = {}
E.__index = E
function E:timer(ms, fn) timers[#timers+1] = { ms = ms, fn = fn, e = self } end
function E:setSpawn() end
function E:setMobMod(k, v) self.nolink = (k == 9 and v == 1) end
function E:spawn() self.up = true end
function E:setAggressive(a) self.aggro = a end
function E:setSpellList(s) self.spells = s end
function E:updateHealth() end
function E:getMaxHP() return 5000 end
function E:setHP() end
function E:getID() return self.id end
function E:addListener(ev, name, fn) self.on = self.on or {}; self.on[ev] = fn end
local instance = { limit = 255 * 60 }
function instance:insertDynamicEntity(t)
  nextId = nextId + 1
  local e = setmetatable({ id = nextId, t = t }, E); ents[#ents+1] = e; return e
end
function instance:getTimeLimit() return self.limit end
function instance:setTimeLimit(s) self.limit = s end
local navAsked = 0
local zone66 = { getID = function() return 66 end,
  isNavigablePoint = function(self, p) navAsked = navAsked + 1; return p.x < -100 end }
function instance:getZone() return zone66 end
function instance:getChars() return {} end
local P = { vars = {} }
function P:printToPlayer(s) log[#log+1] = 'say:' .. s end
function P:getID() return 7 end
function P:getZoneID() return 50 end
function P:getCharVar(k) return self.vars[k] or 0 end
function P:setCharVar(k, v) self.vars[k] = v end
function P:setPos(x, y, z, r, zone) log[#log+1] = string.format('move:%%.3f %%.3f %%.3f %%d %%d', x, y, z, r, zone) end
function P:warp() log[#log+1] = 'warp' end
function P:setInstance(i) log[#log+1] = 'setInstance' end
local function run()   -- fire the timers queued so far, once
  local due = timers; timers = {}
  for _, t in ipairs(due) do t.fn(t.e) end
  return due
end
inst.onInstanceCreated(instance)
put('moogle', #ents == 1 and ents[1].t.packetName == 'Camp Moogle' and ents[1].t.objtype == 1)
local first = run()
put('firstms', first[1] and first[1].ms)
local mobs = {}
for i = 2, #ents do mobs[#mobs+1] = ents[i] end
put('mobs', #mobs)
local lo, hi, names, aggro, ok = 0, 0, {}, 0, true
for _, m in ipairs(mobs) do
  if m.t.minLevel == 80 and m.t.maxLevel == 83 then lo = lo + 1 end
  if m.t.minLevel == 84 and m.t.maxLevel == 86 then hi = hi + 1 end
  names[m.t.name] = (names[m.t.name] or 0) + 1
  if m.aggro then aggro = aggro + 1 end
  if not (m.up and m.t.objtype == 2 and m.t.look and m.t.template and m.t.templateZone and not m.t.groupId and m.t.skillList and m.t.releaseIdOnDisappear) then ok = false end
end
put('lo', lo); put('hi', hi); put('aggro', aggro); put('ok', ok); put('navAsked', navAsked)
local where, stacked, offOk = {}, 0, true
for _, m in ipairs(mobs) do
  local k = string.format('%%.2f,%%.2f', m.t.x, m.t.z); if where[k] then stacked = stacked + 1 end; where[k] = true
  if m.t.x >= -100 then local onSpot = false
    for _, s in ipairs(xi.vcMeritZone.map.spots) do if math.abs(s[1] - m.t.x) < 0.01 and math.abs(s[3] - m.t.z) < 0.01 then onSpot = true end end
    if not onSpot then offOk = false end end
end
put('stacked', stacked); put('offOk', offOk)
local nn = {}
for k, v in pairs(names) do nn[#nn+1] = k .. ':' .. v end
table.sort(nn); put('names', table.concat(nn, ','))
-- one falls: back after 60 s, as a new monster on the same spot and level
local m3 = mobs[3]
m3.on.DEATH(m3)
local due = run()
local rms; for _, t in ipairs(due) do if t.ms ~= 4000 then rms = rms or t.ms end end
put('respawnms', rms)
put('pulltick', (function() for _, t in ipairs(due) do if t.ms == 4000 then return true end end return false end)())
local new = ents[#ents]
put('respawn', #ents == 52 and new.t.name == m3.t.name and new.t.x == m3.t.x and new.t.minLevel == m3.t.minLevel)
local m40 = mobs[40]; m40.on.DEATH(m40); run(); local new40 = ents[#ents]
put('respawn40', #ents == 53 and new40.t.x == m40.t.x and new40.t.z == m40.t.z)
m3.on.DEATH(m3)   -- a second death event for the old one: ignored
local left = 0; for _, t in ipairs(timers) do if t.ms ~= 4000 then left = left + 1 end end
put('twice', left == 0)
-- Camp Moogle: first talk = status, second talk within 10 s = back to where Curio sent you from
local npc = ents[1]
P.vars['[VCMZ]zone'] = 230; P.vars['[VCMZ]x'] = 12500; P.vars['[VCMZ]y'] = -3250; P.vars['[VCMZ]z'] = 100125; P.vars['[VCMZ]rot'] = 77
log = {}; npc.t.onTrigger(P, npc); put('talk1', table.concat(log, '|'))
now = now + 5; log = {}; npc.t.onTrigger(P, npc); put('talk2', table.concat(log, '|'))
now = now + 100; log = {}; npc.t.onTrigger(P, npc); now = now + 20; npc.t.onTrigger(P, npc); put('slow', table.concat(log, '|'))
log = {}; now = now + 1; npc.t.onTrigger(P, npc); put('nohome', table.concat(log, '|'))
-- instance callback: in, or told why not
log = {}; inst.onInstanceCreatedCallback(P, instance); put('cbin', table.concat(log, '|'))
log = {}; inst.onInstanceCreatedCallback(P, nil); put('cbnil', table.concat(log, '|'))
-- the time limit: pushed back when it gets close, never runs out
inst.onInstanceTimeUpdate(instance, 100); put('lim1', instance.limit)
inst.onInstanceTimeUpdate(instance, 255 * 60 - 600); put('lim2', instance.limit)
return table.concat(out, '\n')
''' % {'camps': str(CAMPS).replace('\\', '/'), 'zone': str(ZONE).replace('\\', '/'), 'inst': str(INST).replace('\\', '/')}
st = L.luaL_newstate(); L.luaL_openlibs(st)
rc = L.luaL_loadbuffer(st, code.encode(), len(code.encode()), b'=zone') or L.lua_pcall(st, 0, 1, 0)
out = (L.lua_tolstring(st, -1, None) or b'').decode(); L.lua_close(st)
check(rc == 0, 'vc_merit_camps.lua + vc_merit_zone.lua + the instance script load and run under LuaJIT' + ('' if rc == 0 else ': ' + out))
R = dict(l.split('=', 1) for l in out.splitlines() if '=' in l) if rc == 0 else {}
check(R.get('moogle') == 'true', 'instance opens with a Camp Moogle first')
check(R.get('firstms') == '3000' and R.get('mobs') == '50', '50 monsters 3 s later')
check(R.get('lo') == '0' and R.get('hi') == '50', 'all 50 at level 84-86, none at 80-83')
check(R.get('names') == 'Locus_Bight_Rarab:12,Locus_Camelopard:13,Locus_Ghost_Crab:13,Locus_Hypnos_Eft:12',
      'kinds in turn: 13 Ghost Crab, 13 Camelopard, 12 Bight Rarab, 12 Hypnos Eft (named by kind for the squad puller)')
check(int(R.get('navAsked', '0')) > 0 and R.get('offOk') == 'true',
      'monsters beside a spot are placed only where the navmesh says walkable (else on the spot itself)')
check(int(R.get('stacked', '99')) <= 3, 'monsters sharing a spot stand apart (%s stacked)' % R.get('stacked'))
check(R.get('respawn40') == 'true', 'a monster beside a spot comes back where it stood')
check(R.get('aggro') == '0' and R.get('ok') == 'true', 'all passive; each spawned with look, base monster by name, skills, ID freed on despawn')
check(R.get('respawnms') == '60000' and R.get('respawn') == 'true', 'a fallen monster is back 60 s later, same kind, spot and level')
check(R.get('pulltick') == 'true', 'the zone checks every 4 s whether to send the next monster (keeps going with nobody inside)')
check(R.get('twice') == 'true', 'a second death event for the same monster does not queue a second one')
t1, t2 = R.get('talk1', ''), R.get('talk2', '')
check('of 50 Locus monsters up (level 84-86)' in t1 and 'again within 10 seconds' in t1 and 'move:' not in t1,
      'Camp Moogle, first talk: how many are up, how to leave; nobody moved')
check(t2.endswith('move:12.500 -3.250 100.125 77 230'), 'Camp Moogle, second talk within 10 s: back to the spot Curio sent you from')
check('move:' not in R.get('slow', ''), 'two talks more than 10 s apart: nobody moved')
check(R.get('nohome', '').endswith('warp'), 'no stored spot (already used): to your Home Point instead')
check(R.get('cbin', '') == 'setInstance|move:0.000 0.000 0.000 0 66', 'instance ready: you are put in it (entry spot of the instance)')
check('could not be opened' in R.get('cbnil', '') and 'move:' not in R.get('cbnil', ''), 'no instance: told why, nobody moved')
check(R.get('lim1') == str(255 * 60) and R.get('lim2') == str(255 * 60 + 3600), 'time limit pushed back an hour when 15 min are left')


# ---------------------------------------------------------------- v0.1.1: the party (entry NPC, join, way back)
code2 = r"""
package.preload['modules/module_utils'] = function() return true end
local overrides = {}
Module = { new = function() return setmetatable({}, {__index = {addOverride = function(_, name, fn) overrides[name] = fn end}}) end }
function super() end
xi = { objType = { MOB = 2, NPC = 1 }, mobMod = { NO_LINK = 9 }, zone = { BIBIKI_BAY = 4, KING_RANPERRES_TOMB = 190 },
       settings = { main = { HOMEPOINT_TELEPORT = 1 } }, effect = { BATTLEFIELD = 254 } }
function DisallowRespawn() end
function GetNPCByID() return nil end
local now = 9000
os.time = function() return now end
dofile('CAMPSPATH')
dofile('ZONEPATH')
local inst = dofile('INSTPATH')
local Z = xi.vcMeritZone
local out, log, ents, timers = {}, {}, {}, {}
local function put(k, v) out[#out+1] = k .. '=' .. tostring(v) end
local E = {}; E.__index = E
function E:timer(ms, fn) timers[#timers+1] = fn end
function E:setSpawn() end function E:setMobMod() end function E:spawn() end function E:setAggressive() end
function E:setSpellList() end function E:updateHealth() end function E:getMaxHP() return 1 end function E:setHP() end
function E:getID() return self.id end function E:addListener() end
local nid = 0x700
local function newInst(id)
  local i = { id = id }
  function i:insertDynamicEntity(t) nid = nid + 1; local e = setmetatable({ id = nid, t = t }, E); ents[#ents+1] = e; return e end
  function i:getName() return self.id end   -- v0.5.9+: no getID
  function i:getZone() return { getID = function() return 66 end } end
  function i:getTimeLimit() return 1000 end
  function i:setTimeLimit() end
  function i:getChars() return {} end
  return i
end
-- players
local byId, party = {}, {}
local Pm = {}; Pm.__index = Pm
function Pm:getID() return self.id end
function Pm:getName() return self.name end
function Pm:getZoneID() return self.zone end
function Pm:getParty() return party end
function Pm:getLeaderID() return party[1] and party[1].id or self.id end
function Pm:isDead() return false end
function Pm:isEngaged() return self.fight end
function Pm:hasEnmity() return false end
function Pm:isInEvent() return false end
function Pm:getInstance() return self.inst end
function Pm:hasStatusEffect() return false end
function Pm:checkDistance(o) return math.abs(self.x - o.x) end
function Pm:getPos() return { x = self.x, y = 0, z = 0, rot = 0 } end
function Pm:printToPlayer(s) log[#log+1] = self.name .. ' say:' .. s end
function Pm:setCharVar(k, v) self.vars[k] = v end
function Pm:getCharVar(k) return self.vars[k] or 0 end
function Pm:setInstance(i) self.inst = i; log[#log+1] = self.name .. ' setInstance' end
function Pm:setPos(x, y, z, r, zone) self.zone = zone; log[#log+1] = string.format('%s move:%d', self.name, zone) end
function Pm:warp() log[#log+1] = self.name .. ' warp' end
function Pm:createInstance(zoneId, name) log[#log+1] = self.name .. ' createInstance:' .. zoneId .. ':' .. name end
local function mk(id, name, zone, x) local p = setmetatable({ id = id, name = name, zone = zone, x = x, vars = {} }, Pm); byId[id] = p; return p end
function GetPlayerByID(id) return byId[id] end
local lead, near, far, away = mk(1, 'Lead', 50, 0), mk(2, 'Friend', 50, 5), mk(3, 'Far', 50, 40), mk(4, 'Away', 230, 0)
party = { lead, near, far, away }
-- the entry NPC in Whitegate
local zone50 = newInst('zone')
overrides['xi.zones.Aht_Urhgan_Whitegate.Zone.onInitialize'](zone50)
local gate = ents[#ents]
put('gate', gate.t.packetName == 'Merit Zone Moogle' and gate.t.x == 121.5 and gate.t.objtype == 1)
-- a member who is not the leader, nobody inside: refused
log = {}; gate.t.onTrigger(near, gate); now = now + 3; gate.t.onTrigger(near, gate); put('notlead', table.concat(log, '|'))
-- the leader: first talk explains, second goes; members within 20 yalms in the same zone go along
now = now + 30; log = {}; gate.t.onTrigger(lead, gate); put('talk1', table.concat(log, '|'))
now = now + 3; log = {}; gate.t.onTrigger(lead, gate); put('talk2', table.concat(log, '|'))
put('origin', near.vars['[VCMZ]zone'] == 50 and far.vars['[VCMZ]zone'] == nil and lead.vars['[VCMZ]zone'] == 50)
local I = newInst('vc_merit_zone')
inst.onInstanceCreated(I)
log = {}; inst.onInstanceCreatedCallback(lead, I); put('cb', table.concat(log, '|'))
-- later the far member comes over: joins the open zone straight away (no leader needed)
far.x = 0; now = now + 30; log = {}; gate.t.onTrigger(far, gate); now = now + 3; gate.t.onTrigger(far, gate); put('join', table.concat(log, '|'))
-- in combat: refused
local solo = mk(9, 'Solo', 50, 0); party = { solo }; solo.fight = true
now = now + 30; log = {}; gate.t.onTrigger(solo, gate); now = now + 3; gate.t.onTrigger(solo, gate); put('fight', table.concat(log, '|'))
party = { lead, near, far, away }
-- Camp Moogle inside: a member goes back alone; the leader takes everyone still inside
local moogle; for _, e in ipairs(ents) do if e.t.name == 'MeritZoneMoogle' then moogle = e end end
now = now + 30; log = {}; moogle.t.onTrigger(far, moogle); now = now + 3; moogle.t.onTrigger(far, moogle); put('back1', table.concat(log, '|'))
far.inst = nil
now = now + 30; log = {}; moogle.t.onTrigger(lead, moogle); now = now + 3; moogle.t.onTrigger(lead, moogle); put('backall', table.concat(log, '|'))
return table.concat(out, '\n')
"""
for k, v in (('CAMPSPATH', CAMPS), ('ZONEPATH', ZONE), ('INSTPATH', INST)):
    code2 = code2.replace(k, str(v).replace('\\', '/'))
st = L.luaL_newstate(); L.luaL_openlibs(st)
rc = L.luaL_loadbuffer(st, code2.encode(), len(code2.encode()), b'=party') or L.lua_pcall(st, 0, 1, 0)
out2 = (L.lua_tolstring(st, -1, None) or b'').decode(); L.lua_close(st)
check(rc == 0, 'party scenarios run under LuaJIT' + ('' if rc == 0 else ': ' + out2))
Q = dict(l.split('=', 1) for l in out2.splitlines() if '=' in l) if rc == 0 else {}
check(Q.get('gate') == 'true', 'entry NPC "Merit Zone Moogle" placed in Aht Urhgan Whitegate by the Runic Portal')
check('Only the party leader' in Q.get('notlead', '') and 'createInstance' not in Q.get('notlead', ''),
      'a party member who is not the leader cannot open it (nobody inside yet)')
check('with 1 party member(s)' in Q.get('talk1', '') and 'createInstance' not in Q.get('talk1', ''),
      'leader, first talk: explains, counts who goes (1: within 20 yalms, same zone), nothing happens yet')
t2 = Q.get('talk2', '')
check('Lead createInstance:66:vc_merit_zone' in t2 and 'Friend say:Merit zone: Lead is taking the party in' in t2 and 'Far say' not in t2
      and 'Away' not in t2, 'leader, second talk within 10 s: instance opens; the near member is told; far and other-zone members are not taken')
check(Q.get('origin') == 'true', 'where each traveller came from is kept (leader and near member only)')
check(Q.get('cb') == 'Lead setInstance|Lead move:66|Friend setInstance|Friend move:66', 'instance ready: the leader and the near member are moved in')
check('Far setInstance|Far move:66' in Q.get('join', '') and 'createInstance' not in Q.get('join', ''),
      'a party member who comes later joins the open zone (no second instance, no leader needed)')
check('Not while you are fighting' in Q.get('fight', '') and 'createInstance' not in Q.get('fight', ''), 'in combat: refused')
b1 = Q.get('back1', '')
check('Far move:50' in b1 and 'Lead move' not in b1 and 'Friend move' not in b1, 'Camp Moogle: a member goes back alone, to where they came from')
ba = Q.get('backall', '')
check('Lead move:50' in ba and 'Friend move:50' in ba and 'Far move' not in ba,
      'Camp Moogle: the leader takes everyone still inside back (each to where they came from)')

# ---------------------------------------------------------------- v0.1.3: the zone pulls for the party
code3 = r"""
package.preload['modules/module_utils'] = function() return true end
Module = { new = function() return setmetatable({}, {__index = {addOverride = function() end}}) end }
xi = { objType = { MOB = 2, NPC = 1 }, mobMod = { NO_LINK = 9 }, zone = { BIBIKI_BAY = 4, KING_RANPERRES_TOMB = 190 } }
function DisallowRespawn() end
function GetNPCByID() return nil end
local now = 100
os.time = function() return now end
dofile('CAMPSPATH')
dofile('ZONEPATH')
local inst = dofile('INSTPATH')
local Z = xi.vcMeritZone
local out, timers, ents, byId = {}, {}, {}, {}
local prints = {}
print = function(t) prints[#prints+1] = tostring(t) end
local function put(k, v) out[#out+1] = k .. '=' .. tostring(v) end
local E = {}; E.__index = E
function E:timer(ms, fn) timers[#timers+1] = { ms = ms, fn = fn } end
function E:setSpawn(x) end function E:setMobMod() end function E:spawn() end function E:setAggressive() end
function E:setSpellList() end function E:updateHealth() end function E:getMaxHP() return 1 end function E:setHP() end
function E:getID() return self.id end function E:addListener() end
function E:isAlive() return not self.dead end
function E:isEngaged() return self.fight or false end
function E:updateEnmity(p) self.sentTo = p.name; self.fight = false end
function E:getHPP() return self.hpp or 100 end
function E:setPos(x, y, z) self.movedTo = { x, y, z } end
function E:disengage() self.fight = false; self.let = true end
local nid = 0x700
local I = { chars = {} }
function I:insertDynamicEntity(t) nid = nid + 1; local e = setmetatable({ id = nid, t = t }, E); ents[#ents+1] = e; byId[nid] = e; return e end
function I:getName() return 'vc_merit_zone' end
function I:getZone() return { getID = function() return 66 end } end
function I:getChars() return self.chars end
function GetMobByID(id, instance) return nil end   -- as on the real server: instance monsters added at run time are not found
function E:getName() return self.t.name end
local P = {}; P.__index = P
function P:getID() return self.id end
function P:getName() return self.name end
function P:getPos() return { x = self.x, y = 0, z = self.z, rot = 0 } end
function P:isDead() return self.dead or false end
function P:getParty() return self.party end
function P:getLeaderID() return self.party[1].id end
function P:getCharVar(k) return self.vars[k] or 0 end
function P:isInEvent() return false end
function P:getHP() return self.hp end
function P:getMaxHP() return 100 end
function P:checkDistance(m) return math.abs(m.t.x - self.x) + math.abs(m.t.z - self.z) end
local lead = setmetatable({ id = 1, name = 'Lead', x = -100, z = -20, hp = 100, vars = {} }, P)
local mate = setmetatable({ id = 2, name = 'Mate', x = -100, z = -20, hp = 100, vars = {} }, P)
lead.party = { lead, mate }; mate.party = lead.party
local function run() local due = timers; timers = {}; for _, t in ipairs(due) do t.fn() end end
inst.onInstanceCreated(I)
run()                                   -- monsters up, pull loop started
I.chars = { mate, lead }
run()                                   -- first pull
local sent, n = nil, 0
for _, e in pairs(byId) do if e.sentTo then sent = e; n = n + 1 end end
put('sent', n); put('sentTo', sent and sent.sentTo)
local best, bd = nil, 1e9
for _, e in pairs(byId) do if e.t.objtype == 2 then local d = math.abs(e.t.x + 100) + math.abs(e.t.z + 20); if d < bd then best, bd = e, d end end end
put('nearest', math.abs(sent.t.x + 100) + math.abs(sent.t.z + 20) == bd)
run()                                   -- still on its way: no second one
n = 0; for _, e in pairs(byId) do if e.sentTo then n = n + 1 end end; put('onway', n)
sent.fight = true; now = now + 30; run() -- fighting: none
n = 0; for _, e in pairs(byId) do if e.sentTo then n = n + 1 end end; put('fighting', n)
sent.fight = false; sent.dead = true
mate.hp = 30; run()                     -- dead, but the mate is low (no squad module: 50% rule)
put('waitlow', select(2, Z.nextPull(I, Z.open[1])))
function squadCampWaitsFor(player, member) return member == mate and member.hp < 60 end
mate.hp = 55; put('squadrule', select(2, Z.nextPull(I, Z.open[1])))
mate.hp = 90; run()
n = 0; local second; for _, e in pairs(byId) do if e.sentTo then n = n + 1; if e ~= sent then second = e end end end
put('second', n == 2 and second ~= nil and second.sentTo == 'Lead')
-- a sent monster that fights but loses no HP: moved to the leader after 20 s, sent back 20 s later, next one comes
second.fight = true; now = now + 30; run()
second.hpp = 90; now = now + 15; run(); now = now + 15; run()
put('losing', second.movedTo == nil)
now = now + 21; run()
put('moved', second.movedTo ~= nil and second.movedTo[1] == lead.x + 1.5 and second.movedTo[3] == lead.z + 1.5)
second.movedTo = nil; now = now + 21; run()
put('sentback', second.let == true and second.movedTo ~= nil and second.movedTo[1] == second.t.x)
local third; now = now + 1; run()
for _, e in pairs(byId) do if e.sentTo and e ~= sent and e ~= second then third = e end end
put('third', third ~= nil)
lead.vars['[VCMZ]nopull'] = 1; put('off', select(2, Z.nextPull(I, Z.open[1]))); lead.vars['[VCMZ]nopull'] = nil
lead.dead = true; mate.dead = true; put('leaderdead', select(2, Z.nextPull(I, Z.open[1])))
function E:isAlive() error('boom') end
local before = #timers; run(); put('errsafe', #timers == 1)
put('log', table.concat(prints, ' | '))
return table.concat(out, '\n')
"""
for k, v in (('CAMPSPATH', CAMPS), ('ZONEPATH', ZONE), ('INSTPATH', INST)):
    code3 = code3.replace(k, str(v).replace('\\', '/'))
st = L.luaL_newstate(); L.luaL_openlibs(st)
rc = L.luaL_loadbuffer(st, code3.encode(), len(code3.encode()), b'=pull') or L.lua_pcall(st, 0, 1, 0)
out3 = (L.lua_tolstring(st, -1, None) or b'').decode(); L.lua_close(st)
check(rc == 0, 'pull scenarios run under LuaJIT' + ('' if rc == 0 else ': ' + out3))
U = dict(l.split('=', 1) for l in out3.splitlines() if '=' in l) if rc == 0 else {}
check(U.get('sent') == '1' and U.get('sentTo') == 'Lead' and U.get('nearest') == 'true',
      'party inside and ready: the nearest monster is sent to the party leader, one only')
check(U.get('onway') == '1', 'while it is on its way, no second one is sent')
check(U.get('fighting') == '1', 'while a monster here is fighting, none is sent')
check(U.get('waitlow') == 'PARTY_NOT_READY', 'a party member low on HP: the zone waits (50% without the squad module)')
check(U.get('squadrule') == 'PARTY_NOT_READY', 'with the squad module: its own camp rule (squadCampWaitsFor) decides')
check(U.get('second') == 'true', 'after the kill, with everyone ready: the next monster comes')
check(U.get('losing') == 'true', 'a fighting monster that loses HP is left alone')
check(U.get('moved') == 'true', 'a sent monster fighting 20 s without losing HP is moved next to the leader')
check(U.get('sentback') == 'true', 'still no HP lost 20 s later: it lets go and goes back to its spot')
check(U.get('third') == 'true', 'then the next monster is sent (the stuck one left alone)')
check(U.get('off') == 'OFF', 'off for a character with [VCMZ]nopull = 1')
check(U.get('leaderdead') == 'NO_LEADER', 'leader knocked out: nothing is sent')
check(U.get('errsafe') == 'true', 'an error in a check is caught and the loop keeps going')
PL = U.get('log', '')
check(PL.count('pull: SENT') == 3 and 'pull: STUCK_MOVED' in PL and 'pull: STUCK_SENT_BACK' in PL and 'pull: PARTY_NOT_READY' in PL and PL.count('pull: FIGHTING') == 2 and 'pull: ON_ITS_WAY' not in PL,
      'the log has one line per send and per change of decision, never one every 4 s: ' + PL)

NEED = ['data/zones/mamool_ja_training_grounds/mobs.yaml', 'data/zones/mamool_ja_training_grounds/instances.yaml', 'modules/README.md']
MISSING = [n for n in NEED if not (SRV and (SRV / n).is_file())]
if SRV and MISSING:
    print('SKIP  server data checks: not found: ' + ', '.join(MISSING))
if SRV and not MISSING:
    y = (SRV / 'data/zones/mamool_ja_training_grounds/mobs.yaml').read_text(encoding='utf-8').split('\nspawns:', 1)[1]
    spots = {tuple(round(float(v), 3) for v in m) for m in re.findall(r'at:\s*\[\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)', y)}
    zt = ZONE.read_text(encoding='utf-8')
    block = zt[zt.index('    spots    ='):zt.index('MAP.slots = {}')]
    mine = [tuple(round(float(v), 3) for v in m) for m in
            re.findall(r"\{\s*(-?[\d.]+),\s*(-?[\d.]+),\s*(-?[\d.]+)\s*\}", block)]
    check(len(mine) == 19 and all(s in spots for s in mine), 'all 19 spots are spots this map\'s own monsters use (mobs.yaml)')
    def blocks(text):
        return {m.group(1): dict(re.findall(r'^    (entrance|time_limit|start):\s*(.+?)\s*$', m.group(2), re.M))
                for m in re.finditer(r'^  (\w+):\n((?:    .*\n|\s*\n)+)', text.replace('\r\n', '\n') + '\n', re.M)}
    stock = blocks((SRV / NEED[1]).read_text(encoding='utf-8'))
    ours = blocks((KIT / 'payload/server/modules/curiomerchant' / NEED[1]).read_text(encoding='utf-8'))
    ps, mz = stock.get('preemptive_strike', {}), ours.get('vc_merit_zone', {})
    check(list(ours) == ['vc_merit_zone'] and 'vc_merit_zone' not in stock and ps and mz.get('time_limit') == '255'
          and mz.get('entrance') == ps.get('entrance') and mz.get('start') == ps.get('start'),
          'our instances.yaml adds one instance, vc_merit_zone, with the Preemptive Strike entrance and start of this map')
    check(INST.stem in ours and "instance = 'vc_merit_zone'" in zt and INST.parent.parent.name.lower() == Path(NEED[1]).parent.name,
          'the same name in the yaml, the module and the instance script\'s file name')
    check('mirroring its path under the' in (SRV / NEED[2]).read_text(encoding='utf-8'), 'this server lets a module patch zone data')
    check((SRV / 'navmeshes/Mamool_Ja_Training_Grounds.nav').is_file(), 'the map has a navmesh (monsters can walk)')
elif not SRV:
    print('SKIP  server data checks: no server folder given')

print('%d/%d passed' % (sum(1 for c, _ in results if c), len(results)))
sys.exit(0 if all(c for c, _ in results) else 1)
