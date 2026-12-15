.class Lcom/coretools/magnet/engine/MagnetRouter$1;
.super Ljava/lang/Object;
.source "MagnetRouter.java"

# interfaces
.implements Ljava/util/concurrent/Callable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/engine/MagnetRouter;->probeAll(Ljava/lang/String;)Ljava/util/List;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Ljava/util/concurrent/Callable<",
        "Lcom/coretools/magnet/model/LineProbe;",
        ">;"
    }
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/engine/MagnetRouter;

.field final synthetic val$e:Lcom/coretools/magnet/engine/LineEngine;

.field final synthetic val$magnet:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/engine/MagnetRouter;Lcom/coretools/magnet/engine/LineEngine;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 39
    iput-object p1, p0, Lcom/coretools/magnet/engine/MagnetRouter$1;->this$0:Lcom/coretools/magnet/engine/MagnetRouter;

    iput-object p2, p0, Lcom/coretools/magnet/engine/MagnetRouter$1;->val$e:Lcom/coretools/magnet/engine/LineEngine;

    iput-object p3, p0, Lcom/coretools/magnet/engine/MagnetRouter$1;->val$magnet:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public call()Lcom/coretools/magnet/model/LineProbe;
    .locals 7

    # 用户取消后别再探测任何线路。
    # 原来 probeAll 会 8 线程并发跑 9 条线、每轮 13 秒、无休止，
    # 用户点取消后界面还在不停刷 [pikpak] probe begin / [seedr] check。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->cancelled()Z

    move-result v6

    if-eqz v6, :mr1_proceed

    new-instance v6, Lcom/coretools/magnet/model/LineProbe;

    const-string v0, "skipped"

    invoke-direct {v6, v0}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    return-object v6

    :mr1_proceed
    .line 41
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    .line 44
    :try_start_0
    iget-object v2, p0, Lcom/coretools/magnet/engine/MagnetRouter$1;->val$e:Lcom/coretools/magnet/engine/LineEngine;

    iget-object v3, p0, Lcom/coretools/magnet/engine/MagnetRouter$1;->val$magnet:Ljava/lang/String;

    invoke-interface {v2, v3}, Lcom/coretools/magnet/engine/LineEngine;->probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;

    move-result-object v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    :catchall_0
    move-exception v2

    .line 46
    new-instance v3, Lcom/coretools/magnet/model/LineProbe;

    iget-object v4, p0, Lcom/coretools/magnet/engine/MagnetRouter$1;->val$e:Lcom/coretools/magnet/engine/LineEngine;

    invoke-interface {v4}, Lcom/coretools/magnet/engine/LineEngine;->name()Ljava/lang/String;

    move-result-object v4

    invoke-direct {v3, v4}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    const/4 v4, 0x0

    .line 47
    iput-boolean v4, v3, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 48
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "\u63a2\u6d4b\u5f02\u5e38 "

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 49
    invoke-virtual {v2}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v5

    if-nez v5, :cond_0

    const-string v5, ""

    goto :goto_0

    :cond_0
    new-instance v5, Ljava/lang/StringBuilder;

    const-string v6, ": "

    invoke-direct {v5, v6}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    :goto_0
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    iput-object v4, v3, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    .line 51
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "probe["

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v5, p0, Lcom/coretools/magnet/engine/MagnetRouter$1;->val$e:Lcom/coretools/magnet/engine/LineEngine;

    invoke-interface {v5}, Lcom/coretools/magnet/engine/LineEngine;->name()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, "] \u5f02\u5e38"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    const-string v5, "CoreTools"

    invoke-static {v5, v4, v2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    move-object v2, v3

    .line 53
    :goto_1
    iget-wide v3, v2, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    const-wide/16 v5, 0x0

    cmp-long v3, v3, v5

    if-nez v3, :cond_1

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    sub-long/2addr v3, v0

    iput-wide v3, v2, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    :cond_1
    return-object v2
.end method

.method public bridge synthetic call()Ljava/lang/Object;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 39
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/MagnetRouter$1;->call()Lcom/coretools/magnet/model/LineProbe;

    move-result-object v0

    return-object v0
.end method
