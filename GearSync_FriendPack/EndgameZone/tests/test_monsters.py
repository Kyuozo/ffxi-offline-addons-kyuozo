"""Endgame Zone v0.22.2: do the camps and every boss ask for monsters this server has? Runs the real egz_endgame.lua in the
server's LuaJIT with pretend zones, and reads the server's own data/zones/*/mobs.yaml and zone numbers (read only).
TESTS.bat runs it:  test_monsters.py --root "<game folder>" """
if __name__ != '__main__':
    import unittest
    raise unittest.SkipTest('run it with TESTS.bat')
import ctypes, re, sys
from pathlib import Path
KIT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(KIT / 'tool'))
import egz_setup  # noqa: E402
ROOT = egz_setup.find_root(sys.argv[sys.argv.index('--root') + 1] if '--root' in sys.argv[:-1] else None)
SRV = ROOT / 'server'
MOD = KIT / 'payload/server/modules/custom/late/egz_endgame.lua'
results = []


def check(ok, text):
    results.append(bool(ok))
    print(('PASS  ' if ok else 'FAIL  ') + text)


def plain(s):   # enum names and folder names are compared without punctuation
    return re.sub(r'[^a-z0-9]', '', s.lower())


enum = {plain(n): int(i) for n, i in
        re.findall(r'^\s*(\w+)\s*=\s*(\d+),', (SRV / 'scripts/enum/zone.codegen.lua').read_text(encoding='utf-8'), re.M)}
folders = {enum.get(plain(d.name)): d for d in (SRV / 'data/zones').iterdir() if d.is_dir()}


def monsters(zone):
    d = folders.get(zone)
    if not d or not (d / 'mobs.yaml').is_file():
        return {}
    t = (d / 'mobs.yaml').read_text(encoding='utf-8').replace('\r\n', '\n').split('\nspawns:')[0] + '\n'
    return dict(re.findall(r'^  (\w+):\n((?:    .*\n|\s*\n)+)', t, re.M))


CODE = r'''
local HAVE, MISSING = { @have@ }, '@missing@'
package.preload['modules/module_utils'] = function() return true end
local overrides, prints, timers, made, failed, old, nextId = {}, {}, {}, {}, 0, 0, 1000
Module = { new = function() return { addOverride = function(_, n, f) overrides[n] = f end } end }
xi = setmetatable({ objType = { MOB = 2, NPC = 1 }, zones = {}, actions = { mobskills = {} } }, { __index = function(t, k)
  local v = setmetatable({}, { __index = function() return 1 end }); rawset(t, k, v); return v end })
print = function(s) prints[#prints + 1] = tostring(s) end
GetMobByID, GetNPCByID, GetPlayerByID = function() end, function() end, function() end
DisallowRespawn, DespawnMob = function() end, function() end
super = function() end
local entity = { __index = function(t, k) return function() if k:find('^get') then return 1 end end end }
local function zone(id)
  return setmetatable({ getID = function() return id end, getMobs = function() return {} end, getPlayers = function() return {} end,
    insertDynamicEntity = function(_, p)
      if p.objtype == 2 then
        if p.groupId or p.groupZoneId then old = old + 1 end
        local key = tostring(p.template) .. ':' .. tostring(p.templateZone or id)
        if not HAVE[key] or key == MISSING then failed = failed + 1; return nil end
        made[#made + 1] = string.format('%s|%s|%s|%s', id, p.packetName, key, tostring(p.look))
      end
      nextId = nextId + 1
      local own = nextId
      return setmetatable({ getID = function() return own end,
        timer = function(_, ms, fn) timers[#timers + 1] = { ms, fn } end }, entity)
    end }, { __index = function() return function() end end })
end
dofile('@mod@')
local ZONES = { @zones@ }
local starts, out = {}, {}
for name, fn in pairs(overrides) do
  local z = name:match('^xi%.zones%.(.+)%.Zone%.onInitialize$')
  if z then starts[#starts + 1] = { z, fn } end
end
table.sort(starts, function(a, b) return a[1] < b[1] end)
for _, s in ipairs(starts) do
  if not ZONES[s[1]] then out[#out + 1] = 'nozone=' .. s[1] end
  s[2](zone(ZONES[s[1]] or 0))
end
local first = timers; timers = {}
for _, t in ipairs(first) do if t[1] <= 60000 then t[2]() end end   -- the camps and bosses come a few seconds later
local function put(k, v) out[#out + 1] = k .. '=' .. tostring(v) end
put('starts', #starts); put('failed', failed); put('old', old)
for _, m in ipairs(made) do put('mob', m) end
for _, p in ipairs(prints) do put('print', (p:gsub('\n', ' '))) end
return table.concat(out, '\n')
'''
L = ctypes.CDLL(str(SRV / 'libluajit_64.dll'))
L.luaL_newstate.restype = ctypes.c_void_p
L.luaL_openlibs.argtypes = [ctypes.c_void_p]
L.luaL_loadbuffer.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p]
L.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
L.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
L.lua_tolstring.restype = ctypes.c_char_p
L.lua_close.argtypes = [ctypes.c_void_p]

asked = {(n, int(z)) for n, z in
         re.findall(r"(?:base|spare)\s*=\s*(?:t\.base or )?\{ '(\w+)', (\d+) \}", MOD.read_text(encoding='utf-8'))}
have = {(n, z) for n, z in asked if n in monsters(z)}
check(len(asked) >= 4 and asked == have, 'every base monster is in this server\'s data: ' + ', '.join(
    '%s (zone %d)%s' % (n, z, '' if (n, z) in have else ' MISSING') for n, z in sorted(asked)))
names = {d.name: enum.get(plain(d.name)) for d in (SRV / 'scripts/zones').iterdir() if d.is_dir()}


def run(missing=''):
    code = CODE
    for key, val in (('have', ', '.join("['%s:%d'] = true" % k for k in have)), ('missing', missing),
                     ('mod', str(MOD).replace('\\', '/')),
                     ('zones', ', '.join('[ [==[%s]==] ] = %d' % (n, i) for n, i in names.items() if i is not None))):
        code = code.replace('@%s@' % key, val)
    st = L.luaL_newstate()
    L.luaL_openlibs(st)
    b = code.encode('utf-8')
    rc = L.luaL_loadbuffer(st, b, len(b), b'=egz') or L.lua_pcall(st, 0, 1, 0)
    out = (L.lua_tolstring(st, -1, None) or b'').decode('utf-8', 'replace')
    L.lua_close(st)
    r = {}
    for line in out.splitlines():
        k, _, v = line.partition('=')
        r.setdefault(k, []).append(v)
    return rc, out, r


rc, out, R = run()
check(rc == 0, 'the module loads and every zone start runs' + ('' if rc == 0 else ': ' + out[:400]))
if rc == 0:
    mobs = [m.split('|') for m in R.get('mob', [])]
    camp = ('Ridge Tiger', 'Bulwark Beetle', 'Gleaming Mantis')
    camps = [m for m in mobs if m[0] == '291' and m[1] in camp]
    count = {n: sum(1 for m in camps if m[1] == n) for n in camp}
    check(all(v == 12 for v in count.values()), 'the three camps: %s' % count)
    said = R.get('print', [])
    lines = [p for p in said if ' bosses in ' in p]
    none = [p for p in lines if ': 0 ' in p]
    check(lines and not none, '%d boss groups started, none of them empty%s' % (len(lines), '' if not none else ': ' + none[0]))
    told = sum(int(re.search(r': (\d+) ', p).group(1)) for p in lines)
    print('      bosses placed: %d in %d zones; the module\'s own count: %d' % (len(mobs) - len(camps), len({m[0] for m in mobs}), told))
    check(R['failed'] == ['0'] and R['old'] == ['0'], 'no monster asked for that the server does not have, none by number')
    check('nozone' not in R, 'every zone name of the module is a zone of this server' + (
        '' if 'nozone' not in R else ': %s' % R['nozone']))
    bad = [p for p in said if re.search(r'attempt to|could not|not available', p)]
    check(not bad, 'no error line from the module' + ('' if not bad else ': ' + bad[0]))
    rc, out, R = run('Mired_Mantis:287')
    spare = [m for m in R.get('mob', []) if '|Gleaming Mantis|Territorial_Mantis:291|' in m]
    check(rc == 0 and len(spare) == 12 and R['failed'] == ['1'],
          'if the server cannot find the mantis base monster: the 12 mantises come up from the spare one')
fails = results.count(False)
print('\n%d/%d passed' % (len(results) - fails, len(results)))
sys.exit(1 if fails else 0)
