.class public Lcom/coretools/magnet/cred/WebRegistrarHost;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/cred/WebRegistrarHost$JsBridge;,
        Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;
    }
.end annotation


# static fields
.field private static final BROWSER_SESSION:Ljava/util/concurrent/Semaphore;


# instance fields
.field private final ctx:Landroid/content/Context;

.field private volatile loadError:Ljava/lang/String;

.field private volatile loaded:Z

.field private final main:Landroid/os/Handler;

.field private ownsBrowserSession:Z

.field private ownsProxyOverride:Z

.field private final pending:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/Integer;",
            "Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;",
            ">;"
        }
    .end annotation
.end field

.field private final seq:Ljava/util/concurrent/atomic/AtomicInteger;

.field private wv:Landroid/webkit/WebView;


# direct methods
.method static constructor <clinit>()V
    .locals 2

    .line 46
    new-instance v0, Ljava/util/concurrent/Semaphore;

    const/4 v1, 0x1

    invoke-direct {v0, v1, v1}, Ljava/util/concurrent/Semaphore;-><init>(IZ)V

    sput-object v0, Lcom/coretools/magnet/cred/WebRegistrarHost;->BROWSER_SESSION:Ljava/util/concurrent/Semaphore;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 2

    .line 60
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 49
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    .line 57
    new-instance v0, Ljava/util/concurrent/ConcurrentHashMap;

    invoke-direct {v0}, Ljava/util/concurrent/ConcurrentHashMap;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->pending:Ljava/util/Map;

    .line 58
    new-instance v0, Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-direct {v0}, Ljava/util/concurrent/atomic/AtomicInteger;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->seq:Ljava/util/concurrent/atomic/AtomicInteger;

    .line 61
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->ctx:Landroid/content/Context;

    return-void
.end method

.method static synthetic access$000(Lcom/coretools/magnet/cred/WebRegistrarHost;)Landroid/webkit/WebView;
    .locals 0

    .line 44
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->createWebView()Landroid/webkit/WebView;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$102(Lcom/coretools/magnet/cred/WebRegistrarHost;Z)Z
    .locals 0

    .line 44
    iput-boolean p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loaded:Z

    return p1
.end method

.method static synthetic access$202(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/lang/String;)Ljava/lang/String;
    .locals 0

    .line 44
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadError:Ljava/lang/String;

    return-object p1
.end method

.method static synthetic access$400(Lcom/coretools/magnet/cred/WebRegistrarHost;)Landroid/os/Handler;
    .locals 0

    .line 44
    iget-object p0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    return-object p0
.end method

.method static synthetic access$600(Lcom/coretools/magnet/cred/WebRegistrarHost;)Z
    .locals 0

    .line 44
    iget-boolean p0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->ownsProxyOverride:Z

    return p0
.end method

.method static synthetic access$602(Lcom/coretools/magnet/cred/WebRegistrarHost;Z)Z
    .locals 0

    .line 44
    iput-boolean p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->ownsProxyOverride:Z

    return p1
.end method

.method static synthetic access$700(Lcom/coretools/magnet/cred/WebRegistrarHost;)V
    .locals 0

    .line 44
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->releaseBrowserSession()V

    return-void
.end method

.method static synthetic access$800(Lcom/coretools/magnet/cred/WebRegistrarHost;)Ljava/util/Map;
    .locals 0

    .line 44
    iget-object p0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->pending:Ljava/util/Map;

    return-object p0
.end method

.method private static await(Ljava/util/concurrent/CountDownLatch;I)V
    .locals 2

    int-to-long v0, p1

    .line 336
    :try_start_0
    sget-object p1, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {p0, v0, v1, p1}, Ljava/util/concurrent/CountDownLatch;->await(JLjava/util/concurrent/TimeUnit;)Z
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method

.method private createWebView()Landroid/webkit/WebView;
    .locals 3

    .line 97
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->wv:Landroid/webkit/WebView;

    if-eqz v0, :cond_0

    return-object v0

    .line 98
    :cond_0
    new-instance v0, Landroid/webkit/WebView;

    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->ctx:Landroid/content/Context;

    invoke-direct {v0, v1}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    .line 99
    invoke-virtual {v0}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    const/4 v2, 0x1

    .line 100
    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 101
    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    .line 102
    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setDatabaseEnabled(Z)V

    const-string v2, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

    .line 105
    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setUserAgentString(Ljava/lang/String;)V

    .line 106
    new-instance v1, Lcom/coretools/magnet/cred/WebRegistrarHost$2;

    invoke-direct {v1, p0}, Lcom/coretools/magnet/cred/WebRegistrarHost$2;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;)V

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    .line 118
    new-instance v1, Lcom/coretools/magnet/cred/WebRegistrarHost$JsBridge;

    const/4 v2, 0x0

    invoke-direct {v1, p0, v2}, Lcom/coretools/magnet/cred/WebRegistrarHost$JsBridge;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Lcom/coretools/magnet/cred/WebRegistrarHost$1;)V

    const-string v2, "AndroidBridge"

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V

    .line 119
    iput-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->wv:Landroid/webkit/WebView;

    return-object v0
.end method

.method private ensure()Landroid/webkit/WebView;
    .locals 5

    .line 65
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    if-eq v0, v1, :cond_3

    .line 68
    iget-boolean v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->ownsBrowserSession:Z

    const/4 v1, 0x1

    if-nez v0, :cond_1

    .line 70
    :try_start_0
    sget-object v0, Lcom/coretools/magnet/cred/WebRegistrarHost;->BROWSER_SESSION:Ljava/util/concurrent/Semaphore;

    sget-object v2, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v3, 0xb4

    invoke-virtual {v0, v3, v4, v2}, Ljava/util/concurrent/Semaphore;->tryAcquire(JLjava/util/concurrent/TimeUnit;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 73
    iput-boolean v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->ownsBrowserSession:Z

    goto :goto_0

    .line 71
    :cond_0
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "\u7b49\u5f85\u6d4f\u89c8\u5668\u4f1a\u8bdd\u8d85\u65f6"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    move-exception v0

    .line 75
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Thread;->interrupt()V

    .line 76
    new-instance v1, Ljava/lang/IllegalStateException;

    const-string v2, "\u6d4f\u89c8\u5668\u4f1a\u8bdd\u5df2\u4e2d\u65ad"

    invoke-direct {v1, v2, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v1

    .line 79
    :cond_1
    :goto_0
    new-instance v0, Ljava/util/concurrent/atomic/AtomicReference;

    invoke-direct {v0}, Ljava/util/concurrent/atomic/AtomicReference;-><init>()V

    .line 80
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v2

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v3

    if-ne v2, v3, :cond_2

    .line 81
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->createWebView()Landroid/webkit/WebView;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicReference;->set(Ljava/lang/Object;)V

    goto :goto_1

    .line 83
    :cond_2
    new-instance v2, Ljava/util/concurrent/CountDownLatch;

    invoke-direct {v2, v1}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    .line 84
    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    new-instance v3, Lcom/coretools/magnet/cred/WebRegistrarHost$1;

    invoke-direct {v3, p0, v0, v2}, Lcom/coretools/magnet/cred/WebRegistrarHost$1;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/util/concurrent/atomic/AtomicReference;Ljava/util/concurrent/CountDownLatch;)V

    invoke-virtual {v1, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    const/16 v1, 0xa

    .line 90
    invoke-static {v2, v1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->await(Ljava/util/concurrent/CountDownLatch;I)V

    .line 92
    :goto_1
    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/webkit/WebView;

    return-object v0

    .line 66
    :cond_3
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "WebRegistrarHost \u7684\u963b\u585e\u65b9\u6cd5\u9700\u8981\u5728\u540e\u53f0\u7ebf\u7a0b\u8c03\u7528"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static jsString(Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    if-nez p0, :cond_0

    const-string p0, "\'\'"

    return-object p0

    .line 349
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    add-int/lit8 v1, v1, 0x8

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    const/16 v1, 0x27

    .line 350
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    const/4 v2, 0x0

    .line 351
    :goto_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v3

    if-ge v2, v3, :cond_8

    .line 352
    invoke-virtual {p0, v2}, Ljava/lang/String;->charAt(I)C

    move-result v3

    const/16 v4, 0x9

    if-eq v3, v4, :cond_7

    const/16 v4, 0xa

    if-eq v3, v4, :cond_6

    const/16 v4, 0xd

    if-eq v3, v4, :cond_5

    if-eq v3, v1, :cond_4

    const/16 v4, 0x5c

    if-eq v3, v4, :cond_3

    const/16 v4, 0x20

    if-ge v3, v4, :cond_2

    const-string v4, "\\u"

    .line 361
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 362
    invoke-static {v3}, Ljava/lang/Integer;->toHexString(I)Ljava/lang/String;

    move-result-object v3

    .line 363
    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v4

    :goto_1
    const/4 v5, 0x4

    if-ge v4, v5, :cond_1

    const/16 v5, 0x30

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    .line 364
    :cond_1
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_2

    .line 366
    :cond_2
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    goto :goto_2

    :cond_3
    const-string v3, "\\\\"

    .line 354
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_2

    :cond_4
    const-string v3, "\\\'"

    .line 355
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_2

    :cond_5
    const-string v3, "\\r"

    .line 357
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_2

    :cond_6
    const-string v3, "\\n"

    .line 356
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_2

    :cond_7
    const-string v3, "\\t"

    .line 358
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :goto_2
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 370
    :cond_8
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 371
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private releaseBrowserSession()V
    .locals 1

    .line 324
    iget-boolean v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->ownsBrowserSession:Z

    if-eqz v0, :cond_0

    const/4 v0, 0x0

    .line 325
    iput-boolean v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->ownsBrowserSession:Z

    .line 326
    sget-object v0, Lcom/coretools/magnet/cred/WebRegistrarHost;->BROWSER_SESSION:Ljava/util/concurrent/Semaphore;

    invoke-virtual {v0}, Ljava/util/concurrent/Semaphore;->release()V

    :cond_0
    return-void
.end method

.method private static sleep(J)V
    .locals 0

    .line 342
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method


# virtual methods
.method public clearCookie(Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 256
    new-instance v0, Ljava/util/concurrent/CountDownLatch;

    const/4 v1, 0x1

    invoke-direct {v0, v1}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    .line 257
    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    new-instance v2, Lcom/coretools/magnet/cred/WebRegistrarHost$9;

    invoke-direct {v2, p0, p1, p2, v0}, Lcom/coretools/magnet/cred/WebRegistrarHost$9;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/lang/String;Ljava/lang/String;Ljava/util/concurrent/CountDownLatch;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    const-wide/16 p1, 0x5

    .line 267
    sget-object v1, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {v0, p1, p2, v1}, Ljava/util/concurrent/CountDownLatch;->await(JLjava/util/concurrent/TimeUnit;)Z

    move-result p1

    if-eqz p1, :cond_0

    return-void

    :cond_0
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "\u6e05\u7406\u767b\u5f55 Cookie \u8d85\u65f6"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method public cookie()Ljava/lang/String;
    .locals 4

    .line 272
    new-instance v0, Ljava/util/concurrent/atomic/AtomicReference;

    const-string v1, ""

    invoke-direct {v0, v1}, Ljava/util/concurrent/atomic/AtomicReference;-><init>(Ljava/lang/Object;)V

    .line 273
    new-instance v2, Ljava/util/concurrent/CountDownLatch;

    const/4 v3, 0x1

    invoke-direct {v2, v3}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    .line 274
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->ensure()Landroid/webkit/WebView;

    move-result-object v3

    if-nez v3, :cond_0

    return-object v1

    .line 276
    :cond_0
    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    new-instance v3, Lcom/coretools/magnet/cred/WebRegistrarHost$10;

    invoke-direct {v3, p0, v0, v2}, Lcom/coretools/magnet/cred/WebRegistrarHost$10;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/util/concurrent/atomic/AtomicReference;Ljava/util/concurrent/CountDownLatch;)V

    invoke-virtual {v1, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    const/4 v1, 0x5

    .line 283
    invoke-static {v2, v1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->await(Ljava/util/concurrent/CountDownLatch;I)V

    .line 284
    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    return-object v0
.end method

.method public destroy()V
    .locals 4

    .line 288
    new-instance v0, Ljava/util/concurrent/CountDownLatch;

    const/4 v1, 0x1

    invoke-direct {v0, v1}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    .line 289
    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->wv:Landroid/webkit/WebView;

    const/4 v2, 0x0

    .line 290
    iput-object v2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->wv:Landroid/webkit/WebView;

    .line 291
    iget-object v2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    new-instance v3, Lcom/coretools/magnet/cred/WebRegistrarHost$11;

    invoke-direct {v3, p0, v1, v0}, Lcom/coretools/magnet/cred/WebRegistrarHost$11;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/util/concurrent/CountDownLatch;)V

    invoke-virtual {v2, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 315
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v2

    if-eq v1, v2, :cond_0

    const/16 v1, 0xa

    invoke-static {v0, v1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->await(Ljava/util/concurrent/CountDownLatch;I)V

    .line 316
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->pending:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;

    .line 317
    iget-object v2, v1, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;->value:Ljava/util/concurrent/atomic/AtomicReference;

    const-string v3, "ERR:WebView destroyed"

    invoke-virtual {v2, v3}, Ljava/util/concurrent/atomic/AtomicReference;->set(Ljava/lang/Object;)V

    .line 318
    iget-object v1, v1, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;->latch:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v1}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    goto :goto_0

    .line 320
    :cond_1
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->pending:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->clear()V

    return-void
.end method

.method public jsEval(Ljava/lang/String;)Ljava/lang/String;
    .locals 10

    .line 211
    new-instance v6, Ljava/util/concurrent/atomic/AtomicReference;

    const-string v0, ""

    invoke-direct {v6, v0}, Ljava/util/concurrent/atomic/AtomicReference;-><init>(Ljava/lang/Object;)V

    .line 212
    new-instance v7, Ljava/util/concurrent/CountDownLatch;

    const/4 v1, 0x1

    invoke-direct {v7, v1}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    .line 213
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->ensure()Landroid/webkit/WebView;

    move-result-object v2

    if-nez v2, :cond_0

    return-object v0

    .line 215
    :cond_0
    iget-object v8, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    new-instance v9, Lcom/coretools/magnet/cred/WebRegistrarHost$7;

    move-object v0, v9

    move-object v1, p0

    move-object v3, p1

    move-object v4, v6

    move-object v5, v7

    invoke-direct/range {v0 .. v5}, Lcom/coretools/magnet/cred/WebRegistrarHost$7;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/lang/String;Ljava/util/concurrent/atomic/AtomicReference;Ljava/util/concurrent/CountDownLatch;)V

    invoke-virtual {v8, v9}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    const/16 p1, 0x14

    .line 230
    invoke-static {v7, p1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->await(Ljava/util/concurrent/CountDownLatch;I)V

    .line 231
    invoke-virtual {v6}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    return-object p1
.end method

.method public jsFetch(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    .line 179
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->ensure()Landroid/webkit/WebView;

    move-result-object v0

    const-string v1, ""

    if-nez v0, :cond_0

    return-object v1

    .line 181
    :cond_0
    iget-object v2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->seq:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v2}, Ljava/util/concurrent/atomic/AtomicInteger;->incrementAndGet()I

    move-result v2

    .line 182
    new-instance v3, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;

    const/4 v4, 0x0

    invoke-direct {v3, v4}, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost$1;)V

    .line 183
    iget-object v4, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->pending:Ljava/util/Map;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    invoke-interface {v4, v5, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 185
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "(function(){var h="

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p4, :cond_1

    const-string p4, "{}"

    .line 186
    :cond_1
    invoke-virtual {v4, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, ";h[\'Content-Type\']=h[\'Content-Type\']||\'application/x-www-form-urlencoded\';var opts={method:"

    invoke-virtual {v4, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 188
    invoke-static {p2}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, ",headers:h,credentials:\'include\'"

    invoke-virtual {v4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-eqz p3, :cond_2

    .line 189
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p4, ",body:"

    invoke-direct {p2, p4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {p3}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :cond_2
    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "};fetch("

    invoke-virtual {v4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 191
    invoke-static {p1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, ",opts).then(function(r){return r.text();}).then(function(t){AndroidBridge.onFetchResult("

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p1, ",t);}).catch(function(e){AndroidBridge.onFetchResult("

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p1, ",\'ERR:\'+(e&&e.message?e.message:e));});return \'ok\';})()"

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 198
    iget-object p2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    new-instance p3, Lcom/coretools/magnet/cred/WebRegistrarHost$6;

    invoke-direct {p3, p0, v0, p1}, Lcom/coretools/magnet/cred/WebRegistrarHost$6;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/lang/String;)V

    invoke-virtual {p2, p3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 203
    iget-object p1, v3, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;->latch:Ljava/util/concurrent/CountDownLatch;

    const/16 p2, 0x1e

    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/WebRegistrarHost;->await(Ljava/util/concurrent/CountDownLatch;I)V

    .line 204
    iget-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->pending:Ljava/util/Map;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p2

    invoke-interface {p1, p2}, Ljava/util/Map;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 205
    iget-object p1, v3, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;->latch:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {p1}, Ljava/util/concurrent/CountDownLatch;->getCount()J

    move-result-wide p1

    const-wide/16 p3, 0x0

    cmp-long p1, p1, p3

    if-eqz p1, :cond_3

    const-string p1, "ERR:fetch timeout"

    return-object p1

    .line 206
    :cond_3
    iget-object p1, v3, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;->value:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-virtual {p1}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    return-object p1
.end method

.method public loadData(Ljava/lang/String;Ljava/lang/String;)Z
    .locals 6

    .line 236
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->ensure()Landroid/webkit/WebView;

    move-result-object v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return v1

    .line 238
    :cond_0
    iput-boolean v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loaded:Z

    const/4 v1, 0x0

    .line 239
    iput-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadError:Ljava/lang/String;

    .line 240
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v2

    if-ne v1, v2, :cond_1

    const-string v3, "text/html"

    const-string v4, "utf-8"

    const/4 v5, 0x0

    move-object v1, p2

    move-object v2, p1

    .line 241
    invoke-virtual/range {v0 .. v5}, Landroid/webkit/WebView;->loadDataWithBaseURL(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    goto :goto_0

    .line 243
    :cond_1
    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    new-instance v2, Lcom/coretools/magnet/cred/WebRegistrarHost$8;

    invoke-direct {v2, p0, v0, p2, p1}, Lcom/coretools/magnet/cred/WebRegistrarHost$8;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 247
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide p1

    const-wide/16 v0, 0x3a98

    add-long/2addr p1, v0

    .line 248
    :goto_1
    iget-boolean v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loaded:Z

    if-nez v0, :cond_2

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    cmp-long v0, v0, p1

    if-gez v0, :cond_2

    const-wide/16 v0, 0xc8

    .line 249
    invoke-static {v0, v1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->sleep(J)V

    goto :goto_1

    .line 251
    :cond_2
    iget-boolean p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loaded:Z

    return p1
.end method

.method public loadError()Ljava/lang/String;
    .locals 1

    .line 169
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadError:Ljava/lang/String;

    return-object v0
.end method

.method public loadUrl(Ljava/lang/String;)Z
    .locals 6

    .line 150
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->ensure()Landroid/webkit/WebView;

    move-result-object v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return v1

    .line 152
    :cond_0
    iput-boolean v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loaded:Z

    const/4 v2, 0x0

    .line 153
    iput-object v2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadError:Ljava/lang/String;

    .line 154
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v2

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v3

    if-ne v2, v3, :cond_1

    .line 155
    invoke-virtual {v0, p1}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    goto :goto_0

    .line 157
    :cond_1
    iget-object v2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->main:Landroid/os/Handler;

    new-instance v3, Lcom/coretools/magnet/cred/WebRegistrarHost$5;

    invoke-direct {v3, p0, v0, p1}, Lcom/coretools/magnet/cred/WebRegistrarHost$5;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/lang/String;)V

    invoke-virtual {v2, v3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 162
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    const-wide/16 v4, 0x4e20

    add-long/2addr v2, v4

    .line 163
    :goto_1
    iget-boolean p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loaded:Z

    if-nez p1, :cond_2

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    cmp-long p1, v4, v2

    if-gez p1, :cond_2

    const-wide/16 v4, 0xc8

    .line 164
    invoke-static {v4, v5}, Lcom/coretools/magnet/cred/WebRegistrarHost;->sleep(J)V

    goto :goto_1

    .line 166
    :cond_2
    iget-boolean p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loaded:Z

    if-eqz p1, :cond_3

    iget-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadError:Ljava/lang/String;

    if-nez p1, :cond_3

    const/4 v1, 0x1

    :cond_3
    return v1
.end method

.method public setProxy(Ljava/net/Proxy;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 125
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->ensure()Landroid/webkit/WebView;

    if-eqz p1, :cond_4

    .line 126
    invoke-virtual {p1}, Ljava/net/Proxy;->type()Ljava/net/Proxy$Type;

    move-result-object v0

    sget-object v1, Ljava/net/Proxy$Type;->DIRECT:Ljava/net/Proxy$Type;

    if-ne v0, v1, :cond_0

    goto/16 :goto_0

    .line 127
    :cond_0
    invoke-virtual {p1}, Ljava/net/Proxy;->type()Ljava/net/Proxy$Type;

    move-result-object v0

    sget-object v1, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    if-ne v0, v1, :cond_3

    invoke-virtual {p1}, Ljava/net/Proxy;->address()Ljava/net/SocketAddress;

    move-result-object v0

    instance-of v0, v0, Ljava/net/InetSocketAddress;

    if-eqz v0, :cond_3

    const-string v0, "PROXY_OVERRIDE"

    .line 130
    invoke-static {v0}, Landroidx/webkit/WebViewFeature;->isFeatureSupported(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_2

    .line 133
    invoke-virtual {p1}, Ljava/net/Proxy;->address()Ljava/net/SocketAddress;

    move-result-object p1

    check-cast p1, Ljava/net/InetSocketAddress;

    .line 134
    new-instance v0, Landroidx/webkit/ProxyConfig$Builder;

    invoke-direct {v0}, Landroidx/webkit/ProxyConfig$Builder;-><init>()V

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "http://"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 135
    invoke-virtual {p1}, Ljava/net/InetSocketAddress;->getHostString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, ":"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/net/InetSocketAddress;->getPort()I

    move-result p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroidx/webkit/ProxyConfig$Builder;->addProxyRule(Ljava/lang/String;)Landroidx/webkit/ProxyConfig$Builder;

    move-result-object p1

    .line 136
    invoke-virtual {p1}, Landroidx/webkit/ProxyConfig$Builder;->build()Landroidx/webkit/ProxyConfig;

    move-result-object p1

    .line 137
    new-instance v0, Ljava/util/concurrent/CountDownLatch;

    const/4 v1, 0x1

    invoke-direct {v0, v1}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    .line 138
    new-instance v2, Lcom/coretools/magnet/cred/WebRegistrarHost$3;

    invoke-direct {v2, p0}, Lcom/coretools/magnet/cred/WebRegistrarHost$3;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;)V

    .line 141
    iput-boolean v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost;->ownsProxyOverride:Z

    .line 142
    invoke-static {}, Landroidx/webkit/ProxyController;->getInstance()Landroidx/webkit/ProxyController;

    move-result-object v1

    new-instance v3, Lcom/coretools/magnet/cred/WebRegistrarHost$4;

    invoke-direct {v3, p0, v0}, Lcom/coretools/magnet/cred/WebRegistrarHost$4;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/util/concurrent/CountDownLatch;)V

    invoke-virtual {v1, p1, v2, v3}, Landroidx/webkit/ProxyController;->setProxyOverride(Landroidx/webkit/ProxyConfig;Ljava/util/concurrent/Executor;Ljava/lang/Runnable;)V

    const-wide/16 v1, 0xa

    .line 145
    sget-object p1, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {v0, v1, v2, p1}, Ljava/util/concurrent/CountDownLatch;->await(JLjava/util/concurrent/TimeUnit;)Z

    move-result p1

    if-eqz p1, :cond_1

    return-void

    :cond_1
    new-instance p1, Ljava/lang/Exception;

    const-string v0, "WebView \u4ee3\u7406\u8bbe\u7f6e\u8d85\u65f6"

    invoke-direct {p1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1

    .line 131
    :cond_2
    new-instance p1, Ljava/lang/Exception;

    const-string v0, "\u5f53\u524d Android System WebView \u4e0d\u652f\u6301\u4ee3\u7406\u8986\u76d6\uff0c\u8bf7\u66f4\u65b0 WebView"

    invoke-direct {p1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1

    .line 128
    :cond_3
    new-instance p1, Ljava/lang/Exception;

    const-string v0, "WebView \u9700\u8981 HTTP \u4ee3\u7406"

    invoke-direct {p1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1

    :cond_4
    :goto_0
    return-void
.end method
