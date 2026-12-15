.class Lcom/coretools/magnet/cred/WebRegistrarHost$11;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;->destroy()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

.field final synthetic val$done:Ljava/util/concurrent/CountDownLatch;

.field final synthetic val$v:Landroid/webkit/WebView;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/util/concurrent/CountDownLatch;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 291
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    iput-object p2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->val$v:Landroid/webkit/WebView;

    iput-object p3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->val$done:Ljava/util/concurrent/CountDownLatch;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 294
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->val$v:Landroid/webkit/WebView;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/webkit/WebView;->destroy()V

    .line 295
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-static {v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$600(Lcom/coretools/magnet/cred/WebRegistrarHost;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 296
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    const/4 v1, 0x0

    invoke-static {v0, v1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$602(Lcom/coretools/magnet/cred/WebRegistrarHost;Z)Z

    .line 297
    invoke-static {}, Landroidx/webkit/ProxyController;->getInstance()Landroidx/webkit/ProxyController;

    move-result-object v0

    new-instance v1, Lcom/coretools/magnet/cred/WebRegistrarHost$11$1;

    invoke-direct {v1, p0}, Lcom/coretools/magnet/cred/WebRegistrarHost$11$1;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost$11;)V

    new-instance v2, Lcom/coretools/magnet/cred/WebRegistrarHost$11$2;

    invoke-direct {v2, p0}, Lcom/coretools/magnet/cred/WebRegistrarHost$11$2;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost$11;)V

    invoke-virtual {v0, v1, v2}, Landroidx/webkit/ProxyController;->clearProxyOverride(Ljava/util/concurrent/Executor;Ljava/lang/Runnable;)V

    goto :goto_0

    .line 306
    :cond_1
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-static {v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$700(Lcom/coretools/magnet/cred/WebRegistrarHost;)V

    .line 307
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->val$done:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->countDown()V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 310
    :catch_0
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-static {v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$700(Lcom/coretools/magnet/cred/WebRegistrarHost;)V

    .line 311
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->val$done:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    :goto_0
    return-void
.end method
