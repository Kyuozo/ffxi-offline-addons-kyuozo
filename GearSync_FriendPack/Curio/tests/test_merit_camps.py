"""Curio Merchant v0.1.18: merit camps. Runs vc_merit_camps.lua under LuaJIT with stub zones, monsters and timers, and
checks its tables against the server's own data (read-only): base monsters exist by name, with no fixed HP and a normal
monster type; looks and skill lists equal the retail Locus templates; every spot lies inside a retail Locus region of the zone;
the Curio teleport spots (vc_curio.lua CAMP 13-16) are the Camp Moogles' spots, away from aggressive monsters.
Usage: python -B tests/test_merit_camps.py <libluajit_64.dll> <server folder>"""
if __name__ != '__main__':   # a test script with arguments, not a unittest module: test discovery skips it
    import unittest
    raise unittest.SkipTest('Curio kit test script - run it as: python -B tests/test_merit_camps.py <arguments>')
import ctypes, json, math, re, sys
from pathlib import Path
KIT = Path(__file__).resolve().parent.parent
SRV = Path(sys.argv[2])
MOD = KIT / 'payload/server/modules/custom/late/vc_merit_camps.lua'
CUR = KIT / 'payload/server/modules/custom/late/vc_curio.lua'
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
local overrides = {}
Module = { new = function() return { addOverride = function(self, name, fn) overrides[name] = fn end } end }
xi = { objType = { MOB = 2, NPC = 1 }, zone = { BIBIKI_BAY = 4, KING_RANPERRES_TOMB = 190 }, mobMod = { NO_LINK = 69 } }
local timers, entities, nextId, prints = {}, {}, 1000, {}
print = function(s) prints[#prints + 1] = s end
local failInsert = false
local function newEntity(zoneId, t)
  if failInsert then return nil end
  nextId = nextId + 1
  local e = { id = nextId, zone = zoneId, p = t, mods = {}, listeners = {}, spawned = false, alive = true }
  function e:getID() return self.id end
  function e:timer(ms, fn) timers[#timers + 1] = { ms = ms, fn = fn, owner = self.id } end
  function e:setSpawn(x, y, z, r) self.spawnAt = { x, y, z } end
  function e:setMobMod(k, v) self.mods[k] = v end
  function e:spawn() self.spawned = true end
  function e:setAggressive(a) self.aggro = a end
  function e:setSpellList(s) self.spells = s end
  function e:updateHealth() end
  function e:getMaxHP() return 5000 end
  function e:setHP(h) self.hp = h end
  function e:addListener(kind, name, fn) self.listeners[kind] = fn end
  entities[nextId] = e
  return e
end
local zones = {}
local function zone(id) zones[id] = zones[id] or { getID = function() return id end,
  insertDynamicEntity = function(self, t) return newEntity(id, t) end }; return zones[id] end
function GetNPCByID(id) local e = entities[id]; if e and e.p.objtype == 1 then return e end end
function DisallowRespawn(id, v) entities[id].noRespawn = v end
dofile('%s')
local out = {}
local function put(k, v) out[#out + 1] = k .. '=' .. tostring(v) end
put('hooks', (overrides['xi.zones.Bibiki_Bay.Zone.onInitialize'] and 1 or 0) + (overrides['xi.zones.King_Ranperres_Tomb.Zone.onInitialize'] and 1 or 0))
local superCalls = 0
super = function() superCalls = superCalls + 1 end
for _, id in ipairs({ 4, 190 }) do
  local name = id == 4 and 'xi.zones.Bibiki_Bay.Zone.onInitialize' or 'xi.zones.King_Ranperres_Tomb.Zone.onInitialize'
  overrides[name](zone(id))
end
put('super', superCalls)
local npcs, mobsBefore = 0, 0
for _, e in pairs(entities) do if e.p.objtype == 1 then npcs = npcs + 1 else mobsBefore = mobsBefore + 1 end end
put('npcs', npcs); put('mobs_before_timer', mobsBefore)
local firstTimers = #timers
local t0 = timers; timers = {}
for _, t in ipairs(t0) do put('first_ms', t.ms); t.fn() end
local mobs, perZone, bad, names = {}, { [4] = 0, [190] = 0 }, {}, {}
for _, e in pairs(entities) do
  if e.p.objtype == 2 then
    mobs[#mobs + 1] = e; perZone[e.zone] = perZone[e.zone] + 1
    if e.p.minLevel ~= 80 or e.p.maxLevel ~= 83 then bad[#bad + 1] = 'level' end
    if not e.spawned or not e.noRespawn or e.hp ~= 5000 then bad[#bad + 1] = 'spawn' end
    if not e.p.releaseIdOnDisappear then bad[#bad + 1] = 'release' end
    if e.p.name ~= 'Locus_' .. e.p.packetName:gsub('^Locus ', ''):gsub(' ', '_') then bad[#bad + 1] = 'name:' .. e.p.name end
    names[e.p.name] = true
    if not e.listeners.DEATH then bad[#bad + 1] = 'nodeath' end
  end
end
local nn = 0; for _ in pairs(names) do nn = nn + 1 end
put('mobs', #mobs); put('bibiki', perZone[4]); put('krt', perZone[190]); put('bad', table.concat(bad, ',')); put('names', nn)
-- kinds as spawned: label|look|skills|spells|aggro|nolink|group
local kinds = {}
for _, e in ipairs(mobs) do
  kinds[e.p.packetName] = string.format('%%s|%%s|%%s|%%s|%%s|%%s,%%s', e.p.look, e.p.skillList, tostring(e.p.spellList), tostring(e.aggro),
    tostring(e.mods[69] == 1), e.p.template, e.p.templateZone)
end
for k, v in pairs(kinds) do put('kind:' .. k, v) end
-- a death: back 60 s later at the same spot, only once
local victim = mobs[1]; local spot = victim.spawnAt
victim.listeners.DEATH(victim); victim.listeners.DEATH(victim)
put('respawn_timers', #timers); put('respawn_ms', timers[1] and timers[1].ms)
local before = 0; for _ in pairs(entities) do before = before + 1 end
local t1 = timers; timers = {}; for _, t in ipairs(t1) do t.fn() end
local after, newOne = 0, nil
for id, e in pairs(entities) do after = after + 1; if id > victim.id and e.p.objtype == 2 and e.zone == victim.zone and id == nextId then newOne = e end end
put('respawned', after - before)
put('same_spot', newOne and newOne.spawnAt[1] == spot[1] and newOne.spawnAt[3] == spot[3])
-- the old monster dying again after its replacement exists changes nothing
victim.listeners.DEATH(victim); put('stale_death_timers', #timers)
-- server out of dynamic IDs: no error, the slot comes back later through the next death only
failInsert = true
newOne.listeners.DEATH(newOne)
local t2 = timers; timers = {}; local ok = pcall(function() for _, t in ipairs(t2) do t.fn() end end)
put('noid_ok', ok); put('noid_retry', #timers == 1 and timers[1].ms)
failInsert = false
local t3 = timers; timers = {}; for _, t in ipairs(t3) do t.fn() end
local back = false; for id, e in pairs(entities) do if id == nextId and e.p.objtype == 2 then back = true end end
put('noid_back', back)
-- the moogle tells the camp
local said = {}
local player = { printToPlayer = function(_, s) said[#said + 1] = s end }
local moogle
for _, e in pairs(entities) do if e.p.objtype == 1 and e.p.name:find('krt_spartoi') then moogle = e end end
moogle.p.onTrigger(player, moogle)
put('moogle', said[1])
put('prints', table.concat(prints, ' / '))
put('exported', xi.vcMeritCamps and #xi.vcMeritCamps.camps)
local arr = {}
for _, c in ipairs(xi.vcMeritCamps.camps) do arr[#arr + 1] = string.format('%%s:%%d:%%.3f,%%.3f,%%.3f', c.key, c.zone, c.arrive[1], c.arrive[2], c.arrive[3]) end
put('arrive', table.concat(arr, ';'))
local sl = {}
for _, c in ipairs(xi.vcMeritCamps.camps) do for _, s in ipairs(c.slots) do sl[#sl + 1] = string.format('%%d:%%s:%%.3f,%%.3f,%%.3f', c.zone, s[1], s[2], s[3], s[4]) end end
put('slots', table.concat(sl, ';'))
return table.concat(out, '\n')
''' % str(MOD).replace('\\', '/')
st = L.luaL_newstate(); L.luaL_openlibs(st)
rc = L.luaL_loadbuffer(st, code.encode(), len(code.encode()), b'=merit') or L.lua_pcall(st, 0, 1, 0)
out = (L.lua_tolstring(st, -1, None) or b'').decode(); L.lua_close(st)
check(rc == 0, 'vc_merit_camps.lua loads and runs under LuaJIT with stub zones' + ('' if rc == 0 else ': ' + out))
R = dict(l.split('=', 1) for l in out.splitlines() if '=' in l) if rc == 0 else {}
check(R.get('hooks') == '2' and R.get('super') == '2', 'hooks the start of Bibiki Bay and King Ranperre\'s Tomb, and still runs their own start')
check(R.get('npcs') == '4' and R.get('mobs_before_timer') == '0', 'zone start: 4 Camp Moogles placed, no monster yet')
check(R.get('first_ms') == '5000', 'monsters come 5 s after the zone start (after the zone\'s own monsters)')
check(R.get('mobs') == '74' and R.get('bibiki') == '52' and R.get('krt') == '22',
      'then 74 monsters: 52 in Bibiki Bay (two camps), 22 in King Ranperre\'s Tomb (two camps)')
check(R.get('bad') == '', 'every monster: level 80-83, spawned, normal full HP, ID freed when gone, death watched, named by its kind')
check(R.get('names') == '8', 'one name per kind (8 names for 74 monsters), so the squad menu and puller see 8 kinds')
check(R.get('respawn_timers') == '1' and R.get('respawn_ms') == '60000', 'a defeated monster: one comeback after 60 s (a second death signal adds nothing)')
check(R.get('respawned') == '1' and R.get('same_spot') == 'true', 'after 60 s: one new monster on the same spot')
check(R.get('stale_death_timers') == '0', 'the old monster\'s late death signal does not double the camp')
check(R.get('noid_ok') == 'true' and R.get('noid_retry') == '60000' and R.get('noid_back') == 'true',
      'server out of IDs for a new monster: no error, the spot is tried again 60 s later and filled')
check(re.match(r"Camp Moogle: King Ranperre's Tomb - Spartoi Hall, level 80-83 merit camp\. (7|8) of 8 monsters up; each comes back 60 seconds", R.get('moogle') or ''),
      'Camp Moogle tells the camp and how many monsters are up: ' + (R.get('moogle') or ''))

# ---- against the server's own data (read-only)
NEED = [SRV / 'data/zones' / z / f for z in ('bibiki_bay', 'king_ranperres_tomb') for f in ('mobs.yaml', 'regions.yaml')]
BASE_ZONES = {55: 'ilrusi_atoll', 76: 'silver_sea_remnants', 86: 'everbloom_hollow'}
NEED += [SRV / 'data/zones' / z / 'mobs.yaml' for z in BASE_ZONES.values()] + [SRV / 'scripts/enum/zone.codegen.lua']
MISSING = [str(f) for f in NEED if not f.exists()]


def server_checks():
    def list_ids(name):
        f = SRV / 'data' / name
        if not f.exists():
            return {}
        return {k: v for k, v in re.findall(r'\n  (\w+):\n    id:\s*(\d+)', f.read_text(encoding='utf-8'))}
    LISTS = {'skill': list_ids('mob_skill_lists.yaml'), 'spell': list_ids('mob_spell_lists.yaml')}
    def yaml_templates(zone):
        t = (SRV / 'data/zones' / zone / 'mobs.yaml').read_text(encoding='utf-8').split('\nspawns:')[0]
        out = {}
        for m in re.finditer(r'\n  (Locus_\w+):\n((?:    .*\n|\s*\n)+?)(?=\n  \w|\Z)', t):
            b = m.group(2)
            g = lambda rx: (re.search(rx, b) or [None, None])[1]
            # skill and spell lists: a number (older servers: skill_list_id) or a name looked up in data/mob_*_lists.yaml (v0.5.0+)
            sk = g(r'skill_list_id:\s*(\d+)') or LISTS['skill'].get(g(r'skill_list:\s*(\w+)'))
            sp = g(r'spell_list_id:\s*(\d+)') or LISTS['spell'].get(g(r'spell_list:\s*(\w+)'))
            out[m.group(1).replace('_', ' ')] = {'look': g(r'model:\s*(\d+)'), 'skills': sk,
                                                 'spells': sp, 'aggro': 'aggressive: true' in b,
                                                 'link': bool(re.search(r'links:\s*true', b))}
        return out
    T = {**yaml_templates('bibiki_bay'), **yaml_templates('king_ranperres_tomb')}
    enum = (SRV / 'scripts/enum/zone.codegen.lua').read_text(encoding='utf-8')
    check(all(re.search(r'\b%s\s*=\s*%d,' % (n.upper(), i), enum) for i, n in BASE_ZONES.items()), 'base monster zone numbers are right')
    base = {}
    for i, n in BASE_ZONES.items():
        t = (SRV / 'data/zones' / n / 'mobs.yaml').read_text(encoding='utf-8').replace('\r\n', '\n').split('\nspawns:')[0]
        base[i] = dict(re.findall(r'^  (\w+):\n((?:    .*\n|\s*\n)+)', t + '\n', re.M))
    kinds = {k[5:]: v.split('|') for k, v in R.items() if k.startswith('kind:')}
    check(len(kinds) == 8, '8 kinds of Locus monsters: ' + ', '.join(sorted(kinds)))
    for name, (look, skills, spells, aggro, nolink, grp) in sorted(kinds.items()):
        t = T.get(name, {})
        g, z = grp.split(',')
        b = base.get(int(z), {}).get(g)
        check(t and look == t['look'] and skills == t['skills'] and (spells == 'nil') == (t['spells'] is None)
              and (spells == 'nil' or spells == t['spells']) and aggro == str(t['aggro']).lower() and nolink == str(not t['link']).lower(),
              '%s: look %s, skills %s, spells %s, aggressive %s, links %s = the retail template' % (name, look, skills, spells, aggro, nolink == 'false'))
        check(b is not None and not re.search(r'^\s+(hp|type):\s*(\d|\[(?!scripted))', b, re.M),
              '%s: base monster %s exists in that zone\'s mobs.yaml, no fixed HP (HP from its level), normal monster type' % (name, grp))


    def regions(zone):
        t = (SRV / 'data/zones' / zone / 'regions.yaml').read_text(encoding='utf-8')
        return {m.group(1): [tuple(float(v) for v in p.split(',')) for p in re.findall(r'\[([^\]]*)\]', m.group(2))]
                for m in re.finditer(r'\n  (\w+):\n    poly:\n((?:      - \[.*\]\n)+)', t)}


    def inside(P, x, z):
        c = False
        for i in range(len(P)):
            x1, _, z1 = P[i]; x2, _, z2 = P[i - 1]
            if (z1 > z) != (z2 > z) and x < (x2 - x1) * (z - z1) / (z2 - z1) + x1:
                c = not c
        return c


    def locus_regions(zone):
        t = (SRV / 'data/zones' / zone / 'mobs.yaml').read_text(encoding='utf-8').split('\nspawns:', 1)[1]
        return set(re.findall(r'template:\s*Locus_\w+\n\s+region:\s*(\w+)', t))


    ZN = {4: 'bibiki_bay', 190: 'king_ranperres_tomb'}
    RG = {z: regions(n) for z, n in ZN.items()}; LR = {z: locus_regions(n) for z, n in ZN.items()}
    slots = [s.split(':') for s in R.get('slots', '').split(';') if s]
    outside = []
    for z, kind, xyz in slots:
        x, y, zz = (float(v) for v in xyz.split(','))
        hit = [r for r in LR[int(z)] if inside(RG[int(z)][r], x, zz)]
        if not hit or min(abs(y - p[1]) for r in hit for p in RG[int(z)][r]) > 3:
            outside.append((z, kind, xyz))
    check(len(slots) == 74 and not outside, 'all 74 spots lie inside a retail Locus spawn region of their zone, on its floor height'
          + ('' if not outside else ': %s' % outside[:3]))
    arr = [a.split(':') for a in R.get('arrive', '').split(';') if a]
    cur = CUR.read_text(encoding='utf-8')
    rows = re.findall(r'\{\s*(-?[\d.]+),\s*(-?[\d.]+),\s*(-?[\d.]+),\s*0,\s*(\d+),\s*"([^"]+)",\s*\'80-83\',\s*merit = true \}', cur)
    check(len(rows) == 4 and all(abs(float(r[0]) - float(a[2].split(',')[0])) < 0.001 and abs(float(r[2]) - float(a[2].split(',')[2])) < 0.001
                                 and int(r[3]) == int(a[1]) for r, a in zip(rows, arr)),
          'Curio CAMP 13-16 go to the 4 camps\' arrival spots (the Camp Moogles), same zones')
    aggro_kinds = {k for k, v in kinds.items() if v[3] == 'true'}
    for (key, zid, xyz), r in zip(arr, rows):
        ax, ay, az = (float(v) for v in xyz.split(','))
        d = min([math.hypot(float(s[2].split(',')[0]) - ax, float(s[2].split(',')[2]) - az) for s in slots
                 if int(s[0]) == int(zid) and ('Locus ' + s[1].replace('_', ' ')) in aggro_kinds] or [999])
        check(d >= 16, '%s: nearest aggressive monster %.1f yalms from the arrival spot (at least 16)' % (r[4], d))


if MISSING:   # not a server folder (or an older layout): these checks need the server's monster data
    print('SKIP  server data checks: not found: ' + ', '.join(MISSING[:3]))
else:
    server_checks()
fails = sum(1 for c, _ in results if not c)
print('\n%d/%d passed' % (len(results) - fails, len(results)))
sys.exit(1 if fails else 0)
