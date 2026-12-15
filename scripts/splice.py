import struct, zlib, zipfile, os, sys

SRC = '/root/build/app-merged.apk'
OUT = '/root/build/app-final.apk'
NEW_DEX = '/root/build/classes_new.dex'
EXTRA_DEX = '/root/build/dexout/classes.dex'

z = zipfile.ZipFile(SRC)
entries = []
for i in z.infolist():
    if i.filename.startswith('META-INF/') and i.filename.upper().endswith(('.SF', '.RSA', '.DSA', '.MF')):
        continue
    data = z.read(i.filename)
    if i.filename == 'classes.dex':
        data = open(NEW_DEX, 'rb').read()
    if i.filename == 'classes2.dex':
        # classes2.dex 整体就是 libtorrent4j，换成 2.0.6 版本（配合 2.0.6 的 so）
        data = open('/tmp/out39/classes.dex', 'rb').read()
    if i.filename == 'lib/arm64-v8a/libtorrent4j.so':
        # libtorrent 2.1.0 在部分设备 native abort，换 2.0.6 的 so
        try:
            import zipfile as _z2
            data = open('/tmp/lt122/libtorrent4j-official39.so','rb').read()
        except Exception as e:
            print('so replace failed', e)
    if i.filename == 'lib/arm64-v8a/libc++_shared.so' or (i.filename.startswith('lib/') and i.filename.endswith('libc++_shared.so')):
        data = open('/tmp/libcxx_shared.so','rb').read()
    if i.filename == 'classes3.dex':
        # poolsrc 编译出的 Java 类一直放这里，之前漏了替换，导致 Java 侧改动全部没进包
        data = open(EXTRA_DEX, 'rb').read()
    if i.filename == 'AndroidManifest.xml':
        import zipfile as _z
        data = _z.ZipFile('/root/build/linked3.apk').read('AndroidManifest.xml')
    entries.append([i.filename, i.compress_type, data])

# 若原包没有 libc++_shared.so，补一条
if not any(n.endswith('libc++_shared.so') for n, _, _ in entries):
    try:
        entries.append(['lib/arm64-v8a/libc++_shared.so', 0, open('/tmp/libcxx_shared.so','rb').read()])
        print('appended libc++_shared.so')
    except Exception as e:
        print('libcxx append failed', e)

# 插入 classes3.dex 到 classes2.dex 之后
pass

buf = bytearray()
central = []

def align_for(name):
    if name.startswith('lib/') or name == 'resources.arsc':
        return 4096
    return 4

for name, method, data in entries:
    nb = name.encode('utf-8')
    crc = zlib.crc32(data) & 0xffffffff
    if method == 8:
        co = zlib.compressobj(9, zlib.DEFLATED, -15)
        comp = co.compress(data) + co.flush()
        cmethod = 8
    else:
        comp = data
        cmethod = 0
    off = len(buf)
    A = align_for(name) if cmethod == 0 else 4
    base = off + 30 + len(nb)
    pad = (-base) % A
    if cmethod == 0:
        if pad < 4:
            pad += A
        ex = struct.pack('<HH', 0xD935, pad - 4) + b'\x00' * (pad - 4)
    else:
        ex = b''
    flags = 0x800
    buf += struct.pack('<IHHHHHIIIHH', 0x04034b50, 20, flags, cmethod, 0, 0x21,
                       crc, len(comp), len(data), len(nb), len(ex))
    buf += nb + ex
    buf += comp
    central.append((nb, cmethod, crc, len(comp), len(data), off, ex))

cd_start = len(buf)
for nb, cmethod, crc, csize, usize, off, ex in central:
    buf += struct.pack('<IHHHHHHIIIHHHHHII', 0x02014b50, 20, 20, 0x800, cmethod, 0, 0x21,
                       crc, csize, usize, len(nb), len(ex), 0, 0, 0, 0, off)
    buf += nb + ex
cd_size = len(buf) - cd_start
buf += struct.pack('<IHHHHIIH', 0x06054b50, 0, 0, len(central), len(central),
                   cd_size, cd_start, 0)
open(OUT, 'wb').write(buf)
print('wrote', OUT, len(buf), 'entries', len(central))
# 校验对齐
for nb, cmethod, crc, csize, usize, off, ex in central:
    if cmethod == 0 and (nb.startswith(b'lib/') or nb == b'resources.arsc'):
        doff = off + 30 + len(nb) + len(ex)
        assert doff % (4096 if nb.startswith(b'lib/') else 4096) == 0, (nb, doff)
print('alignment ok')
