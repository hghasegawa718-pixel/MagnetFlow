.class Lcom/coretools/magnet/cred/WebRegistrarHost$7$1;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Landroid/webkit/ValueCallback;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost$7;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Landroid/webkit/ValueCallback<",
        "Ljava/lang/String;",
        ">;"
    }
.end annotation


# instance fields
.field final synthetic this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$7;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost$7;)V
    .locals 0

    .line 217
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7$1;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$7;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public bridge synthetic onReceiveValue(Ljava/lang/Object;)V
    .locals 0

    .line 217
    check-cast p1, Ljava/lang/String;

    invoke-virtual {p0, p1}, Lcom/coretools/magnet/cred/WebRegistrarHost$7$1;->onReceiveValue(Ljava/lang/String;)V

    return-void
.end method

.method public onReceiveValue(Ljava/lang/String;)V
    .locals 3

    const-string v0, ""

    .line 220
    :try_start_0
    new-instance v1, Lorg/json/JSONTokener;

    if-nez p1, :cond_0

    const-string p1, "null"

    :cond_0
    invoke-direct {v1, p1}, Lorg/json/JSONTokener;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1}, Lorg/json/JSONTokener;->nextValue()Ljava/lang/Object;

    move-result-object p1

    .line 221
    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7$1;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$7;

    iget-object v1, v1, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->val$out:Ljava/util/concurrent/atomic/AtomicReference;

    sget-object v2, Lorg/json/JSONObject;->NULL:Ljava/lang/Object;

    if-ne p1, v2, :cond_1

    move-object p1, v0

    goto :goto_0

    :cond_1
    invoke-static {p1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    :goto_0
    invoke-virtual {v1, p1}, Ljava/util/concurrent/atomic/AtomicReference;->set(Ljava/lang/Object;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    .line 223
    :catch_0
    iget-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7$1;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$7;

    iget-object p1, p1, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->val$out:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-virtual {p1, v0}, Ljava/util/concurrent/atomic/AtomicReference;->set(Ljava/lang/Object;)V

    .line 225
    :goto_1
    iget-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7$1;->this$1:Lcom/coretools/magnet/cred/WebRegistrarHost$7;

    iget-object p1, p1, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->val$l:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {p1}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    return-void
.end method
