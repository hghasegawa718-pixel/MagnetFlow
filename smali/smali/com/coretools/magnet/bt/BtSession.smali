.class public Lcom/coretools/magnet/bt/BtSession;
.super Ljava/lang/Object;
.source "BtSession.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/bt/BtSession$BtListener;
    }
.end annotation


# instance fields
.field private saveDir:Ljava/io/File;

.field private sm:Lorg/libtorrent4j/SessionManager;

.field private volatile started:Z


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 23
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static hexOf(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    const/4 v0, 0x0

    .line 79
    :try_start_0
    invoke-virtual {p0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object v1

    const-string v2, "btih:"

    invoke-virtual {v1, v2}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v1

    if-gez v1, :cond_0

    return-object v0

    :cond_0
    add-int/lit8 v1, v1, 0x5

    .line 81
    invoke-virtual {p0, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    const/16 v1, 0x26

    .line 82
    invoke-virtual {p0, v1}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-lez v1, :cond_1

    const/4 v2, 0x0

    .line 83
    invoke-virtual {p0, v2, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    .line 84
    :cond_1
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0x28

    if-ne v1, v2, :cond_2

    invoke-virtual {p0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_2
    return-object v0
.end method

.method public static rateText(D)Ljava/lang/String;
    .locals 5

    const-wide/high16 v0, 0x4090000000000000L    # 1024.0

    cmpg-double v2, p0, v0

    if-gez v2, :cond_0

    .line 141
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.0fB/s"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_0
    const-wide/high16 v2, 0x4130000000000000L    # 1048576.0

    cmpg-double v4, p0, v2

    if-gez v4, :cond_1

    .line 142
    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    div-double/2addr p0, v0

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1fKB/s"

    invoke-static {v2, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 143
    :cond_1
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    div-double/2addr p0, v2

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.2fMB/s"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method


# virtual methods
.method public addListener(Lorg/libtorrent4j/AlertListener;)V
    .locals 1

    .line 136
    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    if-eqz v0, :cond_0

    invoke-virtual {v0, p1}, Lorg/libtorrent4j/SessionManager;->addListener(Lorg/libtorrent4j/AlertListener;)V

    :cond_0
    return-void
.end method

.method public addMagnet(Ljava/lang/String;)Z
    .locals 4

    .line 92
    invoke-virtual {p0}, Lcom/coretools/magnet/bt/BtSession;->isRunning()Z

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return v1

    .line 94
    :cond_0
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    iget-object v2, p0, Lcom/coretools/magnet/bt/BtSession;->saveDir:Ljava/io/File;

    new-instance v3, Lorg/libtorrent4j/swig/torrent_flags_t;

    invoke-direct {v3}, Lorg/libtorrent4j/swig/torrent_flags_t;-><init>()V

    invoke-virtual {v0, p1, v2, v3}, Lorg/libtorrent4j/SessionManager;->download(Ljava/lang/String;Ljava/io/File;Lorg/libtorrent4j/swig/torrent_flags_t;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    # torrent 已提交，交给 TrackerBoost 用官方 API 补 tracker（不进 magnet URI）
    invoke-static {p0, p1}, Lcom/coretools/magnet/TrackerBoost;->onAdded(Ljava/lang/Object;Ljava/lang/String;)V

    const/4 p1, 0x1

    return p1

    :catchall_0
    return v1
.end method

.method public pause(Ljava/lang/String;)V
    .locals 3

    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    if-eqz v0, :pd_smnull

    invoke-static {p1}, Lorg/libtorrent4j/Sha1Hash;->parseHex(Ljava/lang/String;)Lorg/libtorrent4j/Sha1Hash;

    move-result-object v1

    invoke-virtual {v0, v1}, Lorg/libtorrent4j/SessionManager;->find(Lorg/libtorrent4j/Sha1Hash;)Lorg/libtorrent4j/TorrentHandle;

    move-result-object v0

    if-eqz v0, :pd_findnull

    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentHandle;->isValid()Z

    move-result v1

    if-eqz v1, :pd_invalid

    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentHandle;->pause()V

    const-string v1, "BtSession"

    const-string v2, "torrent 已暂停"

    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    return-void

    :pd_smnull
    const-string v1, "BtSession"
    const-string v2, "pause: sm 为空"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return-void

    :pd_findnull
    const-string v1, "BtSession"
    const-string v2, "pause: find 返回 null"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return-void

    :pd_invalid
    const-string v1, "BtSession"
    const-string v2, "pause: handle 无效"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    return-void

    :pd_old

    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentHandle;->isValid()Z

    move-result v1

    if-eqz v1, :pd

    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentHandle;->pause()V

    const-string v1, "BtSession"

    const-string v2, "torrent 已暂停"

    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    :pd
    return-void
.end method

.method public resumeTorrent(Ljava/lang/String;)V
    .locals 3

    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    if-nez v0, :rd

    invoke-static {p1}, Lorg/libtorrent4j/Sha1Hash;->parseHex(Ljava/lang/String;)Lorg/libtorrent4j/Sha1Hash;

    move-result-object v1

    invoke-virtual {v0, v1}, Lorg/libtorrent4j/SessionManager;->find(Lorg/libtorrent4j/Sha1Hash;)Lorg/libtorrent4j/TorrentHandle;

    move-result-object v0

    if-eqz v0, :rd

    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentHandle;->isValid()Z

    move-result v1

    if-eqz v1, :rd

    invoke-virtual {v0}, Lorg/libtorrent4j/TorrentHandle;->resume()V

    const-string v1, "BtSession"

    const-string v2, "torrent 已继续"

    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    :rd
    return-void
.end method

.method public dhtNodes()I
    .locals 2

    .line 120
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    invoke-virtual {v0}, Lorg/libtorrent4j/SessionManager;->dhtNodes()J

    move-result-wide v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    long-to-int v0, v0

    return v0

    :catchall_0
    const/4 v0, 0x0

    return v0
.end method

.method public downloadRate()J
    .locals 2

    .line 115
    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    if-nez v0, :cond_0

    const-wide/16 v0, 0x0

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Lorg/libtorrent4j/SessionManager;->downloadRate()J

    move-result-wide v0

    :goto_0
    return-wide v0
.end method

.method public isRunning()Z
    .locals 1

    .line 73
    iget-boolean v0, p0, Lcom/coretools/magnet/bt/BtSession;->started:Z

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method

.method public saveResume()V
    .locals 1

    .line 130
    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    if-eqz v0, :cond_0

    .line 131
    :try_start_0
    invoke-virtual {v0}, Lorg/libtorrent4j/SessionManager;->saveState()[B
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method public setRateLimit(I)V
    .locals 1

    .line 125
    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    if-eqz v0, :cond_0

    invoke-virtual {v0, p1}, Lorg/libtorrent4j/SessionManager;->downloadRateLimit(I)V

    :cond_0
    return-void
.end method

.method public declared-synchronized start(Ljava/io/File;)V
    .locals 2

    monitor-enter p0

    const/4 v0, 0x0

    const/4 v1, 0x0

    .line 37
    :try_start_0
    invoke-virtual {p0, p1, v0, v1}, Lcom/coretools/magnet/bt/BtSession;->start(Ljava/io/File;Ljava/lang/String;I)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 38
    monitor-exit p0

    return-void

    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method public declared-synchronized start(Ljava/io/File;Ljava/lang/String;I)V
    .locals 3

    monitor-enter p0

    .line 46
    :try_start_0
    iget-boolean v0, p0, Lcom/coretools/magnet/bt/BtSession;->started:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v0, :cond_0

    monitor-exit p0

    return-void

    .line 47
    :cond_0
    :try_start_1
    iput-object p1, p0, Lcom/coretools/magnet/bt/BtSession;->saveDir:Ljava/io/File;

    .line 48
    invoke-virtual {p1}, Ljava/io/File;->exists()Z

    move-result v0

    if-nez v0, :cond_1

    invoke-virtual {p1}, Ljava/io/File;->mkdirs()Z

    .line 49
    :cond_1
    new-instance p1, Lorg/libtorrent4j/SessionManager;

    invoke-direct {p1}, Lorg/libtorrent4j/SessionManager;-><init>()V

    iput-object p1, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    if-eqz p2, :cond_2

    .line 50
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_2

    if-lez p3, :cond_2

    .line 51
    new-instance p1, Lorg/libtorrent4j/SettingsPack;

    invoke-direct {p1}, Lorg/libtorrent4j/SettingsPack;-><init>()V

    # DHT 引导节点必须写 IP，不能写域名：
    # Clash TUN + fake-ip 会把 router.bittorrent.com 等解析成 198.18.1.x 假地址，
    # 假地址进了不转发 UDP 的节点 -> 路由表恒 0 节点（实测 dht=0~35）。
    # 下面是 DoH 拿到的真实 IP，35 秒内能凑到 33~388 节点。
    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$string_types;->dht_bootstrap_nodes:Lorg/libtorrent4j/swig/settings_pack$string_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$string_types;->swigValue()I

    move-result v0

    const-string v1, "52.72.45.48:6881,52.72.53.129:6881,212.129.33.59:6881,87.98.162.88:6881,185.157.221.247:25401,54.156.25.148:6881,162.159.200.1:6881,162.159.200.123:6881"

    invoke-virtual {p1, v0, v1}, Lorg/libtorrent4j/SettingsPack;->setString(ILjava/lang/String;)Lorg/libtorrent4j/SettingsPack;

    # 域名在代理端解析（避免本地 DNS 污染把 tracker 解析到假 IP）
    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$bool_types;->proxy_hostnames:Lorg/libtorrent4j/swig/settings_pack$bool_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$bool_types;->swigValue()I

    move-result v0

    const/4 v1, 0x1

    invoke-virtual {p1, v0, v1}, Lorg/libtorrent4j/SettingsPack;->setBoolean(IZ)Lorg/libtorrent4j/SettingsPack;

    # tracker/DHT 走 SOCKS5（UDP associate 实测可用），但 peer 连接直连：
    # tracker 返回的 peer 大多是国内 IP（49.66.x / 58.219.x），直连比绕代理快，
    # 也避免代理节点对 BT 端口的限制。
    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$bool_types;->proxy_peer_connections:Lorg/libtorrent4j/swig/settings_pack$bool_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$bool_types;->swigValue()I

    move-result v0

    const/4 v1, 0x0

    invoke-virtual {p1, v0, v1}, Lorg/libtorrent4j/SettingsPack;->setBoolean(IZ)Lorg/libtorrent4j/SettingsPack;







    # unchoke_slots_limit 默认只有 8：同时只让 8 个 peer 给数据，是速度天花板
    # 的主因。放开到 -1（不限制），让所有已连上的 peer 都能传。
    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$int_types;->unchoke_slots_limit:Lorg/libtorrent4j/swig/settings_pack$int_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$int_types;->swigValue()I

    move-result v0

    const/4 v1, -0x1

    invoke-virtual {p1, v0, v1}, Lorg/libtorrent4j/SettingsPack;->setInteger(II)Lorg/libtorrent4j/SettingsPack;

    # connection_speed 默认 30/秒，-1 表示用内置的 200/秒，peer 发现更快
    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$int_types;->connection_speed:Lorg/libtorrent4j/swig/settings_pack$int_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$int_types;->swigValue()I

    move-result v0

    const/4 v1, -0x1

    invoke-virtual {p1, v0, v1}, Lorg/libtorrent4j/SettingsPack;->setInteger(II)Lorg/libtorrent4j/SettingsPack;

    # 连接上限 200 -> 400，配合不限 unchoke
    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$int_types;->connections_limit:Lorg/libtorrent4j/swig/settings_pack$int_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$int_types;->swigValue()I

    move-result v0

    const/16 v1, 0x190

    invoke-virtual {p1, v0, v1}, Lorg/libtorrent4j/SettingsPack;->setInteger(II)Lorg/libtorrent4j/SettingsPack;

    # 直连 + 加密：DHT 能用，同时躲开运营商对明文 BT 握手的特征识别
    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$int_types;->out_enc_policy:Lorg/libtorrent4j/swig/settings_pack$int_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$int_types;->swigValue()I

    move-result v0

    # 加密：enabled(1) 而非 forced(2)。forced 会拒绝不支持加密的 peer，
    # 实测 seed 63 个但只有 2MB/s，优先保证能连上更多 peer。
    const/4 v1, 0x1

    invoke-virtual {p1, v0, v1}, Lorg/libtorrent4j/SettingsPack;->setInteger(II)Lorg/libtorrent4j/SettingsPack;

    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$int_types;->in_enc_policy:Lorg/libtorrent4j/swig/settings_pack$int_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$int_types;->swigValue()I

    move-result v0

    const/4 v1, 0x2

    invoke-virtual {p1, v0, v1}, Lorg/libtorrent4j/SettingsPack;->setInteger(II)Lorg/libtorrent4j/SettingsPack;
























    .line 52
    # 完全直连（A/B 对照用）：bootstrap 已改成真实 IP，绕过 fake-ip 污染后
    # 直连才有机会让 DHT 起来；配了 SOCKS5 时 libtorrent 上游会强制 DHT 走代理。
    goto :no_proxy_cfg

    # host 为空时绝不能设 socks5：libtorrent 2.1.0 在 socks5 host 空串上会 abort
    if-eqz p2, :no_proxy_cfg

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result v0

    if-nez v0, :no_proxy_cfg

    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$int_types;->proxy_type:Lorg/libtorrent4j/swig/settings_pack$int_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$int_types;->swigValue()I

    move-result v0

    sget-object v1, Lorg/libtorrent4j/swig/settings_pack$proxy_type_t;->socks5:Lorg/libtorrent4j/swig/settings_pack$proxy_type_t;

    .line 53
    invoke-virtual {v1}, Lorg/libtorrent4j/swig/settings_pack$proxy_type_t;->swigValue()I

    move-result v1

    .line 52
    invoke-virtual {p1, v0, v1}, Lorg/libtorrent4j/SettingsPack;->setInteger(II)Lorg/libtorrent4j/SettingsPack;

    .line 54
    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$string_types;->proxy_hostname:Lorg/libtorrent4j/swig/settings_pack$string_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$string_types;->swigValue()I

    move-result v0

    invoke-virtual {p1, v0, p2}, Lorg/libtorrent4j/SettingsPack;->setString(ILjava/lang/String;)Lorg/libtorrent4j/SettingsPack;

    .line 55
    sget-object p2, Lorg/libtorrent4j/swig/settings_pack$int_types;->proxy_port:Lorg/libtorrent4j/swig/settings_pack$int_types;

    invoke-virtual {p2}, Lorg/libtorrent4j/swig/settings_pack$int_types;->swigValue()I

    move-result p2

    invoke-virtual {p1, p2, p3}, Lorg/libtorrent4j/SettingsPack;->setInteger(II)Lorg/libtorrent4j/SettingsPack;

    :no_proxy_cfg

    # mmap 写盘在 Android(Scudo) 上会把堆搞坏，改走普通 pwrite
    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$int_types;->disk_io_write_mode:Lorg/libtorrent4j/swig/settings_pack$int_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$int_types;->swigValue()I

    move-result v1

    const/4 v2, 0x1

    invoke-virtual {p1, v1, v2}, Lorg/libtorrent4j/SettingsPack;->setInteger(II)Lorg/libtorrent4j/SettingsPack;

    sget-object v0, Lorg/libtorrent4j/swig/settings_pack$int_types;->disk_io_read_mode:Lorg/libtorrent4j/swig/settings_pack$int_types;

    invoke-virtual {v0}, Lorg/libtorrent4j/swig/settings_pack$int_types;->swigValue()I

    move-result v1

    invoke-virtual {p1, v1, v2}, Lorg/libtorrent4j/SettingsPack;->setInteger(II)Lorg/libtorrent4j/SettingsPack;

    .line 56
    new-instance p2, Lorg/libtorrent4j/SessionParams;

    invoke-direct {p2, p1}, Lorg/libtorrent4j/SessionParams;-><init>(Lorg/libtorrent4j/SettingsPack;)V

    .line 57
    iget-object p1, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    invoke-virtual {p1, p2}, Lorg/libtorrent4j/SessionManager;->start(Lorg/libtorrent4j/SessionParams;)V

    goto :goto_0

    .line 59
    :cond_2
    iget-object p1, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    invoke-virtual {p1}, Lorg/libtorrent4j/SessionManager;->start()V

    :goto_0
    const/4 p1, 0x1

    .line 61
    iput-boolean p1, p0, Lcom/coretools/magnet/bt/BtSession;->started:Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 62
    monitor-exit p0

    return-void

    :catchall_0
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method public status(Ljava/lang/String;)Lorg/libtorrent4j/TorrentStatus;
    .locals 2

    .line 103
    invoke-virtual {p0}, Lcom/coretools/magnet/bt/BtSession;->isRunning()Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_2

    if-nez p1, :cond_0

    goto :goto_0

    .line 105
    :cond_0
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    invoke-static {p1}, Lorg/libtorrent4j/Sha1Hash;->parseHex(Ljava/lang/String;)Lorg/libtorrent4j/Sha1Hash;

    move-result-object p1

    invoke-virtual {v0, p1}, Lorg/libtorrent4j/SessionManager;->find(Lorg/libtorrent4j/Sha1Hash;)Lorg/libtorrent4j/TorrentHandle;

    move-result-object p1

    if-eqz p1, :cond_2

    .line 106
    invoke-virtual {p1}, Lorg/libtorrent4j/TorrentHandle;->isValid()Z

    move-result v0

    if-nez v0, :cond_1

    goto :goto_0

    .line 107
    :cond_1
    invoke-virtual {p1}, Lorg/libtorrent4j/TorrentHandle;->status()Lorg/libtorrent4j/TorrentStatus;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p1

    :catchall_0
    :cond_2
    :goto_0
    return-object v1
.end method

.method public declared-synchronized stop()V
    .locals 1

    monitor-enter p0

    .line 65
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    if-eqz v0, :cond_0

    .line 66
    :try_start_1
    invoke-virtual {v0}, Lorg/libtorrent4j/SessionManager;->stop()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :catchall_0
    const/4 v0, 0x0

    .line 67
    :try_start_2
    iput-object v0, p0, Lcom/coretools/magnet/bt/BtSession;->sm:Lorg/libtorrent4j/SessionManager;

    :cond_0
    const/4 v0, 0x0

    .line 69
    iput-boolean v0, p0, Lcom/coretools/magnet/bt/BtSession;->started:Z
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    .line 70
    monitor-exit p0

    return-void

    :catchall_1
    move-exception v0

    monitor-exit p0

    throw v0
.end method
