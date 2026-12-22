.class public Lcom/coretools/magnet/ui/DownloadService;
.super Landroid/app/Service;
.source "DownloadService.java"


# static fields
.field public static final ACTION_START:Ljava/lang/String; = "com.coretools.magnet.action.START_DOWNLOAD"

.field private static final CHANNEL_ID:Ljava/lang/String; = "download"

.field public static final EXTRA_LINE:Ljava/lang/String; = "line"

.field public static final EXTRA_MAGNET:Ljava/lang/String; = "magnet"

.field public static final EXTRA_NAME:Ljava/lang/String; = "name"

.field private static final K_PROXY:Ljava/lang/String; = "proxy"

.field private static final NOTIF_ID:I = 0x1

.field private static final PREFS:Ljava/lang/String; = "cfg"


# instance fields
.field private volatile progress:I

.field private volatile running:Z

.field private volatile statusText:Ljava/lang/String;

.field private wakeLock:Landroid/os/PowerManager$WakeLock;

.field private wifiLock:Landroid/net/wifi/WifiManager$WifiLock;

.field private workThread:Ljava/lang/Thread;


# direct methods
.method public constructor <init>()V
    .locals 1

    .line 48
    invoke-direct {p0}, Landroid/app/Service;-><init>()V

    const-string v0, "\u51c6\u5907\u4e2d\u2026"

    .line 61
    iput-object v0, p0, Lcom/coretools/magnet/ui/DownloadService;->statusText:Ljava/lang/String;

    return-void
.end method

.method static synthetic access$000(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 48
    invoke-direct {p0, p1, p2, p3}, Lcom/coretools/magnet/ui/DownloadService;->doDownload(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$102(Lcom/coretools/magnet/ui/DownloadService;Z)Z
    .locals 0

    .line 48
    iput-boolean p1, p0, Lcom/coretools/magnet/ui/DownloadService;->running:Z

    return p1
.end method

.method static synthetic access$200(Lcom/coretools/magnet/ui/DownloadService;)V
    .locals 0

    .line 48
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->releaseKeepAliveLocks()V

    return-void
.end method

.method static synthetic access$302(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;)Ljava/lang/String;
    .locals 0

    .line 48
    iput-object p1, p0, Lcom/coretools/magnet/ui/DownloadService;->statusText:Ljava/lang/String;

    return-object p1
.end method

.method static synthetic access$402(Lcom/coretools/magnet/ui/DownloadService;I)I
    .locals 0

    .line 48
    iput p1, p0, Lcom/coretools/magnet/ui/DownloadService;->progress:I

    return p1
.end method

.method static synthetic access$500(Lcom/coretools/magnet/ui/DownloadService;)V
    .locals 0

    .line 48
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->notifyProgress()V

    return-void
.end method

.method static synthetic access$600(J)Ljava/lang/String;
    .locals 0

    .line 48
    invoke-static {p0, p1}, Lcom/coretools/magnet/ui/DownloadService;->fmt(J)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$700(D)Ljava/lang/String;
    .locals 0

    .line 48
    invoke-static {p0, p1}, Lcom/coretools/magnet/ui/DownloadService;->rate(D)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private acquireKeepAliveLocks()V
    .locals 4

    const-string v0, "coretools-dl"

    const/4 v1, 0x0

    .line 127
    :try_start_0
    invoke-virtual {p0}, Lcom/coretools/magnet/ui/DownloadService;->getApplicationContext()Landroid/content/Context;

    move-result-object v2

    const-string v3, "wifi"

    invoke-virtual {v2, v3}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/net/wifi/WifiManager;

    if-eqz v2, :cond_0

    const/4 v3, 0x3

    .line 129
    invoke-virtual {v2, v3, v0}, Landroid/net/wifi/WifiManager;->createWifiLock(ILjava/lang/String;)Landroid/net/wifi/WifiManager$WifiLock;

    move-result-object v2

    iput-object v2, p0, Lcom/coretools/magnet/ui/DownloadService;->wifiLock:Landroid/net/wifi/WifiManager$WifiLock;

    .line 130
    invoke-virtual {v2}, Landroid/net/wifi/WifiManager$WifiLock;->isHeld()Z

    move-result v2

    if-nez v2, :cond_0

    .line 131
    iget-object v2, p0, Lcom/coretools/magnet/ui/DownloadService;->wifiLock:Landroid/net/wifi/WifiManager$WifiLock;

    invoke-virtual {v2}, Landroid/net/wifi/WifiManager$WifiLock;->acquire()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 135
    :catchall_0
    iput-object v1, p0, Lcom/coretools/magnet/ui/DownloadService;->wifiLock:Landroid/net/wifi/WifiManager$WifiLock;

    .line 138
    :cond_0
    :goto_0
    :try_start_1
    invoke-virtual {p0}, Lcom/coretools/magnet/ui/DownloadService;->getApplicationContext()Landroid/content/Context;

    move-result-object v2

    const-string v3, "power"

    invoke-virtual {v2, v3}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/os/PowerManager;

    if-eqz v2, :cond_1

    const/4 v3, 0x1

    .line 140
    invoke-virtual {v2, v3, v0}, Landroid/os/PowerManager;->newWakeLock(ILjava/lang/String;)Landroid/os/PowerManager$WakeLock;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/ui/DownloadService;->wakeLock:Landroid/os/PowerManager$WakeLock;

    .line 141
    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->isHeld()Z

    move-result v0

    if-nez v0, :cond_1

    .line 142
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService;->wakeLock:Landroid/os/PowerManager$WakeLock;

    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->acquire()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_1

    .line 146
    :catchall_1
    iput-object v1, p0, Lcom/coretools/magnet/ui/DownloadService;->wakeLock:Landroid/os/PowerManager$WakeLock;

    :cond_1
    :goto_1
    return-void
.end method

.method private buildNotification()Landroid/app/Notification;
    .locals 5

    .line 285
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/coretools/magnet/ui/MainActivity;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const/high16 v1, 0x20000000

    .line 286
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;

    const/4 v1, 0x0

    const/high16 v2, 0xc000000

    .line 287
    invoke-static {p0, v1, v0, v2}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object v0

    .line 293
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v3, 0x1a

    if-lt v2, v3, :cond_0

    .line 294
    new-instance v2, Landroid/app/Notification$Builder;

    const-string v3, "download"

    invoke-direct {v2, p0, v3}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    goto :goto_0

    .line 296
    :cond_0
    new-instance v2, Landroid/app/Notification$Builder;

    invoke-direct {v2, p0}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V

    :goto_0
    const v3, 0x1080081

    .line 298
    invoke-virtual {v2, v3}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    move-result-object v3

    const-string v4, "CoreTools \u78c1\u529b\u4e0b\u8f7d"

    .line 299
    invoke-virtual {v3, v4}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object v3

    iget-object v4, p0, Lcom/coretools/magnet/ui/DownloadService;->statusText:Ljava/lang/String;

    .line 300
    invoke-virtual {v3, v4}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    move-result-object v3

    .line 301
    invoke-virtual {v3, v0}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    move-result-object v0

    const/4 v3, 0x1

    .line 302
    invoke-virtual {v0, v3}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;

    move-result-object v0

    const/16 v3, 0x64

    iget v4, p0, Lcom/coretools/magnet/ui/DownloadService;->progress:I

    .line 303
    invoke-virtual {v0, v3, v4, v1}, Landroid/app/Notification$Builder;->setProgress(IIZ)Landroid/app/Notification$Builder;

    .line 304
    invoke-virtual {v2}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object v0

    return-object v0
.end method

.method private buildRouter(Ljava/net/Proxy;)Lcom/coretools/magnet/engine/MagnetRouter;
    .locals 8

    .line 235
    new-instance v0, Lcom/coretools/magnet/engine/MagnetRouter;

    invoke-direct {v0}, Lcom/coretools/magnet/engine/MagnetRouter;-><init>()V

    const/16 v1, 0x9

    new-array v2, v1, [Lcom/coretools/magnet/engine/LineEngine;

    .line 236
    new-instance v3, Lcom/coretools/magnet/line/BtEngineV2;

    invoke-direct {v3}, Lcom/coretools/magnet/line/BtEngineV2;-><init>()V

    const/4 v4, 0x0

    aput-object v3, v2, v4

    new-instance v3, Lcom/coretools/magnet/line/WebseedEngine;

    invoke-direct {v3}, Lcom/coretools/magnet/line/WebseedEngine;-><init>()V

    const/4 v5, 0x1

    aput-object v3, v2, v5

    new-instance v3, Lcom/coretools/magnet/line/P2spEngine;

    invoke-direct {v3}, Lcom/coretools/magnet/line/P2spEngine;-><init>()V

    const/4 v5, 0x2

    aput-object v3, v2, v5

    new-instance v3, Lcom/coretools/magnet/line/PikpakEngineV2;

    invoke-direct {v3}, Lcom/coretools/magnet/line/PikpakEngineV2;-><init>()V

    const/4 v5, 0x3

    aput-object v3, v2, v5

    new-instance v3, Lcom/coretools/magnet/line/TeraboxEngine;

    invoke-direct {v3}, Lcom/coretools/magnet/line/TeraboxEngine;-><init>()V

    const/4 v5, 0x4

    aput-object v3, v2, v5

    new-instance v3, Lcom/coretools/magnet/line/TorboxEngine;

    invoke-direct {v3}, Lcom/coretools/magnet/line/TorboxEngine;-><init>()V

    const/4 v5, 0x5

    aput-object v3, v2, v5

    new-instance v3, Lcom/coretools/magnet/line/SeedrEngine;

    invoke-direct {v3}, Lcom/coretools/magnet/line/SeedrEngine;-><init>()V

    const/4 v5, 0x6

    aput-object v3, v2, v5

    new-instance v3, Lcom/coretools/magnet/line/CilizhaiEngine;

    invoke-direct {v3}, Lcom/coretools/magnet/line/CilizhaiEngine;-><init>()V

    const/4 v5, 0x7

    aput-object v3, v2, v5

    new-instance v3, Lcom/coretools/magnet/line/XunleiEngine;

    invoke-direct {v3}, Lcom/coretools/magnet/line/XunleiEngine;-><init>()V

    const/16 v5, 0x8

    aput-object v3, v2, v5

    .line 241
    invoke-static {p0}, Lcom/coretools/magnet/cred/CredentialLoader;->loadPool(Landroid/content/Context;)Ljava/util/Map;

    move-result-object v3

    :goto_0
    if-ge v4, v1, :cond_1

    .line 242
    aget-object v5, v2, v4

    .line 243
    invoke-interface {v5, p1}, Lcom/coretools/magnet/engine/LineEngine;->setProxy(Ljava/net/Proxy;)V

    .line 244
    invoke-interface {v5}, Lcom/coretools/magnet/engine/LineEngine;->name()Ljava/lang/String;

    move-result-object v6

    invoke-interface {v3, v6}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/util/List;

    if-eqz v6, :cond_0

    .line 245
    invoke-interface {v6}, Ljava/util/List;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_0

    .line 246
    invoke-interface {v5, v6}, Lcom/coretools/magnet/engine/LineEngine;->setCredentialPool(Ljava/util/List;)V

    .line 248
    :cond_0
    invoke-virtual {v0, v5}, Lcom/coretools/magnet/engine/MagnetRouter;->add(Lcom/coretools/magnet/engine/LineEngine;)Lcom/coretools/magnet/engine/MagnetRouter;

    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    :cond_1
    return-object v0
.end method

.method private createChannel()V
    .locals 4

    .line 272
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1a

    if-lt v0, v1, :cond_0

    .line 273
    new-instance v0, Landroid/app/NotificationChannel;

    const-string v1, "\u78c1\u529b\u4e0b\u8f7d"

    const/4 v2, 0x2

    const-string v3, "download"

    invoke-direct {v0, v3, v1, v2}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V

    const-string v1, "\u4e0b\u8f7d\u8fdb\u5ea6\u4e0e\u4fdd\u6d3b"

    .line 275
    invoke-virtual {v0, v1}, Landroid/app/NotificationChannel;->setDescription(Ljava/lang/String;)V

    const/4 v1, 0x0

    .line 276
    invoke-virtual {v0, v1}, Landroid/app/NotificationChannel;->setShowBadge(Z)V

    const-string v1, "notification"

    .line 277
    invoke-virtual {p0, v1}, Lcom/coretools/magnet/ui/DownloadService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/app/NotificationManager;

    if-eqz v1, :cond_0

    .line 279
    invoke-virtual {v1, v0}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    :cond_0
    return-void
.end method

.method private doDownload(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 11

    invoke-static/range {p1 .. p1}, Lcom/coretools/magnet/LiveTask;->start(Ljava/lang/String;)V

    # 下载前把 socket 绑到 WiFi：Android 用 fwmark 选路由，
    # 系统默认网络是移动数据时，看着连 WiFi 其实全程烧流量。
    invoke-virtual {p0}, Lcom/coretools/magnet/ui/DownloadService;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    invoke-static {v0}, Lcom/coretools/magnet/NetBind;->preferWifi(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v0

    # 记下这条任务实际走的线路，完成时写进 tasks.jsonl 的 source 字段
    invoke-static {p2}, Lcom/coretools/magnet/LiveTask;->setLine(Ljava/lang/String;)V

    const-string v9, "DlSvc"
    const-string v10, "1 after LiveTask.start"
    invoke-static/range {v9 .. v10}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const-string v0, "dl-"

    .line 173
    :try_start_0
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->proxy()Ljava/net/Proxy;

    move-result-object v1
    const-string v9, "DlSvc"
    const-string v10, "2 proxy done"
    invoke-static/range {v9 .. v10}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 174
    invoke-direct {p0, v1}, Lcom/coretools/magnet/ui/DownloadService;->buildRouter(Ljava/net/Proxy;)Lcom/coretools/magnet/engine/MagnetRouter;

    move-result-object v1
    const-string v9, "DlSvc"
    const-string v10, "3 router done"
    invoke-static/range {v9 .. v10}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const/4 v2, 0x0

    # line extra 有时是空的（DownloadService$1 构造参数在特定时序下会被覆盖），
    # 空的 line 会让 MagnetRouter.engineOf 返回 null，走进「无对应引擎」直接失败。
    # 退回 RetryPlan.current（真正在跑的那条线）。
    invoke-static {p2}, Lcom/coretools/magnet/RetryPlan;->isEmpty(Ljava/lang/String;)Z
    move-result v9
    if-eqz v9, :line_check2

    sget-object p2, Lcom/coretools/magnet/RetryPlan;->current:Ljava/lang/String;

    const-string v9, "DlSvc"

    const-string v10, "line extra empty -> fallback RetryPlan.current"

    invoke-static/range {v9 .. v10}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :line_check2
    # RetryPlan.current 也可能是空串（新代际刚 bump 过）。
    # 空串会让 engineOf 返回 null，任务直接「无对应引擎」失败。
    if-eqz p2, :line_default

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result v9

    if-nez v9, :line_ok

    :line_default
    const-string p2, "bt"

    const-string v9, "DlSvc"

    const-string v10, "line still empty -> default bt"

    invoke-static/range {v9 .. v10}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :line_ok
    if-nez p2, :cond_0

    move-object v1, v2

    goto :goto_0

    .line 175
    :cond_0
    invoke-virtual {v1, p2}, Lcom/coretools/magnet/engine/MagnetRouter;->engineOf(Ljava/lang/String;)Lcom/coretools/magnet/engine/LineEngine;

    move-result-object v1

    :goto_0
    if-nez v1, :cond_1

    const-string p1, "\u65e0\u5bf9\u5e94\u5f15\u64ce"

    .line 177
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/DownloadService;->notifyFailure(Ljava/lang/String;)V

    return-void

    .line 181
    :cond_1
    new-instance v3, Ljava/io/File;

    # 关键性能点：/sdcard 走 FUSE（内核<->用户态多次切换），高速写入时是主要瓶颈。
    # 改成写 App 内部存储（ext4 直写），下完再由 TaskStore.sweep 搬到外部目录。
    invoke-virtual {p0}, Lcom/coretools/magnet/ui/DownloadService;->getFilesDir()Ljava/io/File;

    move-result-object v2

    const-string v4, "downloads"

    invoke-direct {v3, v2, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 182
    invoke-virtual {v3}, Ljava/io/File;->mkdirs()Z

    if-eqz p3, :cond_2

    .line 184
    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result v2

    if-lez v2, :cond_2

    goto :goto_2

    .line 186
    :cond_2
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {p1}, Lcom/coretools/magnet/ui/DownloadService;->infohash(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_3

    invoke-static {p1}, Lcom/coretools/magnet/ui/DownloadService;->infohash(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    goto :goto_1

    :cond_3
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    invoke-static {v4, v5}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v0

    :goto_1
    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    :goto_2
    const-string v0, "bt"

    .line 187
    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    goto :goto_3

    :cond_4
    new-instance v0, Ljava/io/File;

    invoke-static {p3}, Lcom/coretools/magnet/ui/DownloadService;->sanitize(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-direct {v0, v3, p3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    move-object v3, v0

    :goto_3
    const/4 p3, 0x1

    new-array p3, p3, [J

    const/4 v0, 0x0

    const-wide/16 v4, 0x0

    aput-wide v4, p3, v0

    .line 190
    new-instance v0, Lcom/coretools/magnet/ui/DownloadService$2;

    invoke-direct {v0, p0, p2, p3}, Lcom/coretools/magnet/ui/DownloadService$2;-><init>(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;[J)V

    .line 221
    const-string v9, "DlSvc"
    const-string v10, "4 calling engine.download"
    invoke-static/range {v9 .. v10}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    invoke-interface {v1, p1, v3, v0}, Lcom/coretools/magnet/engine/LineEngine;->download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z

    move-result p1

    # 用户取消时 engine 返回 false，不会走到下面 finish()，
    # running 永远是 true → 卡片永远挂着。这里补一个取消分支。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->cancelled()Z

    move-result p3

    if-eqz p3, :not_cancelled_after_engine

    const-string v9, "DlSvc"

    const-string v10, "engine returned false but cancelled -> finish"

    invoke-static {v9, v10}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    invoke-static {}, Lcom/coretools/magnet/LiveTask;->finish()V

    # 取消后直接返回，不要再往下走去搬文件
    return-void

    :not_cancelled_after_engine
    if-eqz p1, :skip_ok_signal
    # 原来只有 BtDownload 会调 LiveTask.finish()，cilizhai/torbox/seedr
    # 这些走 LineEngine 的线路完成后 running 一直为 true，
    # 界面就永远停在"下载中"（进度 100% 但不切已完成）。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->finish()V

    invoke-static {}, Lcom/coretools/magnet/RetryPlan;->noteSuccess()V

    # 只补录明确的单个产物，不猜测共享目录中的最大文件。
    move-object v6, p0
    move-object v7, p2
    move-object v8, v3
    invoke-static {v6, v7, v8}, Lcom/coretools/magnet/TaskStore;->addFile(Landroid/content/Context;Ljava/lang/String;Ljava/io/File;)V

    :skip_ok_signal
    if-nez p1, :cond_5

        const-string v0, "DlSvc"
    invoke-static {v0, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

const-string p1, "\u4e0b\u8f7d\u5931\u8d25"

    .line 223
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/DownloadService;->notifyFailure(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_4

    :catchall_0
    move-exception p1

    .line 226
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "\u5f02\u5e38: "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/DownloadService;->notifyFailure(Ljava/lang/String;)V

    :cond_5
    :goto_4
    invoke-static {p0}, Lcom/coretools/magnet/TaskStore;->sweep(Landroid/content/Context;)V

    return-void
.end method

.method private static fmt(J)Ljava/lang/String;
    .locals 3

    const-wide/16 v0, 0x400

    cmp-long v0, p0, v0

    if-gez v0, :cond_0

    .line 336
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string p0, " B"

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_0
    long-to-double p0, p0

    const-wide/high16 v0, 0x4090000000000000L    # 1024.0

    div-double/2addr p0, v0

    cmpg-double v2, p0, v0

    if-gez v2, :cond_1

    .line 338
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1f KB"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_1
    div-double/2addr p0, v0

    cmpg-double v2, p0, v0

    if-gez v2, :cond_2

    .line 340
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1f MB"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 341
    :cond_2
    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    div-double/2addr p0, v0

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.2f GB"

    invoke-static {v2, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static infohash(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    :cond_0
    const-string v1, "[?&]xt=urn:btih:([0-9a-fA-F]{40})"

    .line 331
    invoke-static {v1}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p0

    .line 332
    invoke-virtual {p0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object v0

    :cond_1
    return-object v0
.end method

.method private notifyFailure(Ljava/lang/String;)V
    .locals 1

    # 所有失败分支的统一出口。doDownload 开头就 LiveTask.start() 把 running
    # 置成 true，之后 engineOf 返回 null / 直链拿不到 / 引擎返回 false 都会
    # 直接 return-void，没人把 running 设回 false —— 表现就是卡片永远挂着、
    # 点取消也消失不掉。这里统一兜底：任何失败都先收尾。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->finish()V

    # 失败信号落盘：换线逻辑在 Java 侧（RetryWatch）读它决定要不要换下一条。
    # 这里只调一个静态 void 方法，不引入返回值/类型推断，避免 VerifyError。
    invoke-static {p1}, Lcom/coretools/magnet/RetryPlan;->noteFailure(Ljava/lang/String;)V

    .line 315
    iput-object p1, p0, Lcom/coretools/magnet/ui/DownloadService;->statusText:Ljava/lang/String;

    .line 316
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->notifyProgress()V

    return-void
.end method

.method private notifyProgress()V
    .locals 3

    const-string v0, "notification"

    .line 308
    invoke-virtual {p0, v0}, Lcom/coretools/magnet/ui/DownloadService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    if-eqz v0, :cond_0

    const/4 v1, 0x1

    .line 310
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->buildNotification()Landroid/app/Notification;

    move-result-object v2

    invoke-virtual {v0, v1, v2}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V

    :cond_0
    return-void
.end method

.method private proxy()Ljava/net/Proxy;
    .locals 6

    const-string v0, "cfg"

    const/4 v1, 0x0

    .line 254
    invoke-virtual {p0, v0, v1}, Lcom/coretools/magnet/ui/DownloadService;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "proxy"

    const-string v3, ""

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_1

    const-string v2, ":"

    .line 255
    invoke-virtual {v0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v3

    if-nez v3, :cond_0

    goto :goto_0

    .line 258
    :cond_0
    invoke-virtual {v0, v2}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    .line 260
    :try_start_0
    new-instance v2, Ljava/net/Proxy;

    sget-object v3, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    new-instance v4, Ljava/net/InetSocketAddress;

    aget-object v1, v0, v1

    .line 261
    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    const/4 v5, 0x1

    aget-object v0, v0, v5

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v0

    invoke-direct {v4, v1, v0}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-direct {v2, v3, v4}, Ljava/net/Proxy;-><init>(Ljava/net/Proxy$Type;Ljava/net/SocketAddress;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object v2

    .line 263
    :catchall_0
    sget-object v0, Ljava/net/Proxy;->NO_PROXY:Ljava/net/Proxy;

    return-object v0

    .line 256
    :cond_1
    :goto_0
    sget-object v0, Ljava/net/Proxy;->NO_PROXY:Ljava/net/Proxy;

    return-object v0
.end method

.method private static rate(D)Ljava/lang/String;
    .locals 3

    const-wide/16 v0, 0x0

    cmpg-double v0, p0, v0

    if-gtz v0, :cond_0

    const-string p0, ""

    return-object p0

    :cond_0
    const-wide/high16 v0, 0x4090000000000000L    # 1024.0

    cmpg-double v2, p0, v0

    if-gez v2, :cond_1

    .line 346
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.0f B/s"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_1
    div-double/2addr p0, v0

    cmpg-double v2, p0, v0

    if-gez v2, :cond_2

    .line 348
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.0f KB/s"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 349
    :cond_2
    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    div-double/2addr p0, v0

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1f MB/s"

    invoke-static {v2, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private releaseKeepAliveLocks()V
    .locals 2

    .line 151
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService;->wifiLock:Landroid/net/wifi/WifiManager$WifiLock;

    const/4 v1, 0x0

    if-eqz v0, :cond_1

    .line 153
    :try_start_0
    invoke-virtual {v0}, Landroid/net/wifi/WifiManager$WifiLock;->isHeld()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 154
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService;->wifiLock:Landroid/net/wifi/WifiManager$WifiLock;

    invoke-virtual {v0}, Landroid/net/wifi/WifiManager$WifiLock;->release()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 158
    :catchall_0
    :cond_0
    iput-object v1, p0, Lcom/coretools/magnet/ui/DownloadService;->wifiLock:Landroid/net/wifi/WifiManager$WifiLock;

    .line 160
    :cond_1
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService;->wakeLock:Landroid/os/PowerManager$WakeLock;

    if-eqz v0, :cond_3

    .line 162
    :try_start_1
    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->isHeld()Z

    move-result v0

    if-eqz v0, :cond_2

    .line 163
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService;->wakeLock:Landroid/os/PowerManager$WakeLock;

    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->release()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 167
    :catchall_1
    :cond_2
    iput-object v1, p0, Lcom/coretools/magnet/ui/DownloadService;->wakeLock:Landroid/os/PowerManager$WakeLock;

    :cond_3
    return-void
.end method

.method private static sanitize(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const-string v0, "[\\\\/:*?\"<>|]"

    const-string v1, "_"

    .line 324
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private startDownload(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    # 新代际：旧线程收尾时会发现自己不是当前代，从而不回滚状态
    invoke-static {}, Lcom/coretools/magnet/RetryPlan;->bump()I

    const/4 v0, 0x1

    .line 104
    iput-boolean v0, p0, Lcom/coretools/magnet/ui/DownloadService;->running:Z

    .line 105
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "\u51c6\u5907\u4e0b\u8f7d "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p2, :cond_0

    const-string v1, ""

    goto :goto_0

    :cond_0
    move-object v1, p2

    :goto_0
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "\u2026"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/ui/DownloadService;->statusText:Ljava/lang/String;

    const/4 v0, 0x0

    .line 106
    iput v0, p0, Lcom/coretools/magnet/ui/DownloadService;->progress:I

    .line 107
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->acquireKeepAliveLocks()V

    .line 108
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->notifyProgress()V

    .line 109
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/coretools/magnet/ui/DownloadService$1;

    invoke-direct {v1, p0, p1, p2, p3}, Lcom/coretools/magnet/ui/DownloadService$1;-><init>(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    const-string p1, "download-service"

    invoke-direct {v0, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    iput-object v0, p0, Lcom/coretools/magnet/ui/DownloadService;->workThread:Ljava/lang/Thread;

    # 取消看门狗：云端线路在转存阶段没有进度回调，gate() 挂不到，
    # 只能靠定时检查打断工作线程，否则取消按钮在转存阶段完全没反应。
    invoke-static {p0, v0}, Lcom/coretools/magnet/LiveTask;->armWatchdog(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 121
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method


# virtual methods
.method public onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    .locals 0

    const/4 p1, 0x0

    return-object p1
.end method

.method public onCreate()V
    .locals 0

    .line 68
    invoke-super {p0}, Landroid/app/Service;->onCreate()V

    .line 69
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->createChannel()V

    return-void
.end method

.method public onDestroy()V
    .locals 0

    .line 95
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->releaseKeepAliveLocks()V

    .line 96
    invoke-super {p0}, Landroid/app/Service;->onDestroy()V

    return-void
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .locals 10

    # Enter foreground once, including on cancellation or malformed intents.
    invoke-direct {p0}, Lcom/coretools/magnet/ui/DownloadService;->buildNotification()Landroid/app/Notification;
    move-result-object v2
    const/4 v1, 0x1
    invoke-virtual {p0, v1, v2}, Lcom/coretools/magnet/ui/DownloadService;->startForeground(ILandroid/app/Notification;)V

    # 每次进来都确保 LiveTask.appCtx 有值。
    # 原来只有 PoolService.onCreate 会赋它，用户直接点下载时
    # appCtx 是 null，ctl_cancel / ctl_pause 全部读不到，
    # 界面上点取消根本没反应。
    # 取消标志还在就别启动新任务：用户点取消后，RetryPlan / PoolService
    # 可能还会往这里打一次 START_DOWNLOAD，导致界面又冒出「准备中」。
    new-instance v0, Ljava/io/File;
    const-string v1, "/data/data/com.coretools.magnet/files/ctl_cancel"
    invoke-direct {v0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V
    invoke-virtual {v0}, Ljava/io/File;->exists()Z
    move-result v0
    if-eqz v0, :not_cancelled_svc
    const-string v0, "CoreTools"
    const-string v1, "DownloadService: ctl_cancel 仍在，拒绝启动新任务"
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    # 顺手把残留的 nextline 清掉，避免下次又拉起来
    new-instance v0, Ljava/io/File;
    const-string v1, "/data/data/com.coretools.magnet/files/nextline.txt"
    invoke-direct {v0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V
    invoke-virtual {v0}, Ljava/io/File;->delete()Z
    invoke-virtual {p0}, Lcom/coretools/magnet/ui/DownloadService;->stopSelf()V
    const/4 v0, 0x2
    return v0
    :not_cancelled_svc
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->ensureCtx()V

    invoke-virtual {p0}, Lcom/coretools/magnet/ui/DownloadService;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/LiveTask;->appCtx:Landroid/content/Context;

    const/4 p2, 0x0

    if-nez p1, :cond_0

    move-object p3, p2

    goto :goto_0

    :cond_0
    const-string p3, "magnet"

    .line 74
    invoke-virtual {p1, p3}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    :goto_0
    if-nez p1, :cond_1

    move-object v0, p2

    goto :goto_1

    :cond_1
    const-string v0, "line"

    .line 75
    invoke-virtual {p1, v0}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    :goto_1

    # force 必须在 p1 还是 Intent 时读（后面 const/4 p1,0x2 会把它变成返回值）
    const/4 v3, 0x0

    if-eqz p1, :force_read_done

    # getBooleanExtra(String, Z) 需要 3 个寄存器：this + key + 默认值
    const-string v4, "force"

    const/4 v3, 0x0

    invoke-virtual {p1, v4, v3}, Landroid/content/Intent;->getBooleanExtra(Ljava/lang/String;Z)Z

    move-result v3

    :force_read_done
    if-nez p1, :cond_2

    goto :goto_2

    :cond_2
    const-string p2, "name"

    .line 76
    invoke-virtual {p1, p2}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    :goto_2
    # 把 Intent 存进全新的 v5：v4 已被 "force" 字符串占用，复用会触发 VerifyError
    move-object v5, p1

    const/4 p1, 0x2

    if-eqz p3, :cond_5

    .line 77
    invoke-virtual {p3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_3

    goto :goto_3

    :cond_3
    .line 82
    iget-boolean v1, p0, Lcom/coretools/magnet/ui/DownloadService;->running:Z

    # running==true 才排队；running==false 直接开始（之前极性反了，导致冷启动永远只排队）
    if-nez v1, :cond_pending

    .line 83
    # 只有真要执行时才设置候选（避免排队 intent 污染当前任务的 cand）
    invoke-static {v5}, Lcom/coretools/magnet/RetryPlan;->setCandidatesFrom(Landroid/content/Intent;)V

    invoke-direct {p0, p3, v0, p2}, Lcom/coretools/magnet/ui/DownloadService;->startDownload(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    goto :cond_4

    :cond_pending
    # v3 是 :goto_1 处读到的 force；force!=0 → 抢占（force==0 才排队）
    if-nez v3, :cond_force

    invoke-static {p3, v0}, Lcom/coretools/magnet/RetryPlan;->setPendingFor(Ljava/lang/String;Ljava/lang/String;)V

    goto :cond_4

    :cond_force
    # 抢占式换线：必须先把旧任务停掉。
    # 原来这里直接 startDownload，旧线程仍在跑，于是同一个资源出现两条卡片
    # （一条 torbox 一条 terabox），取消一次只停一个，要取消两次才干净。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->requestCancel()V

    # 等旧线程真正退出（gate() 抛 Cancelled 需要一点时间），最多 3 秒
    const/4 v6, 0x0

    :wait_old
    sget-boolean v7, Lcom/coretools/magnet/LiveTask;->running:Z

    if-nez v7, :old_gone

    const/16 v7, 0x14

    if-lt v6, v7, :old_gone

    const-wide/16 v8, 0x96

    :try_start_w
    invoke-static {v8, v9}, Ljava/lang/Thread;->sleep(J)V
    :try_end_w
    .catch Ljava/lang/InterruptedException; {:try_start_w .. :try_end_w} :catch_w

    goto :wait_w2

    :catch_w
    goto :old_gone

    :wait_w2
    add-int/lit8 v6, v6, 0x1

    goto :wait_old

    :old_gone
    invoke-static {v5}, Lcom/coretools/magnet/RetryPlan;->setCandidatesFrom(Landroid/content/Intent;)V

    invoke-direct {p0, p3, v0, p2}, Lcom/coretools/magnet/ui/DownloadService;->startDownload(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    :cond_4
    return p1

    .line 78
    :cond_5
    :goto_3
    invoke-virtual {p0}, Lcom/coretools/magnet/ui/DownloadService;->stopSelf()V

    return p1
.end method
