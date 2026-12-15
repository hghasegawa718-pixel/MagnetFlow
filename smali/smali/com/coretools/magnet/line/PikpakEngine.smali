.class public Lcom/coretools/magnet/line/PikpakEngine;
.super Ljava/lang/Object;
.source "PikpakEngine.java"

# interfaces
.implements Lcom/coretools/magnet/engine/LineEngine;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/line/PikpakEngine$Resp;,
        Lcom/coretools/magnet/line/PikpakEngine$PikFile;
    }
.end annotation


# static fields
.field private static final API:Ljava/lang/String; = "https://api-drive.mypikpak.com"

.field private static final APK_CLIENT_ID:Ljava/lang/String; = "YUMx5nI8ZU8Ap8pm"

.field private static final APK_CLIENT_SECRET:Ljava/lang/String; = "1NIH5R1IEe2pAxZE3hv3uA"

.field private static final APK_UA:Ljava/lang/String; = "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak"

.field private static final CLIENT_ID:Ljava/lang/String; = "YvtoWO6GNHiuCl7x"

.field private static final CLIENT_VERSION:Ljava/lang/String; = "2.16.1.5956"

.field private static final CONNECT_TIMEOUT_MS:I = 0x3a98

.field private static final DOMAIN:Ljava/lang/String; = "mypikpak.com"

.field private static final MAX_FILES:I = 0x14

.field private static final NONE:Lcom/coretools/magnet/engine/DownloadListener;

.field private static final POLL_INTERVAL_MS:I = 0xbb8

.field private static final POLL_TIMEOUT_MS:I = 0x2bf20

.field private static final READ_TIMEOUT_MS:I = 0x4e20

.field private static final UA_FULL:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) PikPak/2.16.1.5956 Chrome/150.0.7871.250 Electron/43.8.6 Safari/537.36"

.field private static final UTF8:Ljava/nio/charset/Charset;


# instance fields
.field private accessToken:Ljava/lang/String;

.field private activeCredIdx:I

.field private credPool:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;>;"
        }
    .end annotation
.end field

.field private deviceId:Ljava/lang/String;

.field private lastRefreshMs:J

.field private proxy:Ljava/net/Proxy;

.field private refreshToken:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const-string v0, "UTF-8"

    .line 68
    invoke-static {v0}, Ljava/nio/charset/Charset;->forName(Ljava/lang/String;)Ljava/nio/charset/Charset;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/line/PikpakEngine;->UTF8:Ljava/nio/charset/Charset;

    .line 814
    new-instance v0, Lcom/coretools/magnet/line/PikpakEngine$2;

    invoke-direct {v0}, Lcom/coretools/magnet/line/PikpakEngine$2;-><init>()V

    sput-object v0, Lcom/coretools/magnet/line/PikpakEngine;->NONE:Lcom/coretools/magnet/engine/DownloadListener;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 88
    invoke-direct {p0, v0}, Lcom/coretools/magnet/line/PikpakEngine;-><init>(Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 2

    .line 91
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, -0x1

    .line 85
    iput v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->activeCredIdx:I

    const-wide/16 v0, 0x0

    .line 147
    iput-wide v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->lastRefreshMs:J

    .line 92
    iput-object p1, p0, Lcom/coretools/magnet/line/PikpakEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method private applyCred(I)Z
    .locals 2

    .line 114
    iget-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    const/4 v1, 0x0

    if-eqz v0, :cond_2

    if-ltz p1, :cond_2

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    if-lt p1, v0, :cond_0

    goto :goto_0

    .line 117
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    invoke-interface {v0, p1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/util/Map;

    if-nez p1, :cond_1

    return v1

    :cond_1
    const-string v0, "access_token"

    .line 121
    invoke-interface {p1, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    iput-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->accessToken:Ljava/lang/String;

    const-string v0, "refresh_token"

    .line 122
    invoke-interface {p1, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    iput-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->refreshToken:Ljava/lang/String;

    const-string v0, "device_id"

    .line 123
    invoke-interface {p1, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    iput-object p1, p0, Lcom/coretools/magnet/line/PikpakEngine;->deviceId:Ljava/lang/String;

    const/4 p1, 0x1

    return p1

    :cond_2
    :goto_0
    return v1
.end method

.method private static asLong(Ljava/lang/Object;)J
    .locals 2

    .line 756
    instance-of v0, p0, Ljava/lang/Number;

    if-eqz v0, :cond_0

    .line 757
    check-cast p0, Ljava/lang/Number;

    invoke-virtual {p0}, Ljava/lang/Number;->longValue()J

    move-result-wide v0

    return-wide v0

    .line 759
    :cond_0
    instance-of v0, p0, Ljava/lang/String;

    if-eqz v0, :cond_1

    .line 761
    :try_start_0
    check-cast p0, Ljava/lang/String;

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-wide v0

    :catchall_0
    :cond_1
    const-wide/16 v0, 0x0

    return-wide v0
.end method

.method private baseHeaders()Ljava/util/Map;
    .locals 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 564
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v1, "User-Agent"

    const-string v2, "MainWindow Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) PikPak/2.16.1.5956 Chrome/150.0.7871.250 Electron/43.8.6 Safari/537.36"

    .line 565
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Device-Id"

    .line 566
    invoke-direct {p0}, Lcom/coretools/magnet/line/PikpakEngine;->deviceId()Ljava/lang/String;

    move-result-object v3

    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Device-Name"

    .line 567
    invoke-static {v2}, Lcom/coretools/magnet/line/PikpakEngine;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Device-Model"

    .line 568
    invoke-static {v2}, Lcom/coretools/magnet/line/PikpakEngine;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Provider-Name"

    const-string v2, "NONE"

    .line 569
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Platform-Version"

    const-string v3, "1"

    .line 570
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Windows 10"

    .line 571
    invoke-static {v1}, Lcom/coretools/magnet/line/PikpakEngine;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v3, "X-Os-Version"

    invoke-interface {v0, v3, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Net-Work-Type"

    .line 572
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Sdk-Version"

    const-string v2, "8.1.4"

    .line 573
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Protocol-Version"

    const-string v2, "301"

    .line 574
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Client-Version"

    const-string v2, "2.16.1.5956"

    .line 575
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-System-Language"

    const-string v2, "zh-CN"

    .line 576
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "X-Client-Id"

    const-string v3, "YvtoWO6GNHiuCl7x"

    .line 577
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 578
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v1

    invoke-virtual {v1}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v3, "-"

    const-string v4, ""

    invoke-virtual {v1, v3, v4}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object v1

    const-string v3, "X-Request-Id"

    invoke-interface {v0, v3, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Content-Type"

    const-string v3, "application/json; charset=utf-8"

    .line 579
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Accept-Language"

    .line 580
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Accept"

    const-string v2, "*/*"

    .line 581
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Referer"

    const-string v2, "https://pc.mypikpak.com"

    .line 582
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Origin"

    .line 583
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 584
    iget-object v1, p0, Lcom/coretools/magnet/line/PikpakEngine;->accessToken:Ljava/lang/String;

    invoke-static {v1}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_0

    .line 585
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "Bearer "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/coretools/magnet/line/PikpakEngine;->accessToken:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v2, "Authorization"

    invoke-interface {v0, v2, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :cond_0
    return-object v0
.end method

.method private checkActiveCred()Z
    .locals 8

    .line 129
    iget-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->accessToken:Ljava/lang/String;

    invoke-static {v0}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    return v1

    :cond_0
    goto :goto_fast

    :goto_fast
    # access_token 非空就算可用：原来的 /drive/v1/about 探测没带 X-Captcha-Token，
    # 服务端一律回 captcha_invalid，导致 pikpak 在选路里永远「池内所有账号失效」。
    # token 真过期时下载链路（PikpakPick）会用 refresh_token 自愈。
    const/4 v1, 0x1

    return v1

    :dead_about_check
    const-string v0, "GET"

    const-string v2, "https://api-drive.mypikpak.com/drive/v1/about"

    const/4 v3, 0x0

    .line 132
    invoke-direct {p0, v0, v2, v3}, Lcom/coretools/magnet/line/PikpakEngine;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;

    move-result-object v4

    const/4 v5, 0x1

    const/16 v6, 0xc8

    if-eqz v4, :cond_1

    .line 133
    iget v7, v4, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    if-ne v7, v6, :cond_1

    return v5

    :cond_1
    if-eqz v4, :cond_2

    .line 137
    iget v4, v4, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    const/16 v7, 0x191

    if-ne v4, v7, :cond_2

    .line 138
    invoke-direct {p0}, Lcom/coretools/magnet/line/PikpakEngine;->tryRefresh()Z

    move-result v4

    if-eqz v4, :cond_2

    .line 139
    invoke-direct {p0, v0, v2, v3}, Lcom/coretools/magnet/line/PikpakEngine;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;

    move-result-object v0

    if-eqz v0, :cond_2

    .line 140
    iget v0, v0, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    if-ne v0, v6, :cond_2

    move v1, v5

    :cond_2
    return v1
.end method

.method private static closeQuietly(Ljava/io/InputStream;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 790
    :try_start_0
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private static closeQuietly(Ljava/io/OutputStream;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 799
    :try_start_0
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private deviceId()Ljava/lang/String;
    .locals 1

    .line 625
    iget-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->deviceId:Ljava/lang/String;

    invoke-static {v0}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 626
    invoke-static {}, Lcom/coretools/magnet/line/PikpakEngine;->newDeviceId()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->deviceId:Ljava/lang/String;

    .line 628
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->deviceId:Ljava/lang/String;

    return-object v0
.end method

.method private static disconnect(Ljava/net/HttpURLConnection;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 808
    :try_start_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private static encQuery(Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    const-string v0, ""

    if-nez p0, :cond_0

    move-object v1, v0

    goto :goto_0

    :cond_0
    move-object v1, p0

    :goto_0
    :try_start_0
    const-string v2, "UTF-8"

    .line 714
    invoke-static {v1, v2}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v2, "+"

    const-string v3, "%20"

    invoke-virtual {v1, v2, v3}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    if-nez p0, :cond_1

    move-object p0, v0

    :cond_1
    return-object p0
.end method

.method private ensurePoolCred(Ljava/lang/String;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 3

    .line 321
    iget-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    const/4 v1, 0x1

    if-eqz v0, :cond_4

    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 324
    :cond_0
    iget v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->activeCredIdx:I

    if-ltz v0, :cond_1

    iget-object v2, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v2

    if-ge v0, v2, :cond_1

    .line 325
    iget p1, p0, Lcom/coretools/magnet/line/PikpakEngine;->activeCredIdx:I

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/PikpakEngine;->applyCred(I)Z

    return v1

    .line 328
    :cond_1
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/line/PikpakEngine;->probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;

    move-result-object p1

    .line 329
    iget-boolean v0, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    if-nez v0, :cond_3

    if-eqz p2, :cond_2

    .line 331
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "PikPak \u8d26\u53f7\u6c60\u65e0\u53ef\u7528\u8d26\u53f7\uff1a"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p2, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    :cond_2
    const/4 p1, 0x0

    return p1

    .line 335
    :cond_3
    iget p1, p0, Lcom/coretools/magnet/line/PikpakEngine;->activeCredIdx:I

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/PikpakEngine;->applyCred(I)Z

    :cond_4
    :goto_0
    return v1
.end method

.method private static fileIdOf(Lorg/json/JSONObject;)Ljava/lang/String;
    .locals 3

    const-string v0, "file_id"

    const-string v1, ""

    .line 542
    invoke-virtual {p0, v0, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 543
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    if-lez v2, :cond_0

    return-object v0

    :cond_0
    const-string v0, "file"

    .line 546
    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p0

    if-nez p0, :cond_1

    const/4 p0, 0x0

    goto :goto_0

    :cond_1
    const-string v0, "id"

    .line 547
    invoke-virtual {p0, v0, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    :goto_0
    return-object p0
.end method

.method private static filtersJson()Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 551
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    .line 552
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "in"

    const-string v3, "PHASE_TYPE_RUNNING,PHASE_TYPE_ERROR,PHASE_TYPE_COMPLETE,PHASE_TYPE_PENDING"

    .line 553
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "phase"

    .line 554
    invoke-virtual {v0, v2, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 555
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method private static findCompleteTask(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 12

    const-string v0, ""

    const/4 v1, 0x0

    .line 509
    :try_start_0
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2, p0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p0, "tasks"

    invoke-virtual {v2, p0}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p0

    if-nez p0, :cond_0

    return-object v1

    :cond_0
    const/4 v2, 0x0

    move-object v3, v1

    .line 514
    :goto_0
    invoke-virtual {p0}, Lorg/json/JSONArray;->length()I

    move-result v4

    if-ge v2, v4, :cond_6

    .line 515
    invoke-virtual {p0, v2}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v4

    if-eqz v4, :cond_5

    const-string v6, "phase"

    .line 516
    invoke-virtual {v4, v6, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    # 任务失败要立刻报出来：之前只认 PHASE_TYPE_COMPLETE，
    # 云端把任务标成 ERROR 后代码照样每 3 秒轮询，白等满 3 分钟才报
    # "离线未产出可下载文件"，完全看不出真实原因。
    const-string v5, "PHASE_TYPE_ERROR"

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :pk_phase_err

    const-string v5, "PHASE_TYPE_COMPLETE"

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_1

    goto :goto_2

    :pk_phase_err
    const-string v5, "message"

    invoke-virtual {v4, v5, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    const-string v7, "CoreTools"

    new-instance v8, Ljava/lang/StringBuilder;
    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V
    const-string v9, "[pikpak] 任务失败: "
    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v8, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v8
    invoke-static {v7, v8}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    goto :goto_2

    .line 519
    :cond_1
    invoke-static {v4}, Lcom/coretools/magnet/line/PikpakEngine;->fileIdOf(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v5

    if-eqz v5, :cond_5

    .line 520
    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v6

    if-nez v6, :cond_2

    goto :goto_2

    :cond_2
    const-string v6, "params"

    .line 524
    invoke-virtual {v4, v6}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v4

    if-eqz v4, :cond_3

    const-string v6, "url"

    .line 526
    invoke-virtual {v4, v6, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    goto :goto_1

    :cond_3
    move-object v4, v0

    :goto_1
    if-eqz p1, :cond_4

    .line 528
    invoke-virtual {p1, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v4, :cond_4

    return-object v5

    :cond_4
    if-nez v3, :cond_5

    move-object v3, v5

    :cond_5
    :goto_2
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_6
    return-object v3

    :catchall_0
    return-object v1
.end method

.method private static firstNonEmpty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 773
    invoke-static {p0}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    move-object p0, p1

    :cond_0
    return-object p0
.end method

.method private http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;
    .locals 6

    # 每个 API 调用都记一行：请求方式 + 路径。
    # resolve 里有 6~7 次 API 调用，失败时报错全是"下载失败"，
    # 有了这行才能看出是上传种子、建任务还是查任务挂的。
    const-string v4, "CoreTools"

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "[pikpak] http "

    invoke-virtual {v5, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, " "

    invoke-virtual {v5, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-static {v4, v5}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const/4 v0, 0x0

    .line 595
    :try_start_0
    new-instance v1, Ljava/net/URL;

    invoke-direct {v1, p2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 596
    iget-object p2, p0, Lcom/coretools/magnet/line/PikpakEngine;->proxy:Ljava/net/Proxy;

    if-eqz p2, :cond_0

    invoke-virtual {v1, p2}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object p2

    goto :goto_0

    :cond_0
    invoke-virtual {v1}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p2

    :goto_0
    check-cast p2, Ljava/net/HttpURLConnection;

    invoke-static {p2}, Lcom/coretools/magnet/HttpAbort;->register(Ljava/net/HttpURLConnection;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 597
    :try_start_1
    invoke-virtual {p2, p1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/16 p1, 0x3a98

    .line 598
    invoke-virtual {p2, p1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 p1, 0x2ee0

    .line 599
    invoke-virtual {p2, p1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 p1, 0x1

    .line 600
    invoke-virtual {p2, p1}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const/4 v1, 0x0

    .line 601
    invoke-virtual {p2, v1}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    .line 602
    invoke-direct {p0}, Lcom/coretools/magnet/line/PikpakEngine;->baseHeaders()Ljava/util/Map;

    move-result-object v1

    .line 603
    invoke-interface {v1}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :goto_1
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/Map$Entry;

    .line 604
    invoke-interface {v2}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    invoke-interface {v2}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    invoke-virtual {p2, v3, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    goto :goto_1

    :cond_1
    if-eqz p3, :cond_2

    .line 607
    invoke-virtual {p2, p1}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    .line 608
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 609
    :try_start_2
    sget-object v1, Lcom/coretools/magnet/line/PikpakEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p3, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p3

    invoke-virtual {p1, p3}, Ljava/io/OutputStream;->write([B)V

    .line 610
    invoke-virtual {p1}, Ljava/io/OutputStream;->flush()V

    goto :goto_2

    :cond_2
    move-object p1, v0

    .line 612
    :goto_2
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p3

    const/16 v1, 0x190

    if-lt p3, v1, :cond_3

    .line 613
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object v1

    goto :goto_3

    :cond_3
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 614
    :goto_3
    :try_start_3
    new-instance v2, Lcom/coretools/magnet/line/PikpakEngine$Resp;

    invoke-static {v1}, Lcom/coretools/magnet/line/PikpakEngine;->readAll(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object v3

    invoke-direct {v2, p3, v3}, Lcom/coretools/magnet/line/PikpakEngine$Resp;-><init>(ILjava/lang/String;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_3

    .line 618
    invoke-static {v1}, Lcom/coretools/magnet/line/PikpakEngine;->closeQuietly(Ljava/io/InputStream;)V

    .line 619
    invoke-static {p1}, Lcom/coretools/magnet/line/PikpakEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 620
    invoke-static {p2}, Lcom/coretools/magnet/line/PikpakEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v2

    :catchall_0
    move-object v1, v0

    goto :goto_4

    :catchall_1
    move-object p1, v0

    move-object v1, p1

    goto :goto_4

    :catchall_2
    move-object p1, v0

    move-object p2, p1

    move-object v1, p2

    .line 618
    :catchall_3
    :goto_4
    invoke-static {v1}, Lcom/coretools/magnet/line/PikpakEngine;->closeQuietly(Ljava/io/InputStream;)V

    .line 619
    invoke-static {p1}, Lcom/coretools/magnet/line/PikpakEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 620
    invoke-static {p2}, Lcom/coretools/magnet/line/PikpakEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private httpRaw(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;
    .locals 4

    const/4 p5, 0x0

    .line 234
    :try_start_0
    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 235
    iget-object p2, p0, Lcom/coretools/magnet/line/PikpakEngine;->proxy:Ljava/net/Proxy;

    if-eqz p2, :cond_0

    goto :goto_0

    :cond_0
    sget-object p2, Ljava/net/Proxy;->NO_PROXY:Ljava/net/Proxy;

    .line 234
    :goto_0
    invoke-virtual {v0, p2}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object p2

    check-cast p2, Ljava/net/HttpURLConnection;

    invoke-static {p2}, Lcom/coretools/magnet/HttpAbort;->register(Ljava/net/HttpURLConnection;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 236
    :try_start_1
    invoke-virtual {p2, p1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/16 p1, 0x3a98

    .line 237
    invoke-virtual {p2, p1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 p1, 0x2ee0

    .line 238
    invoke-virtual {p2, p1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const-string p1, "Content-Type"

    const-string v0, "application/json"

    .line 239
    invoke-virtual {p2, p1, v0}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string p1, "User-Agent"

    .line 240
    invoke-virtual {p2, p1, p6}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string p1, "X-Client-Id"

    .line 241
    invoke-virtual {p2, p1, p4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string p1, "X-Client-Version"

    const-string p4, "1.0.0"

    .line 242
    invoke-virtual {p2, p1, p4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    if-eqz p3, :cond_1

    const/4 p1, 0x1

    .line 244
    invoke-virtual {p2, p1}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    .line 245
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p1

    .line 246
    sget-object p4, Lcom/coretools/magnet/line/PikpakEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p3, p4}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p3

    invoke-virtual {p1, p3}, Ljava/io/OutputStream;->write([B)V

    .line 247
    invoke-virtual {p1}, Ljava/io/OutputStream;->close()V

    .line 249
    :cond_1
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p1

    const/16 p3, 0x190

    if-lt p1, p3, :cond_2

    .line 250
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object p3

    goto :goto_1

    :cond_2
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p3

    .line 251
    :goto_1
    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    if-eqz p3, :cond_4

    const/16 p6, 0x1000

    new-array p6, p6, [B

    .line 255
    :goto_2
    invoke-virtual {p3, p6}, Ljava/io/InputStream;->read([B)I

    move-result v0

    if-lez v0, :cond_3

    .line 256
    new-instance v1, Ljava/lang/String;

    sget-object v2, Lcom/coretools/magnet/line/PikpakEngine;->UTF8:Ljava/nio/charset/Charset;

    const/4 v3, 0x0

    invoke-direct {v1, p6, v3, v0, v2}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    invoke-virtual {p4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_2

    .line 258
    :cond_3
    invoke-virtual {p3}, Ljava/io/InputStream;->close()V

    .line 260
    :cond_4
    new-instance p3, Lcom/coretools/magnet/line/PikpakEngine$Resp;

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p4

    invoke-direct {p3, p1, p4}, Lcom/coretools/magnet/line/PikpakEngine$Resp;-><init>(ILjava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz p2, :cond_5

    .line 265
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_5
    return-object p3

    :catchall_0
    move-exception p1

    goto :goto_3

    :catchall_1
    move-exception p1

    move-object p2, p5

    .line 262
    :goto_3
    :try_start_2
    sget-object p3, Ljava/lang/System;->out:Ljava/io/PrintStream;

    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    const-string p6, "PikpakEngine: httpRaw err "

    invoke-virtual {p4, p6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-eqz p2, :cond_6

    .line 265
    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_6
    return-object p5

    :catchall_2
    move-exception p1

    if-eqz p2, :cond_7

    invoke-virtual {p2}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 266
    :cond_7
    throw p1
.end method

.method private static isEmpty(Ljava/lang/String;)Z
    .locals 0

    if-eqz p0, :cond_1

    .line 769
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result p0

    if-nez p0, :cond_0

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p0, 0x1

    :goto_1
    return p0
.end method

.method private static varargs kv([Ljava/lang/String;)Ljava/util/Map;
    .locals 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 705
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    const/4 v1, 0x0

    :goto_0
    add-int/lit8 v2, v1, 0x1

    .line 706
    array-length v3, p0

    if-ge v2, v3, :cond_0

    .line 707
    aget-object v3, p0, v1

    aget-object v2, p0, v2

    invoke-interface {v0, v3, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    add-int/lit8 v1, v1, 0x2

    goto :goto_0

    :cond_0
    return-object v0
.end method

.method private static newDeviceId()Ljava/lang/String;
    .locals 3

    .line 633
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "-"

    const-string v2, ""

    invoke-virtual {v0, v1, v2}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object v0

    .line 634
    invoke-virtual {v0}, Ljava/lang/String;->toCharArray()[C

    move-result-object v0

    const/16 v1, 0xc

    const/16 v2, 0x34

    .line 635
    aput-char v2, v0, v1

    const/16 v1, 0x10

    .line 636
    aget-char v2, v0, v1

    invoke-static {v2, v1}, Ljava/lang/Character;->digit(CI)I

    move-result v2

    and-int/lit8 v2, v2, 0x3

    or-int/lit8 v2, v2, 0x8

    .line 637
    invoke-static {v2, v1}, Ljava/lang/Character;->forDigit(II)C

    move-result v2

    aput-char v2, v0, v1

    .line 638
    new-instance v1, Ljava/lang/String;

    invoke-direct {v1, v0}, Ljava/lang/String;-><init>([C)V

    return-object v1
.end method

.method private static qs(Ljava/util/Map;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Ljava/lang/String;"
        }
    .end annotation

    const-string v0, ""

    if-eqz p0, :cond_4

    .line 691
    invoke-interface {p0}, Ljava/util/Map;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_2

    .line 694
    :cond_0
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    .line 695
    invoke-interface {p0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_3

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/Map$Entry;

    .line 696
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->length()I

    move-result v3

    if-lez v3, :cond_1

    const/16 v3, 0x26

    .line 697
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 699
    :cond_1
    invoke-interface {v2}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    invoke-static {v3}, Lcom/coretools/magnet/line/PikpakEngine;->encQuery(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v3, 0x3d

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    invoke-interface {v2}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v3

    if-nez v3, :cond_2

    move-object v2, v0

    goto :goto_1

    :cond_2
    invoke-interface {v2}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    :goto_1
    invoke-static {v2}, Lcom/coretools/magnet/line/PikpakEngine;->encQuery(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_0

    .line 701
    :cond_3
    new-instance p0, Ljava/lang/StringBuilder;

    const-string v0, "?"

    invoke-direct {p0, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_4
    :goto_2
    return-object v0
.end method

.method private static quote(Ljava/lang/String;)Ljava/lang/String;
    .locals 7

    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    .line 725
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    add-int/lit8 v1, v1, 0x8

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 726
    sget-object v1, Lcom/coretools/magnet/line/PikpakEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    array-length v1, p0

    const/4 v2, 0x0

    move v3, v2

    :goto_0
    if-ge v3, v1, :cond_7

    aget-byte v4, p0, v3

    and-int/lit16 v4, v4, 0xff

    const/16 v5, 0x41

    if-lt v4, v5, :cond_1

    const/16 v5, 0x5a

    if-le v4, v5, :cond_5

    :cond_1
    const/16 v5, 0x61

    if-lt v4, v5, :cond_2

    const/16 v5, 0x7a

    if-le v4, v5, :cond_5

    :cond_2
    const/16 v5, 0x30

    if-lt v4, v5, :cond_3

    const/16 v5, 0x39

    if-le v4, v5, :cond_5

    :cond_3
    const/16 v5, 0x2d

    if-eq v4, v5, :cond_5

    const/16 v5, 0x5f

    if-eq v4, v5, :cond_5

    const/16 v5, 0x2e

    if-eq v4, v5, :cond_5

    const/16 v5, 0x7e

    if-eq v4, v5, :cond_5

    const/16 v5, 0x2f

    if-ne v4, v5, :cond_4

    goto :goto_1

    :cond_4
    move v5, v2

    goto :goto_2

    :cond_5
    :goto_1
    const/4 v5, 0x1

    :goto_2
    if-eqz v5, :cond_6

    int-to-char v4, v4

    .line 731
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    goto :goto_3

    :cond_6
    const/16 v5, 0x25

    .line 733
    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    shr-int/lit8 v5, v4, 0x4

    and-int/lit8 v5, v5, 0xf

    const/16 v6, 0x10

    .line 734
    invoke-static {v5, v6}, Ljava/lang/Character;->forDigit(II)C

    move-result v5

    invoke-static {v5}, Ljava/lang/Character;->toUpperCase(C)C

    move-result v5

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    and-int/lit8 v4, v4, 0xf

    .line 735
    invoke-static {v4, v6}, Ljava/lang/Character;->forDigit(II)C

    move-result v4

    invoke-static {v4}, Ljava/lang/Character;->toUpperCase(C)C

    move-result v4

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    :goto_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 738
    :cond_7
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static readAll(Ljava/io/InputStream;)Ljava/lang/String;
    .locals 5

    const-string v0, ""

    if-nez p0, :cond_0

    return-object v0

    .line 674
    :cond_0
    :try_start_0
    new-instance v1, Ljava/io/ByteArrayOutputStream;

    const/16 v2, 0x2000

    invoke-direct {v1, v2}, Ljava/io/ByteArrayOutputStream;-><init>(I)V

    new-array v2, v2, [B

    .line 677
    :cond_1
    invoke-virtual {p0, v2}, Ljava/io/InputStream;->read([B)I

    move-result v3

    if-lez v3, :cond_2

    const/4 v4, 0x0

    .line 678
    invoke-virtual {v1, v2, v4, v3}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    .line 679
    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v3

    const/high16 v4, 0x400000

    if-le v3, v4, :cond_1

    .line 683
    :cond_2
    new-instance p0, Ljava/lang/String;

    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v1

    sget-object v2, Lcom/coretools/magnet/line/PikpakEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {p0, v1, v2}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    return-object v0
.end method

.method private resolve(Ljava/lang/String;)Ljava/util/List;
    .locals 26
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/line/PikpakEngine$PikFile;",
            ">;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v0, p0

    move-object/from16 v1, p1

    # 转存入口日志（用 /range 规避 invoke 单寄存器 v0-v15 限制）
    const-string v20, "CoreTools"

    const-string v21, "[pikpak] resolve begin"

    invoke-static/range {v20 .. v21}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 390
    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    .line 393
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "kind"

    const-string v5, "drive#file"

    .line 394
    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v6, "upload_type"

    const-string v7, "UPLOAD_TYPE_URL"

    .line 395
    invoke-virtual {v3, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 396
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    const-string v7, "url"

    .line 397
    invoke-virtual {v6, v7, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 398
    invoke-virtual {v3, v7, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v6, "folder_type"

    const-string v8, "DOWNLOAD"

    .line 399
    invoke-virtual {v3, v6, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v6, "parent_id"

    const-string v8, ""

    .line 400
    invoke-virtual {v3, v6, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 401
    invoke-virtual {v3}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v6, "POST"

    const-string v9, "https://api-drive.mypikpak.com/drive/v1/files"

    invoke-direct {v0, v6, v9, v3}, Lcom/coretools/magnet/line/PikpakEngine;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;

    move-result-object v3

    if-eqz v3, :cond_0

    # 建离线任务的结果之前完全没记录：code 读出来就扔了，
    # 之后不管成不成都要空轮询 3 分钟。这里把 code+body 打出来。
    const-string v4, "CoreTools"
    new-instance v5, Ljava/lang/StringBuilder;
    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V
    const-string v6, "[pikpak] POST create code="
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget v6, v3, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v6, " body="
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    iget-object v6, v3, Lcom/coretools/magnet/line/PikpakEngine$Resp;->body:Ljava/lang/String;
    invoke-static {v6}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;
    move-result-object v6
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v5
    invoke-static {v4, v5}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 402
    iget v3, v3, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    .line 407
    :cond_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v10

    const-wide/32 v12, 0x2bf20

    add-long/2addr v10, v12

    .line 409
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v12

    cmp-long v3, v12, v10

    const/16 v6, 0xc8

    const-string v12, "GET"

    const/4 v13, 0x0

    if-gez v3, :cond_2

    .line 410
    new-instance v3, Ljava/util/LinkedHashMap;

    invoke-direct {v3}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v14, "type"

    const-string v15, "offline"

    .line 411
    invoke-interface {v3, v14, v15}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v14, "thumbnail_size"

    const-string v15, "SIZE_SMALL"

    .line 412
    invoke-interface {v3, v14, v15}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v14, "limit"

    const-string v15, "100"

    .line 413
    invoke-interface {v3, v14, v15}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v14, "with"

    const-string v15, "reference_resource"

    .line 414
    invoke-interface {v3, v14, v15}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v14, "filters"

    .line 415
    invoke-static {}, Lcom/coretools/magnet/line/PikpakEngine;->filtersJson()Ljava/lang/String;

    move-result-object v15

    invoke-interface {v3, v14, v15}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 416
    new-instance v14, Ljava/lang/StringBuilder;

    const-string v15, "https://api-drive.mypikpak.com/drive/v1/tasks"

    invoke-direct {v14, v15}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {v3}, Lcom/coretools/magnet/line/PikpakEngine;->qs(Ljava/util/Map;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v14, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v14}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v0, v12, v3, v13}, Lcom/coretools/magnet/line/PikpakEngine;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;

    move-result-object v3

    if-eqz v3, :cond_1

    .line 417
    iget v14, v3, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    if-ne v14, v6, :cond_1

    .line 418
    iget-object v3, v3, Lcom/coretools/magnet/line/PikpakEngine$Resp;->body:Ljava/lang/String;

    invoke-static {v3, v1}, Lcom/coretools/magnet/line/PikpakEngine;->findCompleteTask(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    if-eqz v3, :cond_1

    goto :goto_1

    :cond_1
    const-wide/16 v12, 0xbb8

    .line 424
    invoke-static {v12, v13}, Lcom/coretools/magnet/line/PikpakEngine;->sleepQuiet(J)V

    goto :goto_0

    :cond_2
    move-object v3, v13

    :goto_1
    if-nez v3, :cond_3

    return-object v2

    .line 431
    :cond_3
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v10, "https://api-drive.mypikpak.com/drive/v1/files/"

    invoke-direct {v1, v10}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v11, "_magic"

    const-string v14, "2021"

    const-string v15, "usage"

    const-string v6, "FETCH"

    filled-new-array {v15, v6, v11, v14}, [Ljava/lang/String;

    move-result-object v6

    .line 432
    invoke-static {v6}, Lcom/coretools/magnet/line/PikpakEngine;->kv([Ljava/lang/String;)Ljava/util/Map;

    move-result-object v6

    invoke-static {v6}, Lcom/coretools/magnet/line/PikpakEngine;->qs(Ljava/util/Map;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v1, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 431
    invoke-direct {v0, v12, v1, v13}, Lcom/coretools/magnet/line/PikpakEngine;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;

    move-result-object v1

    if-eqz v1, :cond_4

    .line 434
    iget v6, v1, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    const/16 v11, 0xc8

    if-ne v6, v11, :cond_4

    .line 436
    :try_start_0
    new-instance v6, Lorg/json/JSONObject;

    iget-object v1, v1, Lcom/coretools/magnet/line/PikpakEngine$Resp;->body:Ljava/lang/String;

    invoke-direct {v6, v1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-virtual {v6, v4, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_2

    :catchall_0
    :cond_4
    move-object v1, v5

    .line 441
    :goto_2
    new-instance v6, Ljava/util/ArrayList;

    invoke-direct {v6}, Ljava/util/ArrayList;-><init>()V

    const-string v11, "drive#folder"

    .line 442
    invoke-virtual {v11, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v11, 0x0

    if-eqz v1, :cond_7

    .line 443
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v14, "parent_id"

    const-string v16, "limit"

    const-string v17, "100"

    const-string v18, "thumbnail_size"

    const-string v19, "SIZE_LARGE"

    move-object v15, v3

    filled-new-array/range {v14 .. v19}, [Ljava/lang/String;

    move-result-object v9

    invoke-static {v9}, Lcom/coretools/magnet/line/PikpakEngine;->kv([Ljava/lang/String;)Ljava/util/Map;

    move-result-object v9

    invoke-static {v9}, Lcom/coretools/magnet/line/PikpakEngine;->qs(Ljava/util/Map;)Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v1, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v12, v1, v13}, Lcom/coretools/magnet/line/PikpakEngine;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;

    move-result-object v1

    if-eqz v1, :cond_7

    .line 445
    iget v9, v1, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    const/16 v14, 0xc8

    if-ne v9, v14, :cond_7

    .line 447
    :try_start_1
    new-instance v9, Lorg/json/JSONObject;

    iget-object v1, v1, Lcom/coretools/magnet/line/PikpakEngine$Resp;->body:Ljava/lang/String;

    invoke-direct {v9, v1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v1, "files"

    invoke-virtual {v9, v1}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v1

    if-eqz v1, :cond_7

    move v9, v11

    .line 449
    :goto_3
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v14

    if-ge v9, v14, :cond_7

    .line 450
    invoke-virtual {v1, v9}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v14

    if-nez v14, :cond_5

    goto :goto_4

    .line 454
    :cond_5
    invoke-virtual {v14, v4, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v15

    invoke-virtual {v5, v15}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v15

    if-eqz v15, :cond_6

    const-string v15, "id"

    .line 455
    invoke-virtual {v14, v15, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v14

    .line 456
    invoke-virtual {v14}, Ljava/lang/String;->length()I

    move-result v15

    if-lez v15, :cond_6

    .line 457
    invoke-interface {v6, v14}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :cond_6
    :goto_4
    add-int/lit8 v9, v9, 0x1

    goto :goto_3

    .line 466
    :catchall_1
    :cond_7
    invoke-interface {v6}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_8

    .line 467
    invoke-interface {v6, v3}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 471
    :cond_8
    invoke-interface {v6}, Ljava/util/List;->size()I

    move-result v1

    const/16 v3, 0x14

    invoke-static {v1, v3}, Ljava/lang/Math;->min(II)I

    move-result v1

    move v3, v11

    :goto_5
    if-ge v3, v1, :cond_e

    .line 473
    invoke-interface {v6, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v4

    move-object v15, v4

    check-cast v15, Ljava/lang/String;

    .line 474
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4, v10}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v20, "usage"

    const-string v21, "FETCH"

    const-string v22, "_magic"

    const-string v23, "2021"

    const-string v24, "thumbnail_size"

    const-string v25, "SIZE_LARGE"

    filled-new-array/range {v20 .. v25}, [Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Lcom/coretools/magnet/line/PikpakEngine;->kv([Ljava/lang/String;)Ljava/util/Map;

    move-result-object v5

    invoke-static {v5}, Lcom/coretools/magnet/line/PikpakEngine;->qs(Ljava/util/Map;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {v0, v12, v4, v13}, Lcom/coretools/magnet/line/PikpakEngine;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;

    move-result-object v4

    if-eqz v4, :cond_c

    .line 476
    iget v5, v4, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    const/16 v8, 0xc8

    if-eq v5, v8, :cond_9

    goto :goto_7

    .line 480
    :cond_9
    :try_start_2
    new-instance v5, Lorg/json/JSONObject;

    iget-object v4, v4, Lcom/coretools/magnet/line/PikpakEngine$Resp;->body:Ljava/lang/String;

    invoke-direct {v5, v4}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v4, "name"

    .line 481
    invoke-virtual {v5, v4, v13}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v16

    # 真名推给界面（v16 超出 4-bit，用 /range）
    invoke-static/range {v16 .. v16}, Lcom/coretools/magnet/LiveTask;->setName(Ljava/lang/String;)V

    const-string v4, "size"

    .line 482
    invoke-virtual {v5, v4}, Lorg/json/JSONObject;->opt(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v4

    invoke-static {v4}, Lcom/coretools/magnet/line/PikpakEngine;->asLong(Ljava/lang/Object;)J

    move-result-wide v17

    const-string v4, "medias"

    .line 484
    invoke-virtual {v5, v4}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v4

    if-eqz v4, :cond_a

    .line 485
    invoke-virtual {v4}, Lorg/json/JSONArray;->length()I

    move-result v9

    if-lez v9, :cond_a

    .line 486
    invoke-virtual {v4, v11}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v4

    if-eqz v4, :cond_a

    const-string v9, "link"

    .line 488
    invoke-virtual {v4, v9}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v4

    if-eqz v4, :cond_a

    .line 490
    invoke-virtual {v4, v7, v13}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    goto :goto_6

    :cond_a
    move-object v4, v13

    .line 494
    :goto_6
    invoke-static {v4}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v9

    if-eqz v9, :cond_b

    const-string v4, "web_content_link"

    .line 495
    invoke-virtual {v5, v4, v13}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    :cond_b
    move-object/from16 v19, v4

    .line 497
    invoke-static/range {v19 .. v19}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_d

    .line 498
    new-instance v4, Lcom/coretools/magnet/line/PikpakEngine$PikFile;

    move-object v14, v4

    invoke-direct/range {v14 .. v19}, Lcom/coretools/magnet/line/PikpakEngine$PikFile;-><init>(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)V

    invoke-interface {v2, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    goto :goto_7

    :cond_c
    const/16 v8, 0xc8

    :catchall_2
    :cond_d
    :goto_7
    add-int/lit8 v3, v3, 0x1

    goto/16 :goto_5

    :cond_e
    return-object v2
.end method

.method private static sleepQuiet(J)V
    .locals 2

    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    return-void

    .line 781
    :cond_0
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 783
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    :goto_0
    return-void
.end method

.method private static toMagnet(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    if-nez p0, :cond_0

    const-string p0, ""

    goto :goto_0

    .line 743
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 744
    :goto_0
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "magnet:"

    .line 745
    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_2

    const-string v1, "http://"

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_2

    const-string v1, "https://"

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    goto :goto_1

    .line 748
    :cond_1
    invoke-static {p0}, Lcom/coretools/magnet/engine/RouteEngine;->parseInfoHash(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_2

    .line 750
    new-instance p0, Ljava/lang/StringBuilder;

    const-string v1, "magnet:?xt=urn:btih:"

    invoke-direct {p0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    :cond_2
    :goto_1
    return-object p0
.end method

.method private tryRefresh()Z
    .locals 14

    const-string v0, ""

    const-string v8, "access_token"

    const-string v9, "refresh_token"

    const-string v10, "PikpakEngine: refresh ok, token="

    const-string v11, "PikpakEngine: refresh ok (single cred), token="

    const-string v12, "PikpakEngine: refresh failed: "

    .line 167
    iget-object v1, p0, Lcom/coretools/magnet/line/PikpakEngine;->refreshToken:Ljava/lang/String;

    invoke-static {v1}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v1

    const/4 v13, 0x0

    if-eqz v1, :cond_0

    return v13

    .line 170
    :cond_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    .line 171
    iget-wide v3, p0, Lcom/coretools/magnet/line/PikpakEngine;->lastRefreshMs:J

    sub-long v3, v1, v3

    const-wide/16 v5, 0x7530

    cmp-long v3, v3, v5

    if-gez v3, :cond_1

    return v13

    .line 174
    :cond_1
    iput-wide v1, p0, Lcom/coretools/magnet/line/PikpakEngine;->lastRefreshMs:J

    .line 176
    :try_start_0
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "client_id"

    const-string v3, "YUMx5nI8ZU8Ap8pm"

    .line 178
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "client_secret"

    const-string v3, "1NIH5R1IEe2pAxZE3hv3uA"

    .line 179
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "grant_type"

    .line 180
    invoke-virtual {v1, v2, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 181
    iget-object v2, p0, Lcom/coretools/magnet/line/PikpakEngine;->refreshToken:Ljava/lang/String;

    invoke-virtual {v1, v9, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "POST"

    const-string v3, "https://user.mypikpak.com/v1/auth/token"

    .line 185
    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v4

    const-string v5, "YUMx5nI8ZU8Ap8pm"

    const-string v6, "1NIH5R1IEe2pAxZE3hv3uA"

    const-string v7, "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak"

    move-object v1, p0

    .line 184
    invoke-direct/range {v1 .. v7}, Lcom/coretools/magnet/line/PikpakEngine;->httpRaw(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/PikpakEngine$Resp;

    move-result-object v1

    if-eqz v1, :cond_7

    .line 186
    iget v2, v1, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    const/16 v3, 0xc8

    if-eq v2, v3, :cond_2

    goto/16 :goto_1

    .line 191
    :cond_2
    new-instance v2, Lorg/json/JSONObject;

    iget-object v1, v1, Lcom/coretools/magnet/line/PikpakEngine$Resp;->body:Ljava/lang/String;

    invoke-direct {v2, v1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 192
    invoke-virtual {v2, v8, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 193
    invoke-virtual {v2, v9, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 194
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0x32

    if-ge v2, v3, :cond_3

    return v13

    .line 197
    :cond_3
    iput-object v1, p0, Lcom/coretools/magnet/line/PikpakEngine;->accessToken:Ljava/lang/String;

    .line 198
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0x14

    if-le v2, v3, :cond_4

    .line 199
    iput-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->refreshToken:Ljava/lang/String;

    .line 202
    :cond_4
    iget-object v2, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    if-eqz v2, :cond_6

    iget v4, p0, Lcom/coretools/magnet/line/PikpakEngine;->activeCredIdx:I

    if-ltz v4, :cond_6

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v2

    if-ge v4, v2, :cond_6

    .line 203
    iget-object v2, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    iget v4, p0, Lcom/coretools/magnet/line/PikpakEngine;->activeCredIdx:I

    invoke-interface {v2, v4}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/Map;

    .line 204
    invoke-interface {v2, v8, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 205
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v4

    if-le v4, v3, :cond_5

    invoke-interface {v2, v9, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 206
    :cond_5
    sget-object v0, Ljava/lang/System;->out:Ljava/io/PrintStream;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v10}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v1, " rt="

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v1, p0, Lcom/coretools/magnet/line/PikpakEngine;->refreshToken:Ljava/lang/String;

    .line 207
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 206
    invoke-virtual {v0, v1}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V

    goto :goto_0

    .line 209
    :cond_6
    sget-object v0, Ljava/lang/System;->out:Ljava/io/PrintStream;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v11}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 210
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 209
    invoke-virtual {v0, v1}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V

    :goto_0
    const/4 v0, 0x1

    return v0

    .line 187
    :cond_7
    :goto_1
    sget-object v0, Ljava/lang/System;->out:Ljava/io/PrintStream;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v1, :cond_8

    const-string v1, "null"

    goto :goto_2

    .line 188
    :cond_8
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    iget v4, v1, Lcom/coretools/magnet/line/PikpakEngine$Resp;->code:I

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v4, " "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v1, v1, Lcom/coretools/magnet/line/PikpakEngine$Resp;->body:Ljava/lang/String;

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_2
    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 187
    invoke-virtual {v0, v1}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return v13

    :catchall_0
    move-exception v0

    .line 214
    sget-object v1, Ljava/lang/System;->out:Ljava/io/PrintStream;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "PikpakEngine: refresh err "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V

    return v13
.end method


# virtual methods
.method public download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 8
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->cancelled()Z

    move-result v7

    if-eqz v7, :PikpakEngine_ok

    const/4 v7, 0x0

    return v7

    :PikpakEngine_ok


    if-nez p3, :cond_0

    .line 341
    sget-object p3, Lcom/coretools/magnet/line/PikpakEngine;->NONE:Lcom/coretools/magnet/engine/DownloadListener;

    .line 342
    :cond_0
    invoke-direct {p0, p1, p3}, Lcom/coretools/magnet/line/PikpakEngine;->ensurePoolCred(Ljava/lang/String;Lcom/coretools/magnet/engine/DownloadListener;)Z

    move-result v0

    const/4 v7, 0x0

    if-nez v0, :cond_1

    return v7

    .line 345
    :cond_1
    # 凭证就绪日志：resolve 之前如果 accessToken 为空，会在下面直接
    # 报"缺账号凭据"返回，日志里连 resolve begin 都看不到。
    const-string v0, "CoreTools"

    const-string v1, "[pikpak] cred ok, entering resolve"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    iget-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->accessToken:Ljava/lang/String;

    invoke-static {v0}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_2

    const-string p1, "\u7f3a\u8d26\u53f7\u51ed\u636e"

    const-string v0, "CoreTools"

    const-string v1, "[pikpak] accessToken EMPTY"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 346
    invoke-interface {p3, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v7

    .line 350
    :cond_2
    :try_start_0
    invoke-static {p1}, Lcom/coretools/magnet/line/PikpakEngine;->toMagnet(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 351
    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/PikpakEngine;->resolve(Ljava/lang/String;)Ljava/util/List;

    move-result-object p1

    .line 352
    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_3

    const-string p1, "PikPak \u79bb\u7ebf\u672a\u4ea7\u51fa\u53ef\u4e0b\u8f7d\u6587\u4ef6"

    .line 353
    invoke-interface {p3, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v7

    .line 357
    :cond_3
    new-instance v0, Lcom/coretools/magnet/line/PikpakEngine$1;

    invoke-direct {v0, p0}, Lcom/coretools/magnet/line/PikpakEngine$1;-><init>(Lcom/coretools/magnet/line/PikpakEngine;)V

    invoke-static {p1, v0}, Ljava/util/Collections;->sort(Ljava/util/List;Ljava/util/Comparator;)V

    .line 366
    invoke-interface {p1, v7}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lcom/coretools/magnet/line/PikpakEngine$PikFile;

    .line 367
    iget-object v0, p1, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->url:Ljava/lang/String;

    invoke-static {v0}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_4

    const-string p1, "PikPak \u76f4\u94fe\u4e3a\u7a7a"

    .line 368
    invoke-interface {p3, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v7

    .line 371
    :cond_4
    new-instance v0, Lcom/coretools/magnet/engine/SocketDownloader;

    iget-object v1, p0, Lcom/coretools/magnet/line/PikpakEngine;->proxy:Ljava/net/Proxy;

    invoke-direct {v0, v1}, Lcom/coretools/magnet/engine/SocketDownloader;-><init>(Ljava/net/Proxy;)V

    .line 372
    iget-object v1, p1, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->url:Ljava/lang/String;

    iget-wide v3, p1, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->size:J

    const/16 v5, 0xa

    move-object v2, p2

    move-object v6, p3

    invoke-virtual/range {v0 .. v6}, Lcom/coretools/magnet/engine/SocketDownloader;->download(Ljava/lang/String;Ljava/io/File;JILcom/coretools/magnet/engine/DownloadListener;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return p1

    :catchall_0
    move-exception p1

    .line 374
    new-instance p2, Ljava/lang/StringBuilder;

    const-string v0, "PikPak \u4e0b\u8f7d\u5f02\u5e38\uff1a"

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 375
    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_5

    const-string p1, ""

    goto :goto_0

    :cond_5
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, ": "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_0
    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 374
    invoke-interface {p3, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v7
.end method

.method public name()Ljava/lang/String;
    .locals 1

    const-string v0, "pikpak"

    return-object v0
.end method

.method public probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;
    .locals 7

    .line 276
    new-instance p1, Lcom/coretools/magnet/model/LineProbe;

    const-string v0, "pikpak"

    invoke-direct {p1, v0}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    # probe 把所有失败的线都 drop 掉了，之前 probe 内部一条日志都没有，
    # 只能看到 RouteSel2 的 dropped=4，不知道 pikpak 为什么被判死。
    iget-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    if-nez v0, :pk_pool_null

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    goto :pk_pool_sz

    :pk_pool_null
    const/4 v0, -0x1

    :pk_pool_sz
    const-string v3, "CoreTools"

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "[pikpak] probe begin credPool="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v3, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 277
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    const/4 v2, 0x0

    .line 279
    :try_start_0
    iget-object v3, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    const/4 v4, 0x1

    if-eqz v3, :cond_3

    invoke-interface {v3}, Ljava/util/List;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_3

    move v3, v2

    .line 280
    :goto_0
    iget-object v5, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    invoke-interface {v5}, Ljava/util/List;->size()I

    move-result v5

    if-ge v3, v5, :cond_2

    .line 281
    invoke-direct {p0, v3}, Lcom/coretools/magnet/line/PikpakEngine;->applyCred(I)Z

    move-result v5

    if-nez v5, :cond_0

    goto :goto_2

    .line 284
    :cond_0
    invoke-direct {p0}, Lcom/coretools/magnet/line/PikpakEngine;->checkActiveCred()Z

    move-result v5

    if-eqz v5, :cond_1

    .line 285
    iput v3, p0, Lcom/coretools/magnet/line/PikpakEngine;->activeCredIdx:I

    .line 286
    iput-boolean v4, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 287
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "token \u6709\u6548\uff08\u6c60\u5185\u7b2c "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    add-int/2addr v3, v4

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v3, " \u53f7\uff09"

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    iput-object v3, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 315
    :goto_1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    sub-long/2addr v2, v0

    iput-wide v2, p1, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    # probe 结果日志
    const-string v3, "CoreTools"

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "[pikpak] probe result hit="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-boolean v5, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    const-string v5, " detail="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v5, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v3, v4}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I


    return-object p1

    :cond_1
    :goto_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 291
    :cond_2
    :try_start_1
    iput-boolean v2, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v3, "\u6c60\u5185\u6240\u6709\u8d26\u53f7\u5931\u6548"

    .line 292
    iput-object v3, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 296
    :cond_3
    iget-object v3, p0, Lcom/coretools/magnet/line/PikpakEngine;->accessToken:Ljava/lang/String;

    invoke-static {v3}, Lcom/coretools/magnet/line/PikpakEngine;->isEmpty(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_4

    .line 297
    iput-boolean v2, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v3, "\u7f3a\u8d26\u53f7\u51ed\u636e"

    .line 298
    iput-object v3, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 301
    :cond_4
    invoke-direct {p0}, Lcom/coretools/magnet/line/PikpakEngine;->checkActiveCred()Z

    move-result v3

    if-eqz v3, :cond_5

    .line 302
    iput-boolean v4, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v3, "token \u6709\u6548"

    .line 303
    iput-object v3, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 305
    :cond_5
    iput-boolean v2, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v3, "token \u6821\u9a8c\u5931\u8d25"

    .line 306
    iput-object v3, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_1

    :catchall_0
    move-exception v3

    .line 310
    :try_start_2
    iput-boolean v2, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 311
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 312
    invoke-virtual {v3}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v4

    if-nez v4, :cond_6

    const-string v3, ""

    goto :goto_3

    :cond_6
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, ": "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    :goto_3
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    iput-object v2, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception v2

    .line 315
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    sub-long/2addr v3, v0

    iput-wide v3, p1, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    .line 316
    throw v2
.end method

.method public setCredential(Ljava/util/Map;)V
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation

    if-nez p1, :cond_0

    return-void

    :cond_0
    const-string v0, "access_token"

    .line 100
    invoke-interface {p1, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    iget-object v1, p0, Lcom/coretools/magnet/line/PikpakEngine;->accessToken:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/coretools/magnet/line/PikpakEngine;->firstNonEmpty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->accessToken:Ljava/lang/String;

    const-string v0, "refresh_token"

    .line 101
    invoke-interface {p1, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    iget-object v1, p0, Lcom/coretools/magnet/line/PikpakEngine;->refreshToken:Ljava/lang/String;

    invoke-static {v0, v1}, Lcom/coretools/magnet/line/PikpakEngine;->firstNonEmpty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->refreshToken:Ljava/lang/String;

    const-string v0, "device_id"

    .line 102
    invoke-interface {p1, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    iget-object v0, p0, Lcom/coretools/magnet/line/PikpakEngine;->deviceId:Ljava/lang/String;

    invoke-static {p1, v0}, Lcom/coretools/magnet/line/PikpakEngine;->firstNonEmpty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lcom/coretools/magnet/line/PikpakEngine;->deviceId:Ljava/lang/String;

    return-void
.end method

.method public setCredentialPool(Ljava/util/List;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;>;)V"
        }
    .end annotation

    .line 108
    iput-object p1, p0, Lcom/coretools/magnet/line/PikpakEngine;->credPool:Ljava/util/List;

    const/4 p1, -0x1

    .line 109
    iput p1, p0, Lcom/coretools/magnet/line/PikpakEngine;->activeCredIdx:I

    return-void
.end method

.method public setProxy(Ljava/net/Proxy;)V
    .locals 0

    .line 382
    iput-object p1, p0, Lcom/coretools/magnet/line/PikpakEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method
