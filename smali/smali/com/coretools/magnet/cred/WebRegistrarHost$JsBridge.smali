.class Lcom/coretools/magnet/cred/WebRegistrarHost$JsBridge;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x2
    name = "JsBridge"
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;


# direct methods
.method private constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;)V
    .locals 0

    .line 380
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$JsBridge;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Lcom/coretools/magnet/cred/WebRegistrarHost$1;)V
    .locals 0

    .line 380
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/WebRegistrarHost$JsBridge;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost;)V

    return-void
.end method


# virtual methods
.method public onFetchResult(ILjava/lang/String;)V
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 388
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$JsBridge;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-static {v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$800(Lcom/coretools/magnet/cred/WebRegistrarHost;)Ljava/util/Map;

    move-result-object v0

    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p1

    invoke-interface {v0, p1}, Ljava/util/Map;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;

    if-eqz p1, :cond_1

    .line 390
    iget-object v0, p1, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;->value:Ljava/util/concurrent/atomic/AtomicReference;

    if-nez p2, :cond_0

    const-string p2, ""

    :cond_0
    invoke-virtual {v0, p2}, Ljava/util/concurrent/atomic/AtomicReference;->set(Ljava/lang/Object;)V

    .line 391
    iget-object p1, p1, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;->latch:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {p1}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    :cond_1
    return-void
.end method

.method public onToken(Ljava/lang/String;)V
    .locals 0
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    return-void
.end method
