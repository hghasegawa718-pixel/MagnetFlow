.class public Lcom/coretools/magnet/line/TorboxEngine;
.super Ljava/lang/Object;
.source "TorboxEngine.java"

# interfaces
.implements Lcom/coretools/magnet/engine/LineEngine;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/line/TorboxEngine$Resp;
    }
.end annotation


# static fields
.field private static final API:Ljava/lang/String; = "https://api.torbox.app/v1/api"

.field private static final CONNECT_TIMEOUT_MS:I = 0x3a98

.field private static final POLL_INTERVAL_MS:J = 0x1388L

.field private static final READ_TIMEOUT_MS:I = 0x7530

.field private static final USER_AGENT:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

.field private static final UTF8:Ljava/nio/charset/Charset;

.field private static final WAIT_DEADLINE_MS:J = 0x2bf20L


# instance fields
.field private activeCredIdx:I

.field private final cred:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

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

.field private proxy:Ljava/net/Proxy;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const-string v0, "UTF-8"

    .line 49
    invoke-static {v0}, Ljava/nio/charset/Charset;->forName(Ljava/lang/String;)Ljava/nio/charset/Charset;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/line/TorboxEngine;->UTF8:Ljava/nio/charset/Charset;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 64
    invoke-direct {p0, v0}, Lcom/coretools/magnet/line/TorboxEngine;-><init>(Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 1

    .line 67
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 58
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->cred:Ljava/util/Map;

    const/4 v0, -0x1

    .line 61
    iput v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->activeCredIdx:I

    .line 68
    iput-object p1, p0, Lcom/coretools/magnet/line/TorboxEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method private applyCred(I)Z
    .locals 2

    .line 88
    iget-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->credPool:Ljava/util/List;

    const/4 v1, 0x0

    if-eqz v0, :cond_2

    if-ltz p1, :cond_2

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    if-lt p1, v0, :cond_0

    goto :goto_0

    .line 91
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->credPool:Ljava/util/List;

    invoke-interface {v0, p1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/util/Map;

    if-nez p1, :cond_1

    return v1

    .line 95
    :cond_1
    iget-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->cred:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->clear()V

    .line 96
    iget-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->cred:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->putAll(Ljava/util/Map;)V

    const/4 p1, 0x1

    return p1

    :cond_2
    :goto_0
    return v1
.end method

.method private static applyHeaders(Ljava/net/HttpURLConnection;Ljava/util/Map;)V
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/net/HttpURLConnection;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation

    if-nez p1, :cond_0

    return-void

    .line 389
    :cond_0
    invoke-interface {p1}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p1

    :goto_0
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-eqz v0, :cond_1

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/util/Map$Entry;

    .line 390
    invoke-interface {v0}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    invoke-interface {v0}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    invoke-virtual {p0, v1, v0}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    goto :goto_0

    :cond_1
    return-void
.end method

.method private authHeaders(Ljava/lang/String;)Ljava/util/Map;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 351
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    .line 352
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "Bearer "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v1, "Authorization"

    invoke-interface {v0, v1, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "User-Agent"

    const-string v1, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

    .line 353
    invoke-interface {v0, p1, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "Accept"

    const-string v1, "application/json"

    .line 354
    invoke-interface {v0, p1, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object v0
.end method

.method private bodyRequest(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/TorboxEngine$Resp;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ")",
            "Lcom/coretools/magnet/line/TorboxEngine$Resp;"
        }
    .end annotation

    const/4 v0, 0x0

    .line 418
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/TorboxEngine;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 419
    :try_start_1
    invoke-virtual {p1, p4}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 p4, 0x1

    .line 420
    invoke-virtual {p1, p4}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const-string p4, "Content-Type"

    .line 421
    invoke-virtual {p1, p4, p5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 422
    invoke-static {p1, p2}, Lcom/coretools/magnet/line/TorboxEngine;->applyHeaders(Ljava/net/HttpURLConnection;Ljava/util/Map;)V

    .line 423
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 424
    :try_start_2
    sget-object p4, Lcom/coretools/magnet/line/TorboxEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p3, p4}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p3

    invoke-virtual {p2, p3}, Ljava/io/OutputStream;->write([B)V

    .line 425
    invoke-virtual {p2}, Ljava/io/OutputStream;->flush()V

    .line 426
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p3

    .line 427
    new-instance p4, Lcom/coretools/magnet/line/TorboxEngine$Resp;

    invoke-static {p1, p3}, Lcom/coretools/magnet/line/TorboxEngine;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object p5

    invoke-direct {p4, p3, p5}, Lcom/coretools/magnet/line/TorboxEngine$Resp;-><init>(ILjava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 431
    invoke-static {p2}, Lcom/coretools/magnet/line/TorboxEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 432
    invoke-static {p1}, Lcom/coretools/magnet/line/TorboxEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p4

    :catchall_0
    move-object p2, v0

    goto :goto_0

    :catchall_1
    move-object p1, v0

    move-object p2, p1

    .line 431
    :catchall_2
    :goto_0
    invoke-static {p2}, Lcom/coretools/magnet/line/TorboxEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 432
    invoke-static {p1}, Lcom/coretools/magnet/line/TorboxEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private checkActiveCred()Z
    .locals 4

    .line 102
    invoke-direct {p0}, Lcom/coretools/magnet/line/TorboxEngine;->token()Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return v1

    :cond_0
    const-string v2, "https://api.torbox.app/v1/api/user/me"

    .line 106
    invoke-direct {p0, v0}, Lcom/coretools/magnet/line/TorboxEngine;->authHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v0

    invoke-direct {p0, v2, v0}, Lcom/coretools/magnet/line/TorboxEngine;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/line/TorboxEngine$Resp;

    move-result-object v0

    if-eqz v0, :cond_3

    .line 107
    iget v2, v0, Lcom/coretools/magnet/line/TorboxEngine$Resp;->code:I

    const/16 v3, 0xc8

    if-eq v2, v3, :cond_1

    goto :goto_0

    .line 110
    :cond_1
    invoke-virtual {v0}, Lcom/coretools/magnet/line/TorboxEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v0

    const/4 v2, 0x1

    if-eqz v0, :cond_2

    const-string v3, "success"

    .line 111
    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_3

    :cond_2
    move v1, v2

    :cond_3
    :goto_0
    return v1
.end method

.method private static closeQuietly(Ljava/io/InputStream;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 488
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

    .line 497
    :try_start_0
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private static containsNoSettings(Ljava/lang/String;)Z
    .locals 1

    if-eqz p0, :cond_0

    const-string v0, "No settings row"

    .line 285
    invoke-virtual {p0, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method private static disconnect(Ljava/net/HttpURLConnection;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 506
    :try_start_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private ensurePoolCred(Ljava/lang/String;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 3

    .line 173
    iget-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->credPool:Ljava/util/List;

    const/4 v1, 0x1

    if-eqz v0, :cond_4

    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 176
    :cond_0
    iget v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->activeCredIdx:I

    if-ltz v0, :cond_1

    iget-object v2, p0, Lcom/coretools/magnet/line/TorboxEngine;->credPool:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v2

    if-ge v0, v2, :cond_1

    .line 177
    iget p1, p0, Lcom/coretools/magnet/line/TorboxEngine;->activeCredIdx:I

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/TorboxEngine;->applyCred(I)Z

    return v1

    .line 180
    :cond_1
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/line/TorboxEngine;->probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;

    move-result-object p1

    .line 181
    iget-boolean v0, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    if-nez v0, :cond_3

    if-eqz p2, :cond_2

    .line 183
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "TorBox \u8d26\u53f7\u6c60\u65e0\u53ef\u7528\u8d26\u53f7\uff1a"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p2, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    :cond_2
    const/4 p1, 0x0

    return p1

    .line 187
    :cond_3
    iget p1, p0, Lcom/coretools/magnet/line/TorboxEngine;->activeCredIdx:I

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/TorboxEngine;->applyCred(I)Z

    :cond_4
    :goto_0
    return v1
.end method

.method private static extractTorrentId(Lcom/coretools/magnet/line/TorboxEngine$Resp;)Ljava/lang/String;
    .locals 3

    const/4 v0, 0x0

    if-eqz p0, :cond_4

    .line 275
    iget v1, p0, Lcom/coretools/magnet/line/TorboxEngine$Resp;->code:I

    const/16 v2, 0xc8

    if-lt v1, v2, :cond_4

    iget v1, p0, Lcom/coretools/magnet/line/TorboxEngine$Resp;->code:I

    const/16 v2, 0x12b

    if-le v1, v2, :cond_0

    goto :goto_0

    .line 276
    :cond_0
    invoke-virtual {p0}, Lcom/coretools/magnet/line/TorboxEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object p0

    if-nez p0, :cond_1

    return-object v0

    :cond_1
    const-string v1, "data"

    .line 278
    invoke-virtual {p0, v1}, Lorg/json/JSONObject;->opt(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    .line 279
    instance-of v1, p0, Lorg/json/JSONObject;

    if-nez v1, :cond_2

    return-object v0

    .line 280
    :cond_2
    check-cast p0, Lorg/json/JSONObject;

    const-string v1, "torrent_id"

    const-string v2, ""

    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 281
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_3

    goto :goto_0

    :cond_3
    move-object v0, p0

    :cond_4
    :goto_0
    return-object v0
.end method

.method private get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/line/TorboxEngine$Resp;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Lcom/coretools/magnet/line/TorboxEngine$Resp;"
        }
    .end annotation

    const/4 v0, 0x0

    .line 397
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/TorboxEngine;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :try_start_1
    const-string v1, "GET"

    .line 398
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 399
    invoke-static {p1, p2}, Lcom/coretools/magnet/line/TorboxEngine;->applyHeaders(Ljava/net/HttpURLConnection;Ljava/util/Map;)V

    .line 400
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    .line 401
    new-instance v1, Lcom/coretools/magnet/line/TorboxEngine$Resp;

    invoke-static {p1, p2}, Lcom/coretools/magnet/line/TorboxEngine;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, p2, v2}, Lcom/coretools/magnet/line/TorboxEngine$Resp;-><init>(ILjava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 405
    invoke-static {p1}, Lcom/coretools/magnet/line/TorboxEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v1

    :catchall_0
    move-object p1, v0

    :catchall_1
    invoke-static {p1}, Lcom/coretools/magnet/line/TorboxEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private open(Ljava/lang/String;)Ljava/net/HttpURLConnection;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 378
    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 379
    iget-object p1, p0, Lcom/coretools/magnet/line/TorboxEngine;->proxy:Ljava/net/Proxy;

    if-eqz p1, :cond_0

    invoke-virtual {v0, p1}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object p1

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p1

    :goto_0
    check-cast p1, Ljava/net/HttpURLConnection;

    const/16 v0, 0x3a98

    .line 380
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v0, 0x7530

    .line 381
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v0, 0x1

    .line 382
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const/4 v0, 0x0

    .line 383
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    return-object p1
.end method

.method private postMultipart(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/TorboxEngine$Resp;
    .locals 8
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ")",
            "Lcom/coretools/magnet/line/TorboxEngine$Resp;"
        }
    .end annotation

    const-string v0, "\r\n"

    const-string v1, "--"

    const-string v2, "Content-Disposition: form-data; name=\""

    const-string v3, "multipart/form-data; boundary="

    .line 440
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "----coretools"

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v5

    invoke-virtual {v5}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v5

    const-string v6, "-"

    const-string v7, ""

    invoke-virtual {v5, v6, v7}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    const/4 v5, 0x0

    .line 442
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/TorboxEngine;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    :try_start_1
    const-string v6, "POST"

    .line 443
    invoke-virtual {p1, v6}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 v6, 0x1

    .line 444
    invoke-virtual {p1, v6}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const-string v6, "Content-Type"

    .line 445
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v7, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p1, v6, v3}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 446
    invoke-static {p1, p2}, Lcom/coretools/magnet/line/TorboxEngine;->applyHeaders(Ljava/net/HttpURLConnection;Ljava/util/Map;)V

    .line 447
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 448
    :try_start_2
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {p2, v3}, Lcom/coretools/magnet/line/TorboxEngine;->writeString(Ljava/io/OutputStream;Ljava/lang/String;)V

    .line 449
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p3, "\"\r\n"

    invoke-virtual {v3, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-static {p2, p3}, Lcom/coretools/magnet/line/TorboxEngine;->writeString(Ljava/io/OutputStream;Ljava/lang/String;)V

    .line 450
    invoke-static {p2, v0}, Lcom/coretools/magnet/line/TorboxEngine;->writeString(Ljava/io/OutputStream;Ljava/lang/String;)V

    .line 451
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p3, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-static {p2, p3}, Lcom/coretools/magnet/line/TorboxEngine;->writeString(Ljava/io/OutputStream;Ljava/lang/String;)V

    .line 452
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "--\r\n"

    invoke-virtual {p3, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-static {p2, p3}, Lcom/coretools/magnet/line/TorboxEngine;->writeString(Ljava/io/OutputStream;Ljava/lang/String;)V

    .line 453
    invoke-virtual {p2}, Ljava/io/OutputStream;->flush()V

    .line 454
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p3

    .line 455
    new-instance p4, Lcom/coretools/magnet/line/TorboxEngine$Resp;

    invoke-static {p1, p3}, Lcom/coretools/magnet/line/TorboxEngine;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object v0

    invoke-direct {p4, p3, v0}, Lcom/coretools/magnet/line/TorboxEngine$Resp;-><init>(ILjava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 459
    invoke-static {p2}, Lcom/coretools/magnet/line/TorboxEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 460
    invoke-static {p1}, Lcom/coretools/magnet/line/TorboxEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p4

    :catchall_0
    move-object p2, v5

    goto :goto_0

    :catchall_1
    move-object p1, v5

    move-object p2, p1

    .line 459
    :catchall_2
    :goto_0
    invoke-static {p2}, Lcom/coretools/magnet/line/TorboxEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 460
    invoke-static {p1}, Lcom/coretools/magnet/line/TorboxEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v5
.end method

.method private putJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/line/TorboxEngine$Resp;
    .locals 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Ljava/lang/String;",
            ")",
            "Lcom/coretools/magnet/line/TorboxEngine$Resp;"
        }
    .end annotation

    const-string v4, "PUT"

    const-string v5, "application/json"

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    .line 410
    invoke-direct/range {v0 .. v5}, Lcom/coretools/magnet/line/TorboxEngine;->bodyRequest(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/TorboxEngine$Resp;

    move-result-object p1

    return-object p1
.end method

.method private static readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;
    .locals 4

    const/16 v0, 0x190

    const-string v1, ""

    const/4 v2, 0x0

    if-lt p1, v0, :cond_0

    .line 471
    :try_start_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object p0

    goto :goto_0

    :cond_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :goto_0
    move-object v2, p0

    if-nez v2, :cond_1

    .line 481
    invoke-static {v2}, Lcom/coretools/magnet/line/TorboxEngine;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1

    .line 473
    :cond_1
    :try_start_1
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 p1, 0x2000

    new-array p1, p1, [B

    .line 476
    :goto_1
    invoke-virtual {v2, p1}, Ljava/io/InputStream;->read([B)I

    move-result v0

    if-lez v0, :cond_2

    const/4 v3, 0x0

    invoke-virtual {p0, p1, v3, v0}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_1

    .line 477
    :cond_2
    new-instance p1, Ljava/lang/String;

    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    sget-object v0, Lcom/coretools/magnet/line/TorboxEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {p1, p0, v0}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 481
    invoke-static {v2}, Lcom/coretools/magnet/line/TorboxEngine;->closeQuietly(Ljava/io/InputStream;)V

    return-object p1

    :catchall_0
    invoke-static {v2}, Lcom/coretools/magnet/line/TorboxEngine;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1
.end method

.method private requestDl(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    const-string v0, "https://api.torbox.app/v1/api/torrents/requestdl?"

    const-string v1, "torrent_id="

    const/4 v2, 0x0

    .line 314
    :try_start_0
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {p2}, Lcom/coretools/magnet/line/TorboxEngine;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&file_id="

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p3}, Lcom/coretools/magnet/line/TorboxEngine;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&token="

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p1}, Lcom/coretools/magnet/line/TorboxEngine;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 315
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/TorboxEngine;->authHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object p1

    invoke-direct {p0, p2, p1}, Lcom/coretools/magnet/line/TorboxEngine;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/line/TorboxEngine$Resp;

    move-result-object p1

    if-eqz p1, :cond_2

    .line 316
    iget p2, p1, Lcom/coretools/magnet/line/TorboxEngine$Resp;->code:I

    const/16 p3, 0xc8

    if-ne p2, p3, :cond_2

    invoke-virtual {p1}, Lcom/coretools/magnet/line/TorboxEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    if-nez p2, :cond_0

    goto :goto_0

    .line 317
    :cond_0
    invoke-virtual {p1}, Lcom/coretools/magnet/line/TorboxEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "data"

    invoke-virtual {p1, p2}, Lorg/json/JSONObject;->opt(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    .line 318
    instance-of p2, p1, Ljava/lang/String;

    if-eqz p2, :cond_1

    check-cast p1, Ljava/lang/String;

    return-object p1

    .line 319
    :cond_1
    instance-of p2, p1, Lorg/json/JSONObject;

    if-eqz p2, :cond_2

    .line 320
    check-cast p1, Lorg/json/JSONObject;

    const-string p2, "url"

    const-string p3, ""

    invoke-virtual {p1, p2, p3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 321
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-lez p2, :cond_2

    return-object p1

    :catchall_0
    :cond_2
    :goto_0
    return-object v2
.end method

.method private static sleepQuiet(J)V
    .locals 2

    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    return-void

    .line 515
    :cond_0
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 517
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

    const/4 p0, 0x0

    return-object p0

    .line 339
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 340
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "magnet:"

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    return-object p0

    .line 341
    :cond_1
    invoke-static {p0}, Lcom/coretools/magnet/engine/RouteEngine;->parseInfoHash(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_2

    .line 342
    new-instance p0, Ljava/lang/StringBuilder;

    const-string v1, "magnet:?xt=urn:btih:"

    invoke-direct {p0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    :cond_2
    return-object p0
.end method

.method private token()Ljava/lang/String;
    .locals 2

    .line 117
    iget-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->cred:Ljava/util/Map;

    const-string v1, "access_token"

    invoke-interface {v0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    if-eqz v0, :cond_0

    .line 118
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_1

    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->cred:Ljava/util/Map;

    const-string v1, "session_token"

    invoke-interface {v0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    :cond_1
    if-eqz v0, :cond_3

    .line 119
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_2

    goto :goto_0

    :cond_2
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    goto :goto_1

    :cond_3
    :goto_0
    const/4 v0, 0x0

    :goto_1
    return-object v0
.end method

.method private static urlenc(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    const-string v0, ""

    if-nez p0, :cond_0

    move-object v1, v0

    goto :goto_0

    :cond_0
    move-object v1, p0

    :goto_0
    :try_start_0
    const-string v2, "UTF-8"

    .line 331
    invoke-static {v1, v2}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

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

.method private waitFiles(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 7

    .line 290
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    const-wide/32 v2, 0x2bf20

    add-long/2addr v0, v2

    .line 291
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    cmp-long v2, v2, v0

    if-gez v2, :cond_3

    const-string v2, "https://api.torbox.app/v1/api/torrents/mylist"

    .line 292
    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/TorboxEngine;->authHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v3

    invoke-direct {p0, v2, v3}, Lcom/coretools/magnet/line/TorboxEngine;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/line/TorboxEngine$Resp;

    move-result-object v2

    if-eqz v2, :cond_2

    .line 293
    iget v3, v2, Lcom/coretools/magnet/line/TorboxEngine$Resp;->code:I

    const/16 v4, 0xc8

    if-ne v3, v4, :cond_2

    invoke-virtual {v2}, Lcom/coretools/magnet/line/TorboxEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v3

    if-eqz v3, :cond_2

    .line 294
    invoke-virtual {v2}, Lcom/coretools/magnet/line/TorboxEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "data"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v2

    if-eqz v2, :cond_2

    const/4 v3, 0x0

    .line 296
    :goto_1
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v4

    if-ge v3, v4, :cond_2

    .line 297
    invoke-virtual {v2, v3}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v4

    if-nez v4, :cond_0

    goto :goto_2

    :cond_0
    const-string v5, "id"

    const-string v6, ""

    .line 299
    invoke-virtual {v4, v5, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 300
    invoke-virtual {p2, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_1

    const-string v5, "files"

    invoke-virtual {v4, v5}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v5

    if-eqz v5, :cond_1

    return-object v4

    :cond_1
    :goto_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    :cond_2
    const-wide/16 v2, 0x1388

    .line 306
    invoke-static {v2, v3}, Lcom/coretools/magnet/line/TorboxEngine;->sleepQuiet(J)V

    goto :goto_0

    :cond_3
    const/4 p1, 0x0

    return-object p1
.end method

.method private static writeString(Ljava/io/OutputStream;Ljava/lang/String;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 465
    sget-object v0, Lcom/coretools/magnet/line/TorboxEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/io/OutputStream;->write([B)V

    return-void
.end method


# virtual methods
.method public download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 4
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->cancelled()Z

    move-result v3

    if-eqz v3, :TorboxEngine_ok

    const/4 v3, 0x0

    return v3

    :TorboxEngine_ok


    # 原方法用 application/x-www-form-urlencoded 打 createtorrent，
    # 官方要求 multipart/form-data，所以永远 success:false。
    # 整条链路（createtorrent→mylist→requestdl→下载）改由 TorboxV1 实现。
    invoke-static {p0, p1, p2, p3}, Lcom/coretools/magnet/TorboxV1;->run(Ljava/lang/Object;Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z

    move-result v0

    return v0
.end method

.method public name()Ljava/lang/String;
    .locals 1

    const-string v0, "torbox"

    return-object v0
.end method

.method public probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;
    .locals 7

    .line 128
    new-instance p1, Lcom/coretools/magnet/model/LineProbe;

    const-string v0, "torbox"

    invoke-direct {p1, v0}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    .line 129
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    const/4 v2, 0x0

    .line 131
    :try_start_0
    iget-object v3, p0, Lcom/coretools/magnet/line/TorboxEngine;->credPool:Ljava/util/List;

    const/4 v4, 0x1

    if-eqz v3, :cond_3

    invoke-interface {v3}, Ljava/util/List;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_3

    move v3, v2

    .line 132
    :goto_0
    iget-object v5, p0, Lcom/coretools/magnet/line/TorboxEngine;->credPool:Ljava/util/List;

    invoke-interface {v5}, Ljava/util/List;->size()I

    move-result v5

    if-ge v3, v5, :cond_2

    .line 133
    invoke-direct {p0, v3}, Lcom/coretools/magnet/line/TorboxEngine;->applyCred(I)Z

    move-result v5

    if-nez v5, :cond_0

    goto :goto_2

    .line 136
    :cond_0
    invoke-direct {p0}, Lcom/coretools/magnet/line/TorboxEngine;->checkActiveCred()Z

    move-result v5

    if-eqz v5, :cond_1

    .line 137
    iput v3, p0, Lcom/coretools/magnet/line/TorboxEngine;->activeCredIdx:I

    .line 138
    iput-boolean v4, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 139
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "TorBox \u8d26\u53f7\u6709\u6548\uff08\u6c60\u5185\u7b2c "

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

    .line 167
    :goto_1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    sub-long/2addr v2, v0

    iput-wide v2, p1, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    return-object p1

    :cond_1
    :goto_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 143
    :cond_2
    :try_start_1
    iput-boolean v2, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v3, "\u6c60\u5185\u6240\u6709\u8d26\u53f7\u5931\u6548"

    .line 144
    iput-object v3, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 148
    :cond_3
    invoke-direct {p0}, Lcom/coretools/magnet/line/TorboxEngine;->token()Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_4

    .line 149
    iput-boolean v2, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v3, "\u7f3a\u8d26\u53f7\u51ed\u636e"

    .line 150
    iput-object v3, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 153
    :cond_4
    invoke-direct {p0}, Lcom/coretools/magnet/line/TorboxEngine;->checkActiveCred()Z

    move-result v3

    if-eqz v3, :cond_5

    .line 154
    iput-boolean v4, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v3, "TorBox \u8d26\u53f7\u6709\u6548"

    .line 155
    iput-object v3, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 157
    :cond_5
    iput-boolean v2, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v3, "user/me \u5931\u8d25"

    .line 158
    iput-object v3, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_1

    :catchall_0
    move-exception v3

    .line 162
    :try_start_2
    iput-boolean v2, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 163
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 164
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

    .line 167
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    sub-long/2addr v3, v0

    iput-wide v3, p1, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    .line 168
    throw v2
.end method

.method public setCredential(Ljava/util/Map;)V
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation

    .line 75
    iget-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->cred:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->clear()V

    if-eqz p1, :cond_0

    .line 76
    iget-object v0, p0, Lcom/coretools/magnet/line/TorboxEngine;->cred:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->putAll(Ljava/util/Map;)V

    :cond_0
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

    .line 82
    iput-object p1, p0, Lcom/coretools/magnet/line/TorboxEngine;->credPool:Ljava/util/List;

    const/4 p1, -0x1

    .line 83
    iput p1, p0, Lcom/coretools/magnet/line/TorboxEngine;->activeCredIdx:I

    return-void
.end method

.method public setProxy(Ljava/net/Proxy;)V
    .locals 0

    .line 114
    iput-object p1, p0, Lcom/coretools/magnet/line/TorboxEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method
