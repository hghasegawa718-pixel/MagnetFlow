.class Lcom/coretools/magnet/cred/WebRegistrarHost$11$1;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/util/concurrent/Executor;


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

    .line 297
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11$1;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$11;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public execute(Ljava/lang/Runnable;)V
    .locals 1

    .line 298
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$11$1;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$11;

    iget-object v0, v0, Lcom/coretools/magnet/cred/WebRegistrarHost$11;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-static {v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$400(Lcom/coretools/magnet/cred/WebRegistrarHost;)Landroid/os/Handler;

    move-result-object v0

    invoke-virtual {v0, p1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method
