.class Lcom/coretools/magnet/cred/WebRegistrarHost$11$2;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost$11;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$11;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost$11;)V
    .locals 0

    .line 299
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11$2;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$11;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    .line 301
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11$2;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$11;

    iget-object v0, v0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-static {v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$700(Lcom/coretools/magnet/cred/WebRegistrarHost;)V

    .line 302
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11$2;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$11;

    iget-object v0, v0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->val$done:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    return-void
.end method
