#!/usr/bin/env python3
# TeraboxRegistrar.passportHeadersJson 只有 Content-Type / X-Requested-With；
# 实测 zip 的 tb_register_api.py（浏览器内 fetch 成功）还带了 Origin/Referer：
# 缺这两个 → sendcode 返回 400923 need verify_v2。补上。
import os, sys
p = 'smali/classes/org/magnetflow/app/cred/TeraboxRegistrar.smali'
if not os.path.exists(p):
    print('TeraboxRegistrar.smali missing'); sys.exit(0)
s = open(p).read()
old = "const-string v0, \"{\\'Content-Type\\':\\'application/x-www-form-urlencoded\\',\\'X-Requested-With\\':\\'XMLHttpRequest\\'}\""
new = "const-string v0, \"{\\'Content-Type\\':\\'application/x-www-form-urlencoded\\',\\'X-Requested-With\\':\\'XMLHttpRequest\\',\\'Origin\\':\\'https://www.terabox.com\\',\\'Referer\\':\\'https://www.terabox.com/\\'}\""
if old in s:
    s = s.replace(old, new, 1); open(p,'w').write(s)
    print('TeraboxRegistrar: add Origin/Referer to passport fetch headers')
else:
    print('TeraboxRegistrar header patch target not found (already patched?)')
