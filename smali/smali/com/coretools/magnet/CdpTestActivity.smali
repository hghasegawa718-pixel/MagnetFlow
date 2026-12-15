.class public Lcom/coretools/magnet/CdpTestActivity;
.super Landroid/app/Activity;
.source "CdpTestActivity.java"


# static fields
.field private static final HTML:Ljava/lang/String; = "<html><body style=\'margin:0\'><div id=\'btn\' style=\'position:absolute;left:0;top:0;width:300px;height:300px;background:#ddd\'>TAP</div><script>window.__R__ = {};\nvar b = document.getElementById(\'btn\');\nb.addEventListener(\'click\', function(e){ window.__R__.click = {trusted: e.isTrusted, x:e.clientX, y:e.clientY}; });\nb.addEventListener(\'mousedown\', function(e){ window.__R__.down = {trusted: e.isTrusted}; });\nb.addEventListener(\'pointerdown\', function(e){ window.__R__.pointer = {trusted: e.isTrusted}; });\n</script></body></html>"

.field private static final TAG:Ljava/lang/String; = "CdpTestAct"


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 18
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    return-void
.end method

.method static synthetic lambda$onCreate$0()V
    .locals 17

    const-string v0, "JS_CLICK="

    const-string v1, "RESULT="

    const-string v2, "/devtools/page/"

    const-string v3, ""

    const-string v4, "\n"

    const-string v5, "=== SUMMARY ==="

    const-string v6, "returnByValue"

    const-string v7, "expression"

    const-string v8, "Runtime.evaluate"

    const-string v9, "CdpTestAct"

    const-string v10, "targets="

    .line 48
    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    const-wide/16 v12, 0xbb8

    const/16 v14, 0xa

    .line 50
    :try_start_0
    invoke-static {v12, v13}, Ljava/lang/Thread;->sleep(J)V

    const-string v12, "/json"

    .line 51
    invoke-static {v12}, Lcom/coretools/magnet/engine/CdpClient;->httpJson(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    .line 52
    new-instance v13, Ljava/lang/StringBuilder;

    invoke-direct {v13, v10}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v13, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v13}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-static {v9, v10}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_2
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 55
    :try_start_1
    new-instance v13, Lorg/json/JSONArray;

    invoke-direct {v13, v12}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V

    const/4 v12, 0x0

    .line 56
    :goto_0
    invoke-virtual {v13}, Lorg/json/JSONArray;->length()I

    move-result v15

    if-ge v12, v15, :cond_1

    .line 57
    invoke-virtual {v13, v12}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v15

    const-string v10, "webSocketDebuggerUrl"

    .line 58
    invoke-virtual {v15, v10, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 59
    invoke-virtual {v10, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v16

    if-eqz v16, :cond_0

    .line 60
    invoke-virtual {v10, v2}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v10, v2}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v2
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :try_start_2
    const-string v10, "url"

    .line 61
    invoke-virtual {v15, v10, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    :cond_0
    add-int/lit8 v12, v12, 0x1

    goto :goto_0

    :catch_0
    :cond_1
    const/4 v2, 0x0

    :catch_1
    const/4 v3, 0x0

    :goto_1
    :try_start_3
    const-string v10, "targetUrl="

    .line 67
    invoke-virtual {v11, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, " wsPath="

    invoke-virtual {v11, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v14}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    if-nez v2, :cond_3

    const-string v0, "no target"

    .line 69
    invoke-static {v9, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_2
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 115
    invoke-static {v9, v5}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 116
    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0, v4}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    array-length v1, v0

    const/4 v15, 0x0

    :goto_2
    if-ge v15, v1, :cond_2

    aget-object v2, v0, v15

    invoke-static {v9, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    add-int/lit8 v15, v15, 0x1

    goto :goto_2

    :cond_2
    return-void

    .line 73
    :cond_3
    :try_start_4
    invoke-static {}, Lcom/coretools/magnet/engine/CdpClient;->connect()Lcom/coretools/magnet/engine/CdpClient;

    move-result-object v3

    .line 74
    invoke-virtual {v3, v2}, Lcom/coretools/magnet/engine/CdpClient;->websocketHandshake(Ljava/lang/String;)V

    const-string v2, "ws ok\n"

    .line 75
    invoke-virtual {v11, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "Runtime.enable"

    const/4 v10, 0x0

    .line 77
    invoke-virtual {v3, v2, v10}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    const-string v2, "Page.enable"

    .line 78
    invoke-virtual {v3, v2, v10}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    .line 80
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    const-string v10, "location.href.slice(0,50)+\'|btn=\'+(!!document.getElementById(\'btn\'))"

    .line 81
    invoke-virtual {v2, v7, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    const/4 v10, 0x1

    .line 82
    invoke-virtual {v2, v6, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v2

    .line 80
    invoke-virtual {v3, v8, v2}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v2

    const-string v12, "cur="

    .line 83
    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v14}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 85
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    const-string v12, "window.__R__={};\'ok\'"

    .line 86
    invoke-virtual {v2, v7, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    invoke-virtual {v2, v6, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v2

    .line 85
    invoke-virtual {v3, v8, v2}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    const/high16 v2, 0x43160000    # 150.0f

    .line 89
    invoke-virtual {v3, v2, v2}, Lcom/coretools/magnet/engine/CdpClient;->clickAt(FF)V

    const-string v2, "clicked via CDP\n"

    .line 90
    invoke-virtual {v11, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-wide/16 v12, 0x5dc

    .line 91
    invoke-static {v12, v13}, Ljava/lang/Thread;->sleep(J)V

    .line 93
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    const-string v12, "JSON.stringify(window.__R__)"

    .line 94
    invoke-virtual {v2, v7, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 95
    invoke-virtual {v2, v6, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v2

    .line 93
    invoke-virtual {v3, v8, v2}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v2

    .line 96
    invoke-virtual {v11, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v14}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 97
    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v12, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v9, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 100
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "window.__R2__={};document.getElementById(\'btn\').addEventListener(\'click\',function(e){window.__R2__.trusted=e.isTrusted});document.getElementById(\'btn\').click();\'ok\'"

    .line 101
    invoke-virtual {v1, v7, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 102
    invoke-virtual {v1, v6, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    .line 100
    invoke-virtual {v3, v8, v1}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    const-wide/16 v1, 0x1f4

    .line 103
    invoke-static {v1, v2}, Ljava/lang/Thread;->sleep(J)V

    .line 104
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "JSON.stringify(window.__R2__)"

    .line 105
    invoke-virtual {v1, v7, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 106
    invoke-virtual {v1, v6, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    .line 104
    invoke-virtual {v3, v8, v1}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v1

    .line 107
    invoke-virtual {v11, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v14}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 108
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v9, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 110
    invoke-virtual {v3}, Lcom/coretools/magnet/engine/CdpClient;->close()V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_2
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 115
    invoke-static {v9, v5}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 116
    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0, v4}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    array-length v1, v0

    const/4 v15, 0x0

    :goto_3
    if-ge v15, v1, :cond_4

    aget-object v2, v0, v15

    invoke-static {v9, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    add-int/lit8 v15, v15, 0x1

    goto :goto_3

    :catchall_0
    move-exception v0

    goto :goto_5

    :catch_2
    move-exception v0

    :try_start_5
    const-string v1, "ERR "

    .line 112
    invoke-virtual {v11, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v14}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    const-string v1, "err"

    .line 113
    invoke-static {v9, v1, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    .line 115
    invoke-static {v9, v5}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 116
    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0, v4}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    array-length v1, v0

    const/4 v15, 0x0

    :goto_4
    if-ge v15, v1, :cond_4

    aget-object v2, v0, v15

    invoke-static {v9, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    add-int/lit8 v15, v15, 0x1

    goto :goto_4

    :cond_4
    return-void

    .line 115
    :goto_5
    invoke-static {v9, v5}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 116
    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1, v4}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v1

    array-length v2, v1

    const/4 v15, 0x0

    :goto_6
    if-ge v15, v2, :cond_5

    aget-object v3, v1, v15

    invoke-static {v9, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    add-int/lit8 v15, v15, 0x1

    goto :goto_6

    .line 117
    :cond_5
    throw v0
.end method


# virtual methods
.method protected onCreate(Landroid/os/Bundle;)V
    .locals 6

    .line 35
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    const/4 p1, 0x1

    .line 36
    invoke-static {p1}, Landroid/webkit/WebView;->setWebContentsDebuggingEnabled(Z)V

    .line 37
    new-instance v0, Landroid/webkit/WebView;

    invoke-direct {v0, p0}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    .line 38
    invoke-virtual {v0}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    invoke-virtual {v1, p1}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 39
    new-instance p1, Lcom/coretools/magnet/CdpTestActivity$1;

    invoke-direct {p1, p0}, Lcom/coretools/magnet/CdpTestActivity$1;-><init>(Lcom/coretools/magnet/CdpTestActivity;)V

    invoke-virtual {v0, p1}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    .line 44
    invoke-virtual {p0, v0}, Lcom/coretools/magnet/CdpTestActivity;->setContentView(Landroid/view/View;)V

    const-string v1, "https://example.com/"

    const-string v2, "<html><body style=\'margin:0\'><div id=\'btn\' style=\'position:absolute;left:0;top:0;width:300px;height:300px;background:#ddd\'>TAP</div><script>window.__R__ = {};\nvar b = document.getElementById(\'btn\');\nb.addEventListener(\'click\', function(e){ window.__R__.click = {trusted: e.isTrusted, x:e.clientX, y:e.clientY}; });\nb.addEventListener(\'mousedown\', function(e){ window.__R__.down = {trusted: e.isTrusted}; });\nb.addEventListener(\'pointerdown\', function(e){ window.__R__.pointer = {trusted: e.isTrusted}; });\n</script></body></html>"

    const-string v3, "text/html"

    const-string v4, "utf-8"

    const/4 v5, 0x0

    .line 45
    invoke-virtual/range {v0 .. v5}, Landroid/webkit/WebView;->loadDataWithBaseURL(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 47
    new-instance p1, Ljava/lang/Thread;

    new-instance v0, Lcom/coretools/magnet/CdpTestActivity$$ExternalSyntheticLambda0;

    invoke-direct {v0}, Lcom/coretools/magnet/CdpTestActivity$$ExternalSyntheticLambda0;-><init>()V

    invoke-direct {p1, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 118
    invoke-virtual {p1}, Ljava/lang/Thread;->start()V

    return-void
.end method
