.class public Lcom/coretools/magnet/engine/MagnetRouter;
.super Ljava/lang/Object;
.source "MagnetRouter.java"


# static fields
.field public static final PRIORITY:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field


# instance fields
.field private final engines:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/coretools/magnet/engine/LineEngine;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 8

    const-string v0, "terabox"

    const-string v1, "p2sp"

    const-string v2, "bt"

    const-string v3, "cilizhai"

    const-string v4, "pikpak"

    const-string v5, "torbox"

    const-string v6, "seedr"

    const-string v7, "webseed"

    .line 21
    filled-new-array/range {v0 .. v7}, [Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/engine/MagnetRouter;->PRIORITY:Ljava/util/List;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 18
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 24
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/engine/MagnetRouter;->engines:Ljava/util/List;

    return-void
.end method


# virtual methods
.method public add(Lcom/coretools/magnet/engine/LineEngine;)Lcom/coretools/magnet/engine/MagnetRouter;
    .locals 1

    .line 27
    iget-object v0, p0, Lcom/coretools/magnet/engine/MagnetRouter;->engines:Ljava/util/List;

    invoke-interface {v0, p1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    return-object p0
.end method

.method public engineOf(Ljava/lang/String;)Lcom/coretools/magnet/engine/LineEngine;
    .locals 3

    .line 86
    iget-object v0, p0, Lcom/coretools/magnet/engine/MagnetRouter;->engines:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/coretools/magnet/engine/LineEngine;

    .line 87
    invoke-interface {v1}, Lcom/coretools/magnet/engine/LineEngine;->name()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v2, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    return-object v1

    :cond_1
    const/4 p1, 0x0

    return-object p1
.end method

.method public pickBest(Ljava/util/List;)Lcom/coretools/magnet/model/LineProbe;
    .locals 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/model/LineProbe;",
            ">;)",
            "Lcom/coretools/magnet/model/LineProbe;"
        }
    .end annotation

    .line 76
    sget-object v0, Lcom/coretools/magnet/engine/MagnetRouter;->PRIORITY:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_2

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    .line 77
    invoke-interface {p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :cond_1
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_0

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/coretools/magnet/model/LineProbe;

    .line 78
    iget-object v4, v3, Lcom/coretools/magnet/model/LineProbe;->line:Ljava/lang/String;

    invoke-virtual {v4, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_1

    iget-boolean v4, v3, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    if-eqz v4, :cond_1

    return-object v3

    :cond_2
    const/4 p1, 0x0

    return-object p1
.end method

.method public probeAll(Ljava/lang/String;)Ljava/util/List;
    .locals 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/model/LineProbe;",
            ">;"
        }
    .end annotation

    .line 33
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    .line 34
    iget-object v1, p0, Lcom/coretools/magnet/engine/MagnetRouter;->engines:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    return-object v0

    .line 35
    :cond_0
    iget-object v1, p0, Lcom/coretools/magnet/engine/MagnetRouter;->engines:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v1

    const/16 v2, 0x8

    invoke-static {v1, v2}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-static {v1}, Ljava/util/concurrent/Executors;->newFixedThreadPool(I)Ljava/util/concurrent/ExecutorService;

    move-result-object v1

    .line 37
    :try_start_0
    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    .line 38
    iget-object v3, p0, Lcom/coretools/magnet/engine/MagnetRouter;->engines:Ljava/util/List;

    invoke-interface {v3}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v3

    :goto_0
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v4

    if-eqz v4, :cond_1

    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/coretools/magnet/engine/LineEngine;

    .line 39
    new-instance v5, Lcom/coretools/magnet/engine/MagnetRouter$1;

    invoke-direct {v5, p0, v4, p1}, Lcom/coretools/magnet/engine/MagnetRouter$1;-><init>(Lcom/coretools/magnet/engine/MagnetRouter;Lcom/coretools/magnet/engine/LineEngine;Ljava/lang/String;)V

    invoke-interface {v1, v5}, Ljava/util/concurrent/ExecutorService;->submit(Ljava/util/concurrent/Callable;)Ljava/util/concurrent/Future;

    move-result-object v4

    invoke-interface {v2, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_0

    .line 58
    :cond_1
    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object p1

    :goto_1
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_2

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/concurrent/Future;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 60
    :try_start_1
    sget-object v3, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v4, 0x8

    invoke-interface {v2, v4, v5, v3}, Ljava/util/concurrent/Future;->get(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/coretools/magnet/model/LineProbe;

    invoke-interface {v0, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_1

    .line 62
    :catchall_0
    :try_start_2
    new-instance v2, Lcom/coretools/magnet/model/LineProbe;

    # 超时时 v4 已被 Future 覆盖、拿不到引擎名，只能标成 timeout-probe。
    # 用 "?" 会让人以为线路名坏了；这里改成明确的标记。
    const-string v3, "timeout-probe"

    invoke-direct {v2, v3}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    const/4 v3, 0x0

    .line 63
    iput-boolean v3, v2, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v3, "\u8d85\u65f6"

    .line 64
    iput-object v3, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    .line 65
    invoke-interface {v0, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto :goto_1

    .line 69
    :cond_2
    invoke-interface {v1}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    return-object v0

    :catchall_1
    move-exception p1

    invoke-interface {v1}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    .line 70
    throw p1
.end method
