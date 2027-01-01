"""Endgame Zone setup:  egz_setup.py scan|install|verify|rollback|report [--root DIR] [--answer PHRASE]

A level 91 hunting ground on Reisenjima (three camps of 12, three currencies) and the Endgame Warden's shop of Odyssey
gear, for XI Forever Offline. Runs with any Python 3.8+ (no packages), also the launcher's own:  "XI Forever Offline.exe" --run
scan and report only read (scan looks at the database only when it is already running).
verify only reads too; when the database is off it starts the launcher's portable database for its SELECTs and stops it.
install and rollback need the game, the launcher and the server closed, and a phrase (typed, or --answer).
Writes only:
  server\\modules\\custom\\late\\egz_endgame.lua   (the logic: the camps in Reisenjima, the Warden, the shop)
  Ashita\\addons\\endgamezone\\                   (the window and the Desk tab)
  one line in Ashita\\scripts\\xiforever.txt.
v0.2.0 needs no database row and no init.txt line. Upgrading from v0.1.0 (Ilrusi Atoll) takes out what v0.1.0 added
and v0.2.0 no longer uses: its SQL file, its Ilrusi Atoll instance script, its init.txt line and the database row
instance_list 5550 (only when it is still v0.1.0's own row). Item data is never changed (GearSync+ does the level 75).
v0.22.2 needs server v0.5.9+ (base monsters by name). That server has no instance_list table any more, so there the v0.1.0
row cannot exist and is not looked for.
Backups go to this kit's backups folder (files, the two text files, the database row as it was).
"""
import hashlib, json, os, re, shutil, subprocess, sys
from datetime import datetime
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import egz_db  # noqa: E402
import egz_stats  # noqa: E402

KIT = HERE.parent
VERSION = '0.22.2'
NAME = 'Endgame Zone v' + VERSION
PAYLOAD = KIT / 'payload'
INSTALL_PHRASE, REMOVE_PHRASE = 'INSTALL ENDGAME ZONE', 'REMOVE ENDGAME ZONE'
# v0.1.0 (Ilrusi Atoll) leftovers that v0.2.0 takes out: two files, an init.txt line + comment, one database row
INIT_LINE = 'custom/sql/egz_endgame_zone.sql'
INIT_COMMENT = '# Endgame Zone: the private instance 5550 in Ilrusi Atoll (remove with its ROLLBACK)'
LEGACY = ('server/modules/custom/sql/egz_endgame_zone.sql',
          'server/scripts/zones/Ilrusi_Atoll/instances/egz_endgame_zone.lua')
ADDON_LINE = '/addon load endgamezone'
SCRIPT = 'Ashita/scripts/xiforever.txt'
INSTANCE = 5550
COLUMNS = ('instanceid', 'instance_name', 'instance_zone', 'entrance_zone', 'overlay_id', 'time_limit', 'start_x',
           'start_y', 'start_z', 'start_rot')
# v0.1.0's row, exactly as it wrote it (only this row is ever deleted)
ROW = (INSTANCE, 'egz_endgame_zone', 55, 54, None, 255, 298.099, -3.943, 135.234, 149)
EXE = 'XI Forever Offline.exe'
PROGRAMS = (EXE.lower(), 'pol.exe', 'ffxi.exe', 'xiloader.exe', 'ashita-cli.exe', 'injector.exe', 'xi_map.exe',
            'xi_world.exe', 'xi_connect.exe', 'xi_search.exe')
MARK = b'Endgame Zone'

# The mobdb addon's Reisenjima data: its retail monster list (level 121-127) is looked up by entity index first, and the
# camp monsters take those indexes, so mobdb showed retail levels for them. Install turns that index list off (this
# server has no retail Reisenjima monsters) and adds the camp monsters by name; rollback puts both back as they were.
MOBDB = 'Ashita/addons/mobdb/data/291.lua'
MOBDB_INDICES = '    Indices = {'
MOBDB_OFF = '    Indices = {}, -- Endgame Zone: the retail list below is off (no retail monsters on this server)'
MOBDB_KEPT = '    EgzRetailIndices = {'
MOBDB_BEGIN = '        -- Endgame Zone BEGIN (camp monsters; ROLLBACK takes these out)'
MOBDB_END = '        -- Endgame Zone END'
MOBDB_MOBS = (  # name, level, notorious, respawn seconds: as in egz_endgame.lua (a test checks)
    ('Ridge Tiger', 91, False, 90), ('Bulwark Beetle', 91, False, 90), ('Gleaming Mantis', 91, False, 90),
    ('Cinderfang Sovereign', 91, True, 1200), ('Ironhorn Colossus', 91, True, 1200), ('Prismblade Matriarch', 91, True, 1200),
)


class Stop(Exception):
    pass


def find_root(given):
    def ok(p):
        return (p / 'server' / 'modules' / 'init.txt').is_file() and (p / 'server' / 'scripts' / 'zones').is_dir()
    for g in (given, os.environ.get('GEARSYNC_ROOT', '').strip()):
        if g:
            if not ok(Path(g)):
                raise Stop('This is not an XI Forever Offline folder: ' + str(g))
            return Path(g)
    for p in [Path(r'F:\FFXI OFFLINE'), *list(KIT.parents)[:3]]:
        if ok(p):
            return p
    raise Stop('The XI Forever Offline folder was not found. Add it like this:  --root "D:\\your folder"')


def payload():
    try:
        man = json.loads((PAYLOAD / 'manifest.json').read_text(encoding='utf-8'))
        out = {rel: (PAYLOAD / rel).read_bytes() for rel in man['files']}
    except (OSError, ValueError, KeyError) as ex:
        raise Stop('This kit is incomplete; download or copy it again (%s)' % type(ex).__name__)
    if man.get('version') != VERSION:
        raise Stop('The kit files are from another version; use a fresh copy')
    for rel, data in out.items():
        if hashlib.sha256(data).hexdigest() != man['files'][rel]:
            raise Stop('The kit files were changed (%s); use a fresh copy' % rel)
    return out


def art(rel):
    """the paintings and the letters: this kit's own folders, without the kit's name inside the files"""
    return rel.startswith(('Ashita/addons/endgamezone/posters/', 'Ashita/addons/endgamezone/fonts/'))


def file_state(path, want, own=False):
    if not path.is_file():
        return 'absent'
    data = path.read_bytes()
    if data == want:
        return 'identical'
    return 'older' if own or MARK in data else 'changed'


def lines_of(path):
    try:
        return path.read_bytes()
    except OSError:
        return None


def count_line(raw, line):
    if raw is None:
        return 0
    return [l.strip() for l in raw.decode('utf-8', 'replace').splitlines()].count(line)


def has_rows_table(db):
    """server v0.5.9+ has no instance_list table any more: then there is no v0.1.0 row either"""
    return bool(db.select("SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() "
                          "AND TABLE_NAME = 'instance_list'"))


def db_row(db):
    if not has_rows_table(db):
        return 'absent'
    rows = db.select('SELECT instance_name, instance_zone, entrance_zone, time_limit, ROUND(start_x*1000), '
                     'ROUND(start_y*1000), ROUND(start_z*1000), start_rot FROM instance_list WHERE instanceid = %d' % INSTANCE)
    if not rows:
        return 'absent'
    w = ROW
    want = [w[1], str(w[2]), str(w[3]), str(w[5]), str(round(w[6] * 1000)), str(round(w[7] * 1000)),
            str(round(w[8] * 1000)), str(w[9])]
    return 'ours' if rows[0] == want else 'other'


def legacy_state(path):
    if not path.is_file():
        return 'absent'
    return 'ours' if MARK in path.read_bytes() else 'changed'


def stats_look(st, db):
    """the item stats file against what this server's database says now"""
    raw = st['stats_raw']
    have = raw if raw and MARK in raw else None
    st['stats_want'], waiting = egz_stats.wanted(egz_stats.read(db, st['root']), egz_stats.more(db, st['root']), have)
    st['stats_want'] = egz_stats.with_own(st['stats_want'], st['root'])
    if waiting:
        st['notes'].append('the database still has level 99 items (they change to level 75 at the next PLAY); the shop shows the level 75 stats')
    if raw is None:
        st['stats_s'] = 'absent'
    elif egz_stats.shop_part(raw) == egz_stats.shop_part(st['stats_want']) and egz_stats.MORE.encode('utf-8') in raw:
        st['stats_s'] = 'ours'
    else:
        st['stats_s'] = 'older' if MARK in raw else 'changed'
        if st['stats_s'] == 'changed':
            st['fails'].append('%s exists and is not from this kit; left alone' % egz_stats.REL)


def by_name(root):
    """True when this server picks base monsters by name (v0.5.9+) and has the camps' and bosses' tiger"""
    try:
        spec = (root / 'server/scripts/specs/core/CZone.lua').read_text(encoding='utf-8', errors='replace')
        mobs = (root / 'server/data/zones/zhayolm_remnants/mobs.yaml').read_text(encoding='utf-8', errors='replace')
    except OSError:
        return False
    return 'templateZone' in spec and re.search(r'^  Wajaom_Tiger:', mobs, re.M) is not None


def look(root, db=None):
    pl = payload()
    st = {'root': root, 'files': {}, 'legacy': {}, 'fails': [], 'notes': []}
    for rel, data in pl.items():
        st['files'][rel] = file_state(root / rel, data, art(rel))
    for rel in LEGACY:
        st['legacy'][rel] = legacy_state(root / rel)
        if st['legacy'][rel] == 'changed':
            st['notes'].append('%s is not from this kit; left alone' % rel)
    st['init'] = root / 'server' / 'modules' / 'init.txt'
    st['init_raw'] = lines_of(st['init'])
    st['init_n'] = count_line(st['init_raw'], INIT_LINE)
    st['script'] = root / SCRIPT
    st['script_raw'] = lines_of(st['script'])
    st['script_n'] = count_line(st['script_raw'], ADDON_LINE)
    st['mobdb'] = root / MOBDB
    st['mobdb_raw'] = lines_of(st['mobdb'])
    st['mobdb_s'] = mobdb_state(st['mobdb_raw'])
    if st['mobdb_s'] == 'unknown':
        st['notes'].append('mobdb\'s Reisenjima file has an unknown shape; left alone (mobdb may show retail levels there)')
    if st['init_raw'] is None:
        st['fails'].append('server\\modules\\init.txt cannot be read')
    if st['script_raw'] is None:
        st['fails'].append('Ashita\\scripts\\xiforever.txt is missing (start the launcher once, then try again)')
    if not (root / 'server' / 'scripts' / 'zones' / 'Reisenjima').is_dir():
        st['fails'].append('this server has no Reisenjima scripts')
    if not by_name(root):
        st['fails'].append('this version needs server v0.5.9 or newer; older servers: Endgame Zone v0.22.1')
    for rel, s in st['files'].items():
        if s == 'changed':
            st['fails'].append('%s exists and is not from this kit; left alone' % rel)
    st['stats'] = root / egz_stats.REL
    st['stats_raw'] = lines_of(st['stats'])
    st['stats_s'] = 'present' if st['stats_raw'] is not None else 'absent'
    st['stats_want'] = None
    st['own_ok'] = st['stats_raw'] is None or egz_stats.own_current(st['stats_raw'], root)
    st['db'] = None
    if db is not None:
        st['db'] = db_row(db)
        stats_look(st, db)
    else:
        try:
            up = egz_db.reachable(egz_db.config(root))
            if up:
                with egz_db.opened(root, may_start=False) as d:
                    st['db'] = db_row(d)
                    stats_look(st, d)
            else:
                st['notes'].append('database not checked (it is off while the launcher is closed)')
        except egz_db.DbError as ex:
            st['notes'].append('database not checked: %s' % ex)
    if st['db'] == 'other':
        st['notes'].append('instance_list %d is not v0.1.0\'s row; left alone' % INSTANCE)
    return st


def leftovers(st):
    """what v0.1.0 left that this version takes out"""
    out = [rel for rel, s in st['legacy'].items() if s == 'ours']
    if st['init_n']:
        out.append('init.txt line ' + INIT_LINE)
    if st['db'] == 'ours':
        out.append('database row instance_list %d' % INSTANCE)
    return out


def result_of(st):
    f = st['files'].values()
    if st['fails']:
        return 'NOT READY', 'see the FAIL lines'
    old = leftovers(st)
    mob_ok = st['mobdb_s'] in ('ours', 'absent', 'unknown') and st['stats_s'] in ('ours', 'present')
    if all(s == 'identical' for s in f) and st['script_n'] >= 1 and not old and mob_ok and not st['own_ok']:
        return 'UPGRADE AVAILABLE', 'the shop preview gets the new stats of the Time Mage or Machinist gear'
    if all(s == 'identical' for s in f) and st['script_n'] >= 1 and not old and mob_ok:
        return 'ALREADY INSTALLED', NAME
    if all(s == 'absent' for s in f) and st['script_n'] == 0 and not old and st['mobdb_s'] != 'ours' and st['stats_s'] == 'absent':
        return 'READY TO INSTALL', NAME
    if any(s == 'older' for s in f) or old or st['mobdb_s'] == 'older':
        return 'UPGRADE AVAILABLE', 'an older Endgame Zone can become v' + VERSION
    return 'REPAIR NEEDED', 'part of %s is missing (after a launcher update?); INSTALL puts it back' % NAME


def show(st):
    print('Game folder: %s' % st['root'])
    for rel, s in st['files'].items():
        if not art(rel):
            print('  %-66s %s' % (rel.replace('/', '\\'), s))
    pics = [s for rel, s in st['files'].items() if art(rel)]
    print('  %-66s %s' % ('Ashita\\addons\\endgamezone\\posters and fonts (%d files)' % len(pics),
                          ', '.join('%d %s' % (pics.count(s), s) for s in sorted(set(pics)))))
    print('  xiforever.txt line %s: %s' % (ADDON_LINE, 'yes' if st['script_n'] else 'no'))
    print('  item stats for the preview (%s): %s' % (egz_stats.REL.replace('/', '\\'), st['stats_s']))
    print('  mobdb Reisenjima levels (%s): %s' % (MOBDB.replace('/', '\\'), st['mobdb_s']))
    for rel, s in st['legacy'].items():
        print('  v0.1.0 leftover %-50s %s' % (rel.replace('/', '\\'), s))
    print('  v0.1.0 leftover init.txt line %s: %s' % (INIT_LINE, 'yes' if st['init_n'] else 'no'))
    print('  v0.1.0 leftover database row instance_list %d: %s' % (INSTANCE, st['db'] or 'not checked (database off)'))
    for n in st['notes']:
        print('  note: ' + n)
    for f in st['fails']:
        print('  FAIL: ' + f)


def running(root):
    p = subprocess.run(['tasklist', '/FO', 'CSV', '/NH'], capture_output=True, text=True, errors='replace', timeout=30,
                       creationflags=getattr(subprocess, 'CREATE_NO_WINDOW', 0))
    if p.returncode != 0 or not p.stdout.strip():
        raise Stop('Could not check which programs are open')
    mine = {str(os.getpid()), str(os.getppid())} | {x.strip() for x in os.environ.get('GEARSYNC_RUN_PIDS', '').split(',')}
    found = set()
    for row in p.stdout.splitlines():
        c = [x.strip('"') for x in row.split('","')]
        if len(c) > 1 and c[0].lower() in PROGRAMS and c[1] not in mine:
            if c[0].lower() == EXE.lower() and helper(c[1]):
                continue
            found.add(c[0])
    return sorted(found)


def helper(pid):
    """a launcher-exe process that only runs a script (--run ...), such as the Battle Pilot Desk"""
    try:
        p = subprocess.run(['powershell', '-NoProfile', '-Command',
                            "(Get-CimInstance Win32_Process -Filter \"ProcessId=%s\").CommandLine" % int(pid)],
                           capture_output=True, text=True, errors='replace', timeout=30,
                           creationflags=getattr(subprocess, 'CREATE_NO_WINDOW', 0))
    except (OSError, subprocess.SubprocessError, ValueError):
        return False
    return ' --run ' in ' ' + p.stdout + ' '


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(path.name + '.egztmp')
    tmp.write_bytes(data)
    os.replace(tmp, path)
    if path.read_bytes() != data:
        raise OSError('read-back mismatch: ' + path.name)


def nl_of(raw):
    return '\r\n' if raw and b'\r\n' in raw else '\n'


def without_init_line(raw):
    """takes out v0.1.0's comment + line, and the one blank line v0.1.0 added after them; nothing else changes"""
    nl = nl_of(raw)
    lines = raw.decode('utf-8', 'replace').splitlines()
    i = 0
    while i < len(lines):
        if lines[i].strip() == INIT_COMMENT and i + 1 < len(lines) and lines[i + 1].strip() == INIT_LINE:
            del lines[i:i + 2]
            if i < len(lines) and lines[i].strip() == '' and i > 0 and lines[i - 1].strip() == '':
                del lines[i]
            continue
        if lines[i].strip() in (INIT_LINE, INIT_COMMENT):
            del lines[i]
            continue
        i += 1
    return (nl.join(lines) + nl).encode('utf-8')


def with_addon_line(raw):
    if count_line(raw, ADDON_LINE):
        return raw
    nl = nl_of(raw)
    text = raw.decode('utf-8', 'replace').rstrip('\r\n')
    return (text + nl + ADDON_LINE + nl).encode('utf-8')


def without_addon_line(raw):
    nl = nl_of(raw)
    lines = [l for l in raw.decode('utf-8', 'replace').splitlines() if l.strip() != ADDON_LINE]
    return (nl.join(lines) + nl).encode('utf-8')


def mobdb_block(nl):
    out = [MOBDB_BEGIN]
    for name, lv, nm, respawn in MOBDB_MOBS:
        out.append("        ['%s'] = { Name='%s', Notorious=%s, Aggro=false, Link=false, TrueSight=false, Job=0, "
                   "MinLevel=%d, MaxLevel=%d, Immunities=0, Respawn=%d, Sight=false, Sound=false, Blood=false, "
                   "Magic=false, JA=false, Scent=false, Drops={}, Spells={}, Modifiers={Slashing=1, Piercing=1, H2H=1, "
                   "Impact=1, Fire=1, Ice=1, Wind=1, Earth=1, Lightning=1, Water=1, Light=1, Dark=1} },"
                   % (name, name, 'true' if nm else 'false', lv, lv, respawn))
    out.append(MOBDB_END)
    return out


def without_mobdb(raw):
    """mobdb's Reisenjima file as it was before any Endgame Zone install"""
    nl = nl_of(raw)
    lines, out, skip = raw.decode('utf-8', 'replace').splitlines(), [], False
    for i, l in enumerate(lines):
        if l == MOBDB_BEGIN:
            skip = True
            continue
        if skip:
            skip = l != MOBDB_END
            continue
        if l == MOBDB_OFF and i + 1 < len(lines) and lines[i + 1] == MOBDB_KEPT:
            continue
        out.append(MOBDB_INDICES if l == MOBDB_KEPT else l)
    return (nl.join(out) + (nl if raw.endswith(b'\n') else '')).encode('utf-8')


def with_mobdb(raw):
    """None when the file is not the shape this kit knows (then it is left alone)"""
    base = without_mobdb(raw)
    nl = nl_of(raw)
    lines = base.decode('utf-8', 'replace').splitlines()
    if lines.count('    Names = {') != 1 or lines.count(MOBDB_INDICES) != 1:
        return None
    i = lines.index('    Names = {') + 1
    lines[i:i] = mobdb_block(nl)
    j = lines.index(MOBDB_INDICES)
    lines[j:j + 1] = [MOBDB_OFF, MOBDB_KEPT]
    return (nl.join(lines) + (nl if raw.endswith(b'\n') else '')).encode('utf-8')


def mobdb_state(raw):
    if raw is None:
        return 'absent'
    want = with_mobdb(raw)
    if want is None:
        return 'unknown'
    if want == raw:
        return 'ours'
    return 'older' if MARK in raw else 'plain'


def backup(st, what, db_before):
    d = Path(os.environ.get('EGZ_BACKUPS') or KIT / 'backups') / (datetime.now().strftime('%Y%m%d-%H%M%S-%f') + '-' + what)
    d.mkdir(parents=True)
    if st['init_raw'] is not None:
        (d / 'init.txt').write_bytes(st['init_raw'])
    if st['script_raw'] is not None:
        (d / 'xiforever.txt').write_bytes(st['script_raw'])
    if st['mobdb_raw'] is not None:
        (d / 'mobdb_291.lua').write_bytes(st['mobdb_raw'])
    if st['stats_raw'] is not None:
        (d / 'stats.lua').write_bytes(st['stats_raw'])
    for rel, s in list(st['files'].items()) + list(st['legacy'].items()):
        if s != 'absent':
            p = d / 'files' / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_bytes((st['root'] / rel).read_bytes())
    (d / 'database.json').write_text(json.dumps({'instance_list_%d' % INSTANCE: db_before}, indent=1), encoding='utf-8')
    return d


def db_full_row(db):
    if not has_rows_table(db):
        return None
    rows = db.select('SELECT %s FROM instance_list WHERE instanceid = %d' % (', '.join(COLUMNS), INSTANCE))
    return rows[0] if rows else None


def db_delete(db):
    db.run('DELETE FROM instance_list WHERE instanceid = %d;\n' % INSTANCE)


def db_put_back(db, row):
    if not has_rows_table(db):
        return
    db_delete(db)
    if row:
        vals = ','.join('NULL' if v == 'NULL' else "'%s'" % str(v).replace("'", "''") for v in row)
        db.run('INSERT INTO instance_list (%s) VALUES (%s);\n' % (','.join(COLUMNS), vals))


def put_back(st, bk):
    bad = []
    for key, raw in (('init', st['init_raw']), ('script', st['script_raw']), ('mobdb', st['mobdb_raw'])):
        try:
            if raw is not None and st[key].read_bytes() != raw:
                write(st[key], raw)
        except OSError:
            bad.append(str(st[key]))
    try:
        if st['stats_raw'] is None:
            if st['stats'].exists():
                st['stats'].unlink()
        elif st['stats'].read_bytes() != st['stats_raw']:
            write(st['stats'], st['stats_raw'])
    except OSError:
        bad.append(egz_stats.REL)
    for rel, s in list(st['files'].items()) + list(st['legacy'].items()):
        p = st['root'] / rel
        try:
            if s == 'absent':
                if p.exists():
                    p.unlink()
            else:
                write(p, (bk / 'files' / rel).read_bytes())
        except OSError:
            bad.append(rel)
    return bad


def confirm(root, phrase, ask, busy, answer):
    def closed():
        open_now = busy(root)
        if open_now:
            raise Stop('Close these first (the game, the launcher and its server), then try again: ' + ', '.join(open_now))
    closed()
    typed = answer if answer is not None else ask('Type  %s  and press Enter: ' % phrase)
    if typed.strip() != phrase:
        return False
    closed()
    return True


def lua_check(root, files):
    """compiles each Lua file with the server's LuaJIT: [problems]"""
    dll = root / 'server' / 'libluajit_64.dll'
    if not dll.is_file():
        return ['server\\libluajit_64.dll not found: Lua not checked']
    try:
        import egz_lua
        L = egz_lua.Lua(str(dll))
    except OSError as ex:
        return ['Lua not checked (%s)' % ex]
    bad = []
    try:
        for rel, data in files.items():
            if rel.endswith('.lua'):
                err = L.compile(data, rel)
                if err:
                    bad.append('%s does not compile: %s' % (rel, err))
    finally:
        L.close()
    return bad


def scan(root, **_):
    st = look(root)
    show(st)
    word, why = result_of(st)
    print('SCAN RESULT: %s - %s. Nothing was changed.' % (word, why))
    return 0 if word not in ('NOT READY',) else 1


def items_check(db):
    """the shop's items in the database: (missing ids, how many are level <= 75)"""
    sys.path.insert(0, str(HERE))
    import egz_catalog
    ids = [r[0] for r in egz_catalog.items()]
    rows = db.select('SELECT itemId, level FROM item_equipment WHERE itemId IN (%s)' % ','.join(str(i) for i in ids))
    got = {int(r[0]): int(r[1]) for r in rows}
    from egz_ownjobs import IDS
    ids = [i for i in ids if i in got or i not in IDS]      # the sets of the new jobs: only where that job's kit is
    missing = [i for i in ids if i not in got]
    return missing, sum(1 for i in ids if got.get(i, 99) <= 75), len(ids)


def no_look(db):
    """how many of the shop's armor pieces this server has no look for (the wearer looks bare there); GearSync+ fills them"""
    import egz_catalog
    import egz_ownjobs
    rows = db.select('SELECT itemId FROM item_equipment WHERE MId = 0 AND itemId IN (%s)' % ','.join(
        str(r[0]) for r in egz_catalog.items() if r[0] in egz_catalog.jobs() and r[0] not in egz_ownjobs.IDS and r[4] in egz_catalog.REFORGED_PRICE))
    return len(rows)


def verify(root, **_):
    pl = payload()
    try:
        with egz_db.opened(root) as db:
            st = look(root, db)
            missing, at75, total = items_check(db)
            bare = no_look(db)
    except egz_db.DbError as ex:
        print('VERIFY RESULT: FAIL - the database could not be checked (%s). Nothing was changed.' % ex)
        return 1
    show(st)
    problems = list(st['fails'])
    for rel, s in st['files'].items():
        if s != 'identical':
            problems.append('%s: %s' % (rel, s))
    if not st['script_n']:
        problems.append('xiforever.txt line missing')
    if st['stats_s'] != 'ours':
        problems.append('item stats file %s (INSTALL writes it again)' % st['stats_s'])
    if st['mobdb_s'] in ('plain', 'older'):
        problems.append('mobdb Reisenjima levels not set (%s)' % st['mobdb_s'])
    for what in leftovers(st):
        problems.append('v0.1.0 leftover still there: ' + what)
    if missing:
        problems.append('shop items missing from item_equipment: %s' % missing)
    installed = {rel: (root / rel).read_bytes() for rel in pl if (root / rel).is_file()}
    if st['mobdb_s'] == 'ours':
        installed[MOBDB] = st['mobdb_raw']
    if st['stats_raw'] is not None:
        installed[egz_stats.REL] = st['stats_raw']
    problems += lua_check(root, installed)
    print('  shop items in the database: %d of %d; at level 75 or lower (GearSync+): %d' % (total - len(missing), total, at75))
    if at75 < total:
        print('  note: %d shop items still need level 99 here: GearSync+ makes them level 75 with scaled stats.' % (total - at75))
    if not st['own_ok']:
        print('  note: the Time Mage or Machinist gear has new stats since; INSTALL brings them to the shop preview.')
    if bare:
        print('  note: %d armor pieces of the shop have no look on this server yet: GearSync+ gives them one.' % bare)
    for p in problems:
        print('  FAIL: ' + p)
    ok = not problems
    print('VERIFY RESULT: %s - %s. Nothing was changed.' % ('PASS' if ok else 'FAIL',
          NAME + ' is installed and complete' if ok else '; '.join(problems[:3])))
    return 0 if ok else 1


def report(root, **_):
    sys.path.insert(0, str(HERE))
    import egz_catalog
    n = 0
    for name, family, cur, _nm in egz_catalog.CAMPS:
        print('camp  %-18s %-6s %s' % (name, family, cur)); n += 1
    for i, _b, name, group, slot, cur, price, sec in egz_catalog.items():
        print('item  %5d  %-24s %-8s %-18s %-8s %4d %s' % (i, name, sec, group, slot, price, cur)); n += 1
    print('REPORT RESULT: %d lines listed. Nothing was changed.' % n)
    return 0


def take_out_legacy(root, st, db):
    """removes what v0.1.0 added that this version no longer uses (its own files, line and row only)"""
    for rel, s in st['legacy'].items():
        p = root / rel
        if s == 'ours' and p.exists():
            p.unlink()
    if st['init_n']:
        write(st['init'], without_init_line(st['init_raw']))
    if st['db'] == 'ours':
        db_delete(db)


def install(root, ask=input, busy=running, answer=None, dbctx=None):
    pl = payload()
    st = look(root)
    show(st)
    word, why = result_of(st)
    if word == 'NOT READY':
        raise Stop(why)
    if word == 'ALREADY INSTALLED' and st['db'] is not None:
        print('INSTALL RESULT: SUCCESS - %s was already installed. Nothing was changed.' % NAME)
        return 0
    print('\nThis puts the Endgame Zone files in place and adds a line to xiforever.txt and the camp monster levels to the mobdb addon\'s Reisenjima list (backup first). From v0.1.0 it '
          'also takes out the Ilrusi Atoll files, the init.txt line and the database row instance_list %d. '
          'The database is started for this if it is off.' % INSTANCE)
    if not confirm(root, INSTALL_PHRASE, ask, busy, answer):
        print('INSTALL RESULT: STOPPED - the phrase was not typed. Nothing was changed.')
        return 1
    try:
        ctx = dbctx(root) if dbctx else egz_db.opened(root)
        with ctx as db:
            st = look(root, db)
            if st['fails']:
                raise Stop('; '.join(st['fails']))
            before = db_full_row(db)
            bk = backup(st, 'install', before)
            try:
                for rel, data in pl.items():
                    write(root / rel, data)
                new = with_addon_line(st['script_raw'])
                if new != st['script_raw']:
                    write(st['script'], new)
                if st['mobdb_s'] in ('plain', 'older'):
                    write(st['mobdb'], with_mobdb(st['mobdb_raw']))
                if st['stats_raw'] != st['stats_want']:
                    write(st['stats'], st['stats_want'])
                take_out_legacy(root, st, db)
                after = look(root, db)
                if result_of(after)[0] != 'ALREADY INSTALLED':
                    raise OSError('the check after installing failed')
            except (OSError, Stop, egz_db.DbError) as ex:
                bad = put_back(st, bk)
                try:
                    db_put_back(db, before)
                except egz_db.DbError:
                    bad.append('database row %d' % INSTANCE)
                raise Stop('Could not install (%s); %s' % (ex, 'everything was put back' if not bad
                           else 'could NOT put back: ' + ', '.join(bad) + ' - backup in ' + str(bk)))
    except egz_db.DbError as ex:
        raise Stop('The database: %s' % ex)
    print('INSTALL RESULT: SUCCESS - %s is installed. Start the launcher (PLAY); talk to the Endgame Warden in Lower Jeuno '
          'or type /egz. Backup: %s' % (NAME, bk))
    return 0


def rollback(root, ask=input, busy=running, answer=None, dbctx=None):
    st = look(root)
    show(st)
    nothing = all(s == 'absent' for s in st['files'].values()) and st['script_n'] == 0 and not leftovers(st) and st['mobdb_s'] not in ('ours', 'older') and st['stats_s'] == 'absent'
    if nothing and st['db'] != 'ours':
        print('ROLLBACK RESULT: SUCCESS - the Endgame Zone is not installed. Nothing was changed.')
        return 0
    if any(s == 'changed' for s in st['files'].values()):
        raise Stop('some files are not from this kit; they were left alone (see the FAIL lines)')
    print('\nThis takes the Endgame Zone files and its xiforever.txt line out (backup first), and anything v0.1.0 left '
          '(Ilrusi Atoll files, init.txt line, database row instance_list %d), and puts mobdb\'s Reisenjima list back.'
          '\nCurrencies stay on the characters (char vars [EGZ]*) and come back if you install again; bought gear stays.'
          % INSTANCE)
    if not confirm(root, REMOVE_PHRASE, ask, busy, answer):
        print('ROLLBACK RESULT: STOPPED - the phrase was not typed. Nothing was changed.')
        return 1
    try:
        ctx = dbctx(root) if dbctx else egz_db.opened(root)
        with ctx as db:
            st = look(root, db)
            before = db_full_row(db)
            bk = backup(st, 'rollback', before)
            try:
                if st['script_n']:
                    write(st['script'], without_addon_line(st['script_raw']))
                if st['mobdb_s'] in ('ours', 'older'):
                    write(st['mobdb'], without_mobdb(st['mobdb_raw']))
                for rel, s in st['files'].items():
                    p = root / rel
                    if s in ('identical', 'older') and p.exists():
                        p.unlink()
                if st['stats_s'] in ('ours', 'older', 'present') and st['stats'].exists():
                    st['stats'].unlink()
                own = root / 'Ashita' / 'addons' / 'endgamezone'
                for d in (own / 'posters', own / 'fonts', own):
                    if d.is_dir() and not any(d.iterdir()):
                        d.rmdir()
                take_out_legacy(root, st, db)
            except (OSError, egz_db.DbError) as ex:
                bad = put_back(st, bk)
                try:
                    db_put_back(db, before)
                except egz_db.DbError:
                    bad.append('database row %d' % INSTANCE)
                raise Stop('Could not remove (%s); %s' % (ex, 'everything was put back' if not bad else 'could NOT put back: ' + ', '.join(bad)))
    except egz_db.DbError as ex:
        raise Stop('The database: %s' % ex)
    print('ROLLBACK RESULT: SUCCESS - the Endgame Zone was removed. Backup: %s' % bk)
    return 0


def main(argv):
    mode = argv[0].lower() if argv else ''
    if mode == 'remove':
        mode = 'rollback'
    modes = {'scan': scan, 'install': install, 'verify': verify, 'rollback': rollback, 'report': report}
    root = argv[argv.index('--root') + 1] if '--root' in argv[:-1] else None
    answer = argv[argv.index('--answer') + 1] if '--answer' in argv[:-1] else None
    if mode not in modes:
        print(__doc__)
        return 2
    try:
        r = find_root(root)
        if mode in ('install', 'rollback'):
            return modes[mode](r, answer=answer)
        return modes[mode](r)
    except Stop as ex:
        tail = ' Nothing was changed.' if mode in ('scan', 'verify', 'report') else ''
        word = {'scan': 'NOT READY', 'verify': 'FAIL'}.get(mode, 'STOPPED')
        print('%s RESULT: %s - %s.%s' % (mode.upper(), word, str(ex).rstrip('.'), tail))
        return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
