.class public Lcom/coretools/magnet/line/BtEngine;
.super Ljava/lang/Object;
.source "BtEngine.java"

# interfaces
.implements Lcom/coretools/magnet/engine/LineEngine;


# instance fields
.field private socksHost:Ljava/lang/String;

.field private socksPort:I


# direct methods
.method public constructor <init>()V
    .locals 1

    .line 18
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string v0, "127.0.0.1"

    .line 20
    iput-object v0, p0, Lcom/coretools/magnet/line/BtEngine;->socksHost:Ljava/lang/String;

    const/16 v0, 0x1ed2

    .line 21
    iput v0, p0, Lcom/coretools/magnet/line/BtEngine;->socksPort:I

    return-void
.end method


# virtual methods
.method public download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 20


    move-object/from16 v1, p0

    move-object/from16 v0, p1

    move-object/from16 v9, p3

    # 准备阶段也要能暂停：引擎进轮询循环前可能在取缓存/建 session，
    # 这段没有 shouldStop 覆盖，不在这里挡一下，暂停期间照样会下载。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->gate()V

    .line 35
    invoke-static/range {p1 .. p1}, Lcom/coretools/magnet/bt/BtSession;->hexOf(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    const/4 v11, 0x0

    if-nez v10, :cond_0

    const-string v0, "\u65e0\u6cd5\u89e3\u6790 infohash"

    .line 37
    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v11

    .line 40
    :cond_0
    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->isDirectory()Z

    move-result v2

    if-eqz v2, :cond_1

    move-object/from16 v2, p2

    goto :goto_0

    :cond_1
    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v2

    :goto_0
    if-nez v2, :cond_2

    .line 41
    new-instance v2, Ljava/io/File;

    const-string v3, "."

    invoke-direct {v2, v3}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    :cond_2
    move-object v12, v2

    const-string v18, "BtEngine"
    const-string v19, "1 new BtSession"
    invoke-static/range {v18 .. v19}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    .line 42
    new-instance v13, Lcom/coretools/magnet/bt/BtSession;

    invoke-direct {v13}, Lcom/coretools/magnet/bt/BtSession;-><init>()V

    .line 44
    :try_start_0
    iget-object v2, v1, Lcom/coretools/magnet/line/BtEngine;->socksHost:Ljava/lang/String;

    iget v3, v1, Lcom/coretools/magnet/line/BtEngine;->socksPort:I

    invoke-virtual {v13, v12, v2, v3}, Lcom/coretools/magnet/bt/BtSession;->start(Ljava/io/File;Ljava/lang/String;I)V
    const-string v18, "BtEngine"
    const-string v19, "2 session.start done"
    invoke-static/range {v18 .. v19}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const-wide/16 v2, 0x0

    .line 45
    invoke-interface {v9, v0, v12, v2, v3}, Lcom/coretools/magnet/engine/DownloadListener;->onStart(Ljava/lang/String;Ljava/io/File;J)V
    const-string v18, "BtEngine"
    const-string v19, "3 onStart done"
    invoke-static/range {v18 .. v19}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 46
    # 磁力经常只有 infohash 不带 tracker（搜索站给的就是这样），
    # 这个环境 DHT 不通，不补公共 HTTP tracker 就永远找不到 peer = 没速度
    invoke-static {v0}, Lcom/coretools/magnet/Trackers;->ensure(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    # 死种/冷门种救援：先用 torrent 缓存站按 infohash 拿 .torrent，拿到就直接入队，
    # 完全跳过 metaDL（DHT 上没有 peer 提供 metadata 时这是唯一能起来的路）。
    # 放在 addMagnet 之前、且不包 try/catch，失败就让原流程继续走。
    invoke-static {v13, v10}, Lcom/coretools/magnet/TorrentCache;->tryAdd(Ljava/lang/Object;Ljava/lang/String;)Z

    move-result v17

    if-nez v17, :do_add_magnet

    # tryAdd 命中会跳过 addMagnet，而 tracker 注入挂在 addMagnet 里，
    # 这里必须补一次，否则 torrent 入队了但一条 tracker 都没有 -> 0 peer -> 0 B/s
    # 必须传原始 magnet：v0 在前面已被 hexOf 的返回值覆盖，
    # 传旧的 v0 会让 hashOf() 解析不到 infohash，tracker 一条都注入不了。
    move-object/from16 v0, p1

    invoke-static {v13, v0}, Lcom/coretools/magnet/TrackerBoost;->onAdded(Ljava/lang/Object;Ljava/lang/String;)V

    const-string v17, "BtEngine"
    const-string v18, "cache 命中，已补 tracker"
    invoke-static/range {v17 .. v18}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    goto :after_cache

    const-string v18, "BtEngine"
    :do_add_magnet
    const-string v19, "4 addMagnet begin"
    invoke-static/range {v18 .. v19}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    invoke-virtual {v13, v0}, Lcom/coretools/magnet/bt/BtSession;->addMagnet(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_3

    const-string v0, "addMagnet \u5931\u8d25"

    .line 47
    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    .line 48
    invoke-virtual {v13}, Lcom/coretools/magnet/bt/BtSession;->stop()V

    return v11

    .line 51
    :cond_3
    :after_cache
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v14

    :cond_4
    # 取消/暂停检查放在每轮最开头：之前放在 status() 之后，
    # status 返回 null 或流程没走到那里时，取消永远不生效（用户实测取消不掉）。
    # 返回 void：不占任何寄存器（v9 是 listener 引用、v14 是 long，
    # 都被验证器盯得很死，塞 boolean 就整类 VerifyError）。
    # 取消时 stop() 会让 status() 返回 null，循环走超时分支退出。
    invoke-static {v13, v10}, Lcom/coretools/magnet/LiveTask;->shouldStop(Ljava/lang/Object;Ljava/lang/String;)V

    const-wide/16 v4, 0x3e8

    .line 55
    invoke-static {v4, v5}, Ljava/lang/Thread;->sleep(J)V

    .line 56
    invoke-virtual {v13, v10}, Lcom/coretools/magnet/bt/BtSession;->status(Ljava/lang/String;)Lorg/libtorrent4j/TorrentStatus;

    move-result-object v0

    if-nez v0, :cond_5

    .line 58
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    sub-long/2addr v4, v14

    const-wide/32 v6, 0x1d4c0

    cmp-long v0, v4, v6

    if-lez v0, :cond_4

    .line 59
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u5143\u6570\u636e\u83b7\u53d6\u8d85\u65f6\uff08DHT="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v13}, Lcom/coretools/magnet/bt/BtSession;->dhtNodes()I

    move-result v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v2, "\uff0c\u68c0\u67e5 SOCKS5 \u4ee3\u7406\uff09"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    .line 76
    invoke-virtual {v13}, Lcom/coretools/magnet/bt/BtSession;->saveResume()V

    .line 77
    invoke-virtual {v13}, Lcom/coretools/magnet/bt/BtSession;->stop()V

    goto :goto_1

    .line 64
    :cond_5
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v16

    sub-long v4, v16, v2

    const-wide/16 v6, 0x1f4

    cmp-long v4, v4, v6

    if-lez v4, :cond_6

    .line 66
    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentStatus;->totalDone()J

    move-result-wide v3

    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentStatus;->total()J

    move-result-wide v5

    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentStatus;->downloadRate()I

    move-result v2

    int-to-double v7, v2

    move-object/from16 v2, p3

    invoke-interface/range {v2 .. v8}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V

    move-wide/from16 v2, v16

    .line 69
    :cond_6
    # libtorrent 在 total_bytes==0 时 progress() 返回 1.0（0/0），
    # 不判 total 会让任务刚建就被判完成、名字被重置成 hash
    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentStatus;->total()J

    move-result-wide v17

    const-wide/16 v19, 0x0

    cmp-long v17, v17, v19

    if-gtz v17, :cond_4

    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentStatus;->progress()F

    move-result v4

    const/high16 v5, 0x3f800000    # 1.0f

    cmpl-float v4, v4, v5

    # progress < 1.0（含 NaN）时跳过 onDone；只有真正到 100% 才收尾
    if-ltz v4, :do_done

    goto :cond_4

    :do_done

    .line 70
    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentStatus;->totalDone()J

    move-result-wide v2

    invoke-interface {v9, v12, v2, v3}, Lcom/coretools/magnet/engine/DownloadListener;->onDone(Ljava/io/File;J)V

    .line 71
    invoke-virtual {v13}, Lcom/coretools/magnet/bt/BtSession;->saveResume()V

    .line 72
    invoke-virtual {v13}, Lcom/coretools/magnet/bt/BtSession;->stop()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const/4 v0, 0x1

    return v0

    :catchall_0
    move-exception v0

    .line 79
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, " "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    .line 80
    :try_start_1
    invoke-virtual {v13}, Lcom/coretools/magnet/bt/BtSession;->stop()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :catchall_1
    :goto_1
    return v11
.end method

.method public name()Ljava/lang/String;
    .locals 1

    const-string v0, "bt"

    return-object v0
.end method

.method public probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;
    .locals 2

    .line 26
    new-instance v0, Lcom/coretools/magnet/model/LineProbe;

    const-string v1, "bt"

    invoke-direct {v0, v1}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    .line 27
    invoke-static {p1}, Lcom/coretools/magnet/bt/BtSession;->hexOf(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_0

    invoke-static {p1}, Lcom/coretools/magnet/BtProbe;->quick(Ljava/lang/String;)Z

    move-result p1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    .line 28
    :goto_0
    iput-boolean p1, v0, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 29
    iget-boolean p1, v0, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    if-eqz p1, :cond_1

    const-string p1, "BT/DHT\uff08\u6709 peer \u5373\u53ef\u4e0b\uff09"

    goto :goto_1

    :cond_1
    const-string p1, "\u65e0\u6cd5\u89e3\u6790 infohash"

    :goto_1
    iput-object p1, v0, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    return-object v0
.end method

.method public setProxy(Ljava/net/Proxy;)V
    .locals 1

    if-eqz p1, :cond_0

    .line 86
    invoke-virtual {p1}, Ljava/net/Proxy;->address()Ljava/net/SocketAddress;

    move-result-object v0

    instance-of v0, v0, Ljava/net/InetSocketAddress;

    if-eqz v0, :cond_0

    .line 87
    invoke-virtual {p1}, Ljava/net/Proxy;->address()Ljava/net/SocketAddress;

    move-result-object p1

    check-cast p1, Ljava/net/InetSocketAddress;

    .line 88
    invoke-virtual {p1}, Ljava/net/InetSocketAddress;->getHostString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/line/BtEngine;->socksHost:Ljava/lang/String;

    .line 89
    invoke-virtual {p1}, Ljava/net/InetSocketAddress;->getPort()I

    move-result p1

    iput p1, p0, Lcom/coretools/magnet/line/BtEngine;->socksPort:I

    :cond_0
    return-void
.end method
