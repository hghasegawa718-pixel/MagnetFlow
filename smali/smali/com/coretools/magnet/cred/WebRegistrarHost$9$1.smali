.class Lcom/coretools/magnet/cred/WebRegistrarHost$9$1;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Landroid/webkit/ValueCallback;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost$9;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Landroid/webkit/ValueCallback<",
        "Ljava/lang/Boolean;",
        ">;"
    }
.end annotation


# instance fields
.field final synthetic this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$9;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost$9;)V
    .locals 0

    .line 262
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9$1;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$9;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onReceiveValue(Ljava/lang/Boolean;)V
    .locals 0

    .line 263
    iget-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9$1;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$9;

    iget-object p1, p1, Lcom/coretools/magnet/cred/WebRegistrarHost$9;->val$done:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {p1}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    return-void
.end method

.method public bridge synthetic onReceiveValue(Ljava/lang/Object;)V
    .locals 0

    .line 262
    check-cast p1, Ljava/lang/Boolean;

    invoke-virtual {p0, p1}, Lcom/coretools/magnet/cred/WebRegistrarHost$9$1;->onReceiveValue(Ljava/lang/Boolean;)V

    return-void
.end method
