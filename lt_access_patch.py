#!/usr/bin/env python3
# 把 smali 里对 LiveTask 静态字段的直接读写，改成线程感知的访问器调用
# （这样绑定当前线程 Run 的并行任务不会覆盖主线静态状态）。
import os, re

FIELDS = {
    'running': ('Z', 'g_running', 's_running', 'boolean'),
    'cancel': ('Z', 'g_cancel', 's_cancel', 'boolean'),
    'paused': ('Z', 'g_paused', 's_paused', 'boolean'),
    'finished': ('Z', 'g_finished', 's_finished', 'boolean'),
    'done': ('J', 'g_done', 's_done', 'wide'),
    'total': ('J', 'g_total', 's_total', 'wide'),
    'rate': ('J', 'g_rate', 's_rate', 'wide'),
    'startAt': ('J', 'g_startAt', 's_startAt', 'wide'),
    'name': ('Ljava/lang/String;', 'g_name', 's_name', 'object'),
    'line': ('Ljava/lang/String;', 'g_line', 's_line', 'object'),
    'stage': ('Ljava/lang/String;', 'g_stage', 's_stage', 'object'),
    'sMagnet': ('Ljava/lang/String;', 'g_sMagnet', 's_sMagnet', 'object'),
}
CLS = 'Lorg/magnetflow/app/LiveTask;'
get_re = {}
set_re = {}
for f, (t, g, s, kind) in FIELDS.items():
    get_re[f] = (re.compile(r'(^|[ \t])(sget)-' + kind + r' ((?:v|p)\d+), ' + re.escape(CLS) + '->' + f + ':' + re.escape(t) + r'\s*$', re.M),
                 r'\1invoke-static {}, ' + CLS + '->' + g + '()' + t + '\n    move-result' + ('-wide' if kind == 'wide' else ('-object' if kind == 'object' else '')) + r' \3')
    set_re[f] = (re.compile(r'(^|[ \t])(sput)-' + kind + r' ((?:v|p)\d+), ' + re.escape(CLS) + '->' + f + ':' + re.escape(t) + r'\s*$', re.M),
                 r'\1invoke-static {\3}, ' + CLS + '->' + s + '(' + t + ')V')

changed = 0
for root, _, files in os.walk('smali'):
    for fn in files:
        if not fn.endswith('.smali') or fn.startswith('LiveTask'):
            continue
        p = os.path.join(root, fn)
        s = open(p).read()
        orig = s
        for f in FIELDS:
            s = get_re[f][0].sub(get_re[f][1], s)
            s = set_re[f][0].sub(set_re[f][1], s)
        if s != orig:
            open(p, 'w').write(s)
            changed += 1
print('lt_access_patch: files changed =', changed)
