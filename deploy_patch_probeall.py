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

# ---- 选路阶段取消：probeAll 循环 & MainActivity$5 probeAll 返回后检查 cancelled ----
p2 = 'smali/classes/org/magnetflow/app/engine/MagnetRouter.smali'
if os.path.exists(p2):
    s2 = open(p2).read()
    if 'probeAll-cancel-check' not in s2:
        anchor = '''    :goto_1
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z'''
        ins = '''    :goto_1
    # probeAll-cancel-check
    invoke-static {}, Lorg/magnetflow/app/LiveTask;->cancelled()Z
    move-result v3
    if-eqz v3, :probe_cancel_ok
    goto :cond_2
    :probe_cancel_ok
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z'''
        if anchor in s2:
            s2 = s2.replace(anchor, ins, 1)
            open(p2, 'w').write(s2)
            print('probeAll cancel check inserted')
        else:
            print('probeAll anchor not found')
p3 = 'smali/classes/org/magnetflow/app/ui/MainActivity$5.smali'
if os.path.exists(p3):
    s3 = open(p3).read()
    if 'after-probeAll-cancel-check' not in s3:
        a3 = '''    invoke-virtual {v0, v1}, Lorg/magnetflow/app/engine/MagnetRouter;->probeAll(Ljava/lang/String;)Ljava/util/List;

    move-result-object v0'''
        i3 = a3 + '''

    # after-probeAll-cancel-check
    invoke-static {}, Lorg/magnetflow/app/LiveTask;->cancelled()Z
    move-result v1
    if-eqz v1, :probe_after_ok
    return-void
    :probe_after_ok'''
        if a3 in s3:
            s3 = s3.replace(a3, i3, 1)
            open(p3, 'w').write(s3)
            print('MainActivity$5 cancel-after-probe inserted')
        else:
            print('MainActivity$5 anchor not found')
