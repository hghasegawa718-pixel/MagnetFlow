.class Lcom/coretools/magnet/cred/WebRegistrarHost$1;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;->ensure()Landroid/webkit/WebView;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

.field final synthetic val$l:Ljava/util/concurrent/CountDownLatch;

.field final synthetic val$ref:Ljava/util/concurrent/atomic/AtomicReference;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/util/concurrent/atomic/AtomicReference;Ljava/util/concurrent/CountDownLatch;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 84
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$1;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    iput-object p2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$1;->val$ref:Ljava/util/concurrent/atomic/AtomicReference;

    iput-object p3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$1;->val$l:Ljava/util/concurrent/CountDownLatch;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 86
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$1;->val$ref:Ljava/util/concurrent/atomic/AtomicReference;

    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$1;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-static {v1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$000(Lcom/coretools/magnet/cred/WebRegistrarHost;)Landroid/webkit/WebView;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicReference;->set(Ljava/lang/Object;)V

    .line 87
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$1;->val$l:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    return-void
.end method
