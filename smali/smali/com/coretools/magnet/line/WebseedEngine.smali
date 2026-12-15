.class public Lcom/coretools/magnet/line/WebseedEngine;
.super Ljava/lang/Object;
.source "WebseedEngine.java"

# interfaces
.implements Lcom/coretools/magnet/engine/LineEngine;


# instance fields
.field private proxy:Ljava/net/Proxy;


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 16
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 10

    # 用户已取消就别开新活：webseed 原来完全不看 LiveTask.cancelled()，
    # 结果取消后 RetryPlan 换到 webseed 还会照样下，界面永远卡在「取消中」。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->cancelled()Z

    move-result v9

    if-eqz v9, :ws_not_cancelled

    const-string v9, "CoreTools"

    const-string v0, "[webseed] 已取消，不启动"

    invoke-static {v9, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const/4 v9, 0x0

    return v9

    :ws_not_cancelled
    .line 44
    new-instance v0, Lcom/coretools/magnet/engine/RouteEngine;

    iget-object v1, p0, Lcom/coretools/magnet/line/WebseedEngine;->proxy:Ljava/net/Proxy;

    invoke-direct {v0, v1}, Lcom/coretools/magnet/engine/RouteEngine;-><init>(Ljava/net/Proxy;)V

    invoke-virtual {v0, p1}, Lcom/coretools/magnet/engine/RouteEngine;->decide(Ljava/lang/String;)Lcom/coretools/magnet/model/RouteDecision;

    move-result-object p1

    .line 45
    invoke-virtual {p1}, Lcom/coretools/magnet/model/RouteDecision;->downloadable()Z

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    const-string p1, "webseed \u65e0\u53ef\u4e0b\u8f7d\u6e90"

    .line 46
    invoke-interface {p3, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v1

    .line 49
    :cond_0
    # 记下真实文件名：webseed 之前完全没调 noteName，
    # 界面卡片只能显示 infohash（223f7484d326），看不出下的是什么。
    iget-object v2, p1, Lcom/coretools/magnet/model/RouteDecision;->name:Ljava/lang/String;

    if-eqz v2, :skip_nm

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v3

    if-lez v3, :skip_nm

    invoke-virtual {p2}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3, v2}, Lcom/coretools/magnet/TaskStore;->noteName(Ljava/lang/String;Ljava/lang/String;)V

    :skip_nm
    new-instance v0, Lcom/coretools/magnet/engine/SocketDownloader;

    iget-object v2, p0, Lcom/coretools/magnet/line/WebseedEngine;->proxy:Ljava/net/Proxy;

    invoke-direct {v0, v2}, Lcom/coretools/magnet/engine/SocketDownloader;-><init>(Ljava/net/Proxy;)V

    .line 50
    iget-object v2, p1, Lcom/coretools/magnet/model/RouteDecision;->urls:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v9

    :catchall_0
    invoke-interface {v9}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-interface {v9}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    move-object v3, v2

    check-cast v3, Ljava/lang/String;

    .line 52
    :try_start_0
    iget-object v2, p0, Lcom/coretools/magnet/line/WebseedEngine;->proxy:Ljava/net/Proxy;

    invoke-static {v3, p2, p3, v2}, Lcom/coretools/magnet/WsResume;->download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;Ljava/net/Proxy;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return p1

    :cond_1
    const-string p1, "\u6240\u6709 webseed \u6e90\u5747\u5931\u8d25"

    .line 57
    invoke-interface {p3, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v1
.end method

.method public name()Ljava/lang/String;
    .locals 1

    const-string v0, "webseed"

    return-object v0
.end method

.method public probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;
    .locals 5

    .line 23
    new-instance v0, Lcom/coretools/magnet/model/LineProbe;

    const-string v1, "webseed"

    invoke-direct {v0, v1}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    .line 24
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    .line 25
    new-instance v3, Lcom/coretools/magnet/engine/RouteEngine;

    iget-object v4, p0, Lcom/coretools/magnet/line/WebseedEngine;->proxy:Ljava/net/Proxy;

    invoke-direct {v3, v4}, Lcom/coretools/magnet/engine/RouteEngine;-><init>(Ljava/net/Proxy;)V

    .line 26
    invoke-virtual {v3, p1}, Lcom/coretools/magnet/engine/RouteEngine;->decide(Ljava/lang/String;)Lcom/coretools/magnet/model/RouteDecision;

    move-result-object p1

    .line 27
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    sub-long/2addr v3, v1

    iput-wide v3, v0, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    .line 28
    iget-object v1, p1, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    sget-object v2, Lcom/coretools/magnet/model/RouteDecision$Route;->WEBSEED:Lcom/coretools/magnet/model/RouteDecision$Route;

    const/4 v3, 0x0

    if-ne v1, v2, :cond_0

    invoke-virtual {p1}, Lcom/coretools/magnet/model/RouteDecision;->downloadable()Z

    move-result v1

    if-eqz v1, :cond_0

    const/4 v1, 0x1

    goto :goto_0

    :cond_0
    move v1, v3

    :goto_0
    iput-boolean v1, v0, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 29
    # 只有真命中才登记 size。原来无条件把 RouteDecision.size 抄过来，
    # 探测失败时也带着一个 50GB 的假值，RouteSel2 用它算 effSize，
    # 把 2GB 的种子判成 48GB，pikpak(6G)/seedr(2G) 全被误杀。
    iget-boolean v2, v0, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    if-eqz v2, :ws_nosize

    iget-wide v1, p1, Lcom/coretools/magnet/model/RouteDecision;->size:J

    iput-wide v1, v0, Lcom/coretools/magnet/model/LineProbe;->size:J

    :ws_nosize

    .line 30
    iget-object v1, p1, Lcom/coretools/magnet/model/RouteDecision;->name:Ljava/lang/String;

    iput-object v1, v0, Lcom/coretools/magnet/model/LineProbe;->name:Ljava/lang/String;

    .line 31
    iget-object v1, p1, Lcom/coretools/magnet/model/RouteDecision;->urls:Ljava/util/List;

    iput-object v1, v0, Lcom/coretools/magnet/model/LineProbe;->urls:Ljava/util/List;

    .line 33
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    .line 34
    :goto_1
    iget-object v2, p1, Lcom/coretools/magnet/model/RouteDecision;->log:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v2

    if-ge v3, v2, :cond_2

    if-lez v3, :cond_1

    const-string v2, " | "

    .line 35
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 36
    :cond_1
    iget-object v2, p1, Lcom/coretools/magnet/model/RouteDecision;->log:Ljava/util/List;

    invoke-interface {v2, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    .line 38
    :cond_2
    iget-boolean v2, v0, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    if-eqz v2, :cond_3

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "\u547d\u4e2d "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/model/RouteDecision;->urls:Ljava/util/List;

    invoke-interface {p1}, Ljava/util/List;->size()I

    move-result p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p1, " \u4e2a\u955c\u50cf"

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_3
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, v0, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    return-object v0
.end method

.method public setProxy(Ljava/net/Proxy;)V
    .locals 0

    .line 61
    iput-object p1, p0, Lcom/coretools/magnet/line/WebseedEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method
