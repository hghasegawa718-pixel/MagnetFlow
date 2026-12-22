#!/usr/bin/env python3
"""Internal packaging stages for deploy.sh. No implicit external business DEX inputs."""
import argparse
import os
from pathlib import Path
import re
from struct import unpack_from
from zipfile import ZipFile, ZIP_STORED, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
OLD = 'Lcom/coretools/magnet/'
NEW = 'Lorg/magnetflow/app/'
DEXES = ('classes.dex', 'classes2.dex', 'classes3.dex')


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def class_defs(data):
    """Read actual class definitions, not references or string constants."""
    require(data[:4] == b'dex\n' and len(data) >= 112, 'Invalid DEX header')
    def uint(offset):
        return unpack_from('<I', data, offset)[0]
    strings, types = uint(60), uint(68)
    count, classes = uint(96), uint(100)
    require(0 < count <= 65536, 'Invalid DEX class count')
    result = set()
    for index in range(count):
        type_id = uint(classes + 32 * index)
        string_id = uint(types + 4 * type_id)
        start = uint(strings + 4 * string_id)
        while data[start] & 0x80:
            start += 1
        start += 1
        result.add(data[start:data.index(b'\0', start)].decode('utf-8', 'surrogateescape'))
    require(len(result) == count, 'Duplicate class definition')
    return result


def verify_business(out):
    business = class_defs((out / 'dex/classes.dex').read_bytes())
    sources = ROOT / 'poolsrc/com/coretools/magnet'
    required = {OLD + src.relative_to(sources).with_suffix('').as_posix() + ';'
                for pattern in ('*.java', 'line/*.java') for src in sources.glob(pattern)}
    require(required, 'Missing checkout sources')
    missing = sorted(required - business)
    require(not missing, f'Checkout classes absent from D8 output: {missing}')
    print(f'Checked business DEX: {len(required)} source classes, {len(business)} definitions')
    return business


def expected(out):
    primary = class_defs((out / 'primary.dex').read_bytes())
    business = verify_business(out)
    for name in ('engine/MagnetRouter', 'ui/MainActivity', 'ui/DownloadService'):
        require(OLD + name + ';' in primary, f'Missing primary class: {name}')
    require(not primary.intersection(business), 'Business and primary DEX contain duplicate classes')
    return primary, business


def stage(out, build):
    expected(out)
    # Only libtorrent is prebuilt. Its DEX must not define any app classes.
    native = Path(os.environ.get('MF_NATIVE', '/tmp'))
    lib = native / 'solib2/lib'
    inputs = {'classes.dex': out / 'primary.dex',
              'classes2.dex': native / 'out39/classes.dex',
              'classes3.dex': out / 'dex/classes.dex'}
    external = class_defs(inputs['classes2.dex'].read_bytes())
    require(not any(c.startswith((OLD, NEW)) for c in external), 'External DEX contains app code')
    for file in lib.rglob('*.so'):
        inputs['lib/' + file.relative_to(lib).as_posix()] = file
    # Keep the native runtime paired with the chosen libtorrent DEX.
    inputs['lib/arm64-v8a/libtorrent4j.so'] = native / 'lt122/libtorrent4j-official39.so'
    inputs['lib/arm64-v8a/libc++_shared.so'] = native / 'libcxx_shared.so'
    require('lib/arm64-v8a/libxl_thunder_sdk.so' in inputs, 'Missing arm64 SDK library')
    for file in (ROOT / 'assets/wk').rglob('*.png'):
        inputs[file.relative_to(ROOT).as_posix()] = file
    require(any(name.startswith('assets/wk/') for name in inputs), 'Missing checkout assets')
    for file in inputs.values():
        require(file.is_file() and file.stat().st_size > 0, f'Missing input: {file}')
    with ZipFile(build / 'linked3.apk') as linked:
        manifest = linked.read('AndroidManifest.xml')
    # APKEditor rebuilds this intermediate, zipalign runs on the final unsigned APK.
    with ZipFile(build / 'app-merged.apk') as src, ZipFile(out / 'staged.apk', 'x') as dst:
        names = src.namelist()
        require(len(names) == len(set(names)), 'Shell has duplicate ZIP entries')
        require('resources.arsc' in names, 'Shell resources missing')
        for entry in src.infolist():
            name = entry.filename
            if entry.is_dir() or name in inputs or name == 'AndroidManifest.xml':
                continue
            if name.startswith('META-INF/') and name.upper().endswith(('.SF', '.RSA', '.DSA', '.EC', '.MF')):
                continue
            if name.startswith('assets/wk/') or name == 'lib/arm64-v8a/libvue-native.so':
                continue
            require(not name.endswith('.dex'), f'Unexpected shell DEX: {name}')
            dst.writestr(name, src.read(entry), compress_type=entry.compress_type)
        dst.writestr('AndroidManifest.xml', manifest)
        for name, file in sorted(inputs.items()):
            dst.write(file, name, compress_type=ZIP_STORED if name.endswith('.so') else ZIP_DEFLATED)
    with ZipFile(out / 'staged.apk') as apk:
        for name in DEXES:
            require(apk.read(name) == inputs[name].read_bytes(), f'Staging mismatch: {name}')


def patches(out):
    decoded = out / 'decoded'
    app = decoded / 'smali/classes/org/magnetflow/app'
    required = {
        'ui/MainActivity.smali': ('->onResumeRefresh(', '->install(', ' onNewIntent(', 'XunleiEngine;'),
        'ui/MainActivity$5.smali': ('after-probeAll-cancel-check', '->onRouteThread('),
        'ui/DownloadService$1.smali': ('RetryWatch;->start(', 'RetryPlan;->setCurrent('),
        'engine/MagnetRouter.smali': ('probeAll-cancel-check', '"xunlei"', 'const-wide/16 v4, 0x8'),
        'engine/SocketDownloader.smali': ('cmp-long v0, v5, v16',),
    }
    for name, markers in required.items():
        text = (app / name).read_text()
        for marker in markers:
            require(marker in text, f'Missing release patch: {name} / {marker}')
    socket = (app / 'engine/SocketDownloader.smali').read_text()
    require('cmp-long v0, v16, v0\n\n    if-lez v0, :cond_6\n\n    cmp-long v0, v5, v16' not in socket,
            'SocketDownloader short-circuit still present')
    manifest = (decoded / 'AndroidManifest.xml').read_text()
    require('android:launchMode="singleTask"' in manifest, 'MainActivity launch mode missing')
    require('com.coretools.magnet.' not in manifest, 'Unmigrated component in manifest')
    require(any('Lorg/magnetflow/app/LiveTask;->g_' in f.read_text()
                for f in (decoded / 'smali').rglob('*.smali') if not f.name.startswith('LiveTask')),
            'LiveTask accessor patch did not produce any call sites')


def verify(out, path):
    primary, business = expected(out)
    with ZipFile(path) as apk:
        names = [name for name in apk.namelist() if name.endswith('.dex')]
        require(sorted(names) == sorted(DEXES), f'Unexpected final DEX layout: {names}')
        with ZipFile(out / 'staged.apk') as staged:
            third_party = class_defs(staged.read('classes2.dex'))
        for name, before in zip(DEXES, (primary, third_party, business)):
            after = class_defs(apk.read(name))
            wanted = {c.replace(OLD, NEW, 1) if c.startswith(OLD) else c for c in before}
            delta = sorted(wanted.symmetric_difference(after))
            require(not delta, f'{name} class definitions changed: {delta[:5]}')
            print(f'Checked {name}: {len(after)} class definitions')
        for file in (ROOT / 'assets/wk').rglob('*.png'):
            require(apk.read(file.relative_to(ROOT).as_posix()) == file.read_bytes(), f'Asset mismatch: {file.name}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest='cmd', required=True)
    for name in ('business', 'stage', 'patches', 'verify'):
        command = commands.add_parser(name)
        command.add_argument('out', type=Path)
        if name == 'stage':
            command.add_argument('build', type=Path)
        elif name == 'verify':
            command.add_argument('apk', type=Path)
    args = parser.parse_args()
    if args.cmd == 'business':
        verify_business(args.out)
    elif args.cmd == 'stage':
        stage(args.out, args.build)
    elif args.cmd == 'patches':
        patches(args.out)
    else:
        verify(args.out, args.apk)
