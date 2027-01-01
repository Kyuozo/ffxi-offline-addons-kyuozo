"""Curio Merchant v0.1.36 Complete - installer for XI: Forever Offline v0.5.9 or newer.

v0.1.36: for server v0.5.9+, which has no instance_list table and no monster group numbers any more: the merit zone is
         described in modules\\curiomerchant\\data (+ its init.txt line) instead of a database row; the old
         vc_merit_zone.sql and its init.txt line are taken out; base monsters by name (vc_merit_zone.lua v0.1.6,
         vc_merit_camps.lua v0.1.2). Older servers: keep v0.1.35.
v0.1.35: fewer file looks (desk_open.lua, new: Desk clicks looked for often only while Battle Pilot Desk is open);
         window and Desk link only, nothing else changed.
v0.1.34: the "Painted gold" look of the window (paint.lua, fonts\\Cinzel-700.ttf + OFL.txt, posters\\*.jpg); a narrow window
         puts the tabs on top; window only (no server, database or game-file change).
v0.1.33: menu overhaul (7 main tabs, Home page, tables, filters, confirmations); new file menu.lua; window and Field Manual page only.
v0.1.32: "Use the shared accent colour" switch (Customize and the Desk, off by default; window only).
v0.1.31: also asks the Field Manual counts once after load and after each zone change.
v0.1.30: Field Manual kill counts live (FMSTAT asked after battle messages 558/559/643); window + fieldmanual.lua.
v0.1.29: lighter on frames (lists draw only the rows in view, capped icon cache, slower Desk polling); same features.
v0.1.28: Field Manual page (fieldmanual.lua) and its server half (vc_field_manual.lua; vc_curio.lua v0.1.15 ops FM*):
         Fields/Grounds of Valor pages, kills, Repeat, Cancel, Field Support and the book teleports, also on the Desk.

v0.1.27: Auto-Restock always on (curiomerchant.lua v0.1.27: on by default, no dry run; off only by its switch, /curio
         restock off or the Desk). A stuck monster no longer stops the merit zone pulling (vc_merit_zone.lua v0.1.5: moved to the party, then
         sent back if it still takes no damage, and the next one comes).
v0.1.26: the merit zone pulling finds the monsters (v0.1.25 looked them up by number, which never works inside an
         instance, so it sent nothing; vc_merit_zone.lua v0.1.4 keeps each monster from spawn to death and logs each decision).
v0.1.25: the merit zone pulls for your party (the squad's puller never looked inside the instance; vc_merit_zone.lua
         v0.1.3: one monster at a time comes to the party leader when everyone is ready).
v0.1.24: merit zone with 50 Locus monsters, all level 84-86 (vc_merit_zone.lua v0.1.2, vc_curio.lua v0.1.14); lighter on
         the game (curiomerchant.lua v0.1.24: fewer per-frame checks; same behaviour).
v0.1.23: the merit zone takes the party; its own entry NPC in Aht Urhgan Whitegate (vc_merit_zone.lua v0.1.1,
         vc_curio.lua v0.1.13, curiomerchant.lua v0.1.23).
v0.1.22: private merit zone (instance 6650 in Mamool Ja Training Grounds: vc_merit_zone.lua module + instance script,
         vc_merit_zone.sql + init.txt line, instance_list row); vc_curio.lua v0.1.12, curiomerchant.lua v0.1.22.
v0.1.21: Desk link (desk.lua, new): Curio's own tab in Battle Pilot Desk; addon curiomerchant.lua v0.1.21.
v0.1.20: YunaUI style to pick in the Curio window (Customize > STYLE); addon curiomerchant.lua v0.1.20.
v0.1.19: merit camp monsters named by kind (vc_merit_camps.lua v0.1.1), so the squad menu/puller see 8 kinds.
v0.1.18: Merit camps (CatsEyeXI-style): new server module vc_merit_camps.lua spawns level 80-83 Locus monsters in Bibiki
Bay and King Ranperre's Tomb; vc_curio.lua v0.1.11 teleports there (CAMP 13-16); client addon v0.1.18.
v0.1.17: EXP camps teleporter + Travel (FFXIPort) page; new server module vc_curio.lua v0.1.10 and client addon.
v0.1.16: Armory-style Curio window (client addon curiomerchant.lua); UPGRADE also replaces the previous addon file.
v0.1.15: stronger Leveling Equipment (v2 stats, growth_spec.py); UPGRADE turns an install with the previous (v1)
stats into v2 (tool/v1_growth_spec.py is the v1 data, to recognise it and to go back with ROLLBACK).

v0.1.14: knows v0.4.26; a newer server version no longer blocks by itself (every real check still has to pass).

v0.1.13: accepts server v0.4.25; REPAIR puts back what a game update removed (database rows, init.txt line, PLAY hook).

Installs, with backups first and one ROLLBACK for all of it:
  * Curio Merchant: server module (custom/late/vc_curio.lua 0.1.9) and the Ashita addon (curiomerchant.lua 0.1.12 with
    the junk list Auto-Pass / Auto-Drop, catalog.lua, junk.lua, catalog_data.txt). Fresh, or over any earlier Curio.
  * Leveling Equipment: 30 Lv1 growth items for all jobs (database rows, custom/sql/vc_growth_gear.sql + its init.txt
    line, the 60 item records in the game's item files), the curio_growth\\ folder and a PLAY hook at the end of
    forever_whistle.py that puts the item records back after the launcher's era check, and (when the era files are
    installed) the 22 armor records in Era-DATs\\ROM\\286\\73.DAT and 72.DAT.
Runs with the launcher's own Python (XI Forever Offline.exe --run) and its MariaDB client: nothing to install.
Window by default; command line for tests: friend_setup.py scan|install|repair|verify|rollback --root DIR [--answer PHRASE]
Never prints database credentials.
"""
import argparse, datetime, hashlib, json, os, shutil, struct, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
KIT = HERE.parent
sys.path.insert(0, str(HERE))
import growth_spec as S   # noqa: E402
import growth_gear as G   # noqa: E402
import growth_hook as H   # noqa: E402
import contextlib, importlib.util   # noqa: E402


def _load_v1():
    spec = importlib.util.spec_from_file_location('v1_growth_spec', HERE / 'v1_growth_spec.py')
    mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
    return mod


V1 = _load_v1()                                  # the previous (v1) Leveling Equipment data, as installed until v0.1.14
V1_SPEC_BYTES = (HERE / 'v1_growth_spec.py').read_bytes()


@contextlib.contextmanager
def spec(mod):
    """Run the record/row builders with another item data module (V1 to know what the previous version wrote)."""
    old_g, old_h = G.S, H.S
    G.S = H.S = mod
    try:
        yield
    finally:
        G.S, H.S = old_g, old_h


def v1_wanted(plan_fn):
    with spec(V1):
        return {k: {i: w for i, (_c, w) in recs.items()} for k, recs in plan_fn().items()}


def rec_state2(cur, wanted, old, lang):
    if cur == wanted:
        return 'ours'
    if cur == old:
        return 'old'
    return G.rec_state(cur, wanted, lang)


def play_bytes_v1(name):
    return V1_SPEC_BYTES if name == 'growth_spec.py' else H.play_payload(name)


def play_state2(env):
    s = H.play_state(env)
    if s != 'other':
        return s
    d = env.p(H.PLAY_DIR)
    if all((d / n).is_file() and (d / n).read_bytes() == play_bytes_v1(n) for n in H.PLAY_FILES):
        return 'old'
    return 'other'

VERSION = '0.1.36'
G.VERSION = 'Complete ' + VERSION
SERVER_VERSIONS = (('v0.4.23', 'f4d492ecc0dffd96b0ad410418e1b0215564ac25'),
                   ('v0.4.25', 'ff007bb32d62c0779c23860b530c89d818efbdef'),
                   ('v0.4.26', 'f55cf3964c45c1574518ff86dcce2e4a6b78c382'))
BACKUP_DIR = 'backups/curio-complete-v0112'   # same folder for every version: ROLLBACK finds the install
INSTALL_PHRASE = 'INSTALL CURIO'
ROLLBACK_PHRASE = 'ROLLBACK CURIO'
REPAIR_PHRASE = 'REPAIR CURIO'
UPGRADE_PHRASE = 'UPGRADE CURIO'
REMOVE_PHRASE = 'REMOVE CURIO'
ADDON_DIR = 'Ashita/addons/curiomerchant'
CURIO_FILES = [   # (path in the kit folder, path in payload)
    ('server/modules/custom/late/vc_curio.lua', 'server/modules/custom/late/vc_curio.lua'),
    ('server/modules/custom/late/vc_merit_camps.lua', 'server/modules/custom/late/vc_merit_camps.lua'),
    ('Ashita/addons/curiomerchant/curiomerchant.lua', 'client/addons/curiomerchant/curiomerchant.lua'),
    ('Ashita/addons/curiomerchant/catalog.lua', 'client/addons/curiomerchant/catalog.lua'),
    ('Ashita/addons/curiomerchant/junk.lua', 'client/addons/curiomerchant/junk.lua'),
    ('Ashita/addons/curiomerchant/desk.lua', 'client/addons/curiomerchant/desk.lua'),   # v0.1.21 Desk link
    ('server/modules/custom/late/vc_merit_zone.lua', 'server/modules/custom/late/vc_merit_zone.lua'),   # v0.1.22
    ('server/scripts/zones/Mamool_Ja_Training_Grounds/instances/vc_merit_zone.lua',
     'server/scripts/zones/Mamool_Ja_Training_Grounds/instances/vc_merit_zone.lua'),                  # v0.1.22
    ('server/modules/custom/late/vc_field_manual.lua', 'server/modules/custom/late/vc_field_manual.lua'),   # v0.1.28
    ('Ashita/addons/curiomerchant/fieldmanual.lua', 'client/addons/curiomerchant/fieldmanual.lua'),       # v0.1.28
    ('Ashita/addons/curiomerchant/menu.lua', 'client/addons/curiomerchant/menu.lua'),                     # v0.1.33 menu logic
    ('Ashita/addons/curiomerchant/paint.lua', 'client/addons/curiomerchant/paint.lua'),                   # v0.1.34 Painted gold
    ('Ashita/addons/curiomerchant/desk_open.lua', 'client/addons/curiomerchant/desk_open.lua'),           # v0.1.35 is the Desk open?
    ('server/modules/curiomerchant/data/zones/mamool_ja_training_grounds/instances.yaml',
     'server/modules/curiomerchant/data/zones/mamool_ja_training_grounds/instances.yaml'),   # v0.1.36
    ('Ashita/addons/curiomerchant/fonts/Cinzel-700.ttf', 'client/addons/curiomerchant/fonts/Cinzel-700.ttf'),
    ('Ashita/addons/curiomerchant/fonts/OFL.txt', 'client/addons/curiomerchant/fonts/OFL.txt'),
    ('Ashita/addons/curiomerchant/posters/NOTE.txt', 'client/addons/curiomerchant/posters/NOTE.txt'),
]
JOBS = ('WAR', 'MNK', 'WHM', 'BLM', 'RDM', 'THF', 'PLD', 'DRK', 'BST', 'BRD', 'RNG', 'SAM', 'NIN', 'DRG', 'SMN', 'BLU', 'COR', 'PUP',
        'DNC', 'SCH', 'GEO', 'RUN')
CURIO_FILES += [('Ashita/addons/curiomerchant/posters/%s.jpg' % j, 'client/addons/curiomerchant/posters/%s.jpg' % j) for j in JOBS]   # v0.1.34
PAINT_DIRS = ('Ashita/addons/curiomerchant/posters', 'Ashita/addons/curiomerchant/fonts')
# v0.1.36 private merit zone: a data folder the server merges into its own zone data, and its init.txt line (a game update
# replaces init.txt; REPAIR puts the line back)
MZ_DIR = 'server/modules/curiomerchant'
MZ_LINE = 'curiomerchant/data'
MZ_COMMENT = '# Curio Merchant v0.1.36 merit zone: its private instance (remove with its ROLLBACK)'
MZ_STOCK = 'server/data/zones/mamool_ja_training_grounds/instances.yaml'   # the server's own file, only read
# v0.1.22-v0.1.35: instance_list row 6650 (database), its SQL file and init.txt line. Server v0.5.9+ has no such table, so
# UPGRADE takes the file and the line out (running that SQL would stop the game's database update); ROLLBACK and REMOVE
# still know them.
MZ_SQL_REL = 'server/modules/custom/sql/vc_merit_zone.sql'
MZ_INIT_LINE = 'custom/sql/vc_merit_zone.sql'
MZ_INIT_COMMENT = '# Curio Merchant v0.1.22 merit zone: the private instance 6650 (remove with its ROLLBACK)'
MZ_ID = 6650
MZ_COLUMNS = ('instanceid', 'instance_name', 'instance_zone', 'entrance_zone', 'overlay_id', 'time_limit', 'start_x',
              'start_y', 'start_z', 'start_rot')
MZ_ROW = (6650, 'vc_merit_zone', 66, 52, None, 255, -60.35, -5.0, 27.67, 46)


def mz_sql_text():
    v = ','.join('NULL' if x is None else "'%s'" % x if isinstance(x, str) else ('%.3f' % x if isinstance(x, float)
                 else str(x)) for x in MZ_ROW)
    return ('-- Curio Merchant v0.1.22: the private merit zone, instance 6650 in Mamool Ja Training Grounds (66).\n'
            '-- Generated by the kit; do not edit by hand. Script: scripts/zones/Mamool_Ja_Training_Grounds/instances/'
            'vc_merit_zone.lua\n-- and modules/custom/late/vc_merit_zone.lua. Listed in modules/init.txt so a server '
            'update puts it back.\n-- Remove with the kit\'s ROLLBACK.\n\n'
            'DELETE FROM `instance_list` WHERE `instanceid` = %d;\n'
            'INSERT INTO `instance_list` (%s) VALUES (%s);\n' % (MZ_ID, ','.join('`%s`' % c for c in MZ_COLUMNS), v))


def mz_db_state(cur):
    if not G.db_columns(cur, 'instance_list'):
        return 'empty'          # server v0.5.9+: the table is gone, so there is no row
    cur.execute('SELECT instance_name, instance_zone, entrance_zone, time_limit, ROUND(start_x*100), ROUND(start_y*100), '
                'ROUND(start_z*100), start_rot FROM instance_list WHERE instanceid = %d' % MZ_ID)
    rows = cur.fetchall()
    if not rows:
        return 'empty'
    r = tuple(rows[0]); w = MZ_ROW
    want = (w[1], w[2], w[3], w[5], round(w[6] * 100), round(w[7] * 100), round(w[8] * 100), w[9])
    return 'ours' if tuple(int(x) if not isinstance(x, str) else x for x in r) == want else 'other'


def mz_db_apply(cur):
    cur.execute('DELETE FROM instance_list WHERE instanceid = %d' % MZ_ID)
    cur.execute(mz_sql_text().split('\n')[-2].rstrip(';'))


NEW_LINE = (MZ_COMMENT, MZ_LINE)               # v0.1.36
OLD_LINE = (MZ_INIT_COMMENT, MZ_INIT_LINE)     # v0.1.22-v0.1.35


def mz_init_state(env, pair):
    n = [l.strip() for l in G.init_text(env).splitlines()].count(pair[1])
    return 'ours' if n == 1 else 'absent' if n == 0 else 'other'


def mz_init_add(text, pair):
    nl = '\r\n' if '\r\n' in text else '\n'; both = pair[0] + nl + pair[1] + nl
    if text.count(G.INIT_ANCHOR) == 1:
        return text.replace(G.INIT_ANCHOR, both + nl + G.INIT_ANCHOR)
    return text.rstrip('\r\n') + nl + nl + both


def mz_init_remove(text, pair):
    nl = '\r\n' if '\r\n' in text else '\n'; both = pair[0] + nl + pair[1] + nl
    for old, new in ((both + nl, ''), (nl + nl + both, nl), (both, '')):
        if text.count(old) == 1:
            return text.replace(old, new)
    raise G.Stop('init.txt line was edited by hand; remove "%s" yourself' % pair[1])


def mz_init_write(env, fn, pair):
    raw = env.p(G.INIT_REL).read_bytes()
    G.atomic_write(env.p(G.INIT_REL), fn(G.init_text(env), pair).encode('utf-8'), sha(raw))


def mz_dirs_clean(env):
    """The merit zone's data folders, once empty (deepest first)."""
    d = env.p(MZ_DIR)
    if d.is_dir():
        for sub in sorted((x for x in d.rglob('*') if x.is_dir()), key=lambda x: -len(x.parts)) + [d]:
            if not any(sub.iterdir()):
                sub.rmdir()


def mz_stock_ok(env):
    """True when this server describes instances by zone and name (v0.5.9+), with the entry the merit zone borrows."""
    p = env.p(MZ_STOCK)
    return p.is_file() and '\n  preemptive_strike:' in p.read_text(encoding='utf-8', errors='replace').replace('\r\n', '\n')

CACHE = G.CACHE_REL
# Curio files written by earlier installers (v0.1.12 - v0.1.15): recognised as the previous version, replaced by UPGRADE
OLD_CURIO = {'Ashita/addons/curiomerchant/curiomerchant.lua':
             {'04e994dea44516b607ce38720342dc6b77fecf2da8bbc08512af65e84075972e',    # v0.1.12 window (v0.1.12-v0.1.15)
              'c53e72055d9178197f3159ae7dd9910a3d2c8177860c1f57cfa5b15120fa3bb5',    # v0.1.16 Armory-style window
              '818c7b110bb52ff277da0f2f8965fc792c1f1f3b9f3a02dbe2102c1f705bd840',
              '2f41a794ebcab1892fb98bfe8a8f7a4ecf39e9cdca636c2ff68a65f896634714',
              'b4d0ef53d089e858c83f16e09b0e48dd24baa06554c03a95666fb592db1f9a31',
              'bd96fd6336e4f3186c322281810e3d58d6805043204649e6e51c71aac9980591',
              'ad7092bc2375e296b2f3e87a85ea020f80f8a4c87e81a5263c4deb01b1f4822f',   # v0.1.22 window (merit zone, Curio only)
              'b08d81e60701faad96e75710557f5ab060e83314adf21ef50c8ef1413622aaef',
              'aed71ce549b3fcaa5860a66b96743ab0b0ee3fc9646e91c4d0ac04225f5b0058',
              '49b4fdaa7de087d79b853853728eb0b703f379b4fe42fc667e33d7cd230029c4',   # v0.1.27 window
              '3d5211edf10906ce80def9daa61741591adce0aa355ae12298ad86e368535b0f',   # v0.1.28 window (Field Manual)
              '30822539603ca818e5f1237734c56f8bd1dd1742474f7831d918d6d5c4706f37',   # v0.1.29 window (lighter on frames)
              'a4c9cdecd1db8807103f5fe704d4976eda269b54000fd7be3d469f937799966f',   # v0.1.30 window (live Field Manual counts)
              '75184fcdac163e4467ef42f97a2dc437dfe28162173cd9a411b7d7e40d4e28e9',   # v0.1.31 window (FMSTAT after load/zone)
              'b5a623392aec9756e7a347b1a06c5171da7f5be4c5ae00cc18fea3629bd7c054',   # v0.1.32 window (shared accent colour)
              '662867f352f5df9e29832929debecb837f4897d63a8e2c4ac5ee61f7c08ce1f2',   # v0.1.33 window (menu overhaul)
              '8fa22cd788d16d4206dfba0a4e9c4dc85ae52a0db28569a30f369df7a87306fa'},   # v0.1.34 window (Painted gold)
             'Ashita/addons/curiomerchant/fieldmanual.lua':
             {'b5c89cc3632edb2a8f0bc0bd7bf2a13c30d1463c8fb8e768765a8ae248996f9e',   # v0.1.28-v0.1.29 Field Manual
              '3116a4d92790cb9bcb95f735e30d8c8842135b0aca4e2ed5558c3b6f99a1aeb9',   # v0.1.30 Field Manual
              '04f59028f370e7828a7f32cecdcdfb10d17f705442a1539bc83ced5c6911841d'},   # v0.1.31-v0.1.32 Field Manual
             'Ashita/addons/curiomerchant/desk.lua':
             {'5daa60ff43677cee069c680bc21bfabf9de886e4930a9aec341a21b5b4cfcfd8',    # v0.1.21-v0.1.28 Desk link
              '0e43d2d43e3f46dd5cfd2cae2172242cc39f2274c883e0ab4ab92df4c4a6005e'},   # v0.1.29-v0.1.34 Desk link   # v0.1.27 window (Auto-Restock always on)   # v0.1.24 window (v0.1.24-v0.1.26)   # v0.1.23 window (party merit zone)   # v0.1.21 window (Desk link)   # v0.1.17 window (EXP camps, Travel)
             'server/modules/custom/late/vc_curio.lua':
             {'9ef4517e39084275a488a8ad7b2d5bac2b6a376a00522ac7af640e5a336cd46f',    # server module v0.1.9 (v0.1.12-v0.1.16)
              '0a18b251781f20914db6d13a4c011cb36ddc14c6589f2f318e7fa880b9c5d0f3',
              '5aa9b1ad2b1fc35749d67273addd98c53ddbc12100dddd358b84947c0953c90a',
              'b73879baac653e624528ed9cbeb05ed597d4b290397383da1e257c02ab13cdd0',
              'bba048e593aa57083f1ade05e862f5fbb867121678140785d5af668d8b448f77',
              'e243dda71469a03101b46c50bbd5edd65d06f194648d45b2fb61e9095e342fb5'},   # server module v0.1.14 (v0.1.24-v0.1.27)   # server module v0.1.13 (v0.1.23)   # server module v0.1.12 (v0.1.22)   # server module v0.1.11 (v0.1.18-v0.1.21)   # server module v0.1.10 (v0.1.17, EXP camps)
             'server/modules/custom/late/vc_merit_zone.lua':
             {'51f6ac4c623f0db8b3af6be82446f9c1d0a56d758de499f44fd0743c6f133c90',
              '7f553c090053ac8dffd80f5f51e438cf86f56001769a6698afd95268e0779bbe',
              '3805996cffec280efc7b02124227fe167963cb6004982b2befb6f269ce783929',
              '3237ed7724bce82b501e9150abe60923d7898c435859fefc20fd982a974d763d',
              'f6232be669f877bfd1701018440f040ae58349b29593287417aa8a98b93b2aaa',   # merit zone v0.1.5 (v0.1.27-v0.1.35)
              '98fd1d06822d0d77f953b844a07e620df4ed005f79f7b707ca115048c7adf196'},   # merit zone v0.1.4 (v0.1.26, stopped on a stuck monster)   # merit zone v0.1.3 (v0.1.25, pulling that never found the monsters)   # merit zone v0.1.2 (v0.1.24, 50 monsters, no pulling)   # merit zone v0.1.1 (v0.1.23, 12 monsters)   # merit zone v0.1.0 (v0.1.22, no party, no entry NPC)
             'server/modules/custom/late/vc_merit_camps.lua':
             {'38a4213fdfc5d99fb97b0c3817ed133c829dac5789a4f9c7303026d9a597d320',   # merit camps v0.1.0 (v0.1.18, one name per monster)
              'cb337ab920afab4f96031776202b041a66902bf20a0b5730cbb0b5ebca7b00cc'},   # merit camps v0.1.1 (v0.1.19-v0.1.35)
             'server/scripts/zones/Mamool_Ja_Training_Grounds/instances/vc_merit_zone.lua':
             {'1eaf70f7c636312d14773f985cef7ecfa01cc9656a3959fbe5caf20c53fa3b5a'}}   # instance script (v0.1.22-v0.1.35)
_EDITS = KIT / 'payload' / 'earlier_edits.json'     # versions recorded by update_hashes.py
if _EDITS.is_file():
    for _rel, _prel in CURIO_FILES:
        OLD_CURIO.setdefault(_rel, set()).update(json.loads(_EDITS.read_text(encoding='utf-8')).get(_prel, ()))
SINK = [print]          # where report lines go (the window replaces it)


def sha(b): return hashlib.sha256(b).hexdigest()


def payload(rel): return (KIT / 'payload' / rel).read_bytes()


class Report(G.Report):
    def add(self, line):
        if self.echo:
            SINK[0](line)
        self.lines.append(line)


def payload_check():
    man = json.loads((KIT / 'payload' / 'manifest.json').read_text(encoding='utf-8'))
    for rel, h in man.items():
        if sha(payload(rel)) != h:
            raise G.Stop('Installer files damaged (unzip it again): ' + rel)
    if payload('server/modules/custom/sql/vc_growth_gear.sql') != S.sql_text().encode('utf-8'):
        raise G.Stop('Installer SQL does not match the item list (unzip it again)')


def env_for(root):
    e = G.Env(root)
    os.environ['CURIO_MARIADB_DIR'] = str(e.cfg.get('mariadb_dir') or (e.root / 'mariadb'))
    return e


def lua_version(raw):
    import re
    m = (re.search(rb"addon\.version\s*=\s*'([^']+)'", raw) or re.search(rb"Curio Merchant v?(\d+\.\d+\.\d+)", raw)
         or re.search(rb"v(\d+\.\d+\.\d+)", raw))
    return m.group(1).decode('ascii', 'replace') if m else 'unknown'


def whistle_state(env):
    """original | hooked | changed | missing - from the file alone (no backup needed)."""
    p = env.p(H.WHISTLE)
    if not p.is_file():
        return 'missing'
    raw = p.read_bytes()
    if sha(raw) == H.WHISTLE_HASH:
        return 'original'
    nl = b'\r\n' if b'\r\n' in raw else b'\n'
    block = H.HOOK.encode('utf-8').replace(b'\n', nl)
    if raw.endswith(block) and raw.count(H.HOOK_BEGIN.encode()) == 1:
        base = raw[:-len(block)].rstrip(b'\r\n')
        for end in (b'\n', b'\r\n'):
            if sha(base + end) == H.WHISTLE_HASH:
                return 'hooked'
    return 'changed'


def era_present(env):
    return all(env.p(r).is_file() for r in H.ERA.values()) and env.p('dat-backup').is_dir()


# ------------------------------------------------------------------------------------------------- survey
def survey(env, rep):
    st = {}
    payload_check(); rep.ok('installer files intact')
    vt = env.p('server/VERSION.txt')
    ver = vt.read_text(encoding='utf-8', errors='replace') if vt.is_file() else ''
    st['version_ok'] = any(all(x in ver for x in v) for v in SERVER_VERSIONS)
    first = ver.splitlines()[0].strip() if ver else ''
    if st['version_ok']:
        rep.ok('server version %s' % first)
    elif first.startswith('XI: Forever Offline server v'):
        rep.info('server version %s: this installer was checked offline against the files of v0.5.10. Fine as long '
                 'as every check below passes: they look at the exact files, item slots and database columns it changes.'
                 % first)
    else:
        rep.bad('server version unknown (server\\VERSION.txt missing or not XI: Forever Offline)')
    run = env.running(); st['running'] = run
    (rep.bad if run else rep.ok)('game and world server stopped' + (': running ' + ', '.join(run) if run else ''))
    if H.launcher_open():
        rep.info('launcher is open (fine - it keeps the database running). Do NOT press PLAY until done; then close '
                 'the launcher completely and open it again before PLAY.')
    init = G.init_text(env)
    st['late'] = any(l.strip() == 'custom/late' for l in init.splitlines())
    (rep.ok if st['late'] else rep.bad)('init.txt loads the custom/late folder (where the Curio server module goes)')
    if G.INIT_ANCHOR not in init:
        rep.bad('init.txt has not the layout this installer knows ("Loaded LAST" line missing)')
    # Curio
    st['curio'] = {}
    for rel, prel in CURIO_FILES:
        p = env.p(rel)
        if not p.is_file():
            s = 'absent'
        elif p.read_bytes() == payload(prel):
            s = 'ours'
        elif sha(p.read_bytes()) in OLD_CURIO.get(rel, ()):
            s = 'old'
        else:
            s = 'other'
        st['curio'][rel] = s
        if '/posters/' in rel and rel.endswith('.jpg'):   # v0.1.34: the 22 paintings get one line below
            continue
        rep.info('%-48s %s' % (rel, {'absent': 'not there', 'ours': 'this version (installed)',
                                     'old': 'previous version - UPGRADE replaces it (backup first)',
                                     'other': 'version %s - will be replaced (backup first)'
                                     % lua_version(p.read_bytes()) if s == 'other' else ''}[s]))
    pics = [st['curio'][r] for r, _ in CURIO_FILES if '/posters/' in r and r.endswith('.jpg')]
    rep.info('%-48s %s' % (ADDON_DIR + '/posters/*.jpg', '22 job paintings: %d installed, %d to write'
                           % (pics.count('ours'), len(pics) - pics.count('ours'))))
    c = env.p(CACHE)
    if not c.is_file():
        st['cache'] = 'absent'
    else:
        try:
            rows = G.cache_decode(c.read_bytes())
            mine = sorted(r for r in rows if r[0] == S.CURIO_CATEGORY)
            st['cache'] = 'ours' if mine == sorted((S.CURIO_CATEGORY, i, S.PRICE) for i in S.IDS) else 'plain'
        except Exception:
            st['cache'] = 'unreadable'
    rep.info('catalog_data.txt: %s' % st['cache'])
    # Leveling Equipment
    plan = G.client_plan(env); st['plan'] = plan
    old = v1_wanted(lambda: G.client_plan(env))
    counts = {'empty': 0, 'ours': 0, 'old': 0, 'other': 0}
    for key, recs in plan.items():
        for iid, (cur, wanted) in recs.items():
            counts[rec_state2(cur, wanted, old[key][iid], key.split('_')[1])] += 1
    st['client'] = counts
    rep.info('game item records (60 = 30 items x EN/JP): empty %(empty)d, installed %(ours)d, previous version '
             '%(old)d, other %(other)d' % counts)
    if counts['other']:
        rep.bad('the item slots 22400-22418 / 24400-24410 are used by something else in your game files')
    conn = env.connect()
    try:
        cur = conn.cursor()
        for t, cols in S.COLUMNS.items():
            if G.db_columns(cur, t)[:len(cols)] != cols:
                rep.bad('%s columns differ from what this installer writes' % t)
        st['db'], rows = G.db_state(cur)
        if st['db'] == 'other' and rows == {t_: sorted(r) for t_, r in V1.db_rows().items()}:
            st['db'] = 'old'
        st['db_rows'] = rows
        st['holders'] = G.holders(cur)
        st['mz_db'] = mz_db_state(cur)
    finally:
        conn.close()
    rep.ok('database reachable')
    rep.info('database rows for the 30 items: %s' % {'empty': 'none (free)', 'ours': 'installed',
                                                     'old': 'previous version (v1 stats)',
                                                     'other': 'DIFFERENT rows'}[st['db']])
    if st['db'] == 'other':
        rep.bad('the database already has other rows for item IDs 22400-22418 / 24400-24410')
    rep.info('characters holding Leveling Equipment: %d stacks' % len(st['holders']))
    sqlp = env.p(G.SQL_REL)
    st['sql'] = 'absent' if not sqlp.exists() else 'ours' if sqlp.read_bytes() == payload(
        'server/modules/custom/sql/vc_growth_gear.sql') else 'old' if sqlp.read_bytes() == V1.sql_text().encode(
        'utf-8') else 'other'
    st['init'] = G.init_state(env)
    rep.info('vc_growth_gear.sql: %s | init.txt line: %s' % (st['sql'], st['init']))
    if st['sql'] == 'other':
        rep.bad('a different vc_growth_gear.sql is already there')
    st['whistle'] = whistle_state(env)
    rep.info('forever_whistle.py (PLAY hook): %s' % st['whistle'])
    mzp = env.p(MZ_SQL_REL)
    st['mz_sql'] = 'absent' if not mzp.exists() else 'ours' if mzp.read_bytes() == mz_sql_text().encode('utf-8') else 'other'
    st['mz_oldline'] = mz_init_state(env, OLD_LINE)
    st['mz_line'] = mz_init_state(env, NEW_LINE)
    st['mz_left'] = st['mz_sql'] == 'ours' or st['mz_oldline'] == 'ours'
    rep.info('merit zone: init.txt line %s | left over from v0.1.22-v0.1.35: vc_merit_zone.sql %s, its init.txt line %s'
             % (st['mz_line'], *({'absent': 'no', 'ours': 'yes (UPGRADE takes it out)', 'other': 'DIFFERENT'}[s]
                                 for s in (st['mz_sql'], st['mz_oldline']))))
    if mz_stock_ok(env):
        rep.ok('the server describes instances by zone and name (v0.5.9 or newer)')
    else:
        rep.bad('this Curio version needs server v0.5.9 or newer (%s missing or different); older servers: Curio v0.1.35'
                % MZ_STOCK.replace('/', '\\'))
    if st['mz_db'] != 'empty':
        rep.bad('the database still has an instance 6650 (instance_list): this is an older server, use Curio v0.1.35')
    if st['mz_sql'] == 'other':
        rep.bad('a different vc_merit_zone.sql is already there')
    if 'other' in (st['mz_line'], st['mz_oldline']):
        rep.bad('init.txt lists a merit zone line of Curio more than once')
    if st['whistle'] in ('changed', 'missing'):
        rep.bad('forever_whistle.py is not the v0.4.23 file this installer knows (needed for the PLAY hook)')
    st['play'] = play_state2(env)
    if st['play'] == 'other':
        rep.bad('curio_growth\\ folder holds files this installer did not write')
    st['era_on'] = era_present(env)
    if st['era_on']:
        st['era_plan'] = H.era_plan(env)
        eold = v1_wanted(lambda: H.era_plan(env))
        st['era'] = {'empty': 0, 'ours': 0, 'old': 0, 'other': 0}
        for key, recs in st['era_plan'].items():
            for iid, (cur, wanted) in recs.items():
                st['era'][rec_state2(cur, wanted, eold[key][iid], key.split('_')[1])] += 1
        rep.info('Era-DATs armor records (22): empty %(empty)d, installed %(ours)d, previous version %(old)d, '
                 'other %(other)d' % st['era'])
        if st['era']['other']:
            rep.bad('Era-DATs armor slots hold something else')
    else:
        st['era'] = None
        rep.info('era files not installed in this game: no era base needed')
    lev_absent = (counts == {'empty': 60, 'ours': 0, 'old': 0, 'other': 0} and st['db'] == 'empty' and st['sql'] == 'absent'
                  and st['init'] == 'absent' and st['whistle'] == 'original' and st['play'] == 'absent'
                  and st['mz_db'] == 'empty' and st['mz_sql'] == st['mz_oldline'] == st['mz_line'] == 'absent'
                  and (not st['era_on'] or st['era']['ours'] + st['era']['old'] == 0))
    lev_done = (counts == {'empty': 0, 'ours': 60, 'old': 0, 'other': 0} and st['db'] == 'ours' and st['sql'] == 'ours'
                and st['init'] == 'ours' and st['whistle'] == 'hooked' and st['play'] == 'ours'
                and (not st['era_on'] or st['era'] == {'empty': 0, 'ours': 22, 'old': 0, 'other': 0}))
    curio_done = (all(s == 'ours' for s in st['curio'].values()) and st['cache'] == 'ours' and st['mz_line'] == 'ours'
                  and not st['mz_left'])
    st['old'] = (counts['old'] or st['db'] == 'old' or st['sql'] == 'old' or st['play'] == 'old'
                 or (st['era_on'] and st['era']['old']) or any(s == 'old' for s in st['curio'].values())
                 or st['mz_left'])
    st['kind'] = ('fresh' if lev_absent else 'installed' if (lev_done and curio_done) else
                  'old' if st['old'] else 'mixed')
    return st


# ------------------------------------------------------------------------------------------------- commands
def old_parts(st):
    parts = []
    if any(s == 'old' for s in st['curio'].values()):
        parts.append('Curio files')
    if st['mz_left']:
        parts.append('merit zone database file')
    if (st['client']['old'] or st['db'] == 'old' or st['sql'] == 'old' or st['play'] == 'old'
            or (st['era_on'] and st['era']['old'])):
        parts.append('Leveling Equipment stats')
    return ' and '.join(parts) or 'none'


def confirm(phrase, answer):
    if answer != phrase:
        raise G.Stop('Confirmation not typed. Nothing was changed.')


def cmd_scan(env, answer=None):
    rep = Report('SCAN'); st = survey(env, rep)
    if rep.fail:
        rep.save('SCAN RESULT: NOT READY - see the FAIL lines. Nothing was changed.'); return 1
    if st['kind'] == 'installed':
        rep.save('SCAN RESULT: ALREADY INSTALLED (Curio Merchant Complete). Nothing was changed.'); return 0
    if st['kind'] == 'fresh':
        rep.save('SCAN RESULT: READY TO INSTALL. Nothing was changed.'); return 0
    if st['kind'] == 'old':
        rep.save('SCAN RESULT: UPGRADE AVAILABLE - parts are the previous version (%s): press UPGRADE. Nothing was '
                 'changed.' % old_parts(st)); return 0
    rep.save('SCAN RESULT: NEEDS REPAIR - some parts are missing (a game update removes them): press REPAIR. '
             'Nothing was changed.'); return 1


def cmd_install(env, answer=None):
    rep = Report('INSTALL'); st = survey(env, rep)
    if rep.fail or st['kind'] != 'fresh':
        rep.save('INSTALL RESULT: NOT STARTED - SCAN must say READY TO INSTALL. Nothing was changed.'); return 1
    try:
        confirm(INSTALL_PHRASE, answer)
    except G.Stop as ex:
        rep.save('INSTALL RESULT: NOT STARTED - %s' % ex); return 1
    rc, bdir = apply_pieces(env, st, rep, 'install', set(PIECES) - {'mzclean'})
    if rc:
        return rc
    st2 = survey(env, Report('CHECK', echo=False))
    if st2['kind'] != 'installed':
        rep.save('INSTALL RESULT: WRITTEN BUT CHECK FAILED - run VERIFY; ROLLBACK if it fails. Backup: %s' % bdir); return 1
    rep.save('INSTALL RESULT: SUCCESS. Backup: %s\nNext: CLOSE the launcher completely and open it again (it keeps the forever_whistle.py it loaded earlier in memory until then), start the world server and press PLAY. In game: /addon load curiomerchant (or /addon reload '
             'curiomerchant) and /curio.' % bdir)
    return 0


PLAY_RELS = [H.PLAY_DIR + '/' + n for n in H.PLAY_FILES]
PIECES = ('db', 'sql', 'init', 'client', 'curio', 'cache', 'play', 'era', 'hook', 'mzclean', 'mzline')


def missing_pieces(st):
    """What REPAIR has to put back: the pieces that are not there (a game update replaces init.txt, the database
    and the launcher's files)."""
    need = set()
    if st['db'] in ('empty', 'old'): need.add('db')
    if st['sql'] in ('absent', 'old'): need.add('sql')
    if st['init'] == 'absent': need.add('init')
    if st['client']['empty'] or st['client']['old']: need.add('client')
    if any(s != 'ours' for s in st['curio'].values()): need.add('curio')
    if st['cache'] != 'ours': need.add('cache')
    if st['play'] in ('absent', 'old'): need.add('play')
    if st['era_on'] and (st['era']['empty'] or st['era']['old']): need.add('era')
    if st['whistle'] == 'original': need.add('hook')
    if st['mz_left']: need.add('mzclean')
    if st['mz_line'] == 'absent': need.add('mzline')
    return need


def apply_pieces(env, st, rep, kind, need):
    """Backs up, then writes the pieces in need (all of them for INSTALL, the missing ones for REPAIR); a failure is
    undone. Returns (rc, backup folder)."""
    word = kind.upper()
    stamp = datetime.datetime.now().strftime('%Y%m%d-%H%M%S'); bdir = env.p(BACKUP_DIR) / stamp; n = 1
    while bdir.exists():
        n += 1; bdir = env.p(BACKUP_DIR) / ('%s-%d' % (stamp, n))
    (bdir / 'files').mkdir(parents=True); (bdir / 'records').mkdir(); (bdir / 'era').mkdir()
    man = {'version': VERSION, 'kind': kind, 'done': [], 'files': {}, 'era_on': st['era_on']}

    def save():
        (bdir / 'manifest.json').write_text(json.dumps(man, indent=1), encoding='utf-8')

    def keep(rel):   # back up a file before it is replaced (or note that it did not exist)
        p = env.p(rel)
        if p.is_file():
            dst = bdir / 'files' / rel; dst.parent.mkdir(parents=True, exist_ok=True); shutil.copy2(p, dst)
            man['files'][rel] = {'had': sha(p.read_bytes())}
        else:
            man['files'][rel] = {'had': None}

    def wrote(rel):
        man['files'][rel]['wrote'] = sha(env.p(rel).read_bytes()); save()

    def step(name):
        if name in need:
            man['done'].append(name); save(); return True
        return False

    for key, recs in st['plan'].items():
        for iid, (cur, _) in recs.items():
            (bdir / 'records' / ('%s-%d.bin' % (key, iid))).write_bytes(cur)
    if st['era_on']:
        for key, recs in st['era_plan'].items():
            for iid, (cur, _) in recs.items():
                (bdir / 'era' / ('%s-%d.bin' % (key, iid))).write_bytes(cur)
    for rel in [r for r, _ in CURIO_FILES] + [CACHE, G.INIT_REL, H.WHISTLE, G.SQL_REL, MZ_SQL_REL] + PLAY_RELS:
        keep(rel)
    if 'db' in need and st['db'] == 'old':
        man['db_before'] = {t_: [list(r) for r in rows] for t_, rows in st['db_rows'].items()}
    save(); rep.ok('backups written: %s' % bdir)
    try:
        if step('db'):
            conn = env.connect()
            try:
                G.db_apply(conn.cursor())
                if G.db_state(conn.cursor())[0] != 'ours':
                    raise G.Stop('database rows read back differently')
            finally:
                conn.close()
            rep.ok('database: rows for the 30 Leveling Equipment items')
        if step('sql'):
            G.atomic_write(env.p(G.SQL_REL), payload('server/modules/custom/sql/vc_growth_gear.sql')); wrote(G.SQL_REL)
            rep.ok('server: vc_growth_gear.sql')
        if step('init'):
            old = env.p(G.INIT_REL).read_bytes()
            G.atomic_write(env.p(G.INIT_REL), G.init_add(G.init_text(env)).encode('utf-8'), sha(old)); wrote(G.INIT_REL)
            rep.ok('server: init.txt line for vc_growth_gear.sql')
        if step('client'):
            ch = {k: {i: r for i, r in recs.items() if r[0] != r[1]} for k, recs in st['plan'].items()}
            G.write_records(env, {k: v for k, v in ch.items() if v})
            rep.ok('game: %d item records' % sum(len(v) for v in ch.values()))
        if step('curio'):
            for rel, prel in CURIO_FILES:
                env.p(rel).parent.mkdir(parents=True, exist_ok=True)
                G.atomic_write(env.p(rel), payload(prel)); wrote(rel)
            rep.ok('Curio Merchant: server modules vc_curio 0.1.15 + vc_field_manual 0.1.0 + vc_merit_camps 0.1.2 + vc_merit_zone 0.1.6 (and its '
                   'instance script), addon 0.1.35 (curiomerchant.lua, catalog.lua, junk.lua, desk.lua, desk_open.lua, fieldmanual.lua, menu.lua, paint.lua, '
                   'Cinzel font, 22 job paintings)')
        if step('cache'):
            c = env.p(CACHE)
            if st['cache'] == 'plain':
                G.atomic_write(c, G.cache_new(c.read_bytes()), sha(c.read_bytes()))
            else:
                G.atomic_write(c, payload('client/addons/curiomerchant/catalog_data.txt'))
            wrote(CACHE); rep.ok('catalog_data.txt: Leveling Equipment rows in place')
        if step('play'):
            d = env.p(H.PLAY_DIR); d.mkdir(exist_ok=True)
            for n_ in H.PLAY_FILES:
                G.atomic_write(d / n_, H.play_payload(n_)); wrote(H.PLAY_DIR + '/' + n_)
            rep.ok('curio_growth\\ written')
        if st['era_on'] and step('era'):
            ch = {k: {i: r for i, r in recs.items() if r[0] != r[1]} for k, recs in st['era_plan'].items()}
            H.write_era(env, {k: v for k, v in ch.items() if v})
            rep.ok('Era-DATs: armor records')
        if step('mzclean'):
            man['mz_oldline'] = st['mz_oldline']; save()
            if st['mz_oldline'] == 'ours':
                mz_init_write(env, mz_init_remove, OLD_LINE); wrote(G.INIT_REL)
            if st['mz_sql'] == 'ours':
                env.p(MZ_SQL_REL).unlink()
            rep.ok('server: old vc_merit_zone.sql and its init.txt line taken out (the server has no instance_list any more)')
        if step('mzline'):
            mz_init_write(env, mz_init_add, NEW_LINE); wrote(G.INIT_REL)
            rep.ok('server: init.txt line for the merit zone (curiomerchant/data)')
        if step('hook'):
            orig = env.p(H.WHISTLE).read_bytes()
            G.atomic_write(env.p(H.WHISTLE), H.hooked(orig, env), H.WHISTLE_HASH); wrote(H.WHISTLE)
            rep.ok('forever_whistle.py: PLAY hook added')
        man['done'].append('complete'); save()
    except BaseException as ex:
        rep.bad('%s stopped: %s' % (kind, ex))
        try:
            undo(env, bdir, man, rep)
            man['rolled_back'] = 'undone right after the failure'; save()
            rep.save('%s RESULT: FAILED AND UNDONE - everything is as before. Backup kept: %s' % (word, bdir))
        except BaseException as ex2:
            rep.bad('undo stopped: %s' % ex2)
            rep.save('%s RESULT: FAILED - PARTLY DONE. Do not press PLAY; run ROLLBACK. Backup: %s' % (word, bdir))
        return 1, bdir
    return 0, bdir


def cmd_repair(env, answer=None):
    rep = Report('REPAIR'); st = survey(env, rep)
    if st['kind'] == 'installed' and not rep.fail:
        rep.save('REPAIR RESULT: NOTHING TO DO - everything is installed and matching. Nothing was changed.'); return 0
    if st['kind'] == 'fresh':
        rep.save('REPAIR RESULT: NOT STARTED - not installed here; use INSTALL. Nothing was changed.'); return 1
    if st['kind'] == 'old':
        rep.save('REPAIR RESULT: NOT STARTED - the previous version is installed: press UPGRADE (it also puts back '
                 'anything missing). Nothing was changed.'); return 1
    if rep.fail:
        rep.save('REPAIR RESULT: NOT STARTED - see the FAIL lines. Nothing was changed.'); return 1
    need = missing_pieces(st)
    rep.info('to put back: ' + ', '.join(p for p in PIECES if p in need))
    try:
        confirm(REPAIR_PHRASE, answer)
    except G.Stop as ex:
        rep.save('REPAIR RESULT: NOT STARTED - %s' % ex); return 1
    rc, bdir = apply_pieces(env, st, rep, 'repair', need)
    if rc:
        return rc
    st2 = survey(env, Report('CHECK', echo=False))
    if st2['kind'] != 'installed':
        rep.save('REPAIR RESULT: WRITTEN BUT CHECK FAILED - run VERIFY. Backup: %s' % bdir); return 1
    rep.save('REPAIR RESULT: SUCCESS - everything is back. Backup: %s\nNext: CLOSE the launcher completely and open it again (it keeps the forever_whistle.py it loaded earlier in memory until then), start the world server and press PLAY.' % bdir)
    return 0


def cmd_upgrade(env, answer=None):
    rep = Report('UPGRADE'); st = survey(env, rep)
    if st['kind'] == 'installed' and not rep.fail:
        rep.save('UPGRADE RESULT: NOTHING TO DO - v%s is already installed. Nothing was changed.' % VERSION)
        return 0
    if st['kind'] != 'old':
        rep.save('UPGRADE RESULT: NOT STARTED - no previous version found here (SCAN says what to do). Nothing was '
                 'changed.'); return 1
    if rep.fail:
        rep.save('UPGRADE RESULT: NOT STARTED - see the FAIL lines. Nothing was changed.'); return 1
    need = missing_pieces(st)
    rep.info('to change: ' + ', '.join(p for p in PIECES if p in need))
    try:
        confirm(UPGRADE_PHRASE, answer)
    except G.Stop as ex:
        rep.save('UPGRADE RESULT: NOT STARTED - %s' % ex); return 1
    rc, bdir = apply_pieces(env, st, rep, 'upgrade', need)
    if rc:
        return rc
    st2 = survey(env, Report('CHECK', echo=False))
    if st2['kind'] != 'installed':
        rep.save('UPGRADE RESULT: WRITTEN BUT CHECK FAILED - run VERIFY. Backup: %s' % bdir); return 1
    rep.save('UPGRADE RESULT: SUCCESS - updated to v%s: %s (items in bags change too). In game: /addon reload '
             'curiomerchant. ' % (VERSION, old_parts(st)) + 
             'Backup: %s\n%s' % (bdir, NEXT_STEP))
    return 0


NEXT_STEP = ('Next: CLOSE the launcher completely and open it again (it keeps the forever_whistle.py it loaded earlier '
             'in memory until then), start the world server and press PLAY.')


def db_restore(cur, rows):
    G.db_delete(cur)
    for t_ in ('item_basic', 'item_equipment', 'item_weapon', 'item_mods', 'item_latents'):
        if rows.get(t_):
            cols = ','.join('`%s`' % c for c in S.COLUMNS[t_])
            vals = ','.join('(' + ','.join(S.sql_value(v) for v in r) + ')' for r in rows[t_])
            cur.execute('INSERT INTO `%s` (%s) VALUES %s' % (t_, cols, vals))


def undo(env, bdir, man, rep):
    done = man.get('done', [])
    files = man.get('files', {})

    def restore(rel, allow_other=None):
        info = files.get(rel)
        if not info:
            return
        p = env.p(rel)
        cur = sha(p.read_bytes()) if p.is_file() else None
        if cur == info['had']:
            return
        if cur is not None and cur != info.get('wrote'):
            if allow_other:
                allow_other(p); return
            raise G.Stop('%s was changed after install; left in place (backup: %s)' % (rel, bdir))
        if info['had'] is None:
            if p.exists():
                p.unlink()
        else:
            G.atomic_write(p, (bdir / 'files' / rel).read_bytes(), cur)

    if 'mzline' in done:
        if mz_init_state(env, NEW_LINE) == 'ours':
            mz_init_write(env, mz_init_remove, NEW_LINE)
        rep.ok('init.txt: merit zone line (curiomerchant/data) removed')
    if 'mzclean' in done:
        restore(MZ_SQL_REL)
        if man.get('mz_oldline') == 'ours' and mz_init_state(env, OLD_LINE) == 'absent':
            mz_init_write(env, mz_init_add, OLD_LINE)
        rep.ok('vc_merit_zone.sql and its init.txt line as before')
    if 'mzinit' in done:   # (mzinit, mzsql, mzdb: backups of v0.1.22-v0.1.35)
        if mz_init_state(env, OLD_LINE) == 'ours':
            mz_init_write(env, mz_init_remove, OLD_LINE)
        rep.ok('init.txt: old merit zone line removed')
    if 'mzsql' in done:
        restore(MZ_SQL_REL); rep.ok('vc_merit_zone.sql removed')
    if 'mzdb' in done:
        conn = env.connect()
        try:
            cur = conn.cursor()
            s = mz_db_state(cur)
            if s == 'other':
                raise G.Stop('instance row 6650 was changed by something else; left in place')
            if s == 'ours':
                cur.execute('DELETE FROM instance_list WHERE instanceid = %d' % MZ_ID)
                if mz_db_state(cur) != 'empty':
                    raise G.Stop('instance row 6650 still there after delete')
        finally:
            conn.close()
        rep.ok('database: instance row 6650 removed')
    if 'hook' in done:
        def unhook(p):
            raw = p.read_bytes()
            if H.HOOK_BEGIN.encode() not in raw:
                rep.info('forever_whistle.py was replaced since install (launcher update); no hook in it')
                return
            nl = b'\r\n' if b'\r\n' in raw else b'\n'
            block = H.HOOK.encode('utf-8').replace(b'\n', nl)
            if not raw.endswith(block):
                raise G.Stop('forever_whistle.py changed and the hook is not recognisable; left in place')
            G.atomic_write(p, raw[:-len(block)].rstrip(b'\r\n') + nl, sha(raw))
        p = env.p(H.WHISTLE)
        if p.is_file() and H.HOOK_BEGIN.encode() in p.read_bytes():
            unhook(p)
        rep.ok('forever_whistle.py: no hook')
    if 'era' in done:
        ep = H.era_plan(env); ch = {}; eold = v1_wanted(lambda: H.era_plan(env))
        for key, recs in ep.items():
            for iid, (cur, wanted) in recs.items():
                orig = (bdir / 'era' / ('%s-%d.bin' % (key, iid))).read_bytes()
                if cur == orig:
                    continue
                if cur not in (wanted, eold[key][iid]):
                    raise G.Stop('Era-DATs record %s %d changed by something else; left in place' % (key, iid))
                ch.setdefault(key, {})[iid] = (cur, orig)
        if ch:
            H.write_era(env, ch)
        rep.ok('Era-DATs: armor records as before')
    if 'play' in done and env.p(H.PLAY_DIR).exists():
        d = env.p(H.PLAY_DIR)
        for n_ in H.PLAY_FILES:
            rel = H.PLAY_DIR + '/' + n_
            if rel in files:
                restore(rel)
            else:            # an install by v0.1.12-v0.1.14 (no file entry): it wrote the file, nothing was there before
                f = d / n_
                if f.exists():
                    if f.read_bytes() not in (H.play_payload(n_), play_bytes_v1(n_)):
                        raise G.Stop('%s was changed; left in place' % f)
                    f.unlink()
        if not any((d / n_).exists() for n_ in H.PLAY_FILES):
            (d / 'play_status.json').unlink(missing_ok=True)
            if (d / '__pycache__').is_dir():
                shutil.rmtree(d / '__pycache__')
            if not any(d.iterdir()):
                d.rmdir()
            rep.ok('curio_growth\\ removed')
        else:
            rep.ok('curio_growth\\ as before')
    if 'cache' in done:
        def recache(p):   # Curio re-saved it: keep it, drop only the Leveling Equipment rows
            raw = p.read_bytes(); rows = [r for r in G.cache_decode(raw) if r[0] != S.CURIO_CATEGORY]
            G.atomic_write(p, ('VCCAT1 %d\n' % len(rows) + ''.join('%d,%d,%d\n' % r for r in rows)).encode('ascii'),
                           sha(raw))
        restore(CACHE, recache); rep.ok('catalog_data.txt as before')
    if 'curio' in done:
        for rel, _ in reversed(CURIO_FILES):
            restore(rel)
        for d in PAINT_DIRS:   # v0.1.34: the folders the Painted gold files came in, once empty
            pd = env.p(d)
            if pd.is_dir() and not any(pd.iterdir()):
                pd.rmdir()
        mz_dirs_clean(env)
        rep.ok('Curio Merchant files as before (removed, or the earlier version put back)')
    if 'client' in done:
        plan = G.client_plan(env); ch = {}; cold = v1_wanted(lambda: G.client_plan(env))
        for key, recs in plan.items():
            for iid, (cur, wanted) in recs.items():
                orig = (bdir / 'records' / ('%s-%d.bin' % (key, iid))).read_bytes()
                if cur == orig:
                    continue
                if cur not in (wanted, cold[key][iid]):
                    raise G.Stop('game record %s %d changed by something else; left in place' % (key, iid))
                ch.setdefault(key, {})[iid] = (cur, orig)
        if ch:
            G.write_records(env, ch)
        rep.ok('game item records as before')
    if 'init' in done:
        def deinit(p):
            raw = p.read_bytes()
            G.atomic_write(p, G.init_remove(G.init_text(env)).encode('utf-8'), sha(raw))
        if G.init_state(env) == 'ours':
            deinit(env.p(G.INIT_REL))
        rep.ok('init.txt: line removed')
    if 'sql' in done:
        restore(G.SQL_REL); rep.ok('vc_growth_gear.sql removed')
    if 'db' in done:
        conn = env.connect()
        try:
            cur = conn.cursor()
            s, rows = G.db_state(cur)
            if s == 'other' and not {r[2] for r in rows['item_basic']} <= {it['key'] for it in S.ITEMS}:
                raise G.Stop('database rows for the 30 items were changed by something else; left in place')
            before = man.get('db_before')
            if before:
                db_restore(cur, before)
                if G.db_current(cur) != {t_: sorted(tuple(r) for r in v) for t_, v in before.items()}:
                    raise G.Stop('previous database rows read back differently')
            else:
                G.db_delete(cur)
                if G.db_state(cur)[0] != 'empty':
                    raise G.Stop('database rows still there after delete')
        finally:
            conn.close()
        rep.ok('database rows as before' if man.get('db_before') else 'database rows removed')


def latest(env):
    b = env.p(BACKUP_DIR)
    for m in (sorted(b.glob('*/manifest.json'), reverse=True) if b.exists() else []):
        try:
            j = json.loads(m.read_text(encoding='utf-8'))
            if j.get('kind', 'install') in ('install', 'upgrade') and not j.get('rolled_back'):
                return m.parent
        except ValueError:
            continue
    return None


def cmd_verify(env, answer=None):
    rep = Report('VERIFY'); st = survey(env, rep)
    ps = env.p(H.PLAY_DIR) / 'play_status.json'
    if ps.is_file():
        try:
            j = json.loads(ps.read_text(encoding='utf-8'))
            rep.info('last PLAY re-add: %s at %s (put back %s)' % (j.get('result'), j.get('time'), j.get('added')))
        except ValueError:
            pass
    if st['kind'] == 'installed' and not rep.fail:
        rep.save('VERIFY RESULT: INSTALLED AND MATCHING (Curio Merchant Complete).'); return 0
    if st['kind'] == 'mixed' and not rep.fail:
        rep.save('VERIFY RESULT: NEEDS REPAIR - a game update removed some parts: press REPAIR.'); return 1
    if st['kind'] == 'fresh':
        rep.save('VERIFY RESULT: NOT INSTALLED - run SCAN, then INSTALL.'); return 1
    if st['kind'] == 'old' and not rep.fail:
        rep.save('VERIFY RESULT: PREVIOUS VERSION INSTALLED - press UPGRADE for the stronger stats.'); return 1
    rep.save('VERIFY RESULT: MISMATCH - see the lines above; ROLLBACK puts everything back.'); return 1


def cmd_rollback(env, answer=None):
    rep = Report('ROLLBACK'); st = survey(env, rep)
    if st['running']:
        rep.save('ROLLBACK RESULT: NOT STARTED - close FFXI and stop the world server. Nothing was changed.'); return 1
    bdir = latest(env)
    if not bdir:
        if st['kind'] != 'fresh':
            rep.save('ROLLBACK RESULT: NOT STARTED - this was installed with the separate Curio kits (no install backup '
                     'from this installer): use their ROLLBACK. Nothing was changed.')
            return 1
        rep.save('ROLLBACK RESULT: NOTHING TO DO - this installer has not installed anything here. Nothing was changed.')
        return 0
    man = json.loads((bdir / 'manifest.json').read_text(encoding='utf-8'))
    upgrade = man.get('kind') == 'upgrade'
    if st.get('holders') and not upgrade:
        for h in st['holders']:
            rep.bad('still held: ' + h)
        rep.save('ROLLBACK RESULT: NOT STARTED - drop or sell every Leveling Equipment item first. Nothing was changed.')
        return 1
    rep.info('backup: %s' % bdir)
    try:
        confirm(ROLLBACK_PHRASE, answer)
    except G.Stop as ex:
        rep.save('ROLLBACK RESULT: NOT STARTED - %s' % ex); return 1
    try:
        undo(env, bdir, man, rep)
    except BaseException as ex:
        rep.bad(str(ex)); rep.save('ROLLBACK RESULT: STOPPED - see the FAIL line.'); return 1
    man['rolled_back'] = datetime.datetime.now().isoformat(timespec='seconds')
    (bdir / 'manifest.json').write_text(json.dumps(man, indent=1), encoding='utf-8')
    if upgrade:
        rep.save('ROLLBACK RESULT: SUCCESS - the previous version is back (UPGRADE undone: previous stats and window). '
                 'ROLLBACK once more removes the install too.')
    else:
        rep.save('ROLLBACK RESULT: SUCCESS - everything this installer changed is as it was before.')
    return 0


# ------------------------------------------------------------------------------------------------- REMOVE (v0.1.24)
def empty_record(env, key, iid, lang):
    """The record as it was before Curio used the slot: from a backup made before an install (any Curio installer),
    else a free slot next to it in the same table with its item number changed. None if neither is found."""
    def ok(raw):
        return (len(raw) == G.SIZE and G.rec_state(raw, None, lang) == 'empty'
                and struct.unpack_from('<I', raw.translate(G.DEC))[0] == iid)
    for base in (BACKUP_DIR, G.BACKUP_DIR, H.BACKUP_DIR):
        b = env.p(base)
        if b.exists():
            for sub in ('records', 'era'):
                for f in sorted(b.glob('*/%s/%s-%d.bin' % (sub, key, iid))):
                    raw = f.read_bytes()
                    if ok(raw):
                        return raw
    path, first = G.table_path(env, key)
    data = path.read_bytes(); count = len(data) // G.SIZE
    for d in range(1, 600):
        for j in (iid + d, iid - d):
            if first <= j < first + count and j not in S.IDS:
                raw = data[(j - first) * G.SIZE:(j - first + 1) * G.SIZE]
                if G.rec_state(raw, None, lang) == 'empty':
                    dec = bytearray(raw.translate(G.DEC)); struct.pack_into('<I', dec, 0, iid)
                    new = bytes(dec).translate(G.ENC)
                    if ok(new):
                        return new
    return None


def cmd_remove(env, answer=None):
    """Takes out everything Curio Merchant Complete adds, whatever versions were installed before: the addon folder,
    the server modules and instance script, its init.txt lines and SQL files, its database rows (30 items, instance
    6650), the PLAY hook, curio_growth\\ and the 30 item records (put back empty). Backup first; a failure is undone."""
    rep = Report('REMOVE'); st = survey(env, rep)
    if st['running']:
        rep.save('REMOVE RESULT: NOT STARTED - close FFXI and stop the world server. Nothing was changed.'); return 1
    addon = env.p(ADDON_DIR)
    present = (st['kind'] != 'fresh' or addon.exists() or any(s != 'absent' for s in st['curio'].values()))
    if not present:
        rep.save('REMOVE RESULT: NOTHING TO DO - Curio Merchant is not installed here. Nothing was changed.'); return 0
    if st.get('holders'):
        for h in st['holders']:
            rep.bad('still held: ' + h)
        rep.save('REMOVE RESULT: NOT STARTED - sell or drop every Leveling Equipment item first (characters still have '
                 'them; removing their database rows would break those items). Nothing was changed.')
        return 1
    if st['db'] == 'other' or st['mz_db'] == 'other':
        rep.save('REMOVE RESULT: NOT STARTED - the database rows for items 22400-22418 / 24400-24410 or instance 6650 '
                 'are not Curio\'s; left alone. Nothing was changed.')
        return 1
    # the empty records to put back, found before anything is changed
    plan = st['plan']; old = v1_wanted(lambda: G.client_plan(env)); rec_new = {}
    for key, recs in plan.items():
        for iid, (cur, wanted) in recs.items():
            s = rec_state2(cur, wanted, old[key][iid], key.split('_')[1])
            if s in ('ours', 'old'):
                e = empty_record(env, key, iid, key.split('_')[1])
                if e is None:
                    rep.save('REMOVE RESULT: NOT STARTED - no empty record found to put back for item %d (%s). Nothing '
                             'was changed.' % (iid, key)); return 1
                rec_new.setdefault(key, {})[iid] = (cur, e)
    era_new = {}
    if st['era_on']:
        eold = v1_wanted(lambda: H.era_plan(env))
        for key, recs in st['era_plan'].items():
            for iid, (cur, wanted) in recs.items():
                if rec_state2(cur, wanted, eold[key][iid], key.split('_')[1]) in ('ours', 'old'):
                    e = empty_record(env, key, iid, key.split('_')[1])
                    if e is None:
                        rep.save('REMOVE RESULT: NOT STARTED - no empty record found for Era-DATs item %d. Nothing was '
                                 'changed.' % iid); return 1
                    era_new.setdefault(key, {})[iid] = (cur, e)
    if st['whistle'] == 'hooked-changed':
        rep.info('forever_whistle.py: the hook is there but the rest of the file changed; only the hook is taken out')
    try:
        confirm(REMOVE_PHRASE, answer)
    except G.Stop as ex:
        rep.save('REMOVE RESULT: NOT STARTED - %s' % ex); return 1

    stamp = datetime.datetime.now().strftime('%Y%m%d-%H%M%S'); bdir = env.p(BACKUP_DIR) / ('remove-' + stamp)
    (bdir / 'files').mkdir(parents=True); (bdir / 'records').mkdir(); (bdir / 'era').mkdir()
    man = {'version': VERSION, 'kind': 'remove', 'done': [], 'files': {}}

    def save():
        (bdir / 'manifest.json').write_text(json.dumps(man, indent=1), encoding='utf-8')

    rels = ([r for r, _ in CURIO_FILES if not r.startswith(ADDON_DIR + '/')]
            + [G.INIT_REL, H.WHISTLE, G.SQL_REL, MZ_SQL_REL] + PLAY_RELS)
    if addon.exists():
        rels += [ADDON_DIR + '/' + f.relative_to(addon).as_posix() for f in sorted(addon.rglob('*')) if f.is_file()]
    for rel in rels:
        p = env.p(rel)
        if p.is_file():
            dst = bdir / 'files' / rel; dst.parent.mkdir(parents=True, exist_ok=True); shutil.copy2(p, dst)
            man['files'][rel] = {'had': sha(p.read_bytes())}
    for sub, ch in (('records', rec_new), ('era', era_new)):
        for key, recs in ch.items():
            for iid, (cur, _e) in recs.items():
                (bdir / sub / ('%s-%d.bin' % (key, iid))).write_bytes(cur)
    conn = env.connect()
    try:
        man['db_before'] = {t_: [list(r) for r in rows] for t_, rows in G.db_current(conn.cursor()).items()}
    finally:
        conn.close()
    man['mz_before'] = st['mz_db']
    save(); rep.ok('backups written: %s' % bdir)

    def gone(rel):   # a file Curio put there: delete it (it is in the backup)
        p = env.p(rel)
        if p.is_file():
            p.unlink(); man['files'].setdefault(rel, {})['now'] = None; save()

    try:
        man['done'].append('hook'); save()
        p = env.p(H.WHISTLE)
        if p.is_file() and H.HOOK_BEGIN.encode() in p.read_bytes():
            raw = p.read_bytes(); nl = b'\r\n' if b'\r\n' in raw else b'\n'
            block = H.HOOK.encode('utf-8').replace(b'\n', nl)
            if not raw.endswith(block):
                raise G.Stop('forever_whistle.py: the hook is not recognisable; left in place')
            G.atomic_write(p, raw[:-len(block)].rstrip(b'\r\n') + nl, sha(raw))
            rep.ok('forever_whistle.py: PLAY hook taken out')
        man['done'].append('play'); save()
        d = env.p(H.PLAY_DIR)
        if d.exists():
            if st['play'] == 'other':
                rep.info('curio_growth\\ holds files Curio did not write: left in place')
            else:
                shutil.rmtree(d); rep.ok('curio_growth\\ removed')
        man['done'].append('records'); save()
        if rec_new:
            G.write_records(env, rec_new); rep.ok('game: %d item records put back empty' % sum(len(v) for v in rec_new.values()))
        man['done'].append('era'); save()
        if era_new:
            H.write_era(env, era_new); rep.ok('Era-DATs: %d armor records put back empty' % sum(len(v) for v in era_new.values()))
        man['done'].append('files'); save()
        for rel, _ in CURIO_FILES:
            if not rel.startswith(ADDON_DIR + '/'):
                gone(rel)
        for rel in (G.SQL_REL, MZ_SQL_REL):
            gone(rel)
        mz_dirs_clean(env)
        if addon.exists():
            shutil.rmtree(addon)
        rep.ok('Curio Merchant files removed (addon folder, server modules, instance script, SQL files)')
        man['done'].append('init'); save()
        text = G.init_text(env)
        new = text
        for pair in (NEW_LINE, OLD_LINE):
            if mz_init_state(env, pair) == 'ours':
                new = mz_init_remove(new, pair)
        if G.INIT_LINE in new:
            new = G.init_remove(new)
        if new != text:
            raw = env.p(G.INIT_REL).read_bytes()
            G.atomic_write(env.p(G.INIT_REL), new.encode('utf-8'), sha(raw)); rep.ok('init.txt: Curio lines removed')
        man['done'].append('db'); save()
        conn = env.connect()
        try:
            cur = conn.cursor()
            G.db_delete(cur)
            if st['mz_db'] == 'ours':
                cur.execute('DELETE FROM instance_list WHERE instanceid = %d' % MZ_ID)
            if G.db_state(cur)[0] != 'empty' or mz_db_state(cur) != 'empty':
                raise G.Stop('database rows still there after delete')
        finally:
            conn.close()
        rep.ok('database: rows for the 30 items and instance 6650 removed')
        man['done'].append('complete'); save()
    except BaseException as ex:
        rep.bad('REMOVE stopped: %s' % ex)
        try:
            remove_undo(env, bdir, man, rec_new, era_new)
            man['rolled_back'] = 'undone right after the failure'; save()
            rep.save('REMOVE RESULT: FAILED AND UNDONE - everything is as before. Backup kept: %s' % bdir)
        except BaseException as ex2:
            rep.bad('undo stopped: %s' % ex2)
            rep.save('REMOVE RESULT: FAILED - PARTLY DONE. Do not press PLAY. Backup: %s' % bdir)
        return 1
    # the install/upgrade backups are now history: ROLLBACK must not put Curio back half
    b = env.p(BACKUP_DIR)
    for m in sorted(b.glob('*/manifest.json')):
        try:
            j = json.loads(m.read_text(encoding='utf-8'))
        except ValueError:
            continue
        if j.get('kind', 'install') in ('install', 'upgrade') and not j.get('rolled_back'):
            j['rolled_back'] = 'superseded by REMOVE ' + stamp
            m.write_text(json.dumps(j, indent=1), encoding='utf-8')
    st2 = survey(env, Report('CHECK', echo=False))
    if st2['kind'] != 'fresh' or env.p(ADDON_DIR).exists() or any(s != 'absent' for s in st2['curio'].values()):
        rep.save('REMOVE RESULT: DONE BUT CHECK FAILED - run SCAN. Backup: %s' % bdir); return 1
    rep.save('REMOVE RESULT: SUCCESS - Curio Merchant is removed (everything it added). Backup: %s\n'
             'Next: CLOSE the launcher completely and open it again. If the launcher still loads curiomerchant at start, '
             'turn it off in the launcher\'s add-on list. Your Curio settings in Ashita\\config\\addons\\curiomerchant are '
             'kept for a later reinstall.' % bdir)
    return 0


def remove_undo(env, bdir, man, rec_new, era_new):
    """Puts back what a failed REMOVE already changed, from its backup."""
    done = man.get('done', [])
    for rel, info in man.get('files', {}).items():
        src = bdir / 'files' / rel; p = env.p(rel)
        if info.get('had') and src.is_file() and (not p.is_file() or sha(p.read_bytes()) != info['had']):
            p.parent.mkdir(parents=True, exist_ok=True); shutil.copy2(src, p)
    if 'records' in done:
        back = {}
        for key, recs in rec_new.items():
            path, first = G.table_path(env, key)
            for iid, (orig, e) in recs.items():
                if G.read_rec(path, first, iid) == e:
                    back.setdefault(key, {})[iid] = (e, orig)
        if back:
            G.write_records(env, back)
    if 'era' in done:
        back = {}
        for key, recs in era_new.items():
            p = env.p(H.ERA[key]); first = S.TABLES[key][2]
            for iid, (orig, e) in recs.items():
                if G.read_rec(p, first, iid) == e:
                    back.setdefault(key, {})[iid] = (e, orig)
        if back:
            H.write_era(env, back)
    if 'db' in done:
        conn = env.connect()
        try:
            cur = conn.cursor()
            before = {t_: sorted(tuple(r) for r in v) for t_, v in man['db_before'].items()}
            if any(before.values()) and G.db_current(cur) != before:   # only if the delete got as far as the rows
                db_restore(cur, man['db_before'])
            if man.get('mz_before') == 'ours' and mz_db_state(cur) == 'empty':
                mz_db_apply(cur)
        finally:
            conn.close()


COMMANDS = {'scan': cmd_scan, 'install': cmd_install, 'upgrade': cmd_upgrade, 'repair': cmd_repair, 'verify': cmd_verify, 'rollback': cmd_rollback,
            'remove': cmd_remove}
PHRASES = {'install': INSTALL_PHRASE, 'upgrade': UPGRADE_PHRASE, 'repair': REPAIR_PHRASE, 'rollback': ROLLBACK_PHRASE,
           'remove': REMOVE_PHRASE}


def run(command, root, answer=None):
    try:
        env = env_for(root)
        return COMMANDS[command](env, answer)
    except G.Stop as ex:
        r = Report(command.upper()); r.bad(str(ex))
        r.save('%s RESULT: STOPPED - %s Nothing was changed.' % (command.upper(), ex))
        return 1
    except Exception as ex:   # never a silent crash in the window
        r = Report(command.upper()); r.bad('%s: %s' % (type(ex).__name__, ex))
        r.save('%s RESULT: ERROR - keep this report. Nothing after the FAIL line was changed.' % command.upper())
        return 1


# ------------------------------------------------------------------------------------------------- finding the folder
def is_kit(p):
    p = Path(p)
    return (p / 'XI Forever Offline.exe').is_file() and (p / 'config.json').is_file() and (p / 'server' / 'xi_map.exe').is_file()


def find_root():
    cands = []
    if getattr(sys, 'frozen', False):
        cands.append(Path(sys.executable).resolve().parent)
    cands += list(KIT.resolve().parents)
    for c in cands:
        if is_kit(c):
            return c
    for letter in 'CDEFGHIJKLMNOPQRSTUVWXYZ':
        top = Path(letter + ':/')
        if not top.exists():
            continue
        try:
            for d in top.iterdir():
                if d.is_dir() and is_kit(d):
                    return d
        except OSError:
            continue
    return None


# ------------------------------------------------------------------------------------------------- window
def gui():
    import tkinter as tk
    from tkinter import filedialog, messagebox, simpledialog   # (no tkinter.scrolledtext in the launcher's Python)
    win = tk.Tk(); win.title('Curio Merchant v%s Complete - installer' % VERSION); win.geometry('900x620')
    top = tk.Frame(win); top.pack(fill='x', padx=8, pady=6)
    tk.Label(top, text='XI: Forever Offline folder:').pack(side='left')
    found = find_root()
    path = tk.StringVar(value=str(found) if found else '')
    tk.Entry(top, textvariable=path, width=70).pack(side='left', padx=6, fill='x', expand=True)

    def browse():
        d = filedialog.askdirectory(title='Pick the folder that has "XI Forever Offline.exe"')
        if d:
            path.set(d)
    tk.Button(top, text='Browse...', command=browse).pack(side='left')
    info = tk.Label(win, justify='left', anchor='w', text=(
        'Installs Curio Merchant (shop, junk list Auto-Pass/Auto-Drop) and the 30 Leveling Equipment items.\n'
        'Before: close FFXI and STOP the world server in the launcher, but keep the launcher open (it runs the database).\n'
        'Order: SCAN -> INSTALL -> VERIFY. Have the previous version: SCAN -> UPGRADE -> VERIFY.\n'
        'After a game update: SCAN -> REPAIR -> VERIFY.\n'
        'ROLLBACK removes everything it installed. Reports are saved next to this tool.'))
    info.pack(fill='x', padx=8)
    btns = tk.Frame(win); btns.pack(fill='x', padx=8, pady=6)
    box = tk.Frame(win); box.pack(fill='both', expand=True, padx=8, pady=(0, 8))
    bar = tk.Scrollbar(box); bar.pack(side='right', fill='y')
    log = tk.Text(box, font=('Consolas', 9), yscrollcommand=bar.set); log.pack(side='left', fill='both', expand=True)
    bar.config(command=log.yview)

    def out(line):
        log.insert('end', line + '\n'); log.see('end'); win.update()
    SINK[0] = out

    def go(cmd):
        root = path.get().strip()
        if not root or not is_kit(root):
            messagebox.showerror('Folder', 'That is not an XI: Forever Offline folder (no "XI Forever Offline.exe", '
                                 'config.json and server\\xi_map.exe there). Use Browse...'); return
        answer = None
        if cmd in PHRASES:
            if run('scan', root) != 0 and cmd == 'install':   # (REPAIR: SCAN says NEEDS REPAIR, so go on)
                out(''); out('INSTALL not started: SCAN must say READY TO INSTALL.'); return
            answer = simpledialog.askstring(cmd.upper(), 'To %s, type exactly:\n\n%s' % (cmd, PHRASES[cmd]), parent=win)
            if answer is None:
                out('Cancelled. Nothing was changed.'); return
            answer = answer.strip()
        log.delete('1.0', 'end'); out('== %s ==' % cmd.upper())
        rc = run(cmd, root, answer)
        out(''); out('Report saved: %s' % (KIT / ('REPORT_%s.txt' % cmd.upper())))
        if cmd == 'install' and rc == 0:
            messagebox.showinfo('Installed', 'Installed. Run VERIFY, then CLOSE the launcher completely and open it '
                                'again before PLAY.\nIn game: /addon load curiomerchant, then /curio.')
        if cmd in ('repair', 'upgrade') and rc == 0:
            messagebox.showinfo('Done', 'Done. Run VERIFY, then CLOSE the launcher completely and open it '
                                'again before PLAY (it keeps the old forever_whistle.py loaded until then).')
    for c in ('scan', 'install', 'upgrade', 'repair', 'verify', 'rollback', 'remove'):
        tk.Button(btns, text=c.upper(), width=14, command=lambda c=c: go(c)).pack(side='left', padx=4)
    if not found:
        out('Could not find the XI: Forever Offline folder by itself. Use Browse... to pick it.')
    else:
        out('Found: %s - press SCAN.' % found)
    win.mainloop()


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if not argv:
        return gui()
    ap = argparse.ArgumentParser()
    ap.add_argument('command', choices=list(COMMANDS))
    ap.add_argument('--root')
    ap.add_argument('--answer')
    a = ap.parse_args(argv)
    root = a.root or find_root()
    if not root:
        print('STOPPED: XI: Forever Offline folder not found; give --root'); return 1
    return run(a.command, root, a.answer)


if __name__ == '__main__':
    rc = main()
    if rc:
        sys.exit(rc)
