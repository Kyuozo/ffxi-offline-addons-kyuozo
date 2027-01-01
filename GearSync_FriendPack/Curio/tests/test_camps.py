"""Curio Merchant v0.1.17: the EXP camp teleport in the server module (vc_curio.lua v0.1.10), run under LuaJIT with a
stub player. Every camp moves to exactly the listed spot for 1,000 gil, the reply goes out before the move, and every
blocked case (FFXIPort's travel rules, cooldown, gil, bad number, resent request) neither moves nor charges.
Also: the client's camp list matches the server's. Usage: python -B tests/test_camps.py <libluajit_64.dll>"""
if __name__ != '__main__':   # a test script with arguments, not a unittest module: test discovery skips it
    import unittest
    raise unittest.SkipTest('Curio kit test script - run it as: python -B tests/test_camps.py <arguments>')
import ctypes, re, sys
from pathlib import Path
KIT = Path(__file__).resolve().parent.parent
L = ctypes.CDLL(sys.argv[1])
L.luaL_newstate.restype = ctypes.c_void_p
L.luaL_openlibs.argtypes = [ctypes.c_void_p]
L.luaL_loadbuffer.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p]
L.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
L.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]; L.lua_tolstring.restype = ctypes.c_char_p
L.lua_close.argtypes = [ctypes.c_void_p]
results = []


def check(c, m):
    results.append((c, m)); print(('PASS  ' if c else 'FAIL  ') + m)


SRV = KIT / 'payload/server/modules/custom/late/vc_curio.lua'
CLI = KIT / 'payload/client/addons/curiomerchant/curiomerchant.lua'
GUIDE = [  # the user's EXP_Guide_Camps.txt: x y z zone, levels
    (130.0409, -7.4596, 94.748, 103, '15-26'), (-250.799, -19.8847, 302.2453, 126, '28-29'),
    (-225.3466, -0.2345, 500.188, 123, '30-33'), (-273.0635, 7.1549, 140.0564, 124, '35-37'),
    (-379.6592, -5.9995, 363.5618, 200, '40-44'), (352.7323, -32.2853, -22.2629, 197, '40-44'),
    (-217.1086, -11.3693, 103.1294, 125, '47-59'), (140.4629, 5, -39.7436, 213, '50-53'),
    (-234.6183, -15.4379, 94.3827, 51, '63-65'), (-62.1051, 4.9003, 109.6631, 213, '70-73'),
    (-507.0338, -14.0304, -88.5705, 52, '72-75'), (18.7951, -10.1196, 7.6831, 174, '77-80')]
srv_text = SRV.read_text(encoding='utf-8')
rows = re.findall(r"\{\s*(-?[\d.]+),\s*(-?[\d.]+),\s*(-?[\d.]+),\s*0,\s*(\d+),\s*(?:'([^']*)'|\"([^\"]*)\"),\s*'([\d-]+)'\s*\}", srv_text)
check(len(rows) == 12 and all(abs(float(r[0]) - g[0]) < 1e-9 and abs(float(r[1]) - g[1]) < 1e-9 and abs(float(r[2]) - g[2]) < 1e-9
      and int(r[3]) == g[3] and r[6] == g[4] for r, g in zip(rows, GUIDE)),
      'server camp table = the 12 camps of EXP_Guide_Camps.txt (coordinates, zone IDs, levels), in that order')
cli = re.findall(r"\{\s*(?:'([^']*)'|\"([^\"]*)\"),(\d+),(\d+)\}", CLI.read_text(encoding='utf-8').split('local CAMPS=', 1)[1].split('\n\n', 1)[0])
check([((a or b), '%s-%s' % (lo, hi)) for a, b, lo, hi in cli][:12] == [((r[4] or r[5]), r[6]) for r in rows],
      'client camp list = server camp list (same numbers, names and levels)')

code = r'''
package.preload['modules/module_utils'] = function() return true end
Module = { new = function() return setmetatable({}, {__index = {addOverride = function() end}}) end }
xi = { shop = { curioVendorMoogleStock = { {{4112,300}} } }, commands = {},
       settings = { main = { HOMEPOINT_TELEPORT = 1 } }, effect = { BATTLEFIELD = 254 },
       zone = { MORDION_GAOL = 131 }, animation = { CHOCOBO = 5, MOUNT = 85 } }
function GetItemByID(id) return {} end
local now = 1000000
os.time = function() return now end
dofile('%s')
local cmd = xi.commands.vcurio
local log = {}
local P
local function newP() P = { gil = 5000, zone = 230, anim = 0, status = 0, hp = 100, dead = false, event = false,
  engaged = false, enmity = false, inst = nil, bf = false, mog = false, zoning = 0, hard = false, failMove = false } end
local M = {}
function M:printToPlayer(s) log[#log+1] = 'say:' .. s end
function M:getGil() return self.gil end
function M:setGil(g) self.gil = g end
function M:getID() return 1 end
function M:getStatus() return self.status end
function M:getHP() return self.hp end
function M:getZoneID() return self.zone end
function M:isDead() return self.dead end
function M:isInEvent() return self.event end
function M:isEngaged() return self.engaged end
function M:hasEnmity() return self.enmity end
function M:getInstance() return self.inst end
function M:hasStatusEffect(e) return self.bf and e == 254 end
function M:inMogHouse() return self.mog end
function M:getAnimation() return self.anim end
function M:getLocalVar(k) if k == 'ZoningIn' then return self.zoning end return 0 end
function M:setPos(x, y, z, r, zone)
  if self.failMove then error('setPos failed') end
  log[#log+1] = string.format('move:%%.4f %%.4f %%.4f %%d %%d', x, y, z, r, zone); self.zone = zone end
function M:getPos() return { x = 12.5, y = -3.25, z = 100.125, rot = 77 } end
function M:setCharVar(k, v) self.vars = self.vars or {}; self.vars[k] = v; log[#log+1] = 'var:' .. k .. '=' .. v end
function M:createInstance(zoneId, name) if self.failInst then error('no instance') end; log[#log+1] = 'instance:' .. zoneId .. ':' .. name end
xi.hardcore = { noFastTravel = function(p) return p.hard end }
local n = 0
local function ask(args) n = n + 1; now = now + 2; local rid = string.format('%%012x', n)
  log = {}; cmd.onTrigger(setmetatable(P, {__index = M}), rid .. ' ' .. args); return table.concat(log, '|'), rid end
local out = {}
local function put(k, v) out[#out+1] = k .. '=' .. tostring(v) end
for i = 1, 12 do now = now + 31; newP(); local r = ask('CAMP ' .. i); put('camp' .. i, r .. '|gil:' .. P.gil) end
now = now + 31; newP(); put('unknown', ask('CAMP 18') .. '|gil:' .. P.gil)
newP(); put('zero', ask('CAMP 0') .. '|gil:' .. P.gil)
newP(); put('bad', ask('CAMP x') .. '|gil:' .. P.gil)
newP(); P.gil = 999; put('poor', ask('CAMP 1') .. '|gil:' .. P.gil)
local cases = { {'engaged', 'engaged', true}, {'enmity', 'enmity', true}, {'dead', 'dead', true}, {'status', 'status', 1},
  {'event', 'event', true}, {'inst', 'inst', {}}, {'bf', 'bf', true}, {'mog', 'mog', true}, {'zoning', 'zoning', 1},
  {'hard', 'hard', true}, {'chocobo', 'anim', 5}, {'mount', 'anim', 85}, {'gaol', 'zone', 131} }
for _, c in ipairs(cases) do now = now + 31; newP(); P[c[2]] = c[3]; put(c[1], ask('CAMP 1') .. '|gil:' .. P.gil) end
now = now + 31; newP(); xi.settings.main.HOMEPOINT_TELEPORT = 0; put('fastoff', ask('CAMP 1') .. '|gil:' .. P.gil); xi.settings.main.HOMEPOINT_TELEPORT = 1
-- cooldown: a second camp within 30 s is refused (states are per character id; reset the clock between blocks)
now = now + 100; newP(); local first = ask('CAMP 2'); local second = ask('CAMP 3'); put('cool', second .. '|gil:' .. P.gil)
now = now + 31; put('after', ask('CAMP 3') .. '|gil:' .. P.gil)
-- the same request sent twice (chat resend): one move, one charge
now = now + 100; newP(); n = n + 1; now = now + 2; local rid = string.format('%%012x', n)
log = {}; cmd.onTrigger(setmetatable(P, {__index = M}), rid .. ' CAMP 4'); local a = table.concat(log, '|')
now = now + 2; log = {}; cmd.onTrigger(setmetatable(P, {__index = M}), rid .. ' CAMP 4'); put('resend', a .. '||' .. table.concat(log, '|') .. '|gil:' .. P.gil)
-- the move itself fails: refunded, and the next request is not blocked by the cooldown
now = now + 100; newP(); P.failMove = true; put('fail', ask('CAMP 5') .. '|gil:' .. P.gil); P.failMove = false
put('retry', ask('CAMP 5') .. '|gil:' .. P.gil)
-- merit camps (13-16): refused while vc_merit_camps.lua is not loaded, then moved like the others
now = now + 100; newP(); put('merit_off', ask('CAMP 13') .. '|gil:' .. P.gil)
xi.vcMeritCamps = { camps = {} }
for i = 13, 16 do now = now + 31; newP(); put('merit' .. i, ask('CAMP ' .. i) .. '|gil:' .. P.gil) end
now = now + 31; newP(); put('m17', ask('CAMP 17') .. '|gil:' .. P.gil)
-- v0.1.12: the private merit zone (17): free, origin kept, the instance vc_merit_zone opened after the reply
dofile('ZMODPATH')   -- the real merit zone module (party plan); Module stub ignores its NPC override
now = now + 31; newP(); put('mz', ask('CAMP 17') .. '|gil:' .. P.gil)
now = now + 5; put('mzcool', ask('CAMP 17') .. '|gil:' .. P.gil)
now = now + 31; newP(); P.engaged = true; put('mzfight', ask('CAMP 17') .. '|gil:' .. P.gil)
now = now + 31; newP(); P.failInst = true; put('mzfail', ask('CAMP 17') .. '|gil:' .. P.gil)
P.failInst = false; now = now + 1; put('mzretry', ask('CAMP 17') .. '|gil:' .. P.gil)
now = now + 31; newP(); P.gil = 0; put('mzpoor', ask('CAMP 17') .. '|gil:' .. P.gil)
return table.concat(out, '\n')
''' % str(SRV).replace('\\', '/')
code = code.replace('ZMODPATH', str(KIT / 'payload/server/modules/custom/late/vc_merit_zone.lua').replace('\\', '/'))
st = L.luaL_newstate(); L.luaL_openlibs(st)
rc = L.luaL_loadbuffer(st, code.encode(), len(code.encode()), b'=camps') or L.lua_pcall(st, 0, 1, 0)
out = (L.lua_tolstring(st, -1, None) or b'').decode(); L.lua_close(st)
check(rc == 0, 'server module v0.1.10 loads and runs CAMP under LuaJIT' + ('' if rc == 0 else ': ' + out))
R = dict(l.split('=', 1) for l in out.splitlines() if '=' in l) if rc == 0 else {}
for i, g in enumerate(GUIDE, 1):
    r = R.get('camp%d' % i, '')
    want = 'move:%.4f %.4f %.4f 0 %d' % (g[0], g[1], g[2], g[3])
    parts = r.split('|')
    check(len(parts) == 3 and parts[0].endswith(' CAMP %d 4000' % i) and parts[1] == want and parts[2] == 'gil:4000',
          'camp %d: reply "CAMP %d 4000" first, then the move to %s, 1,000 gil charged' % (i, i, want[5:]))
for k, why in (('unknown', 'UNKNOWN_CAMP'), ('zero', 'UNKNOWN_CAMP'), ('poor', 'NOT_ENOUGH_GIL')):
    r = R.get(k, '')
    check('ERR ' + why in r and 'move:' not in r and r.endswith('gil:%d' % (999 if k == 'poor' else 5000)), '%s: refused (%s), no move, no charge' % (k, why))
mzs = re.findall(r"\{\s*(-?[\d.]+),\s*(-?[\d.]+),\s*(-?[\d.]+),\s*46,\s*66,\s*'([^']+)',\s*'84-86',\s*merit = true, instance = 6650, price = 0 \}", srv_text)
mzc = re.findall(r"\{'([^']+)',84,86,merit='[^']*',price=0\}", CLI.read_text(encoding='utf-8'))
check(len(mzs) == 1 and mzc == [mzs[0][3]], 'merit zone is camp 17 on both sides (server and client, same name, free)')
check('move:' not in R.get('bad', '') and R.get('bad', '').endswith('gil:5000'), 'CAMP x (not a number): refused, no move, no charge')
for k, why in (('engaged', 'IN_COMBAT'), ('enmity', 'IN_COMBAT'), ('dead', 'NOT_IDLE'), ('status', 'NOT_IDLE'),
               ('event', 'NOT_IDLE'), ('inst', 'NOT_FROM_HERE'), ('bf', 'NOT_FROM_HERE'), ('mog', 'NOT_FROM_HERE'),
               ('zoning', 'NOT_IDLE'), ('hard', 'HARDCORE_NO_FAST_TRAVEL'), ('chocobo', 'MOUNTED'), ('mount', 'MOUNTED'),
               ('gaol', 'NOT_FROM_HERE'), ('fastoff', 'FAST_TRAVEL_IS_OFF')):
    r = R.get(k, '')
    check('ERR ' + why in r and 'move:' not in r and r.endswith('gil:5000'), 'blocked when %s: %s, no move, no charge' % (k, why))
check('ERR WAIT_' in R.get('cool', '') and 'move:' not in R.get('cool', '') and R.get('cool', '').endswith('gil:4000'),
      'second camp within 30 s: refused (cooldown), no second charge')
check('move:' in R.get('after', '') and R.get('after', '').endswith('gil:3000'), 'after 30 s: allowed again')
rs = R.get('resend', '')
check(rs.count('move:') == 1 and rs.endswith('gil:4000') and rs.split('||')[1].endswith(' CAMP 4 4000|gil:4000'),
      'same request sent twice: one move, one charge, the same answer again')
f = R.get('fail', '')
check('move:' not in f and 'refunded' in f and f.endswith('gil:5000') and 'move:' in R.get('retry', ''),
      'move fails: 1,000 gil refunded, player told, and a retry is not blocked by the cooldown')
mo = R.get('merit_off', '')
check('ERR MERIT_CAMPS_NOT_LOADED' in mo and 'move:' not in mo and mo.endswith('gil:5000'),
      'merit camp while the camp monsters module is not loaded: refused, no move, no charge')
MR = re.findall(r'\{\s*(-?[\d.]+),\s*(-?[\d.]+),\s*(-?[\d.]+),\s*0,\s*(\d+),\s*"([^"]+)",\s*\'80-83\',\s*merit = true \}', srv_text)
check(len(MR) == 4, 'server lists 4 merit camps after the 12 EXP camps: ' + ', '.join(r[4] for r in MR))
for i, r in enumerate(MR, 13):
    got = R.get('merit%d' % i, '')
    want = 'move:%.4f %.4f %.4f 0 %d' % (float(r[0]), float(r[1]), float(r[2]), int(r[3]))
    parts = got.split('|')
    check(len(parts) == 3 and parts[0].endswith(' CAMP %d 4000' % i) and parts[1] == want and parts[2] == 'gil:4000',
          'merit camp %d (%s): reply first, then the move to %s, 1,000 gil' % (i, r[4], want[5:]))
check('ERR MERIT_ZONE_NOT_INSTALLED' in R.get('m17', '') and 'instance:' not in R.get('m17', '') and R.get('m17', '').endswith('gil:5000'),
      'merit zone (17) while vc_merit_zone.lua is not loaded: refused, nothing opened, no charge')
mz = R.get('mz', '').split('|')
check(len(mz) == 8 and mz[1:6] == ['var:[VCMZ]zone=230', 'var:[VCMZ]x=12500', 'var:[VCMZ]y=-3250', 'var:[VCMZ]z=100125', 'var:[VCMZ]rot=77']
      and mz[0].endswith(' CAMP 17 5000') and mz[6] == 'instance:66:vc_merit_zone' and mz[7] == 'gil:5000',
      'merit zone: reply "CAMP 17 5000" first, then where you are is kept and the instance vc_merit_zone opens; free (no gil taken)')
check('ERR WAIT_' in R.get('mzcool', '') and 'instance:' not in R.get('mzcool', ''), 'merit zone: 30 s cooldown like the camps')
check('ERR IN_COMBAT' in R.get('mzfight', '') and 'instance:' not in R.get('mzfight', ''), 'merit zone: same travel rules (not in combat)')
check('could not be opened' in R.get('mzfail', '') and 'instance:66:vc_merit_zone' in R.get('mzretry', ''),
      'merit zone: instance cannot open: player told, a retry is not blocked by the cooldown')
check('instance:66:vc_merit_zone' in R.get('mzpoor', '') and R.get('mzpoor', '').endswith('gil:0'), 'merit zone with 0 gil: still free, opens')
mcli = re.findall(r"\{(?:'([^']*)'|\"([^\"]*)\"),80,83,merit=", CLI.read_text(encoding='utf-8'))
check([a or b for a, b in mcli] == [r[4] for r in MR], 'client merit camp list = server merit camp list (same names, same order)')
fails = sum(1 for c, _ in results if not c)
print('\n%d/%d passed' % (len(results) - fails, len(results)))
sys.exit(1 if fails else 0)
