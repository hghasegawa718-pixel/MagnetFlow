.class public Lcom/coretools/magnet/ui/MainActivity;
.super Landroid/app/Activity;
.source "MainActivity.java"


# static fields
.field private static final K_PROXY:Ljava/lang/String; = "proxy"

.field private static final PREFS:Ljava/lang/String; = "cfg"


# instance fields
.field private activeEngine:Lcom/coretools/magnet/engine/LineEngine;

.field private btnStart:Landroid/widget/Button;

.field private btnStop:Landroid/widget/Button;

.field private editMagnet:Landroid/widget/EditText;

.field private final logBuf:Ljava/lang/StringBuilder;

.field private logScroll:Landroid/widget/ScrollView;

.field private progressBar:Landroid/widget/ProgressBar;

.field private router:Lcom/coretools/magnet/engine/MagnetRouter;

.field private volatile running:Z

.field private tvInfo:Landroid/widget/TextView;

.field private tvLog:Landroid/widget/TextView;

.field private tvStatus:Landroid/widget/TextView;

.field private final ui:Landroid/os/Handler;

.field private watchThread:Ljava/lang/Thread;


# direct methods
.method public constructor <init>()V
    .locals 2

    .line 50
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    .line 63
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lcom/coretools/magnet/ui/MainActivity;->ui:Landroid/os/Handler;

    .line 64
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/ui/MainActivity;->logBuf:Ljava/lang/StringBuilder;

    return-void
.end method

.method static synthetic access$000(Lcom/coretools/magnet/ui/MainActivity;)V
    .locals 0

    .line 50
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->start()V

    return-void
.end method

.method static synthetic access$100(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    .locals 0

    .line 50
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->stop(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$1000(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    .locals 0

    .line 50
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->stopUi(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$1100(J)Ljava/lang/String;
    .locals 0

    .line 50
    invoke-static {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->fmt(J)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$1200(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/Button;
    .locals 0

    .line 50
    iget-object p0, p0, Lcom/coretools/magnet/ui/MainActivity;->btnStart:Landroid/widget/Button;

    return-object p0
.end method

.method static synthetic access$1300(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/Button;
    .locals 0

    .line 50
    iget-object p0, p0, Lcom/coretools/magnet/ui/MainActivity;->btnStop:Landroid/widget/Button;

    return-object p0
.end method

.method static synthetic access$1400(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/TextView;
    .locals 0

    .line 50
    iget-object p0, p0, Lcom/coretools/magnet/ui/MainActivity;->tvStatus:Landroid/widget/TextView;

    return-object p0
.end method

.method static synthetic access$1500(Lcom/coretools/magnet/ui/MainActivity;)Z
    .locals 0

    .line 50
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->refillPikpakBySignin()Z

    move-result p0

    return p0
.end method

.method static synthetic access$1600(Lcom/coretools/magnet/ui/MainActivity;)Z
    .locals 0

    .line 50
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->refillSeedrBySignin()Z

    move-result p0

    return p0
.end method

.method static synthetic access$1700(Lcom/coretools/magnet/ui/MainActivity;)Ljava/net/Proxy;
    .locals 0

    .line 50
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->proxy()Ljava/net/Proxy;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$1800(Lcom/coretools/magnet/ui/MainActivity;)Landroid/content/SharedPreferences;
    .locals 0

    .line 50
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->prefs()Landroid/content/SharedPreferences;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$200(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/EditText;
    .locals 0

    .line 50
    iget-object p0, p0, Lcom/coretools/magnet/ui/MainActivity;->editMagnet:Landroid/widget/EditText;

    return-object p0
.end method

.method static synthetic access$300(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    .locals 0

    .line 50
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->toast(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    .locals 0

    .line 50
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->append(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$500(Lcom/coretools/magnet/ui/MainActivity;)Ljava/lang/StringBuilder;
    .locals 0

    .line 50
    iget-object p0, p0, Lcom/coretools/magnet/ui/MainActivity;->logBuf:Ljava/lang/StringBuilder;

    return-object p0
.end method

.method static synthetic access$600(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/TextView;
    .locals 0

    .line 50
    iget-object p0, p0, Lcom/coretools/magnet/ui/MainActivity;->tvLog:Landroid/widget/TextView;

    return-object p0
.end method

.method static synthetic access$700(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/ScrollView;
    .locals 0

    .line 50
    iget-object p0, p0, Lcom/coretools/magnet/ui/MainActivity;->logScroll:Landroid/widget/ScrollView;

    return-object p0
.end method

.method static synthetic access$800(Lcom/coretools/magnet/ui/MainActivity;)Lcom/coretools/magnet/engine/MagnetRouter;
    .locals 0

    .line 50
    iget-object p0, p0, Lcom/coretools/magnet/ui/MainActivity;->router:Lcom/coretools/magnet/engine/MagnetRouter;

    return-object p0
.end method

.method static synthetic access$900(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    .locals 0

    .line 50
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->refillAsync(Ljava/lang/String;)V

    return-void
.end method

.method private append(Ljava/lang/String;)V
    .locals 2

    const-string v0, "CoreTools"

    .line 132
    invoke-static {v0, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 133
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity;->ui:Landroid/os/Handler;

    new-instance v1, Lcom/coretools/magnet/ui/MainActivity$4;

    invoke-direct {v1, p0, p1}, Lcom/coretools/magnet/ui/MainActivity$4;-><init>(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method private buildRouter()Lcom/coretools/magnet/engine/MagnetRouter;
    .locals 9

    .line 158
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->proxy()Ljava/net/Proxy;

    move-result-object v0

    .line 159
    new-instance v1, Lcom/coretools/magnet/engine/MagnetRouter;

    invoke-direct {v1}, Lcom/coretools/magnet/engine/MagnetRouter;-><init>()V

    const/16 v2, 0x8

    new-array v3, v2, [Lcom/coretools/magnet/engine/LineEngine;

    .line 160
    new-instance v4, Lcom/coretools/magnet/line/BtEngine;

    invoke-direct {v4}, Lcom/coretools/magnet/line/BtEngine;-><init>()V

    const/4 v5, 0x0

    aput-object v4, v3, v5

    new-instance v4, Lcom/coretools/magnet/line/WebseedEngine;

    invoke-direct {v4}, Lcom/coretools/magnet/line/WebseedEngine;-><init>()V

    const/4 v6, 0x1

    aput-object v4, v3, v6

    new-instance v4, Lcom/coretools/magnet/line/P2spEngine;

    invoke-direct {v4}, Lcom/coretools/magnet/line/P2spEngine;-><init>()V

    const/4 v6, 0x2

    aput-object v4, v3, v6

    new-instance v4, Lcom/coretools/magnet/line/PikpakEngineV2;

    invoke-direct {v4}, Lcom/coretools/magnet/line/PikpakEngineV2;-><init>()V

    const/4 v6, 0x3

    aput-object v4, v3, v6

    new-instance v4, Lcom/coretools/magnet/line/TeraboxEngine;

    invoke-direct {v4}, Lcom/coretools/magnet/line/TeraboxEngine;-><init>()V

    const/4 v6, 0x4

    aput-object v4, v3, v6

    new-instance v4, Lcom/coretools/magnet/line/TorboxEngine;

    invoke-direct {v4}, Lcom/coretools/magnet/line/TorboxEngine;-><init>()V

    const/4 v6, 0x5

    aput-object v4, v3, v6

    new-instance v4, Lcom/coretools/magnet/line/SeedrEngine;

    invoke-direct {v4}, Lcom/coretools/magnet/line/SeedrEngine;-><init>()V

    const/4 v6, 0x6

    aput-object v4, v3, v6

    new-instance v4, Lcom/coretools/magnet/line/CilizhaiEngine;

    invoke-direct {v4}, Lcom/coretools/magnet/line/CilizhaiEngine;-><init>()V

    const/4 v6, 0x7

    aput-object v4, v3, v6

    .line 167
    invoke-static {p0}, Lcom/coretools/magnet/cred/CredentialLoader;->loadPool(Landroid/content/Context;)Ljava/util/Map;

    move-result-object v4

    :goto_0
    if-ge v5, v2, :cond_1

    .line 168
    aget-object v6, v3, v5

    .line 169
    invoke-interface {v6, v0}, Lcom/coretools/magnet/engine/LineEngine;->setProxy(Ljava/net/Proxy;)V

    .line 170
    invoke-interface {v6}, Lcom/coretools/magnet/engine/LineEngine;->name()Ljava/lang/String;

    move-result-object v7

    invoke-interface {v4, v7}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Ljava/util/List;

    if-eqz v7, :cond_0

    .line 171
    invoke-interface {v7}, Ljava/util/List;->isEmpty()Z

    move-result v8

    if-nez v8, :cond_0

    .line 172
    invoke-interface {v6, v7}, Lcom/coretools/magnet/engine/LineEngine;->setCredentialPool(Ljava/util/List;)V

    .line 174
    :cond_0
    invoke-virtual {v1, v6}, Lcom/coretools/magnet/engine/MagnetRouter;->add(Lcom/coretools/magnet/engine/LineEngine;)Lcom/coretools/magnet/engine/MagnetRouter;

    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    :cond_1
    return-object v1
.end method

.method private static fmt(J)Ljava/lang/String;
    .locals 3

    const-wide/16 v0, 0x400

    cmp-long v0, p0, v0

    if-gez v0, :cond_0

    .line 352
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string p0, "B"

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_0
    const-wide/32 v0, 0x100000

    cmp-long v0, p0, v0

    if-gez v0, :cond_1

    .line 353
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v1, 0x4090000000000000L    # 1024.0

    div-double/2addr p0, v1

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1fKB"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_1
    const-wide/32 v0, 0x40000000

    cmp-long v0, p0, v0

    if-gez v0, :cond_2

    .line 354
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v1, 0x4130000000000000L    # 1048576.0

    div-double/2addr p0, v1

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1fMB"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 355
    :cond_2
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v1, 0x41d0000000000000L    # 1.073741824E9

    div-double/2addr p0, v1

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.2fGB"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private prefs()Landroid/content/SharedPreferences;
    .locals 2

    const-string v0, "cfg"

    const/4 v1, 0x0

    .line 127
    invoke-virtual {p0, v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    return-object v0
.end method

.method private proxy()Ljava/net/Proxy;
    .locals 6

    .line 144
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->prefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "proxy"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_1

    const-string v1, ":"

    .line 145
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-nez v2, :cond_0

    goto :goto_0

    .line 146
    :cond_0
    invoke-virtual {v0, v1}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    .line 150
    :try_start_0
    new-instance v1, Ljava/net/Proxy;

    sget-object v2, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    new-instance v3, Ljava/net/InetSocketAddress;

    const/4 v4, 0x0

    aget-object v4, v0, v4

    .line 151
    invoke-virtual {v4}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v4

    const/4 v5, 0x1

    aget-object v0, v0, v5

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v0

    invoke-direct {v3, v4, v0}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-direct {v1, v2, v3}, Ljava/net/Proxy;-><init>(Ljava/net/Proxy$Type;Ljava/net/SocketAddress;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object v1

    .line 153
    :catchall_0
    sget-object v0, Ljava/net/Proxy;->NO_PROXY:Ljava/net/Proxy;

    return-object v0

    .line 145
    :cond_1
    :goto_0
    sget-object v0, Ljava/net/Proxy;->NO_PROXY:Ljava/net/Proxy;

    return-object v0
.end method

.method private static rate(D)Ljava/lang/String;
    .locals 5

    const-wide/high16 v0, 0x4090000000000000L    # 1024.0

    cmpg-double v2, p0, v0

    if-gez v2, :cond_0

    .line 359
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.0fB/s"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_0
    const-wide/high16 v2, 0x4130000000000000L    # 1048576.0

    cmpg-double v4, p0, v2

    if-gez v4, :cond_1

    .line 360
    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    div-double/2addr p0, v0

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1fKB/s"

    invoke-static {v2, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 361
    :cond_1
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    div-double/2addr p0, v2

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.2fMB/s"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private refillAsync(Ljava/lang/String;)V
    .locals 4

    .line 252
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lcom/coretools/magnet/ui/MainActivity$7;

    invoke-direct {v1, p0, p1}, Lcom/coretools/magnet/ui/MainActivity$7;-><init>(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "refill-"

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 289
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method

.method private refillPikpakBySignin()Z
    .locals 10

    const-string v0, "access_token"

    const-string v1, "pikpak"

    const/4 v2, 0x0

    .line 296
    :try_start_0
    invoke-static {p0}, Lcom/coretools/magnet/cred/CredentialLoader;->loadPool(Landroid/content/Context;)Ljava/util/Map;

    move-result-object v3

    invoke-interface {v3, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/util/List;

    if-eqz v3, :cond_3

    .line 297
    invoke-interface {v3}, Ljava/util/List;->isEmpty()Z

    move-result v4

    if-eqz v4, :cond_0

    goto :goto_1

    .line 298
    :cond_0
    new-instance v4, Lcom/coretools/magnet/cred/PikpakSignin;

    .line 299
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->proxy()Ljava/net/Proxy;

    move-result-object v5

    invoke-direct {v4, v5}, Lcom/coretools/magnet/cred/PikpakSignin;-><init>(Ljava/net/Proxy;)V

    .line 301
    invoke-interface {v3}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v3

    move v5, v2

    :cond_1
    :goto_0
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_2

    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/util/Map;

    .line 302
    invoke-virtual {v4, v6}, Lcom/coretools/magnet/cred/PikpakSignin;->refreshAccount(Ljava/util/Map;)Ljava/util/Map;

    move-result-object v7

    if-eqz v7, :cond_1

    .line 303
    invoke-interface {v7, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v8

    if-eqz v8, :cond_1

    .line 304
    invoke-interface {v7, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Ljava/lang/String;

    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v8

    const/16 v9, 0x14

    if-le v8, v9, :cond_1

    .line 305
    invoke-static {p0, v1, v7}, Lcom/coretools/magnet/cred/AccountPool;->append(Landroid/content/Context;Ljava/lang/String;Ljava/util/Map;)V

    .line 306
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "[pikpak] \u5bc6\u7801\u5237\u65b0\u6210\u529f: "

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v8, "email"

    invoke-interface {v6, v8}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/String;

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v6, " \u2192 \u65b0 token \u5165\u6c60"

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-direct {p0, v6}, Lcom/coretools/magnet/ui/MainActivity;->append(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    :cond_2
    if-lez v5, :cond_3

    const/4 v2, 0x1

    :catchall_0
    :cond_3
    :goto_1
    return v2
.end method

.method private refillSeedrBySignin()Z
    .locals 9

    const-string v0, "seedr"

    const/4 v1, 0x0

    .line 320
    :try_start_0
    invoke-static {p0}, Lcom/coretools/magnet/cred/CredentialLoader;->loadPool(Landroid/content/Context;)Ljava/util/Map;

    move-result-object v2

    invoke-interface {v2, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/List;

    if-eqz v2, :cond_3

    .line 321
    invoke-interface {v2}, Ljava/util/List;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_0

    goto :goto_1

    .line 322
    :cond_0
    new-instance v3, Lcom/coretools/magnet/cred/SeedrSignin;

    .line 323
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->proxy()Ljava/net/Proxy;

    move-result-object v4

    invoke-direct {v3, v4}, Lcom/coretools/magnet/cred/SeedrSignin;-><init>(Ljava/net/Proxy;)V

    .line 325
    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    move v4, v1

    :goto_0
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-eqz v5, :cond_2

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/util/Map;

    .line 326
    invoke-virtual {v3, v5}, Lcom/coretools/magnet/cred/SeedrSignin;->refreshAccount(Ljava/util/Map;)Ljava/util/Map;

    move-result-object v6
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-string v7, "email"

    if-eqz v6, :cond_1

    .line 328
    :try_start_1
    invoke-static {p0, v0, v6}, Lcom/coretools/magnet/cred/AccountPool;->append(Landroid/content/Context;Ljava/lang/String;Ljava/util/Map;)V

    .line 329
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "[seedr] \u8d26\u53f7\u6709\u6548(\u5bc6\u7801\u767b\u5f55\u590d\u7528): "

    invoke-virtual {v6, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-interface {v5, v7}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-direct {p0, v5}, Lcom/coretools/magnet/ui/MainActivity;->append(Ljava/lang/String;)V

    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 332
    :cond_1
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "[seedr] \u6b7b\u53f7: "

    invoke-virtual {v6, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-interface {v5, v7}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-direct {p0, v5}, Lcom/coretools/magnet/ui/MainActivity;->append(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    :cond_2
    if-lez v4, :cond_3

    const/4 v1, 0x1

    :catchall_0
    :cond_3
    :goto_1
    return v1
.end method

.method private static sanitize(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const-string v0, "[\\\\/:*?\"<>|]"

    const-string v1, "_"

    .line 348
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private start()V
    .locals 6

    .line 180
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity;->editMagnet:Landroid/widget/EditText;

    invoke-virtual {v0}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    .line 181
    invoke-static {v0}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_1

    const-string v1, "magnet:"

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_0

    goto :goto_0

    .line 185
    :cond_0
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity;->btnStart:Landroid/widget/Button;

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Landroid/widget/Button;->setEnabled(Z)V

    .line 186
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity;->btnStop:Landroid/widget/Button;

    const/4 v3, 0x1

    invoke-virtual {v1, v3}, Landroid/widget/Button;->setEnabled(Z)V

    .line 187
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity;->progressBar:Landroid/widget/ProgressBar;

    invoke-virtual {v1, v2}, Landroid/widget/ProgressBar;->setProgress(I)V

    .line 188
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity;->tvStatus:Landroid/widget/TextView;

    const-string v4, "\u5e76\u884c\u63a2\u6d4b\u6240\u6709\u7ebf\u8def..."

    invoke-virtual {v1, v4}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 189
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v4, "=== \u63a2\u6d4b: "

    invoke-direct {v1, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v4, 0x3c

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v5

    invoke-static {v4, v5}, Ljava/lang/Math;->min(II)I

    move-result v4

    invoke-virtual {v0, v2, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, " ==="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {p0, v1}, Lcom/coretools/magnet/ui/MainActivity;->append(Ljava/lang/String;)V

    .line 191
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->buildRouter()Lcom/coretools/magnet/engine/MagnetRouter;

    move-result-object v1

    iput-object v1, p0, Lcom/coretools/magnet/ui/MainActivity;->router:Lcom/coretools/magnet/engine/MagnetRouter;

    .line 192
    iput-boolean v3, p0, Lcom/coretools/magnet/ui/MainActivity;->running:Z

    .line 193
    new-instance v1, Ljava/lang/Thread;

    new-instance v2, Lcom/coretools/magnet/ui/MainActivity$5;

    invoke-direct {v2, p0, v0}, Lcom/coretools/magnet/ui/MainActivity$5;-><init>(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    const-string v0, "router-watch"

    invoke-direct {v1, v2, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    iput-object v1, p0, Lcom/coretools/magnet/ui/MainActivity;->watchThread:Ljava/lang/Thread;

    .line 236
    invoke-virtual {v1}, Ljava/lang/Thread;->start()V

    return-void

    :cond_1
    :goto_0
    const-string v0, "\u8bf7\u7c98\u8d34 magnet:?xt=urn:btih:... \u78c1\u529b\u94fe\u63a5"

    .line 182
    invoke-direct {p0, v0}, Lcom/coretools/magnet/ui/MainActivity;->toast(Ljava/lang/String;)V

    return-void
.end method

.method private stop(Ljava/lang/String;)V
    .locals 2

    .line 342
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "\u505c\u6b62: "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lcom/coretools/magnet/ui/MainActivity;->append(Ljava/lang/String;)V

    .line 343
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->stopUi(Ljava/lang/String;)V

    const/4 p1, 0x0

    .line 344
    iput-boolean p1, p0, Lcom/coretools/magnet/ui/MainActivity;->running:Z

    return-void
.end method

.method private stopUi(Ljava/lang/String;)V
    .locals 2

    const/4 v0, 0x0

    .line 240
    iput-boolean v0, p0, Lcom/coretools/magnet/ui/MainActivity;->running:Z

    .line 241
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity;->ui:Landroid/os/Handler;

    new-instance v1, Lcom/coretools/magnet/ui/MainActivity$6;

    invoke-direct {v1, p0, p1}, Lcom/coretools/magnet/ui/MainActivity$6;-><init>(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method private toast(Ljava/lang/String;)V
    .locals 1

    const/4 v0, 0x0

    .line 129
    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    return-void
.end method


# virtual methods
.method protected onCreate(Landroid/os/Bundle;)V
    .locals 3

    .line 71
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    const/high16 p1, 0x7f040000

    .line 72
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->setContentView(I)V

    const p1, 0x7f030002

    .line 74
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/EditText;

    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->editMagnet:Landroid/widget/EditText;

    const/high16 p1, 0x7f030000

    .line 75
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/Button;

    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->btnStart:Landroid/widget/Button;

    const p1, 0x7f030001

    .line 76
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/Button;

    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->btnStop:Landroid/widget/Button;

    const p1, 0x7f030004

    .line 77
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/ProgressBar;

    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->progressBar:Landroid/widget/ProgressBar;

    const p1, 0x7f030007

    .line 78
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/TextView;

    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->tvStatus:Landroid/widget/TextView;

    const p1, 0x7f030005

    .line 79
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/TextView;

    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->tvInfo:Landroid/widget/TextView;

    const p1, 0x7f030006

    .line 80
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/TextView;

    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->tvLog:Landroid/widget/TextView;

    const p1, 0x7f030003

    .line 81
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->findViewById(I)Landroid/view/View;

    move-result-object p1

    check-cast p1, Landroid/widget/ScrollView;

    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->logScroll:Landroid/widget/ScrollView;

    .line 83
    iget-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->btnStop:Landroid/widget/Button;

    const/4 v0, 0x0

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setEnabled(Z)V

    .line 84
    iget-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->progressBar:Landroid/widget/ProgressBar;

    const/16 v1, 0x2710

    invoke-virtual {p1, v1}, Landroid/widget/ProgressBar;->setMax(I)V

    .line 85
    iget-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->progressBar:Landroid/widget/ProgressBar;

    invoke-virtual {p1, v0}, Landroid/widget/ProgressBar;->setProgress(I)V

    .line 87
    iget-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->btnStart:Landroid/widget/Button;

    new-instance v0, Lcom/coretools/magnet/ui/MainActivity$1;

    invoke-direct {v0, p0}, Lcom/coretools/magnet/ui/MainActivity$1;-><init>(Lcom/coretools/magnet/ui/MainActivity;)V

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 90
    iget-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->btnStop:Landroid/widget/Button;

    new-instance v0, Lcom/coretools/magnet/ui/MainActivity$2;

    invoke-direct {v0, p0}, Lcom/coretools/magnet/ui/MainActivity$2;-><init>(Lcom/coretools/magnet/ui/MainActivity;)V

    invoke-virtual {p1, v0}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 93
    iget-object p1, p0, Lcom/coretools/magnet/ui/MainActivity;->editMagnet:Landroid/widget/EditText;

    new-instance v0, Lcom/coretools/magnet/ui/MainActivity$3;

    invoke-direct {v0, p0}, Lcom/coretools/magnet/ui/MainActivity$3;-><init>(Lcom/coretools/magnet/ui/MainActivity;)V

    invoke-virtual {p1, v0}, Landroid/widget/EditText;->setOnLongClickListener(Landroid/view/View$OnLongClickListener;)V

    .line 114
    :try_start_0
    invoke-virtual {p0}, Lcom/coretools/magnet/ui/MainActivity;->getIntent()Landroid/content/Intent;

    move-result-object p1

    const-string v0, "magnet"

    invoke-virtual {p1, v0}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-nez p1, :cond_0

    .line 115
    invoke-virtual {p0}, Lcom/coretools/magnet/ui/MainActivity;->getIntent()Landroid/content/Intent;

    move-result-object p1

    invoke-virtual {p1}, Landroid/content/Intent;->getDataString()Ljava/lang/String;

    move-result-object p1

    :cond_0
    if-eqz p1, :cond_1

    const-string v0, "magnet:"

    .line 116
    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 117
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity;->editMagnet:Landroid/widget/EditText;

    invoke-virtual {v0, p1}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 121
    :catchall_0
    :cond_1
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->prefs()Landroid/content/SharedPreferences;

    move-result-object p1

    const-string v0, "proxy"

    const-string v1, ""

    invoke-interface {p1, v0, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 122
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity;->tvStatus:Landroid/widget/TextView;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "\u5c31\u7eea \u00b7 \u4ee3\u7406 "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-nez v2, :cond_2

    const-string p1, "\u76f4\u8fde"

    :cond_2
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const-string p1, "\u7ebf\u8def: bt / webseed / p2sp / pikpak / terabox / torbox / seedr / cilizhai"

    .line 123
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->append(Ljava/lang/String;)V

    const-string p1, "\u83dc\u5355\u53ef\u8bbe\u7f6e HTTP \u4ee3\u7406\u3002\u6a21\u62df\u5668\u8fde\u63a5\u5bbf\u4e3b\u4ee3\u7406\u53ef\u586b 10.0.2.2:7890\u3002"

    .line 124
    invoke-direct {p0, p1}, Lcom/coretools/magnet/ui/MainActivity;->append(Ljava/lang/String;)V

    invoke-static {p0}, Lcom/coretools/magnet/NewUi;->install(Landroid/app/Activity;)V

    return-void
.end method

.method public onCreateOptionsMenu(Landroid/view/Menu;)Z
    .locals 3

    const-string v0, "\u8bbe\u7f6e\u4ee3\u7406(host:port)"

    const/4 v1, 0x0

    const/4 v2, 0x1

    .line 366
    invoke-interface {p1, v1, v2, v1, v0}, Landroid/view/Menu;->add(IIILjava/lang/CharSequence;)Landroid/view/MenuItem;

    return v2
.end method

.method protected onDestroy()V
    .locals 1

    .line 394
    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    const/4 v0, 0x0

    .line 395
    iput-boolean v0, p0, Lcom/coretools/magnet/ui/MainActivity;->running:Z

    return-void
.end method

.method public onOptionsItemSelected(Landroid/view/MenuItem;)Z
    .locals 4

    .line 372
    invoke-interface {p1}, Landroid/view/MenuItem;->getItemId()I

    move-result v0

    const/4 v1, 0x1

    if-ne v0, v1, :cond_0

    .line 373
    new-instance p1, Landroid/widget/EditText;

    invoke-direct {p1, p0}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    .line 374
    invoke-direct {p0}, Lcom/coretools/magnet/ui/MainActivity;->prefs()Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "proxy"

    const-string v3, "127.0.0.1:7890"

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V

    .line 375
    new-instance v0, Landroid/app/AlertDialog$Builder;

    invoke-direct {v0, p0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v2, "HTTP \u4ee3\u7406\uff08host:port\uff0c\u7559\u7a7a=\u76f4\u8fde\uff09"

    .line 376
    invoke-virtual {v0, v2}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    .line 377
    invoke-virtual {v0, p1}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v0

    new-instance v2, Lcom/coretools/magnet/ui/MainActivity$8;

    invoke-direct {v2, p0, p1}, Lcom/coretools/magnet/ui/MainActivity$8;-><init>(Lcom/coretools/magnet/ui/MainActivity;Landroid/widget/EditText;)V

    const-string p1, "\u4fdd\u5b58"

    .line 378
    invoke-virtual {v0, p1, v2}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    const-string v0, "\u53d6\u6d88"

    const/4 v2, 0x0

    .line 386
    invoke-virtual {p1, v0, v2}, Landroid/app/AlertDialog$Builder;->setNegativeButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object p1

    invoke-virtual {p1}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;

    return v1

    .line 389
    :cond_0
    invoke-super {p0, p1}, Landroid/app/Activity;->onOptionsItemSelected(Landroid/view/MenuItem;)Z

    move-result p1

    return p1
.end method
