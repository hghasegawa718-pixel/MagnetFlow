.class Lcom/coretools/magnet/cred/WebRegistrarHost$9;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;->clearCookie(Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

.field final synthetic val$done:Ljava/util/concurrent/CountDownLatch;

.field final synthetic val$name:Ljava/lang/String;

.field final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/lang/String;Ljava/lang/String;Ljava/util/concurrent/CountDownLatch;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 257
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    iput-object p2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9;->val$url:Ljava/lang/String;

    iput-object p3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9;->val$name:Ljava/lang/String;

    iput-object p4, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9;->val$done:Ljava/util/concurrent/CountDownLatch;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 259
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;

    move-result-object v0

    .line 260
    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9;->val$url:Ljava/lang/String;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9;->val$name:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, "=; Max-Age=0; Path=/; Secure"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v1, v2}, Landroid/webkit/CookieManager;->setCookie(Ljava/lang/String;Ljava/lang/String;)V

    .line 261
    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9;->val$url:Ljava/lang/String;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$9;->val$name:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, "=; Max-Age=0; Path=/; Domain=.terabox.com; Secure"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    new-instance v3, Lcom/coretools/magnet/cred/WebRegistrarHost$9$1;

    invoke-direct {v3, p0}, Lcom/coretools/magnet/cred/WebRegistrarHost$9$1;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost$9;)V

    invoke-virtual {v0, v1, v2, v3}, Landroid/webkit/CookieManager;->setCookie(Ljava/lang/String;Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method
