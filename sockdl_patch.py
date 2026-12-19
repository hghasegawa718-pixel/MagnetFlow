#!/usr/bin/env python3
import sys, os
p = 'smali/classes/org/magnetflow/app/engine/SocketDownloader.smali'
if not os.path.exists(p):
    print('SocketDownloader.smali missing:', p); sys.exit(0)
s = open(p).read()
old = "    cmp-long v0, v16, v0\n\n    if-lez v0, :cond_6\n\n    cmp-long v0, v5, v16"
new = "    cmp-long v0, v5, v16"
if old in s:
    s = s.replace(old, new, 1); open(p, 'w').write(s)
    print('SocketDownloader: onDone only when done==total (removed total>0 short-circuit)')
else:
    print('SocketDownloader patch target not found (already patched?)')
