.class Lcom/coretools/magnet/cred/WebRegistrarHost$10;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;->cookie()Ljava/lang/String;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

.field final synthetic val$l:Ljava/util/concurrent/CountDownLatch;

.field final synthetic val$out:Ljava/util/concurrent/atomic/AtomicReference;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/util/concurrent/atomic/AtomicReference;Ljava/util/concurrent/CountDownLatch;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 276
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$10;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    iput-object p2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$10;->val$out:Ljava/util/concurrent/atomic/AtomicReference;

    iput-object p3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$10;->val$l:Ljava/util/concurrent/CountDownLatch;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 278
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;

    move-result-object v0

    .line 279
    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$10;->val$out:Ljava/util/concurrent/atomic/AtomicReference;

    const-string v2, "https://www.terabox.com/"

    invoke-virtual {v0, v2}, Landroid/webkit/CookieManager;->getCookie(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/util/concurrent/atomic/AtomicReference;->set(Ljava/lang/Object;)V

    .line 280
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$10;->val$l:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    return-void
.end method
