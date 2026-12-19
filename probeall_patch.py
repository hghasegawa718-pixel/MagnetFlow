#!/usr/bin/env python3
# MagnetRouter.probeAll：9 个 future 串行 get(45s)，最坏 9×45=405s 才出结果（看起来“卡住不判死”）。
# 实测：拿到这条磁力后 11:29:03 起卡到 11:33 无任何输出/无 routeselect 记录。
# 把单次等待常量 0x2d(45s) 改成 0x8(8s) → 最坏 9×8=72s 内必然走完 timeout-probe 分支并进入选路。
import os, re
p = 'smali/classes/org/magnetflow/app/engine/MagnetRouter.smali'
if not os.path.exists(p):
    print('MagnetRouter.smali missing'); raise SystemExit(0)
s = open(p).read()
if 'const-wide/16 v4, 0x8' in s and 'const-wide/16 v4, 0x2d' not in s:
    print('probeAll timeout already patched'); raise SystemExit(0)
n = s.count('const-wide/16 v4, 0x2d')
s = s.replace('const-wide/16 v4, 0x2d', 'const-wide/16 v4, 0x8')
open(p, 'w').write(s)
print('MagnetRouter.probeAll get timeout 45s -> 8s (%d)' % n)
