.class public Lcom/coretools/magnet/line/SeedrEngine;
.super Ljava/lang/Object;
.source "SeedrEngine.java"

# interfaces
.implements Lcom/coretools/magnet/engine/LineEngine;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/line/SeedrEngine$Session;,
        Lcom/coretools/magnet/line/SeedrEngine$Resp;
    }
.end annotation


# static fields
.field private static final BASE:Ljava/lang/String; = "https://www.seedr.cc/api/v0.1"

.field private static final CONNECT_TIMEOUT_MS:I = 0x3a98

.field private static final POLL_INTERVAL_MS:J = 0xbb8L

.field private static final READ_TIMEOUT_MS:I = 0x7530

.field private static final USER_AGENT:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36"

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

    .line 51
    invoke-static {v0}, Ljava/nio/charset/Charset;->forName(Ljava/lang/String;)Ljava/nio/charset/Charset;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/line/SeedrEngine;->UTF8:Ljava/nio/charset/Charset;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 66
    invoke-direct {p0, v0}, Lcom/coretools/magnet/line/SeedrEngine;-><init>(Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 1

    .line 69
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 60
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    const/4 v0, -0x1

    .line 63
    iput v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->activeCredIdx:I

    .line 70
    iput-object p1, p0, Lcom/coretools/magnet/line/SeedrEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method static synthetic access$100(Ljava/lang/String;Ljava/net/Proxy;)Ljava/net/HttpURLConnection;
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 46
    invoke-static {p0, p1}, Lcom/coretools/magnet/line/SeedrEngine;->openUrl(Ljava/lang/String;Ljava/net/Proxy;)Ljava/net/HttpURLConnection;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$200(Ljava/net/HttpURLConnection;)V
    .locals 0

    .line 46
    invoke-static {p0}, Lcom/coretools/magnet/line/SeedrEngine;->applyCommon(Ljava/net/HttpURLConnection;)V

    return-void
.end method

.method static synthetic access$300(Ljava/net/HttpURLConnection;I)Ljava/lang/String;
    .locals 0

    .line 46
    invoke-static {p0, p1}, Lcom/coretools/magnet/line/SeedrEngine;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static applyCommon(Ljava/net/HttpURLConnection;)V
    .locals 2

    const-string v0, "User-Agent"

    const-string v1, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36"

    .line 538
    invoke-virtual {p0, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "Accept"

    const-string v1, "application/json, text/plain, */*"

    .line 539
    invoke-virtual {p0, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "Referer"

    const-string v1, "https://www.seedr.cc/files"

    .line 540
    invoke-virtual {p0, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method private applyCred(I)Z
    .locals 2

    .line 90
    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->credPool:Ljava/util/List;

    const/4 v1, 0x0

    if-eqz v0, :cond_2

    if-ltz p1, :cond_2

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    if-lt p1, v0, :cond_0

    goto :goto_0

    .line 93
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->credPool:Ljava/util/List;

    invoke-interface {v0, p1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/util/Map;

    if-nez p1, :cond_1

    return v1

    .line 97
    :cond_1
    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->clear()V

    .line 98
    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->putAll(Ljava/util/Map;)V

    const/4 p1, 0x1

    return p1

    :cond_2
    :goto_0
    return v1
.end method

.method private checkActiveCred()Z
    .locals 4

    .line 104
    invoke-direct {p0}, Lcom/coretools/magnet/line/SeedrEngine;->hasCred()Z

    move-result v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return v1

    .line 107
    :cond_0
    invoke-direct {p0}, Lcom/coretools/magnet/line/SeedrEngine;->login()Lcom/coretools/magnet/line/SeedrEngine$Session;

    move-result-object v0

    if-nez v0, :cond_1

    return v1

    :cond_1
    const-string v2, "https://www.seedr.cc/api/v0.1/account/settings"

    const/4 v3, 0x0

    .line 111
    invoke-direct {p0, v2, v3, v0}, Lcom/coretools/magnet/line/SeedrEngine;->get(Ljava/lang/String;Ljava/util/Map;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;

    move-result-object v0

    if-eqz v0, :cond_2

    .line 112
    iget v0, v0, Lcom/coretools/magnet/line/SeedrEngine$Resp;->code:I

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "[seedr] check code="

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const-string v3, "CoreTools"

    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const/16 v2, 0xc8

    if-ne v0, v2, :cond_3

    const/4 v1, 0x1

    goto :cond_2

    :cond_3
    const-string v2, "[seedr] check not 200"

    const-string v3, "CoreTools"

    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    :cond_2
    return v1
.end method

.method private static closeQuietly(Ljava/io/InputStream;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 661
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

    .line 670
    :try_start_0
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private static cut(Ljava/lang/String;I)Ljava/lang/String;
    .locals 2

    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    .line 445
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    if-gt v0, p1, :cond_1

    goto :goto_0

    :cond_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v1, 0x0

    invoke-virtual {p0, v1, p1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p0, "..."

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    :goto_0
    return-object p0
.end method

.method private directUrl(Lcom/coretools/magnet/line/SeedrEngine$Session;Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 421
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "https://www.seedr.cc/api/v0.1/download/file/"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {p2}, Lcom/coretools/magnet/line/SeedrEngine;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "/url"

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const/4 v0, 0x0

    invoke-direct {p0, p2, v0, p1}, Lcom/coretools/magnet/line/SeedrEngine;->get(Ljava/lang/String;Ljava/util/Map;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;

    move-result-object p1

    if-eqz p1, :cond_1

    .line 422
    iget p2, p1, Lcom/coretools/magnet/line/SeedrEngine$Resp;->code:I

    const/16 v1, 0xc8

    if-ne p2, v1, :cond_1

    invoke-virtual {p1}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    if-nez p2, :cond_0

    goto :goto_0

    .line 423
    :cond_0
    invoke-virtual {p1}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "url"

    const-string v0, ""

    invoke-virtual {p1, p2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1

    :cond_1
    :goto_0
    return-object v0
.end method

.method private static disconnect(Ljava/net/HttpURLConnection;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 679
    :try_start_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private static encodeForm(Ljava/util/Map;)Ljava/lang/String;
    .locals 3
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

    .line 631
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    if-eqz p0, :cond_1

    .line 633
    invoke-interface {p0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/Map$Entry;

    .line 634
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->length()I

    move-result v2

    if-lez v2, :cond_0

    const/16 v2, 0x26

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 635
    :cond_0
    invoke-interface {v1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    invoke-static {v2}, Lcom/coretools/magnet/line/SeedrEngine;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v2, 0x3d

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    invoke-interface {v1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    invoke-static {v1}, Lcom/coretools/magnet/line/SeedrEngine;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_0

    .line 638
    :cond_1
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private ensurePoolCred(Ljava/lang/String;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 5

    .line 191
    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->credPool:Ljava/util/List;

    const/4 v1, 0x1

    if-eqz v0, :cond_4

    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 194
    :cond_0
    iget v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->activeCredIdx:I

    if-ltz v0, :cond_1

    iget-object v2, p0, Lcom/coretools/magnet/line/SeedrEngine;->credPool:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v2

    if-ge v0, v2, :cond_1

    .line 195
    iget p1, p0, Lcom/coretools/magnet/line/SeedrEngine;->activeCredIdx:I

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/SeedrEngine;->applyCred(I)Z

    return v1

    .line 198
    :cond_1
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/line/SeedrEngine;->probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;

    move-result-object p1

    .line 199
    iget-boolean v0, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    if-nez v0, :cond_3

    if-eqz p2, :cond_2

    .line 201
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "Seedr \u8d26\u53f7\u6c60\u65e0\u53ef\u7528\u8d26\u53f7\uff1a"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p2, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    :cond_2
    const/4 p1, 0x0

    return p1

    .line 205
    :cond_3
    iget p1, p0, Lcom/coretools/magnet/line/SeedrEngine;->activeCredIdx:I

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/SeedrEngine;->applyCred(I)Z

    :cond_4
    :goto_0
    return v1
.end method

.method private get(Ljava/lang/String;Ljava/util/Map;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;
    .locals 5

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Lcom/coretools/magnet/line/SeedrEngine$Session;",
            ")",
            "Lcom/coretools/magnet/line/SeedrEngine$Resp;"
        }
    .end annotation

    const/4 v0, 0x0

    .line 556
    :try_start_0
    iget-object v1, p0, Lcom/coretools/magnet/line/SeedrEngine;->proxy:Ljava/net/Proxy;

    invoke-static {p1, v1}, Lcom/coretools/magnet/line/SeedrEngine;->openUrl(Ljava/lang/String;Ljava/net/Proxy;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :try_start_1
    const-string v1, "GET"

    .line 557
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 558
    invoke-static {p1}, Lcom/coretools/magnet/line/SeedrEngine;->applyCommon(Ljava/net/HttpURLConnection;)V

    if-eqz p2, :cond_0

    .line 559
    invoke-interface {p2}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p2

    invoke-interface {p2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p2

    :goto_0
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/Map$Entry;

    invoke-interface {v1}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    invoke-interface {v1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    invoke-virtual {p1, v2, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    goto :goto_0

    :cond_0
    if-eqz p3, :cond_2

    .line 561
    invoke-virtual {p3}, Lcom/coretools/magnet/line/SeedrEngine$Session;->header()Ljava/lang/String;

    move-result-object p2

    if-eqz p2, :cond_1

    const-string v1, "Cookie"

    .line 562
    invoke-virtual {p1, v1, p2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 563
    :cond_1
    iget-object p2, p3, Lcom/coretools/magnet/line/SeedrEngine$Session;->csrf:Ljava/lang/String;

    if-eqz p2, :cond_2

    iget-object p2, p3, Lcom/coretools/magnet/line/SeedrEngine$Session;->csrf:Ljava/lang/String;

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p2

    if-lez p2, :cond_2

    const-string p2, "X-CSRF-Token"

    iget-object v1, p3, Lcom/coretools/magnet/line/SeedrEngine$Session;->csrf:Ljava/lang/String;

    invoke-virtual {p1, p2, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 565
    :cond_2
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    if-eqz p3, :cond_3

    .line 566
    invoke-virtual {p3, p1}, Lcom/coretools/magnet/line/SeedrEngine$Session;->harvest(Ljava/net/HttpURLConnection;)V

    .line 567
    :cond_3
    new-instance p3, Lcom/coretools/magnet/line/SeedrEngine$Resp;

    invoke-static {p1, p2}, Lcom/coretools/magnet/line/SeedrEngine;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object v1

    invoke-direct {p3, p2, v1}, Lcom/coretools/magnet/line/SeedrEngine$Resp;-><init>(ILjava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 571
    invoke-static {p1}, Lcom/coretools/magnet/line/SeedrEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p3

    :catchall_0
    move-object p1, v0

    :catchall_1
    invoke-static {p1}, Lcom/coretools/magnet/line/SeedrEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private hasCred()Z
    .locals 2

    .line 124
    invoke-direct {p0}, Lcom/coretools/magnet/line/SeedrEngine;->username()Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_1

    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    const-string v1, "session"

    invoke-interface {v0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    invoke-interface {v0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 v0, 0x1

    :goto_1
    return v0
.end method

.method private listFiles(Lcom/coretools/magnet/line/SeedrEngine$Session;Ljava/lang/String;)Ljava/util/List;
    .locals 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/coretools/magnet/line/SeedrEngine$Session;",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/List<",
            "Lorg/json/JSONObject;",
            ">;"
        }
    .end annotation

    .line 388
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    .line 389
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "https://www.seedr.cc/api/v0.1/fs/folder/"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {p2}, Lcom/coretools/magnet/line/SeedrEngine;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "/items"

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v3, 0x0

    invoke-direct {p0, v1, v3, p1}, Lcom/coretools/magnet/line/SeedrEngine;->get(Ljava/lang/String;Ljava/util/Map;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;

    move-result-object v1

    if-eqz v1, :cond_9

    .line 390
    iget v4, v1, Lcom/coretools/magnet/line/SeedrEngine$Resp;->code:I

    const/16 v5, 0xc8

    if-ne v4, v5, :cond_9

    invoke-virtual {v1}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v4

    if-nez v4, :cond_0

    goto/16 :goto_4

    .line 391
    :cond_0
    invoke-virtual {v1}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v4

    const-string v6, "files"

    invoke-virtual {v4, v6}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v4

    const/4 v7, 0x0

    if-eqz v4, :cond_2

    move v8, v7

    .line 393
    :goto_0
    invoke-virtual {v4}, Lorg/json/JSONArray;->length()I

    move-result v9

    if-ge v8, v9, :cond_2

    .line 394
    invoke-virtual {v4, v8}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v9

    if-eqz v9, :cond_1

    .line 395
    invoke-interface {v0, v9}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_1
    add-int/lit8 v8, v8, 0x1

    goto :goto_0

    .line 398
    :cond_2
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v4

    if-eqz v4, :cond_9

    .line 399
    invoke-virtual {v1}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v1

    const-string v4, "folders"

    invoke-virtual {v1, v4}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v1

    if-eqz v1, :cond_9

    move v4, v7

    .line 401
    :goto_1
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v8

    if-ge v4, v8, :cond_9

    .line 402
    invoke-virtual {v1, v4}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v8

    if-nez v8, :cond_3

    goto :goto_3

    :cond_3
    const-string v9, "id"

    const-string v10, ""

    .line 404
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 405
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v9

    if-nez v9, :cond_4

    goto :goto_3

    .line 406
    :cond_4
    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {v8}, Lcom/coretools/magnet/line/SeedrEngine;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v9, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-direct {p0, v8, v3, p1}, Lcom/coretools/magnet/line/SeedrEngine;->get(Ljava/lang/String;Ljava/util/Map;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;

    move-result-object v8

    if-eqz v8, :cond_8

    .line 407
    iget v9, v8, Lcom/coretools/magnet/line/SeedrEngine$Resp;->code:I

    if-ne v9, v5, :cond_8

    invoke-virtual {v8}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v9

    if-nez v9, :cond_5

    goto :goto_3

    .line 408
    :cond_5
    invoke-virtual {v8}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v8

    invoke-virtual {v8, v6}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v8

    if-nez v8, :cond_6

    goto :goto_3

    :cond_6
    move v9, v7

    .line 410
    :goto_2
    invoke-virtual {v8}, Lorg/json/JSONArray;->length()I

    move-result v10

    if-ge v9, v10, :cond_8

    .line 411
    invoke-virtual {v8, v9}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v10

    if-eqz v10, :cond_7

    .line 412
    invoke-interface {v0, v10}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_7
    add-int/lit8 v9, v9, 0x1

    goto :goto_2

    :cond_8
    :goto_3
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    :cond_9
    :goto_4
    return-object v0
.end method

.method private login()Lcom/coretools/magnet/line/SeedrEngine$Session;
    .locals 9

    .line 309
    new-instance v0, Lcom/coretools/magnet/line/SeedrEngine$Session;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Lcom/coretools/magnet/line/SeedrEngine$Session;-><init>(Lcom/coretools/magnet/line/SeedrEngine$1;)V

    .line 310
    iget-object v2, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    const-string v3, "session"

    invoke-interface {v2, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    if-eqz v2, :cond_0

    .line 311
    invoke-virtual {v2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v3

    if-lez v3, :cond_0

    .line 312
    invoke-virtual {v2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Lcom/coretools/magnet/line/SeedrEngine$Session;->putCookieHeader(Ljava/lang/String;)V

    return-object v0

    .line 315
    :cond_0
    invoke-direct {p0}, Lcom/coretools/magnet/line/SeedrEngine;->username()Ljava/lang/String;

    move-result-object v2

    .line 316
    iget-object v3, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    const-string v4, "password"

    invoke-interface {v3, v4}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    if-eqz v2, :cond_7

    .line 317
    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v5

    if-eqz v5, :cond_7

    if-eqz v3, :cond_7

    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v5

    if-nez v5, :cond_1

    goto/16 :goto_1

    :cond_1
    :try_start_0
    const-string v5, "https://www.seedr.cc/api/v0.1/auth/ptok"

    .line 321
    invoke-direct {p0, v5, v1, v0}, Lcom/coretools/magnet/line/SeedrEngine;->get(Ljava/lang/String;Ljava/util/Map;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;

    move-result-object v5
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const/16 v6, 0xc8

    const-string v7, ""

    if-eqz v5, :cond_2

    .line 322
    :try_start_1
    iget v8, v5, Lcom/coretools/magnet/line/SeedrEngine$Resp;->code:I

    if-ne v8, v6, :cond_2

    invoke-virtual {v5}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v8

    if-eqz v8, :cond_2

    .line 323
    invoke-virtual {v5}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v5

    const-string v8, "sbvt"

    invoke-virtual {v5, v8, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 324
    :cond_2
    invoke-virtual {v7}, Ljava/lang/String;->length()I

    move-result v5

    if-nez v5, :cond_3

    return-object v1

    .line 326
    :cond_3
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v8, "username"

    .line 327
    invoke-virtual {v5, v8, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 328
    invoke-virtual {v5, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "rememberme"

    const/4 v3, 0x1

    .line 329
    invoke-virtual {v5, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v2, "seedr_sbvt"

    .line 330
    invoke-virtual {v5, v2, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "https://www.seedr.cc/api/v0.1/auth/login"

    .line 332
    invoke-virtual {v5}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {p0, v2, v3, v0}, Lcom/coretools/magnet/line/SeedrEngine;->postJson(Ljava/lang/String;Ljava/lang/String;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;

    move-result-object v2

    if-eqz v2, :cond_7

    .line 333
    iget v3, v2, Lcom/coretools/magnet/line/SeedrEngine$Resp;->code:I

    if-ne v3, v6, :cond_7

    invoke-virtual {v2}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v3

    if-nez v3, :cond_4

    goto :goto_1

    .line 334
    :cond_4
    invoke-virtual {v2}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "success"

    const/4 v4, 0x0

    .line 335
    invoke-virtual {v2, v3, v4}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v3

    if-nez v3, :cond_5

    return-object v1

    :cond_5
    const-string v3, "cookies"

    .line 337
    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v2

    if-eqz v2, :cond_6

    .line 339
    :goto_0
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-ge v4, v3, :cond_6

    invoke-virtual {v2, v4}, Lorg/json/JSONArray;->optString(I)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Lcom/coretools/magnet/line/SeedrEngine$Session;->putCookie(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    :cond_6
    return-object v0

    :catchall_0
    :cond_7
    :goto_1
    return-object v1
.end method

.method private static openUrl(Ljava/lang/String;Ljava/net/Proxy;)Ljava/net/HttpURLConnection;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 544
    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    # seedr 走 Clash 时 POST /api/v0.1/task 拿不到响应（实测直连能拿到 401，
    # 说明端点和参数都对，是代理链路的问题）。这里强制直连。
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p0

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p0

    :goto_0
    check-cast p0, Ljava/net/HttpURLConnection;

    const/16 p1, 0x3a98

    .line 546
    invoke-virtual {p0, p1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 p1, 0x7530

    .line 547
    invoke-virtual {p0, p1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 p1, 0x1

    .line 548
    invoke-virtual {p0, p1}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const/4 p1, 0x0

    .line 549
    invoke-virtual {p0, p1}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    return-object p0
.end method

.method private pickMainFile(Lcom/coretools/magnet/line/SeedrEngine$Session;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 9

    .line 373
    invoke-direct {p0, p1, p2}, Lcom/coretools/magnet/line/SeedrEngine;->listFiles(Lcom/coretools/magnet/line/SeedrEngine$Session;Ljava/lang/String;)Ljava/util/List;

    move-result-object p1

    .line 374
    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result p2

    if-eqz p2, :cond_0

    const/4 p1, 0x0

    return-object p1

    :cond_0
    const/4 p2, 0x0

    .line 375
    invoke-interface {p1, p2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Lorg/json/JSONObject;

    const-string v0, "size"

    const-wide/16 v1, 0x0

    .line 376
    invoke-virtual {p2, v0, v1, v2}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v3

    const/4 v5, 0x1

    .line 377
    :goto_0
    invoke-interface {p1}, Ljava/util/List;->size()I

    move-result v6

    if-ge v5, v6, :cond_2

    .line 378
    invoke-interface {p1, v5}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Lorg/json/JSONObject;

    invoke-virtual {v6, v0, v1, v2}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v6

    cmp-long v8, v6, v3

    if-lez v8, :cond_1

    .line 381
    invoke-interface {p1, v5}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Lorg/json/JSONObject;

    move-wide v3, v6

    :cond_1
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    :cond_2
    return-object p2
.end method

.method private postForm(Ljava/lang/String;Ljava/util/Map;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;
    .locals 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Lcom/coretools/magnet/line/SeedrEngine$Session;",
            ")",
            "Lcom/coretools/magnet/line/SeedrEngine$Resp;"
        }
    .end annotation

    const/4 v0, 0x0

    .line 579
    :try_start_0
    iget-object v1, p0, Lcom/coretools/magnet/line/SeedrEngine;->proxy:Ljava/net/Proxy;

    invoke-static {p1, v1}, Lcom/coretools/magnet/line/SeedrEngine;->openUrl(Ljava/lang/String;Ljava/net/Proxy;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    :try_start_1
    const-string v1, "POST"

    .line 580
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 v1, 0x1

    .line 581
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const-string v1, "Content-Type"

    const-string v2, "application/x-www-form-urlencoded; charset=UTF-8"

    .line 582
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 583
    invoke-static {p1}, Lcom/coretools/magnet/line/SeedrEngine;->applyCommon(Ljava/net/HttpURLConnection;)V

    if-eqz p3, :cond_1

    .line 585
    invoke-virtual {p3}, Lcom/coretools/magnet/line/SeedrEngine$Session;->header()Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_0

    const-string v2, "Cookie"

    .line 586
    invoke-virtual {p1, v2, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 587
    :cond_0
    iget-object v1, p3, Lcom/coretools/magnet/line/SeedrEngine$Session;->csrf:Ljava/lang/String;

    if-eqz v1, :cond_1

    iget-object v1, p3, Lcom/coretools/magnet/line/SeedrEngine$Session;->csrf:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_1

    const-string v1, "X-CSRF-Token"

    iget-object v2, p3, Lcom/coretools/magnet/line/SeedrEngine$Session;->csrf:Ljava/lang/String;

    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 589
    :cond_1
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 590
    :try_start_2
    invoke-static {p2}, Lcom/coretools/magnet/line/SeedrEngine;->encodeForm(Ljava/util/Map;)Ljava/lang/String;

    move-result-object p2

    sget-object v2, Lcom/coretools/magnet/line/SeedrEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p2, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p2

    invoke-virtual {v1, p2}, Ljava/io/OutputStream;->write([B)V

    .line 591
    invoke-virtual {v1}, Ljava/io/OutputStream;->flush()V

    .line 592
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    if-eqz p3, :cond_2

    .line 593
    invoke-virtual {p3, p1}, Lcom/coretools/magnet/line/SeedrEngine$Session;->harvest(Ljava/net/HttpURLConnection;)V

    .line 594
    :cond_2
    new-instance p3, Lcom/coretools/magnet/line/SeedrEngine$Resp;

    invoke-static {p1, p2}, Lcom/coretools/magnet/line/SeedrEngine;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object v2

    invoke-direct {p3, p2, v2}, Lcom/coretools/magnet/line/SeedrEngine$Resp;-><init>(ILjava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 598
    invoke-static {v1}, Lcom/coretools/magnet/line/SeedrEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 599
    invoke-static {p1}, Lcom/coretools/magnet/line/SeedrEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p3

    :catchall_0
    move-object v1, v0

    goto :goto_0

    :catchall_1
    move-object p1, v0

    move-object v1, p1

    .line 598
    :catchall_2
    :goto_0
    invoke-static {v1}, Lcom/coretools/magnet/line/SeedrEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 599
    invoke-static {p1}, Lcom/coretools/magnet/line/SeedrEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private postJson(Ljava/lang/String;Ljava/lang/String;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;
    .locals 6

    const/4 v0, 0x0

    .line 607
    :try_start_0
    iget-object v1, p0, Lcom/coretools/magnet/line/SeedrEngine;->proxy:Ljava/net/Proxy;

    invoke-static {p1, v1}, Lcom/coretools/magnet/line/SeedrEngine;->openUrl(Ljava/lang/String;Ljava/net/Proxy;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    :try_start_1
    const-string v1, "POST"

    .line 608
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 v1, 0x1

    .line 609
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const-string v1, "Content-Type"

    const-string v2, "application/json"

    .line 610
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 611
    invoke-static {p1}, Lcom/coretools/magnet/line/SeedrEngine;->applyCommon(Ljava/net/HttpURLConnection;)V

    if-eqz p3, :cond_0

    .line 613
    invoke-virtual {p3}, Lcom/coretools/magnet/line/SeedrEngine$Session;->header()Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_0

    const-string v2, "Cookie"

    .line 614
    invoke-virtual {p1, v2, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 616
    :cond_0
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 617
    :try_start_2
    sget-object v2, Lcom/coretools/magnet/line/SeedrEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p2, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p2

    invoke-virtual {v1, p2}, Ljava/io/OutputStream;->write([B)V

    .line 618
    invoke-virtual {v1}, Ljava/io/OutputStream;->flush()V

    .line 619
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    if-eqz p3, :cond_1

    .line 620
    invoke-virtual {p3, p1}, Lcom/coretools/magnet/line/SeedrEngine$Session;->harvest(Ljava/net/HttpURLConnection;)V

    .line 621
    :cond_1
    new-instance p3, Lcom/coretools/magnet/line/SeedrEngine$Resp;

    invoke-static {p1, p2}, Lcom/coretools/magnet/line/SeedrEngine;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object v2

    invoke-direct {p3, p2, v2}, Lcom/coretools/magnet/line/SeedrEngine$Resp;-><init>(ILjava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 625
    invoke-static {v1}, Lcom/coretools/magnet/line/SeedrEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 626
    invoke-static {p1}, Lcom/coretools/magnet/line/SeedrEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p3

    :catchall_0
    move-object v1, v0

    goto :goto_0

    :catchall_1
    move-object p1, v0

    move-object v1, p1

    .line 625
    :catchall_2
    :goto_0
    invoke-static {v1}, Lcom/coretools/magnet/line/SeedrEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 626
    invoke-static {p1}, Lcom/coretools/magnet/line/SeedrEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private static readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;
    .locals 4

    const/16 v0, 0x190

    const-string v1, ""

    const/4 v2, 0x0

    if-lt p1, v0, :cond_0

    .line 644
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

    .line 654
    invoke-static {v2}, Lcom/coretools/magnet/line/SeedrEngine;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1

    .line 646
    :cond_1
    :try_start_1
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 p1, 0x2000

    new-array p1, p1, [B

    .line 649
    :goto_1
    invoke-virtual {v2, p1}, Ljava/io/InputStream;->read([B)I

    move-result v0

    if-lez v0, :cond_2

    const/4 v3, 0x0

    invoke-virtual {p0, p1, v3, v0}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_1

    .line 650
    :cond_2
    new-instance p1, Ljava/lang/String;

    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    sget-object v0, Lcom/coretools/magnet/line/SeedrEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {p1, p0, v0}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 654
    invoke-static {v2}, Lcom/coretools/magnet/line/SeedrEngine;->closeQuietly(Ljava/io/InputStream;)V

    return-object p1

    :catchall_0
    invoke-static {v2}, Lcom/coretools/magnet/line/SeedrEngine;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1
.end method

.method private static sleepQuiet(J)V
    .locals 2

    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    return-void

    .line 688
    :cond_0
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 690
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

    .line 428
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 429
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "magnet:"

    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    return-object p0

    .line 430
    :cond_1
    invoke-static {p0}, Lcom/coretools/magnet/engine/RouteEngine;->parseInfoHash(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_2

    .line 431
    new-instance p0, Ljava/lang/StringBuilder;

    const-string v1, "magnet:?xt=urn:btih:"

    invoke-direct {p0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    :cond_2
    return-object p0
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

    .line 437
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

.method private username()Ljava/lang/String;
    .locals 2

    .line 118
    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    const-string v1, "username"

    invoke-interface {v0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    if-eqz v0, :cond_0

    .line 119
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_1

    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    const-string v1, "email"

    invoke-interface {v0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    :cond_1
    if-eqz v0, :cond_3

    .line 120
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

.method private waitFinished(Lcom/coretools/magnet/line/SeedrEngine$Session;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 10

    .line 348
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    const-wide/32 v2, 0x2bf20

    add-long/2addr v0, v2

    .line 349
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    cmp-long v2, v2, v0

    const/4 v3, 0x0

    if-gez v2, :cond_4

    const-string v2, "https://www.seedr.cc/api/v0.1/tasks"

    .line 350
    invoke-direct {p0, v2, v3, p1}, Lcom/coretools/magnet/line/SeedrEngine;->get(Ljava/lang/String;Ljava/util/Map;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;

    move-result-object v2

    if-eqz v2, :cond_3

    .line 351
    iget v3, v2, Lcom/coretools/magnet/line/SeedrEngine$Resp;->code:I

    const/16 v4, 0xc8

    if-ne v3, v4, :cond_3

    invoke-virtual {v2}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v3

    if-eqz v3, :cond_3

    .line 352
    invoke-virtual {v2}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "tasks"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v2

    if-eqz v2, :cond_3

    const/4 v3, 0x0

    .line 354
    :goto_1
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v4

    if-ge v3, v4, :cond_3

    .line 355
    invoke-virtual {v2, v3}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v4

    if-nez v4, :cond_0

    goto :goto_2

    :cond_0
    const-string v5, "id"

    const-string v6, ""

    .line 357
    invoke-virtual {v4, v5, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {p2, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_1

    goto :goto_2

    :cond_1
    const-string v5, "state"

    .line 358
    invoke-virtual {v4, v5, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    const-string v6, "progress"

    const-wide/high16 v7, -0x4010000000000000L    # -1.0

    .line 359
    invoke-virtual {v4, v6, v7, v8}, Lorg/json/JSONObject;->optDouble(Ljava/lang/String;D)D

    move-result-wide v6

    const-string v8, "finished"

    .line 360
    invoke-virtual {v8, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_2

    const-wide/high16 v8, 0x4059000000000000L    # 100.0

    cmpl-double v5, v6, v8

    if-ltz v5, :cond_2

    return-object v4

    :cond_2
    :goto_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    :cond_3
    const-wide/16 v2, 0xbb8

    .line 366
    invoke-static {v2, v3}, Lcom/coretools/magnet/line/SeedrEngine;->sleepQuiet(J)V

    goto :goto_0

    :cond_4
    return-object v3
.end method


# virtual methods
.method public download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 4
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->cancelled()Z

    move-result v3

    if-eqz v3, :SeedrEngine_ok

    const/4 v3, 0x0

    return v3

    :SeedrEngine_ok


    # 原方法 637 行里同一个 v6 当 boolean/String/double/引用/StringBuilder 五种类型用，
    # Dalvik verifier 全局数据流分析必然拒整类，单点修补永远收敛不了。
    # 现在整条链路（登录→add_torrent→list_contents→fetch_file→下载）由
    # com.coretools.magnet.SeedrV1 用官方 V1 API 实现，这里只留转调。
    invoke-static {p0, p1, p2, p3}, Lcom/coretools/magnet/SeedrV1;->run(Ljava/lang/Object;Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z

    move-result v0

    return v0
.end method

.method public name()Ljava/lang/String;
    .locals 1

    const-string v0, "seedr"

    return-object v0
.end method

.method public probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;
    .locals 13

    const-string p1, ""

    const-string v0, " \u7a7a\u95f4 "

    const-string v1, "Seedr \u8d26\u53f7\u6709\u6548"

    const-string v2, "HTTP "

    const-string v3, "account/settings \u5931\u8d25\uff1a"

    .line 133
    new-instance v4, Lcom/coretools/magnet/model/LineProbe;

    const-string v5, "seedr"

    invoke-direct {v4, v5}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    .line 134
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v5

    const/4 v7, 0x0

    .line 136
    :try_start_0
    iget-object v8, p0, Lcom/coretools/magnet/line/SeedrEngine;->credPool:Ljava/util/List;

    const/4 v9, 0x1

    if-eqz v8, :cond_3

    invoke-interface {v8}, Ljava/util/List;->isEmpty()Z

    move-result v8

    if-nez v8, :cond_3

    move v0, v7

    .line 137
    :goto_0
    iget-object v1, p0, Lcom/coretools/magnet/line/SeedrEngine;->credPool:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v1

    if-ge v0, v1, :cond_2

    .line 138
    invoke-direct {p0, v0}, Lcom/coretools/magnet/line/SeedrEngine;->applyCred(I)Z

    move-result v1

    if-nez v1, :cond_0

    goto :goto_2

    .line 141
    :cond_0
    invoke-direct {p0}, Lcom/coretools/magnet/line/SeedrEngine;->checkActiveCred()Z

    move-result v1

    if-eqz v1, :cond_1

    .line 142
    iput v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->activeCredIdx:I

    .line 143
    iput-boolean v9, v4, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 144
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Seedr \u8d26\u53f7\u6709\u6548\uff08\u6c60\u5185\u7b2c "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    add-int/2addr v0, v9

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, " \u53f7\uff09"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, v4, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 185
    :goto_1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    sub-long/2addr v0, v5

    iput-wide v0, v4, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    return-object v4

    :cond_1
    :goto_2
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 148
    :cond_2
    :try_start_1
    iput-boolean v7, v4, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v0, "\u6c60\u5185\u6240\u6709\u8d26\u53f7\u5931\u6548"

    .line 149
    iput-object v0, v4, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 153
    :cond_3
    invoke-direct {p0}, Lcom/coretools/magnet/line/SeedrEngine;->hasCred()Z

    move-result v8

    if-nez v8, :cond_4

    .line 154
    iput-boolean v7, v4, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v0, "\u7f3a\u8d26\u53f7\u51ed\u636e"

    .line 155
    iput-object v0, v4, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 158
    :cond_4
    invoke-direct {p0}, Lcom/coretools/magnet/line/SeedrEngine;->login()Lcom/coretools/magnet/line/SeedrEngine$Session;

    move-result-object v8

    if-nez v8, :cond_5

    .line 160
    iput-boolean v7, v4, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v0, "\u767b\u5f55\u5931\u8d25\uff08\u51ed\u636e\u65e0\u6548\u6216\u7f51\u7edc\u5f02\u5e38\uff09"

    .line 161
    iput-object v0, v4, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    :cond_5
    const-string v10, "https://www.seedr.cc/api/v0.1/account/settings"

    const/4 v11, 0x0

    .line 164
    invoke-direct {p0, v10, v11, v8}, Lcom/coretools/magnet/line/SeedrEngine;->get(Ljava/lang/String;Ljava/util/Map;Lcom/coretools/magnet/line/SeedrEngine$Session;)Lcom/coretools/magnet/line/SeedrEngine$Resp;

    move-result-object v8

    if-eqz v8, :cond_a

    .line 165
    iget v10, v8, Lcom/coretools/magnet/line/SeedrEngine$Resp;->code:I

    const/16 v12, 0xc8

    if-ne v10, v12, :cond_a

    .line 166
    iput-boolean v9, v4, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 167
    invoke-virtual {v8}, Lcom/coretools/magnet/line/SeedrEngine$Resp;->json()Lorg/json/JSONObject;

    move-result-object v2

    if-nez v2, :cond_6

    goto :goto_3

    :cond_6
    const-string v3, "account"

    .line 168
    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v11

    :goto_3
    const-wide/16 v2, 0x0

    if-nez v11, :cond_7

    move-wide v8, v2

    goto :goto_4

    :cond_7
    const-string v8, "space_used"

    .line 169
    invoke-virtual {v11, v8, v2, v3}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v8

    :goto_4
    if-nez v11, :cond_8

    move-wide v10, v2

    goto :goto_5

    :cond_8
    const-string v10, "space_max"

    .line 170
    invoke-virtual {v11, v10, v2, v3}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v10

    .line 171
    :goto_5
    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    cmp-long v1, v10, v2

    if-lez v1, :cond_9

    .line 172
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-wide/32 v2, 0x100000

    div-long/2addr v8, v2

    invoke-virtual {v1, v8, v9}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v0, "MB/"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    div-long/2addr v10, v2

    invoke-virtual {v1, v10, v11}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v0, "MB"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    goto :goto_6

    :cond_9
    move-object v0, p1

    :goto_6
    invoke-virtual {v12, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, v4, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto/16 :goto_1

    .line 174
    :cond_a
    iput-boolean v7, v4, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 175
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v8, :cond_b

    const-string v1, "\u7f51\u7edc\u5f02\u5e38"

    goto :goto_7

    .line 176
    :cond_b
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget v2, v8, Lcom/coretools/magnet/line/SeedrEngine$Resp;->code:I

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_7
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, v4, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto/16 :goto_1

    :catchall_0
    move-exception v0

    .line 180
    :try_start_2
    iput-boolean v7, v4, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 181
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 182
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v2

    if-nez v2, :cond_c

    goto :goto_8

    :cond_c
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, ": "

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_8
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, v4, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto/16 :goto_1

    :catchall_1
    move-exception p1

    .line 185
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    sub-long/2addr v0, v5

    iput-wide v0, v4, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    .line 186
    throw p1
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

    .line 77
    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->clear()V

    if-eqz p1, :cond_0

    .line 78
    iget-object v0, p0, Lcom/coretools/magnet/line/SeedrEngine;->cred:Ljava/util/Map;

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

    .line 84
    iput-object p1, p0, Lcom/coretools/magnet/line/SeedrEngine;->credPool:Ljava/util/List;

    const/4 p1, -0x1

    .line 85
    iput p1, p0, Lcom/coretools/magnet/line/SeedrEngine;->activeCredIdx:I

    return-void
.end method

.method public setProxy(Ljava/net/Proxy;)V
    .locals 0

    .line 115
    iput-object p1, p0, Lcom/coretools/magnet/line/SeedrEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method
