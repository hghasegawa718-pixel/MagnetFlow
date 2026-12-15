.class Lcom/coretools/magnet/ui/MainActivity$7;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/ui/MainActivity;->refillAsync(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/ui/MainActivity;

.field final synthetic val$line:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 252
    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    iput-object p2, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    const-string v0, "seedr"

    .line 254
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "["

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v4, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "] \u8d26\u53f7\u6c60\u5168\u5931\u6548\uff0c\u5c1d\u8bd5\u81ea\u52a8\u8865\u53f7..."

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    .line 257
    :try_start_0
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    const-string v2, "pikpak"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 258
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v1}, Lcom/coretools/magnet/ui/MainActivity;->access$1500(Lcom/coretools/magnet/ui/MainActivity;)Z

    move-result v1

    if-eqz v1, :cond_0

    return-void

    .line 259
    :cond_0
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v2, "[pikpak] \u5bc6\u7801\u5237\u65b0\u5168\u90e8\u5931\u8d25\uff0c\u56de\u9000\u5929\u5fa1\u6ce8\u518c..."

    invoke-static {v1, v2}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    .line 262
    :cond_1
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    .line 263
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v1}, Lcom/coretools/magnet/ui/MainActivity;->access$1600(Lcom/coretools/magnet/ui/MainActivity;)Z

    move-result v1

    if-eqz v1, :cond_2

    return-void

    .line 264
    :cond_2
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v2, "[seedr] \u8d26\u53f7\u6c60\u5168\u5c01\u53f7\uff0c\u56de\u9000 Turnstile \u6ce8\u518c..."

    invoke-static {v1, v2}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    .line 267
    :cond_3
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    const-string v2, "terabox"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_4

    .line 268
    new-instance v0, Lcom/coretools/magnet/cred/TeraboxRegistrar;

    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-virtual {v1}, Lcom/coretools/magnet/ui/MainActivity;->getApplicationContext()Landroid/content/Context;

    move-result-object v1

    iget-object v2, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v2}, Lcom/coretools/magnet/ui/MainActivity;->access$1700(Lcom/coretools/magnet/ui/MainActivity;)Ljava/net/Proxy;

    move-result-object v2

    invoke-direct {v0, v1, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;)V

    goto :goto_0

    .line 269
    :cond_4
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    const-string v2, "torbox"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    .line 270
    new-instance v0, Lcom/coretools/magnet/cred/TorboxRegistrar;

    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-virtual {v1}, Lcom/coretools/magnet/ui/MainActivity;->getApplicationContext()Landroid/content/Context;

    move-result-object v1

    iget-object v2, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v2}, Lcom/coretools/magnet/ui/MainActivity;->access$1700(Lcom/coretools/magnet/ui/MainActivity;)Ljava/net/Proxy;

    move-result-object v2

    invoke-direct {v0, v1, v2}, Lcom/coretools/magnet/cred/TorboxRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;)V

    goto :goto_0

    .line 271
    :cond_5
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_6

    .line 272
    new-instance v0, Lcom/coretools/magnet/cred/SeedrRegistrar;

    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-virtual {v1}, Lcom/coretools/magnet/ui/MainActivity;->getApplicationContext()Landroid/content/Context;

    move-result-object v1

    invoke-direct {v0, v1}, Lcom/coretools/magnet/cred/SeedrRegistrar;-><init>(Landroid/content/Context;)V

    goto :goto_0

    .line 274
    :cond_6
    new-instance v0, Lcom/coretools/magnet/cred/PikpakRegistrar;

    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-virtual {v1}, Lcom/coretools/magnet/ui/MainActivity;->getApplicationContext()Landroid/content/Context;

    move-result-object v1

    invoke-direct {v0, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;-><init>(Landroid/content/Context;)V

    .line 276
    :goto_0
    invoke-interface {v0}, Lcom/coretools/magnet/cred/AccountRegistrar;->register()Ljava/util/Map;

    move-result-object v0

    if-eqz v0, :cond_7

    .line 277
    invoke-interface {v0}, Ljava/util/Map;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_7

    .line 278
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    iget-object v2, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    invoke-static {v1, v2, v0}, Lcom/coretools/magnet/cred/AccountPool;->append(Landroid/content/Context;Ljava/lang/String;Ljava/util/Map;)V

    .line 279
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v4, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "] \u8865\u53f7\u6210\u529f: "

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "email"

    invoke-interface {v0, v4}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, "\uff08\u5df2\u5165\u6c60\uff0c\u4e0b\u6b21\u63a2\u6d4b\u81ea\u52a8\u4f7f\u7528\uff09"

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    goto :goto_2

    .line 282
    :cond_7
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "] \u8865\u53f7\u5931\u8d25"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_2

    :catchall_0
    move-exception v0

    .line 285
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$7;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v3, p0, Lcom/coretools/magnet/ui/MainActivity$7;->val$line:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, "] \u8865\u53f7\u5f02\u5e38: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 286
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_8

    const-string v0, ""

    goto :goto_1

    :cond_8
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, ": "

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_1
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 285
    invoke-static {v1, v0}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    :goto_2
    return-void
.end method
