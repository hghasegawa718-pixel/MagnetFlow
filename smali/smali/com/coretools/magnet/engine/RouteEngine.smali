.class public Lcom/coretools/magnet/engine/RouteEngine;
.super Ljava/lang/Object;
.source "RouteEngine.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/engine/RouteEngine$Resp;,
        Lcom/coretools/magnet/engine/RouteEngine$Seed;,
        Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;
    }
.end annotation


# static fields
.field private static final CHAIN_BUDGET_MS:I = 0x4e20

.field private static final GOOD_ENOUGH:I = 0x4

.field public static final ITORRENTS_BASE:Ljava/lang/String; = "https://itorrents.org/torrent/"

.field private static final MAX_PROBE:I = 0x18

.field private static final MAX_REDIRECTS:I = 0x5

.field private static final MAX_TORRENT_BYTES:I = 0x1000000

.field private static final META_TIMEOUT_MS:I = 0x3a98

.field private static final PROBE_BUDGET_MS:I = 0x4e20

.field private static final PROBE_THREADS:I = 0x4

.field private static final PROBE_TIMEOUT_MS:I = 0x1f40

.field public static final USER_AGENT:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

.field private static final UTF8:Ljava/nio/charset/Charset;


# instance fields
.field private final logLock:Ljava/lang/Object;

.field private final proxy:Ljava/net/Proxy;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const-string v0, "UTF-8"

    .line 70
    invoke-static {v0}, Ljava/nio/charset/Charset;->forName(Ljava/lang/String;)Ljava/nio/charset/Charset;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/engine/RouteEngine;->UTF8:Ljava/nio/charset/Charset;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 84
    invoke-direct {p0, v0}, Lcom/coretools/magnet/engine/RouteEngine;-><init>(Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 1

    .line 78
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 76
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/engine/RouteEngine;->logLock:Ljava/lang/Object;

    .line 79
    iput-object p1, p0, Lcom/coretools/magnet/engine/RouteEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method static synthetic access$000(Lcom/coretools/magnet/engine/RouteEngine;Ljava/lang/String;Lcom/coretools/magnet/model/RouteDecision;)J
    .locals 0

    .line 41
    invoke-direct {p0, p1, p2}, Lcom/coretools/magnet/engine/RouteEngine;->probeWebseed(Ljava/lang/String;Lcom/coretools/magnet/model/RouteDecision;)J

    move-result-wide p0

    return-wide p0
.end method

.method private static asUrlList(Ljava/lang/Object;)Ljava/util/List;
    .locals 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/Object;",
            ")",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 852
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    if-nez p0, :cond_0

    return-object v0

    .line 856
    :cond_0
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->asList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object v1

    if-eqz v1, :cond_3

    const/4 p0, 0x0

    .line 858
    :goto_0
    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v2

    if-ge p0, v2, :cond_2

    .line 859
    invoke-interface {v1, p0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    invoke-static {v2}, Lcom/coretools/magnet/engine/Bencode;->asString(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_1

    .line 860
    invoke-virtual {v2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v3

    if-lez v3, :cond_1

    .line 861
    invoke-virtual {v2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v2

    invoke-interface {v0, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_1
    add-int/lit8 p0, p0, 0x1

    goto :goto_0

    :cond_2
    return-object v0

    .line 866
    :cond_3
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->asString(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_4

    .line 867
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_4

    .line 868
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-interface {v0, p0}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_4
    return-object v0
.end method

.method public static base32ToHex(Ljava/lang/String;)Ljava/lang/String;
    .locals 8

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    .line 313
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v1}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    .line 314
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0x20

    if-eq v1, v2, :cond_1

    return-object v0

    .line 317
    :cond_1
    new-instance v1, Ljava/io/ByteArrayOutputStream;

    const/16 v2, 0x14

    invoke-direct {v1, v2}, Ljava/io/ByteArrayOutputStream;-><init>(I)V

    const/4 v3, 0x0

    move v4, v3

    move v5, v4

    .line 320
    :goto_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v6

    if-ge v3, v6, :cond_5

    .line 321
    invoke-virtual {p0, v3}, Ljava/lang/String;->charAt(I)C

    move-result v6

    const/16 v7, 0x41

    if-lt v6, v7, :cond_2

    const/16 v7, 0x5a

    if-gt v6, v7, :cond_2

    add-int/lit8 v6, v6, -0x41

    goto :goto_1

    :cond_2
    const/16 v7, 0x32

    if-lt v6, v7, :cond_4

    const/16 v7, 0x37

    if-gt v6, v7, :cond_4

    add-int/lit8 v6, v6, -0x32

    add-int/lit8 v6, v6, 0x1a

    :goto_1
    shl-int/lit8 v4, v4, 0x5

    or-int/2addr v4, v6

    add-int/lit8 v5, v5, 0x5

    const/16 v6, 0x8

    if-lt v5, v6, :cond_3

    add-int/lit8 v5, v5, -0x8

    shr-int v6, v4, v5

    and-int/lit16 v6, v6, 0xff

    .line 334
    invoke-virtual {v1, v6}, Ljava/io/ByteArrayOutputStream;->write(I)V

    :cond_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :cond_4
    return-object v0

    .line 337
    :cond_5
    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    .line 338
    array-length v1, p0

    if-eq v1, v2, :cond_6

    return-object v0

    .line 341
    :cond_6
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->hex([B)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public static buildWebseedUrls(Ljava/lang/String;Ljava/util/Map;)Ljava/util/List;
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;)",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 374
    invoke-static {p0, p1}, Lcom/coretools/magnet/engine/RouteEngine;->expand(Ljava/lang/String;Ljava/util/Map;)Ljava/util/List;

    move-result-object p0

    .line 375
    new-instance p1, Ljava/util/ArrayList;

    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v0

    invoke-direct {p1, v0}, Ljava/util/ArrayList;-><init>(I)V

    const/4 v0, 0x0

    .line 376
    :goto_0
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v1

    if-ge v0, v1, :cond_0

    .line 377
    invoke-interface {p0, v0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    iget-object v1, v1, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    invoke-interface {p1, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    :cond_0
    return-object p1
.end method

.method private static closeQuietly(Ljava/io/InputStream;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 800
    :try_start_0
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private static collectWebseedBases(Ljava/util/Map;[I)Ljava/util/List;
    .locals 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;[I)",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 833
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    if-nez p0, :cond_0

    return-object v0

    :cond_0
    const-string v1, "url-list"

    .line 837
    invoke-interface {p0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    invoke-static {v1}, Lcom/coretools/magnet/engine/RouteEngine;->asUrlList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object v1

    const-string v2, "httpseeds"

    .line 838
    invoke-interface {p0, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/engine/RouteEngine;->asUrlList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object p0

    .line 839
    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v2

    const/4 v3, 0x0

    aput v2, p1, v3

    .line 840
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v2

    const/4 v4, 0x1

    aput v2, p1, v4

    .line 841
    invoke-interface {v0, v1}, Ljava/util/List;->addAll(Ljava/util/Collection;)Z

    .line 842
    :goto_0
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result p1

    if-ge v3, p1, :cond_2

    .line 843
    invoke-interface {p0, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    invoke-interface {v0, p1}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_1

    .line 844
    invoke-interface {p0, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    invoke-interface {v0, p1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :cond_2
    return-object v0
.end method

.method private static countExpanded(Ljava/util/List;Ljava/util/Map;)I
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;)I"
        }
    .end annotation

    const/4 v0, 0x0

    move v1, v0

    .line 875
    :goto_0
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v2

    if-ge v0, v2, :cond_0

    .line 876
    invoke-interface {p0, v0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    invoke-static {v2, p1}, Lcom/coretools/magnet/engine/RouteEngine;->buildWebseedUrls(Ljava/lang/String;Ljava/util/Map;)Ljava/util/List;

    move-result-object v2

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v2

    add-int/2addr v1, v2

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    :cond_0
    return v1
.end method

.method private static cut(Ljava/lang/String;I)Ljava/lang/String;
    .locals 2

    if-nez p0, :cond_0

    const-string p0, "null"

    return-object p0

    .line 979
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

.method private decideByHash(Ljava/lang/String;Lcom/coretools/magnet/model/RouteDecision;)Lcom/coretools/magnet/model/RouteDecision;
    .locals 16

    move-object/from16 v6, p0

    move-object/from16 v7, p2

    .line 159
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "https://itorrents.org/torrent/"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    move-object/from16 v2, p1

    invoke-virtual {v2, v1}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, ".torrent"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 160
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v2, "[webseed] \u62c9\u53d6\u5143\u6570\u636e "

    invoke-direct {v0, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    const/16 v2, 0x3a98

    const/4 v3, 0x0

    const-string v5, "itorrents"

    move-object/from16 v0, p0

    move-object/from16 v4, p2

    .line 161
    invoke-direct/range {v0 .. v5}, Lcom/coretools/magnet/engine/RouteEngine;->httpGet(Ljava/lang/String;ILjava/lang/String;Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)Lcom/coretools/magnet/engine/RouteEngine$Resp;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 162
    iget v2, v0, Lcom/coretools/magnet/engine/RouteEngine$Resp;->code:I

    const/16 v3, 0xc8

    if-lt v2, v3, :cond_0

    iget v2, v0, Lcom/coretools/magnet/engine/RouteEngine$Resp;->code:I

    const/16 v3, 0x12b

    if-gt v2, v3, :cond_0

    iget-object v2, v0, Lcom/coretools/magnet/engine/RouteEngine$Resp;->body:[B

    goto :goto_0

    :cond_0
    const/4 v2, 0x0

    .line 164
    :goto_0
    new-instance v3, Ljava/util/ArrayList;

    invoke-direct {v3}, Ljava/util/ArrayList;-><init>()V

    const-wide/16 v3, 0x0

    const/4 v5, 0x0

    if-eqz v2, :cond_15

    .line 165
    array-length v8, v2

    if-nez v8, :cond_1

    goto/16 :goto_c

    .line 168
    :cond_1
    new-instance v8, Ljava/lang/StringBuilder;

    const-string v9, "[webseed] itorrents "

    invoke-direct {v8, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget v0, v0, Lcom/coretools/magnet/engine/RouteEngine$Resp;->code:I

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, ", "

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    array-length v0, v2

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, " bytes"

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    .line 169
    invoke-static {v2}, Lcom/coretools/magnet/engine/Bencode;->isTorrent([B)Z

    move-result v0

    if-nez v0, :cond_2

    const-string v0, "[webseed] \u5185\u5bb9\u4e0d\u662f bencode torrent\uff08\u7f3a d../e \u6216 \"4:info\"\uff09\uff0c\u4e22\u5f03"

    .line 170
    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    goto/16 :goto_e

    .line 172
    :cond_2
    invoke-static {v2}, Lcom/coretools/magnet/engine/Bencode;->parseTorrent([B)Ljava/util/Map;

    move-result-object v0

    if-nez v0, :cond_3

    const/4 v2, 0x0

    goto :goto_1

    :cond_3
    const-string v2, "info"

    .line 173
    invoke-interface {v0, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    invoke-static {v2}, Lcom/coretools/magnet/engine/Bencode;->asMap(Ljava/lang/Object;)Ljava/util/Map;

    move-result-object v2

    :goto_1
    if-nez v2, :cond_4

    const-string v0, "[webseed] bencode \u89e3\u6790\u5931\u8d25\uff1a\u65e0 info \u5b57\u5178"

    .line 175
    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    goto/16 :goto_e

    :cond_4
    const-string v8, "name"

    .line 178
    invoke-interface {v2, v8}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v8

    invoke-static {v8}, Lcom/coretools/magnet/engine/Bencode;->asString(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v8

    .line 179
    invoke-static {v2}, Lcom/coretools/magnet/engine/RouteEngine;->sizeOf(Ljava/util/Map;)J

    move-result-wide v9

    .line 180
    new-instance v11, Ljava/lang/StringBuilder;

    const-string v12, "[webseed] info.name="

    invoke-direct {v11, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v12, "?"

    if-nez v8, :cond_5

    move-object v13, v12

    goto :goto_2

    :cond_5
    move-object v13, v8

    :goto_2
    invoke-virtual {v11, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v13, ", size="

    invoke-virtual {v11, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    cmp-long v13, v9, v3

    if-lez v13, :cond_6

    .line 181
    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v12, v9, v10}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v14, "B"

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    :cond_6
    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v11

    .line 180
    invoke-direct {v6, v7, v11}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    const/4 v11, 0x2

    new-array v11, v11, [I

    .line 184
    invoke-static {v0, v11}, Lcom/coretools/magnet/engine/RouteEngine;->collectWebseedBases(Ljava/util/Map;[I)Ljava/util/List;

    move-result-object v0

    .line 185
    new-instance v12, Ljava/lang/StringBuilder;

    const-string v14, "[webseed] url-list="

    invoke-direct {v12, v14}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    aget v14, v11, v5

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const/4 v14, 0x1

    aget v15, v11, v14

    if-lez v15, :cond_7

    .line 186
    new-instance v15, Ljava/lang/StringBuilder;

    const-string v1, ", httpseeds="

    invoke-direct {v15, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    aget v1, v11, v14

    invoke-virtual {v15, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v15}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_3

    :cond_7
    const-string v1, ""

    :goto_3
    invoke-virtual {v12, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, ", \u5c55\u5f00\u540e\u5019\u9009="

    invoke-virtual {v12, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 187
    invoke-static {v0, v2}, Lcom/coretools/magnet/engine/RouteEngine;->countExpanded(Ljava/util/List;Ljava/util/Map;)I

    move-result v1

    invoke-virtual {v12, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 185
    invoke-direct {v6, v7, v1}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    .line 190
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    move v11, v5

    .line 191
    :goto_4
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v12

    if-ge v11, v12, :cond_8

    .line 192
    invoke-interface {v0, v11}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v12

    check-cast v12, Ljava/lang/String;

    invoke-static {v12, v2}, Lcom/coretools/magnet/engine/RouteEngine;->expand(Ljava/lang/String;Ljava/util/Map;)Ljava/util/List;

    move-result-object v12

    invoke-interface {v1, v12}, Ljava/util/List;->addAll(Ljava/util/Collection;)Z

    add-int/lit8 v11, v11, 0x1

    goto :goto_4

    .line 194
    :cond_8
    invoke-static {v1}, Lcom/coretools/magnet/engine/RouteEngine;->dedupeSorted(Ljava/util/List;)Ljava/util/List;

    move-result-object v0

    .line 195
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_9

    const-string v0, "[webseed] url-list \u4e3a\u7a7a\uff0c\u65e0 webseed \u53ef\u7528"

    .line 196
    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    goto/16 :goto_b

    .line 198
    :cond_9
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v1

    if-le v1, v14, :cond_a

    const-string v1, "[webseed] \u591a\u6587\u4ef6 torrent\uff1aurls \u662f\u5404\u6587\u4ef6\u76f4\u94fe\uff08\u5df2\u6309\u5927\u5c0f\u964d\u5e8f\uff09\uff0c\u5c06\u53d6\u6700\u5927\u7684\u4e3b\u6587\u4ef6\u4f5c\u4e3a\u4e0b\u8f7d\u76ee\u6807"

    .line 199
    invoke-direct {v6, v7, v1}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    .line 202
    :cond_a
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    move v2, v5

    .line 203
    :goto_5
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v11

    if-ge v2, v11, :cond_c

    const/4 v11, 0x3

    if-ge v2, v11, :cond_c

    .line 204
    invoke-virtual {v1}, Ljava/lang/StringBuilder;->length()I

    move-result v11

    if-lez v11, :cond_b

    const-string v11, " < "

    .line 205
    invoke-virtual {v1, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 207
    :cond_b
    invoke-interface {v0, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v11

    check-cast v11, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    iget-wide v11, v11, Lcom/coretools/magnet/engine/RouteEngine$Seed;->size:J

    invoke-virtual {v1, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const/16 v11, 0x42

    invoke-virtual {v1, v11}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v2, v2, 0x1

    goto :goto_5

    .line 209
    :cond_c
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v11, "[webseed] \u5019\u9009 "

    invoke-direct {v2, v11}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v11

    invoke-virtual {v2, v11}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v11, " \u6761\uff0c\u5927\u5c0f\u964d\u5e8f\u524d3: "

    invoke-virtual {v2, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v6, v7, v1}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    new-array v1, v14, [J

    const-wide/16 v11, -0x1

    aput-wide v11, v1, v5

    .line 211
    invoke-direct {v6, v0, v7, v1}, Lcom/coretools/magnet/engine/RouteEngine;->probeCandidates(Ljava/util/List;Lcom/coretools/magnet/model/RouteDecision;[J)Ljava/util/List;

    move-result-object v2

    .line 212
    invoke-interface {v2}, Ljava/util/List;->isEmpty()Z

    move-result v11

    if-nez v11, :cond_14

    .line 217
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v11

    if-le v11, v14, :cond_e

    move v11, v5

    .line 218
    :goto_6
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v12

    if-ge v11, v12, :cond_e

    .line 219
    invoke-interface {v0, v11}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v12

    check-cast v12, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    iget-object v12, v12, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    invoke-interface {v2, v12}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_d

    .line 220
    invoke-interface {v0, v11}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    goto :goto_7

    :cond_d
    add-int/lit8 v11, v11, 0x1

    goto :goto_6

    :cond_e
    const/4 v0, 0x0

    .line 225
    :goto_7
    sget-object v11, Lcom/coretools/magnet/model/RouteDecision$Route;->WEBSEED:Lcom/coretools/magnet/model/RouteDecision$Route;

    iput-object v11, v7, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    .line 226
    iput-object v2, v7, Lcom/coretools/magnet/model/RouteDecision;->urls:Ljava/util/List;

    if-eqz v0, :cond_11

    .line 227
    iget-object v11, v0, Lcom/coretools/magnet/engine/RouteEngine$Seed;->fileName:Ljava/lang/String;

    if-eqz v11, :cond_11

    .line 228
    iget-object v8, v0, Lcom/coretools/magnet/engine/RouteEngine$Seed;->fileName:Ljava/lang/String;

    iput-object v8, v7, Lcom/coretools/magnet/model/RouteDecision;->name:Ljava/lang/String;

    .line 229
    iget-wide v8, v0, Lcom/coretools/magnet/engine/RouteEngine$Seed;->size:J

    cmp-long v8, v8, v3

    if-lez v8, :cond_f

    iget-wide v3, v0, Lcom/coretools/magnet/engine/RouteEngine$Seed;->size:J

    goto :goto_8

    :cond_f
    aget-wide v8, v1, v5

    cmp-long v1, v8, v3

    if-lez v1, :cond_10

    move-wide v3, v8

    .line 230
    :cond_10
    :goto_8
    iput-wide v3, v7, Lcom/coretools/magnet/model/RouteDecision;->size:J

    .line 231
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "[webseed] \u4e3b\u6587\u4ef6 "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v0, v0, Lcom/coretools/magnet/engine/RouteEngine$Seed;->fileName:Ljava/lang/String;

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, "\uff08"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-wide v3, v7, Lcom/coretools/magnet/model/RouteDecision;->size:J

    invoke-virtual {v1, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v0, "B\uff09\u4f5c\u4e3a\u4e0b\u8f7d\u76ee\u6807\uff0c\u5176\u4f59 "

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 232
    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v0

    sub-int/2addr v0, v14

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, " \u6761\u4e3a\u540c torrent \u5176\u4ed6\u6587\u4ef6"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 231
    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    goto :goto_a

    .line 234
    :cond_11
    iput-object v8, v7, Lcom/coretools/magnet/model/RouteDecision;->name:Ljava/lang/String;

    if-lez v13, :cond_12

    move-wide v3, v9

    goto :goto_9

    :cond_12
    aget-wide v0, v1, v5

    cmp-long v5, v0, v3

    if-lez v5, :cond_13

    move-wide v3, v0

    .line 235
    :cond_13
    :goto_9
    iput-wide v3, v7, Lcom/coretools/magnet/model/RouteDecision;->size:J

    .line 237
    :goto_a
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "[ok] \u547d\u4e2d WEBSEED\uff1a\u53ef\u7528\u6e90 "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v1, " \u6761"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    return-object v7

    :cond_14
    const-string v0, "[webseed] url-list \u5168\u90e8\u63a2\u6d4b\u5931\u8d25\uff08403/404/\u975e HTTP \u6e90\uff09"

    .line 240
    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    :goto_b
    move-object v1, v8

    move-wide v3, v9

    move v5, v14

    goto :goto_f

    .line 166
    :cond_15
    :goto_c
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "[webseed] \u5143\u6570\u636e\u4e0d\u53ef\u7528\uff1a"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v0, :cond_16

    const-string v0, "\u65e0\u54cd\u5e94/\u5f02\u5e38"

    goto :goto_d

    :cond_16
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v8, "HTTP "

    invoke-direct {v2, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget v0, v0, Lcom/coretools/magnet/engine/RouteEngine$Resp;->code:I

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_d
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    :goto_e
    const/4 v1, 0x0

    :goto_f
    if-eqz v5, :cond_17

    .line 248
    sget-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->METADATA_ONLY:Lcom/coretools/magnet/model/RouteDecision$Route;

    iput-object v0, v7, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    .line 249
    iput-object v1, v7, Lcom/coretools/magnet/model/RouteDecision;->name:Ljava/lang/String;

    .line 250
    iput-wide v3, v7, Lcom/coretools/magnet/model/RouteDecision;->size:J

    const-string v0, "[meta] \u4ec5\u6709\u5143\u6570\u636e\uff0c\u65e0\u53ef\u76f4\u4e0b HTTP \u6e90"

    .line 251
    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    return-object v7

    .line 256
    :cond_17
    sget-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->NONE:Lcom/coretools/magnet/model/RouteDecision$Route;

    iput-object v0, v7, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    const-string v0, "[none] \u9009\u8def\u5931\u8d25\uff1a\u65e0 webseed\uff0c\u4e5f\u672a\u53d6\u5230\u5143\u6570\u636e"

    .line 257
    invoke-direct {v6, v7, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    return-object v7
.end method

.method private static dedupeSorted(Ljava/util/List;)Ljava/util/List;
    .locals 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/engine/RouteEngine$Seed;",
            ">;)",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/engine/RouteEngine$Seed;",
            ">;"
        }
    .end annotation

    .line 455
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    const/4 v1, 0x0

    move v2, v1

    .line 456
    :goto_0
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v3

    if-ge v2, v3, :cond_2

    .line 457
    invoke-interface {p0, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    if-eqz v3, :cond_1

    .line 458
    iget-object v4, v3, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    if-eqz v4, :cond_1

    iget-object v4, v3, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    invoke-virtual {v4}, Ljava/lang/String;->length()I

    move-result v4

    if-nez v4, :cond_0

    goto :goto_1

    .line 461
    :cond_0
    iget-object v4, v3, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    invoke-interface {v0, v4}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_1

    .line 462
    iget-object v4, v3, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    invoke-interface {v0, v4, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :cond_1
    :goto_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 465
    :cond_2
    new-instance p0, Ljava/util/ArrayList;

    invoke-interface {v0}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v0

    invoke-direct {p0, v0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 466
    new-instance v0, Lcom/coretools/magnet/engine/RouteEngine$1;

    invoke-direct {v0}, Lcom/coretools/magnet/engine/RouteEngine$1;-><init>()V

    invoke-static {p0, v0}, Ljava/util/Collections;->sort(Ljava/util/List;Ljava/util/Comparator;)V

    .line 475
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v0

    const/16 v2, 0x18

    if-le v0, v2, :cond_3

    .line 476
    new-instance v0, Ljava/util/ArrayList;

    invoke-interface {p0, v1, v2}, Ljava/util/List;->subList(II)Ljava/util/List;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    return-object v0

    :cond_3
    return-object p0
.end method

.method public static escapeSegment(Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    .line 932
    :cond_0
    sget-object v0, Lcom/coretools/magnet/engine/RouteEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    .line 933
    new-instance v0, Ljava/lang/StringBuilder;

    array-length v1, p0

    add-int/lit8 v1, v1, 0x8

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    const/4 v1, 0x0

    move v2, v1

    .line 934
    :goto_0
    array-length v3, p0

    if-ge v2, v3, :cond_7

    .line 935
    aget-byte v3, p0, v2

    and-int/lit16 v3, v3, 0xff

    const/16 v4, 0x41

    if-lt v3, v4, :cond_1

    const/16 v4, 0x5a

    if-le v3, v4, :cond_5

    :cond_1
    const/16 v4, 0x61

    if-lt v3, v4, :cond_2

    const/16 v4, 0x7a

    if-le v3, v4, :cond_5

    :cond_2
    const/16 v4, 0x30

    if-lt v3, v4, :cond_3

    const/16 v4, 0x39

    if-le v3, v4, :cond_5

    :cond_3
    const/16 v4, 0x2d

    if-eq v3, v4, :cond_5

    const/16 v4, 0x5f

    if-eq v3, v4, :cond_5

    const/16 v4, 0x2e

    if-eq v3, v4, :cond_5

    const/16 v4, 0x7e

    if-ne v3, v4, :cond_4

    goto :goto_1

    :cond_4
    move v4, v1

    goto :goto_2

    :cond_5
    :goto_1
    const/4 v4, 0x1

    :goto_2
    if-eqz v4, :cond_6

    int-to-char v3, v3

    .line 939
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    goto :goto_3

    :cond_6
    const/16 v4, 0x25

    .line 941
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    shr-int/lit8 v4, v3, 0x4

    and-int/lit8 v4, v4, 0xf

    const/16 v5, 0x10

    .line 942
    invoke-static {v4, v5}, Ljava/lang/Character;->forDigit(II)C

    move-result v4

    invoke-static {v4}, Ljava/lang/Character;->toUpperCase(C)C

    move-result v4

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    and-int/lit8 v3, v3, 0xf

    .line 943
    invoke-static {v3, v5}, Ljava/lang/Character;->forDigit(II)C

    move-result v3

    invoke-static {v3}, Ljava/lang/Character;->toUpperCase(C)C

    move-result v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    :goto_3
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 946
    :cond_7
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static expand(Ljava/lang/String;Ljava/util/Map;)Ljava/util/List;
    .locals 14
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;)",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/engine/RouteEngine$Seed;",
            ">;"
        }
    .end annotation

    .line 397
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    if-eqz p0, :cond_11

    if-nez p1, :cond_0

    goto/16 :goto_9

    .line 401
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/engine/RouteEngine;->trimTrailingSlash(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 402
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_1

    return-object v0

    :cond_1
    const-string v1, "name"

    .line 405
    invoke-interface {p1, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    invoke-static {v1}, Lcom/coretools/magnet/engine/Bencode;->asString(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1

    const-string v2, "files"

    .line 406
    invoke-interface {p1, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    invoke-static {v2}, Lcom/coretools/magnet/engine/Bencode;->asList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object v2

    const/4 v3, 0x1

    const/4 v4, 0x0

    if-eqz v2, :cond_2

    .line 407
    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v5

    if-lez v5, :cond_2

    move v5, v3

    goto :goto_0

    :cond_2
    move v5, v4

    :goto_0
    if-eqz v1, :cond_3

    .line 408
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v6

    if-lez v6, :cond_3

    invoke-static {p0, v1}, Lcom/coretools/magnet/engine/RouteEngine;->pathEndsWith(Ljava/lang/String;Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_3

    goto :goto_1

    :cond_3
    move v3, v4

    :goto_1
    const-string v6, "length"

    const/4 v7, 0x0

    const-wide/16 v8, 0x0

    if-eqz v5, :cond_c

    .line 411
    :goto_2
    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result p1

    if-ge v4, p1, :cond_a

    .line 412
    invoke-interface {v2, v4}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    invoke-static {p1}, Lcom/coretools/magnet/engine/Bencode;->asMap(Ljava/lang/Object;)Ljava/util/Map;

    move-result-object p1

    if-nez p1, :cond_4

    move-object v5, v7

    goto :goto_3

    :cond_4
    const-string v5, "path"

    .line 413
    invoke-interface {p1, v5}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    invoke-static {v5}, Lcom/coretools/magnet/engine/Bencode;->asList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object v5

    .line 414
    :goto_3
    invoke-static {v5}, Lcom/coretools/magnet/engine/RouteEngine;->joinEncoded(Ljava/util/List;)Ljava/lang/String;

    move-result-object v10

    if-eqz v10, :cond_9

    .line 415
    invoke-virtual {v10}, Ljava/lang/String;->length()I

    move-result v11

    if-nez v11, :cond_5

    goto :goto_6

    .line 418
    :cond_5
    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11, p0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v12, 0x2f

    if-nez v3, :cond_6

    if-eqz v1, :cond_6

    .line 419
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v13

    if-lez v13, :cond_6

    .line 420
    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    invoke-static {v1}, Lcom/coretools/magnet/engine/RouteEngine;->escapeSegment(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v13

    invoke-virtual {v11, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 422
    :cond_6
    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-nez p1, :cond_7

    move-object p1, v7

    goto :goto_4

    .line 423
    :cond_7
    invoke-interface {p1, v6}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    :goto_4
    invoke-static {p1}, Lcom/coretools/magnet/engine/Bencode;->asLong(Ljava/lang/Object;)Ljava/lang/Long;

    move-result-object p1

    .line 424
    new-instance v10, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v11

    if-nez p1, :cond_8

    move-wide v12, v8

    goto :goto_5

    :cond_8
    invoke-virtual {p1}, Ljava/lang/Long;->longValue()J

    move-result-wide v12

    :goto_5
    invoke-static {v5}, Lcom/coretools/magnet/engine/RouteEngine;->lastPathElement(Ljava/util/List;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {v10, v11, v12, v13, p1}, Lcom/coretools/magnet/engine/RouteEngine$Seed;-><init>(Ljava/lang/String;JLjava/lang/String;)V

    invoke-interface {v0, v10}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_9
    :goto_6
    add-int/lit8 v4, v4, 0x1

    goto :goto_2

    .line 426
    :cond_a
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_b

    .line 427
    new-instance p1, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    invoke-direct {p1, p0, v8, v9, v1}, Lcom/coretools/magnet/engine/RouteEngine$Seed;-><init>(Ljava/lang/String;JLjava/lang/String;)V

    invoke-interface {v0, p1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_b
    return-object v0

    .line 433
    :cond_c
    invoke-interface {p1, v6}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    invoke-static {p1}, Lcom/coretools/magnet/engine/Bencode;->asLong(Ljava/lang/Object;)Ljava/lang/Long;

    move-result-object p1

    if-nez p1, :cond_d

    goto :goto_7

    .line 434
    :cond_d
    invoke-virtual {p1}, Ljava/lang/Long;->longValue()J

    move-result-wide v8

    :goto_7
    if-eqz v1, :cond_10

    .line 435
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result p1

    if-nez p1, :cond_e

    goto :goto_8

    :cond_e
    if-eqz v3, :cond_f

    .line 438
    new-instance p1, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    invoke-direct {p1, p0, v8, v9, v1}, Lcom/coretools/magnet/engine/RouteEngine$Seed;-><init>(Ljava/lang/String;JLjava/lang/String;)V

    invoke-interface {v0, p1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_9

    .line 440
    :cond_f
    new-instance p1, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p0, "/"

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {v1}, Lcom/coretools/magnet/engine/RouteEngine;->escapeSegment(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {p1, p0, v8, v9, v1}, Lcom/coretools/magnet/engine/RouteEngine$Seed;-><init>(Ljava/lang/String;JLjava/lang/String;)V

    invoke-interface {v0, p1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_9

    .line 436
    :cond_10
    :goto_8
    new-instance p1, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    invoke-direct {p1, p0, v8, v9, v7}, Lcom/coretools/magnet/engine/RouteEngine$Seed;-><init>(Ljava/lang/String;JLjava/lang/String;)V

    invoke-interface {v0, p1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_11
    :goto_9
    return-object v0
.end method

.method private static hashValue(Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    .line 294
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 295
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/4 v2, 0x0

    const/16 v3, 0x28

    if-lt v1, v3, :cond_1

    invoke-virtual {p0, v2, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lcom/coretools/magnet/engine/RouteEngine;->isHex(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 296
    invoke-virtual {p0, v2, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 298
    :cond_1
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v3, 0x20

    if-lt v1, v3, :cond_2

    .line 299
    invoke-virtual {p0, v2, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    .line 300
    invoke-static {p0}, Lcom/coretools/magnet/engine/RouteEngine;->base32ToHex(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_2

    return-object p0

    :cond_2
    return-object v0
.end method

.method private httpGet(Ljava/lang/String;ILjava/lang/String;Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)Lcom/coretools/magnet/engine/RouteEngine$Resp;
    .locals 21

    move-object/from16 v1, p0

    move/from16 v0, p2

    move-object/from16 v2, p3

    move-object/from16 v3, p4

    move-object/from16 v4, p5

    .line 531
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v5

    const/16 v7, 0x4e20

    invoke-static {v0, v7}, Ljava/lang/Math;->max(II)I

    move-result v7

    int-to-long v7, v7

    add-long/2addr v5, v7

    move-object/from16 v8, p1

    const/4 v9, 0x0

    :goto_0
    const/4 v10, 0x5

    const-string v11, "["

    const/4 v12, 0x0

    if-gt v9, v10, :cond_c

    .line 533
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v13

    sub-long v13, v5, v13

    const-wide/16 v15, 0x0

    cmp-long v10, v13, v15

    if-gtz v10, :cond_0

    .line 535
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v11}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "] \u6574\u6761\u94fe\u8d85\u9884\u7b97 20000ms\uff0c\u653e\u5f03"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v3, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    return-object v12

    :cond_0
    move-object v15, v8

    int-to-long v7, v0

    .line 538
    invoke-static {v7, v8, v13, v14}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v7

    long-to-int v7, v7

    .line 542
    :try_start_0
    new-instance v8, Ljava/net/URL;

    move-object v13, v15

    invoke-direct {v8, v13}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 543
    iget-object v14, v1, Lcom/coretools/magnet/engine/RouteEngine;->proxy:Ljava/net/Proxy;

    if-eqz v14, :cond_1

    invoke-virtual {v8, v14}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object v14

    goto :goto_1

    :cond_1
    invoke-virtual {v8}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v14

    :goto_1
    check-cast v14, Ljava/net/HttpURLConnection;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_5

    :try_start_1
    const-string v15, "GET"

    .line 544
    invoke-virtual {v14, v15}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 545
    invoke-virtual {v14, v7}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 546
    invoke-virtual {v14, v7}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v7, 0x0

    .line 547
    invoke-virtual {v14, v7}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    .line 548
    invoke-virtual {v14, v7}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    const-string v10, "User-Agent"

    const-string v15, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

    .line 549
    invoke-virtual {v14, v10, v15}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v10, "Accept"

    const-string v15, "*/*"

    .line 550
    invoke-virtual {v14, v10, v15}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v10, "Accept-Encoding"

    const-string v15, "identity"

    .line 551
    invoke-virtual {v14, v10, v15}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    if-eqz v2, :cond_2

    const-string v10, "Range"

    .line 553
    invoke-virtual {v14, v10, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 555
    :cond_2
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v10

    .line 556
    invoke-static {v10}, Lcom/coretools/magnet/engine/RouteEngine;->isRedirect(I)Z

    move-result v15

    if-eqz v15, :cond_5

    const-string v15, "Location"

    .line 557
    invoke-virtual {v14, v15}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v15

    invoke-static {v8, v15}, Lcom/coretools/magnet/engine/RouteEngine;->resolve(Ljava/net/URL;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    if-eqz v8, :cond_5

    .line 558
    invoke-virtual {v8, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    if-nez v13, :cond_5

    if-eqz v3, :cond_3

    .line 559
    new-instance v13, Ljava/lang/StringBuilder;

    invoke-direct {v13}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v13, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v13, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v15, "] "

    invoke-virtual {v13, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v13, v10}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v10, " \u2192 "

    invoke-virtual {v13, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {v8}, Lcom/coretools/magnet/engine/RouteEngine;->shortUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v13, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v13}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-direct {v1, v3, v10}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_4

    .line 584
    :cond_3
    invoke-static {v12}, Lcom/coretools/magnet/engine/RouteEngine;->closeQuietly(Ljava/io/InputStream;)V

    if-eqz v14, :cond_4

    .line 587
    :try_start_2
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :catchall_0
    :cond_4
    add-int/lit8 v9, v9, 0x1

    goto/16 :goto_0

    :cond_5
    :try_start_3
    const-string v0, "Content-Range"

    .line 564
    invoke-virtual {v14, v0}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v20
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_4

    .line 567
    :try_start_4
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->getContentLength()I

    move-result v0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    int-to-long v5, v0

    goto :goto_2

    :catchall_1
    const-wide/16 v5, -0x1

    :goto_2
    move-wide/from16 v18, v5

    const/16 v0, 0xc8

    if-lt v10, v0, :cond_6

    const/16 v0, 0x12b

    if-gt v10, v0, :cond_6

    .line 571
    :try_start_5
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v0

    goto :goto_3

    .line 573
    :cond_6
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object v0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    :goto_3
    move-object v2, v0

    const/high16 v0, 0x1000000

    .line 575
    :try_start_6
    invoke-static {v2, v0}, Lcom/coretools/magnet/engine/RouteEngine;->readAll(Ljava/io/InputStream;I)[B

    move-result-object v17

    .line 576
    new-instance v0, Lcom/coretools/magnet/engine/RouteEngine$Resp;

    move-object v15, v0

    move/from16 v16, v10

    invoke-direct/range {v15 .. v20}, Lcom/coretools/magnet/engine/RouteEngine$Resp;-><init>(I[BJLjava/lang/String;)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    .line 584
    invoke-static {v2}, Lcom/coretools/magnet/engine/RouteEngine;->closeQuietly(Ljava/io/InputStream;)V

    if-eqz v14, :cond_7

    .line 587
    :try_start_7
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    :catchall_2
    :cond_7
    return-object v0

    :catchall_3
    move-exception v0

    goto :goto_4

    :catchall_4
    move-exception v0

    move-object v2, v12

    goto :goto_4

    :catchall_5
    move-exception v0

    move-object v2, v12

    move-object v14, v2

    :goto_4
    if-eqz v3, :cond_a

    .line 579
    :try_start_8
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "] \u5f02\u5e38 "

    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 580
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v4

    if-nez v4, :cond_8

    const-string v0, ""

    goto :goto_5

    :cond_8
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, ": "

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/coretools/magnet/engine/RouteEngine;->oneLine(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_5
    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 579
    invoke-direct {v1, v3, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    goto :goto_6

    :catchall_6
    move-exception v0

    .line 584
    invoke-static {v2}, Lcom/coretools/magnet/engine/RouteEngine;->closeQuietly(Ljava/io/InputStream;)V

    if-eqz v14, :cond_9

    .line 587
    :try_start_9
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_7

    .line 591
    :catchall_7
    :cond_9
    throw v0

    .line 584
    :cond_a
    :goto_6
    invoke-static {v2}, Lcom/coretools/magnet/engine/RouteEngine;->closeQuietly(Ljava/io/InputStream;)V

    if-eqz v14, :cond_b

    .line 587
    :try_start_a
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_8

    :catchall_8
    :cond_b
    return-object v12

    :cond_c
    if-eqz v3, :cond_d

    .line 593
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v11}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "] \u91cd\u5b9a\u5411\u6b21\u6570\u8fc7\u591a"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v3, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    :cond_d
    return-object v12
.end method

.method public static httpProxy(Ljava/lang/String;I)Ljava/net/Proxy;
    .locals 3

    .line 89
    new-instance v0, Ljava/net/Proxy;

    sget-object v1, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    new-instance v2, Ljava/net/InetSocketAddress;

    invoke-direct {v2, p0, p1}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-direct {v0, v1, v2}, Ljava/net/Proxy;-><init>(Ljava/net/Proxy$Type;Ljava/net/SocketAddress;)V

    return-object v0
.end method

.method private static varargs indexOfAny(Ljava/lang/String;[C)I
    .locals 5

    const/4 v0, 0x0

    move v1, v0

    .line 964
    :goto_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v2

    if-ge v1, v2, :cond_2

    .line 965
    invoke-virtual {p0, v1}, Ljava/lang/String;->charAt(I)C

    move-result v2

    move v3, v0

    .line 966
    :goto_1
    array-length v4, p1

    if-ge v3, v4, :cond_1

    .line 967
    aget-char v4, p1, v3

    if-ne v2, v4, :cond_0

    return v1

    :cond_0
    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    :cond_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_2
    const/4 p0, -0x1

    return p0
.end method

.method private static isHex(Ljava/lang/String;)Z
    .locals 5

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return v0

    :cond_0
    move v1, v0

    .line 953
    :goto_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v2

    const/4 v3, 0x1

    if-ge v1, v2, :cond_6

    .line 954
    invoke-virtual {p0, v1}, Ljava/lang/String;->charAt(I)C

    move-result v2

    const/16 v4, 0x30

    if-lt v2, v4, :cond_1

    const/16 v4, 0x39

    if-le v2, v4, :cond_4

    :cond_1
    const/16 v4, 0x61

    if-lt v2, v4, :cond_2

    const/16 v4, 0x66

    if-le v2, v4, :cond_4

    :cond_2
    const/16 v4, 0x41

    if-lt v2, v4, :cond_3

    const/16 v4, 0x46

    if-gt v2, v4, :cond_3

    goto :goto_1

    :cond_3
    move v3, v0

    :cond_4
    :goto_1
    if-nez v3, :cond_5

    return v0

    :cond_5
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_6
    return v3
.end method

.method private static isRedirect(I)Z
    .locals 1

    const/16 v0, 0x12d

    if-eq p0, v0, :cond_1

    const/16 v0, 0x12e

    if-eq p0, v0, :cond_1

    const/16 v0, 0x12f

    if-eq p0, v0, :cond_1

    const/16 v0, 0x133

    if-eq p0, v0, :cond_1

    const/16 v0, 0x134

    if-ne p0, v0, :cond_0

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

.method private static joinEncoded(Ljava/util/List;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/Object;",
            ">;)",
            "Ljava/lang/String;"
        }
    .end annotation

    if-eqz p0, :cond_4

    .line 910
    invoke-interface {p0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_2

    .line 913
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v1, 0x0

    .line 914
    :goto_0
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v2

    if-ge v1, v2, :cond_3

    .line 915
    invoke-interface {p0, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    invoke-static {v2}, Lcom/coretools/magnet/engine/Bencode;->asString(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    if-nez v2, :cond_1

    goto :goto_1

    .line 919
    :cond_1
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->length()I

    move-result v3

    if-lez v3, :cond_2

    const/16 v3, 0x2f

    .line 920
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 922
    :cond_2
    invoke-static {v2}, Lcom/coretools/magnet/engine/RouteEngine;->escapeSegment(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :goto_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 924
    :cond_3
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_4
    :goto_2
    const/4 p0, 0x0

    return-object p0
.end method

.method private static lastPathElement(Ljava/util/List;)Ljava/lang/String;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/Object;",
            ">;)",
            "Ljava/lang/String;"
        }
    .end annotation

    if-eqz p0, :cond_1

    .line 447
    invoke-interface {p0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 450
    :cond_0
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v0

    add-int/lit8 v0, v0, -0x1

    invoke-interface {p0, v0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->asString(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_1
    :goto_0
    const/4 p0, 0x0

    return-object p0
.end method

.method private log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V
    .locals 1

    if-nez p1, :cond_0

    return-void

    .line 97
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/engine/RouteEngine;->logLock:Ljava/lang/Object;

    monitor-enter v0

    .line 98
    :try_start_0
    invoke-virtual {p1, p2}, Lcom/coretools/magnet/model/RouteDecision;->addLog(Ljava/lang/String;)V

    .line 99
    monitor-exit v0

    return-void

    :catchall_0
    move-exception p1

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw p1
.end method

.method public static normalizeHexHash(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    .line 349
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 350
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0x28

    if-ne v1, v2, :cond_1

    invoke-static {p0}, Lcom/coretools/magnet/engine/RouteEngine;->isHex(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    :cond_1
    return-object v0
.end method

.method private static oneLine(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    :cond_0
    const/16 v0, 0xa

    const/16 v1, 0x20

    .line 996
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    const/16 v0, 0xd

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    .line 997
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0xa0

    if-gt v0, v1, :cond_1

    goto :goto_0

    :cond_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v2, 0x0

    invoke-virtual {p0, v2, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p0, "..."

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    :goto_0
    return-object p0
.end method

.method public static parseInfoHash(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    .line 273
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 274
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_1

    return-object v0

    .line 277
    :cond_1
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "btih:"

    .line 278
    invoke-virtual {v0, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v0

    if-ltz v0, :cond_3

    add-int/lit8 v0, v0, 0x5

    .line 280
    invoke-virtual {p0, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    const/4 v0, 0x4

    new-array v0, v0, [C

    .line 281
    fill-array-data v0, :array_0

    invoke-static {p0, v0}, Lcom/coretools/magnet/engine/RouteEngine;->indexOfAny(Ljava/lang/String;[C)I

    move-result v0

    if-ltz v0, :cond_2

    const/4 v1, 0x0

    .line 283
    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    .line 285
    :cond_2
    invoke-static {p0}, Lcom/coretools/magnet/engine/RouteEngine;->hashValue(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 287
    :cond_3
    invoke-static {p0}, Lcom/coretools/magnet/engine/RouteEngine;->hashValue(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    :array_0
    .array-data 2
        0x26s
        0x3fs
        0x23s
        0x20s
    .end array-data
.end method

.method private static pathEndsWith(Ljava/lang/String;Ljava/lang/String;)Z
    .locals 4

    const/16 v0, 0x3f

    .line 897
    invoke-virtual {p0, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v0

    const/4 v1, 0x0

    if-ltz v0, :cond_0

    .line 899
    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    .line 901
    :cond_0
    :goto_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v2, 0x2f

    const/4 v3, 0x1

    if-lez v0, :cond_1

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    sub-int/2addr v0, v3

    invoke-virtual {p0, v0}, Ljava/lang/String;->charAt(I)C

    move-result v0

    if-ne v0, v2, :cond_1

    .line 902
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    sub-int/2addr v0, v3

    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    goto :goto_0

    .line 904
    :cond_1
    invoke-virtual {p0, v2}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v0

    if-ltz v0, :cond_2

    add-int/2addr v0, v3

    .line 905
    invoke-virtual {p0, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    .line 906
    :cond_2
    invoke-virtual {p0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_3

    invoke-static {p1}, Lcom/coretools/magnet/engine/RouteEngine;->escapeSegment(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_4

    :cond_3
    move v1, v3

    :cond_4
    return v1
.end method

.method private probeCandidates(Ljava/util/List;Lcom/coretools/magnet/model/RouteDecision;[J)Ljava/util/List;
    .locals 17
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/engine/RouteEngine$Seed;",
            ">;",
            "Lcom/coretools/magnet/model/RouteDecision;",
            "[J)",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    move-object/from16 v1, p0

    move-object/from16 v0, p2

    .line 687
    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    .line 688
    invoke-interface/range {p1 .. p1}, Ljava/util/List;->size()I

    move-result v3

    const/16 v4, 0x18

    invoke-static {v3, v4}, Ljava/lang/Math;->min(II)I

    move-result v3

    if-nez v3, :cond_0

    return-object v2

    :cond_0
    const/4 v4, 0x4

    .line 692
    invoke-static {v4, v3}, Ljava/lang/Math;->min(II)I

    move-result v5

    const/4 v6, 0x1

    invoke-static {v6, v5}, Ljava/lang/Math;->max(II)I

    move-result v5

    .line 693
    new-instance v6, Ljava/util/HashMap;

    invoke-direct {v6}, Ljava/util/HashMap;-><init>()V

    .line 694
    invoke-static {v5}, Ljava/util/concurrent/Executors;->newFixedThreadPool(I)Ljava/util/concurrent/ExecutorService;

    move-result-object v5

    .line 695
    new-instance v7, Ljava/util/concurrent/ExecutorCompletionService;

    invoke-direct {v7, v5}, Ljava/util/concurrent/ExecutorCompletionService;-><init>(Ljava/util/concurrent/Executor;)V

    const/4 v8, 0x0

    move v9, v8

    :goto_0
    if-ge v9, v3, :cond_1

    move-object/from16 v10, p1

    .line 698
    :try_start_0
    invoke-interface {v10, v9}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v11

    check-cast v11, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    .line 699
    iget-object v12, v11, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    invoke-static {v9}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v13

    invoke-interface {v6, v12, v13}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 700
    iget-object v11, v11, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    .line 701
    new-instance v12, Lcom/coretools/magnet/engine/RouteEngine$2;

    invoke-direct {v12, v1, v11, v0}, Lcom/coretools/magnet/engine/RouteEngine$2;-><init>(Lcom/coretools/magnet/engine/RouteEngine;Ljava/lang/String;Lcom/coretools/magnet/model/RouteDecision;)V

    invoke-interface {v7, v12}, Ljava/util/concurrent/CompletionService;->submit(Ljava/util/concurrent/Callable;)Ljava/util/concurrent/Future;

    add-int/lit8 v9, v9, 0x1

    goto :goto_0

    .line 708
    :cond_1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v9

    const-wide/16 v11, 0x4e20

    add-long/2addr v9, v11

    move v11, v8

    :goto_1
    if-ge v11, v3, :cond_5

    .line 710
    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v12

    if-ge v12, v4, :cond_5

    .line 711
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v12

    sub-long v12, v9, v12

    const-wide/16 v14, 0x0

    cmp-long v16, v12, v14

    if-gtz v16, :cond_2

    .line 713
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "[webseed] \u63a2\u6d4b\u8d85\u9884\u7b97 20000ms\uff0c\u5df2\u547d\u4e2d "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v4, " \u6761\uff0c\u5148\u8fd4\u56de"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v1, v0, v3}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    goto :goto_2

    .line 718
    :cond_2
    :try_start_1
    sget-object v4, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-interface {v7, v12, v13, v4}, Ljava/util/concurrent/CompletionService;->poll(JLjava/util/concurrent/TimeUnit;)Ljava/util/concurrent/Future;

    move-result-object v4
    :try_end_1
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    if-nez v4, :cond_3

    goto :goto_2

    :cond_3
    add-int/lit8 v11, v11, 0x1

    .line 729
    :try_start_2
    invoke-interface {v4}, Ljava/util/concurrent/Future;->get()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    if-eqz v4, :cond_4

    .line 733
    :try_start_3
    iget-wide v12, v4, Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;->total:J

    cmp-long v12, v12, v14

    if-ltz v12, :cond_4

    .line 734
    iget-object v12, v4, Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;->url:Ljava/lang/String;

    invoke-interface {v2, v12}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    if-eqz p3, :cond_4

    .line 735
    aget-wide v12, p3, v8

    cmp-long v12, v12, v14

    if-gez v12, :cond_4

    iget-wide v12, v4, Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;->total:J

    cmp-long v12, v12, v14

    if-lez v12, :cond_4

    .line 736
    iget-wide v12, v4, Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;->total:J

    aput-wide v12, p3, v8

    :catchall_0
    :cond_4
    const/4 v4, 0x4

    goto :goto_1

    .line 720
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    .line 741
    :cond_5
    :goto_2
    invoke-interface {v5}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    .line 744
    new-instance v0, Lcom/coretools/magnet/engine/RouteEngine$3;

    invoke-direct {v0, v1, v6}, Lcom/coretools/magnet/engine/RouteEngine$3;-><init>(Lcom/coretools/magnet/engine/RouteEngine;Ljava/util/Map;)V

    invoke-static {v2, v0}, Ljava/util/Collections;->sort(Ljava/util/List;Ljava/util/Comparator;)V

    return-object v2

    :catchall_1
    move-exception v0

    .line 741
    invoke-interface {v5}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    .line 742
    throw v0
.end method

.method private probeWebseed(Ljava/lang/String;Lcom/coretools/magnet/model/RouteDecision;)J
    .locals 20

    move-object/from16 v1, p0

    move-object/from16 v2, p2

    const-string v3, ""

    const/4 v0, 0x0

    move-object/from16 v5, p1

    move v4, v0

    :goto_0
    const/4 v6, 0x5

    const-wide/16 v7, -0x1

    if-gt v4, v6, :cond_11

    const/4 v6, 0x0

    .line 607
    :try_start_0
    new-instance v9, Ljava/net/URL;

    invoke-direct {v9, v5}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 608
    iget-object v10, v1, Lcom/coretools/magnet/engine/RouteEngine;->proxy:Ljava/net/Proxy;

    if-eqz v10, :cond_0

    invoke-virtual {v9, v10}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object v10

    goto :goto_1

    :cond_0
    invoke-virtual {v9}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v10

    :goto_1
    check-cast v10, Ljava/net/HttpURLConnection;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    :try_start_1
    const-string v6, "GET"

    .line 609
    invoke-virtual {v10, v6}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/16 v6, 0x1f40

    .line 610
    invoke-virtual {v10, v6}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 611
    invoke-virtual {v10, v6}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 612
    invoke-virtual {v10, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    .line 613
    invoke-virtual {v10, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    const-string v6, "User-Agent"

    const-string v11, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

    .line 614
    invoke-virtual {v10, v6, v11}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v6, "Accept"

    const-string v11, "*/*"

    .line 615
    invoke-virtual {v10, v6, v11}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v6, "Accept-Ranges"

    const-string v11, "bytes"

    .line 616
    invoke-virtual {v10, v6, v11}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v6, "Range"

    const-string v11, "bytes=0-0"

    .line 617
    invoke-virtual {v10, v6, v11}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 619
    invoke-virtual {v10}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v6

    .line 620
    invoke-static {v6}, Lcom/coretools/magnet/engine/RouteEngine;->isRedirect(I)Z

    move-result v11
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_3

    const-string v12, "[webseed-probe] "

    if-eqz v11, :cond_2

    :try_start_2
    const-string v11, "Location"

    .line 621
    invoke-virtual {v10, v11}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    invoke-static {v9, v11}, Lcom/coretools/magnet/engine/RouteEngine;->resolve(Ljava/net/URL;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    if-eqz v9, :cond_2

    .line 622
    invoke-virtual {v9, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v11

    if-nez v11, :cond_2

    .line 623
    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v6, " \u2192 "

    invoke-virtual {v11, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {v9}, Lcom/coretools/magnet/engine/RouteEngine;->shortUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v11, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-direct {v1, v2, v6}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    if-eqz v10, :cond_1

    .line 657
    :try_start_3
    invoke-virtual {v10}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    :catchall_0
    :cond_1
    add-int/lit8 v4, v4, 0x1

    move-object v5, v9

    goto/16 :goto_0

    :cond_2
    :try_start_4
    const-string v4, "Content-Range"

    .line 628
    invoke-virtual {v10, v4}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    .line 631
    :try_start_5
    invoke-virtual {v10}, Ljava/net/HttpURLConnection;->getContentLength()I

    move-result v9
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    int-to-long v13, v9

    goto :goto_2

    :catchall_1
    move-wide v13, v7

    :goto_2
    const/16 v9, 0xc8

    const/16 v11, 0xce

    const-wide/16 v15, 0x0

    if-ne v6, v11, :cond_4

    .line 636
    :try_start_6
    invoke-static {v4}, Lcom/coretools/magnet/engine/RouteEngine;->totalFromContentRange(Ljava/lang/String;)J

    move-result-wide v17

    cmp-long v19, v17, v15

    if-gez v19, :cond_6

    :cond_3
    move-wide/from16 v17, v15

    goto :goto_3

    :cond_4
    if-ne v6, v9, :cond_5

    cmp-long v17, v13, v15

    if-lez v17, :cond_3

    move-wide/from16 v17, v13

    goto :goto_3

    :cond_5
    move-wide/from16 v17, v7

    :cond_6
    :goto_3
    if-eq v6, v9, :cond_7

    if-ne v6, v11, :cond_9

    :cond_7
    if-eq v6, v11, :cond_8

    cmp-long v9, v13, v15

    if-gtz v9, :cond_8

    if-eqz v4, :cond_9

    :cond_8
    const/4 v0, 0x1

    .line 645
    :cond_9
    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v9, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v6, " "

    invoke-virtual {v9, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {v5}, Lcom/coretools/magnet/engine/RouteEngine;->shortUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v9, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-eqz v4, :cond_a

    .line 646
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v11, ", Content-Range="

    invoke-virtual {v6, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    goto :goto_4

    :cond_a
    cmp-long v4, v13, v15

    if-ltz v4, :cond_b

    .line 647
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, ", len="

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4, v13, v14}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    goto :goto_4

    :cond_b
    move-object v4, v3

    :goto_4
    invoke-virtual {v9, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    .line 645
    invoke-direct {v1, v2, v4}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    if-eqz v0, :cond_c

    move-wide/from16 v7, v17

    :cond_c
    if-eqz v10, :cond_d

    .line 657
    :try_start_7
    invoke-virtual {v10}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    :catchall_2
    :cond_d
    return-wide v7

    :catchall_3
    move-exception v0

    move-object v6, v10

    goto :goto_5

    :catchall_4
    move-exception v0

    .line 650
    :goto_5
    :try_start_8
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "[webseed-probe] \u5931\u8d25 "

    invoke-virtual {v4, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {v5}, Lcom/coretools/magnet/engine/RouteEngine;->shortUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, " : "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 651
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 652
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v5

    if-nez v5, :cond_e

    goto :goto_6

    :cond_e
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, ": "

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/coretools/magnet/engine/RouteEngine;->oneLine(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    :goto_6
    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 650
    invoke-direct {v1, v2, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    if-eqz v6, :cond_f

    .line 657
    :try_start_9
    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_5

    :catchall_5
    :cond_f
    return-wide v7

    :catchall_6
    move-exception v0

    if-eqz v6, :cond_10

    :try_start_a
    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_7

    .line 661
    :catchall_7
    :cond_10
    throw v0

    .line 663
    :cond_11
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v3, "[webseed-probe] \u91cd\u5b9a\u5411\u8d85\u8fc7 5 \u5c42\uff0c\u653e\u5f03 "

    invoke-direct {v0, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static/range {p1 .. p1}, Lcom/coretools/magnet/engine/RouteEngine;->shortUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v2, v0}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    return-wide v7
.end method

.method private static readAll(Ljava/io/InputStream;I)[B
    .locals 6

    const/4 v0, 0x0

    if-nez p0, :cond_0

    new-array p0, v0, [B

    return-object p0

    :cond_0
    const/4 v1, 0x0

    .line 780
    :try_start_0
    new-instance v2, Ljava/io/ByteArrayOutputStream;

    const/16 v3, 0x2000

    invoke-direct {v2, v3}, Ljava/io/ByteArrayOutputStream;-><init>(I)V

    new-array v3, v3, [B

    move v4, v0

    .line 784
    :goto_0
    invoke-virtual {p0, v3}, Ljava/io/InputStream;->read([B)I

    move-result v5

    if-lez v5, :cond_2

    add-int/2addr v4, v5

    if-le v4, p1, :cond_1

    return-object v1

    .line 789
    :cond_1
    invoke-virtual {v2, v3, v0, v5}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 791
    :cond_2
    invoke-virtual {v2}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    return-object v1
.end method

.method private static resolve(Ljava/net/URL;Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const/4 v0, 0x0

    if-eqz p1, :cond_1

    .line 764
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_0

    goto :goto_0

    .line 768
    :cond_0
    :try_start_0
    new-instance v1, Ljava/net/URL;

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v1, p0, p1}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/net/URL;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    :cond_1
    :goto_0
    return-object v0
.end method

.method private static shortUrl(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    if-nez p0, :cond_0

    const-string p0, "null"

    return-object p0

    .line 986
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x60

    if-gt v0, v1, :cond_1

    return-object p0

    .line 989
    :cond_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v1, 0x0

    const/16 v2, 0x2c

    invoke-virtual {p0, v1, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "..."

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    sub-int/2addr v1, v2

    invoke-virtual {p0, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public static sizeOf(Ljava/util/Map;)J
    .locals 9
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;)J"
        }
    .end annotation

    const-wide/16 v0, 0x0

    if-nez p0, :cond_0

    return-wide v0

    :cond_0
    const-string v2, "length"

    .line 486
    invoke-interface {p0, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/engine/Bencode;->asLong(Ljava/lang/Object;)Ljava/lang/Long;

    move-result-object v3

    if-eqz v3, :cond_1

    .line 487
    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v4

    cmp-long v4, v4, v0

    if-lez v4, :cond_1

    .line 488
    invoke-virtual {v3}, Ljava/lang/Long;->longValue()J

    move-result-wide v0

    return-wide v0

    :cond_1
    const-string v3, "files"

    .line 490
    invoke-interface {p0, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->asList(Ljava/lang/Object;)Ljava/util/List;

    move-result-object p0

    if-eqz p0, :cond_5

    const/4 v3, 0x0

    move-wide v4, v0

    .line 493
    :goto_0
    invoke-interface {p0}, Ljava/util/List;->size()I

    move-result v6

    if-ge v3, v6, :cond_4

    .line 494
    invoke-interface {p0, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v6

    invoke-static {v6}, Lcom/coretools/magnet/engine/Bencode;->asMap(Ljava/lang/Object;)Ljava/util/Map;

    move-result-object v6

    if-nez v6, :cond_2

    const/4 v6, 0x0

    goto :goto_1

    .line 495
    :cond_2
    invoke-interface {v6, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    invoke-static {v6}, Lcom/coretools/magnet/engine/Bencode;->asLong(Ljava/lang/Object;)Ljava/lang/Long;

    move-result-object v6

    :goto_1
    if-eqz v6, :cond_3

    .line 496
    invoke-virtual {v6}, Ljava/lang/Long;->longValue()J

    move-result-wide v7

    cmp-long v7, v7, v0

    if-lez v7, :cond_3

    .line 497
    invoke-virtual {v6}, Ljava/lang/Long;->longValue()J

    move-result-wide v6

    add-long/2addr v4, v6

    :cond_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :cond_4
    return-wide v4

    :cond_5
    return-wide v0
.end method

.method private static totalFromContentRange(Ljava/lang/String;)J
    .locals 6

    const-wide/16 v0, -0x1

    if-nez p0, :cond_0

    return-wide v0

    :cond_0
    const/16 v2, 0x2f

    .line 811
    invoke-virtual {p0, v2}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v2

    if-ltz v2, :cond_3

    .line 812
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v3

    add-int/lit8 v3, v3, -0x1

    if-ne v2, v3, :cond_1

    goto :goto_0

    :cond_1
    add-int/lit8 v2, v2, 0x1

    .line 815
    invoke-virtual {p0, v2}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    const-string v2, "*"

    .line 816
    invoke-virtual {v2, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    return-wide v0

    .line 820
    :cond_2
    :try_start_0
    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-wide/16 v4, 0x0

    cmp-long p0, v2, v4

    if-lez p0, :cond_3

    move-wide v0, v2

    :catchall_0
    :cond_3
    :goto_0
    return-wide v0
.end method

.method private static trimTrailingSlash(Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    :cond_0
    const-string v0, "://"

    .line 885
    invoke-virtual {p0, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v0

    const/4 v1, 0x0

    if-ltz v0, :cond_1

    add-int/lit8 v0, v0, 0x3

    goto :goto_0

    :cond_1
    move v0, v1

    .line 888
    :goto_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v2

    add-int/lit8 v3, v0, 0x1

    if-le v2, v3, :cond_2

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v2

    add-int/lit8 v2, v2, -0x1

    invoke-virtual {p0, v2}, Ljava/lang/String;->charAt(I)C

    move-result v2

    const/16 v3, 0x2f

    if-ne v2, v3, :cond_2

    .line 889
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v2

    add-int/lit8 v2, v2, -0x1

    invoke-virtual {p0, v1, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    goto :goto_0

    :cond_2
    return-object p0
.end method


# virtual methods
.method public decide(Ljava/lang/String;)Lcom/coretools/magnet/model/RouteDecision;
    .locals 5

    const-string v0, "[hash] \u65e0\u6cd5\u89e3\u6790 infohash\uff1a"

    const-string v1, "[hash] infohash="

    .line 113
    new-instance v2, Lcom/coretools/magnet/model/RouteDecision;

    invoke-direct {v2}, Lcom/coretools/magnet/model/RouteDecision;-><init>()V

    .line 115
    :try_start_0
    move-object v4, p1
    invoke-static {p1}, Lcom/coretools/magnet/engine/RouteEngine;->parseInfoHash(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_0

    .line 117
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v0, 0x78

    invoke-static {p1, v0}, Lcom/coretools/magnet/engine/RouteEngine;->cut(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, v2, p1}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    .line 118
    sget-object p1, Lcom/coretools/magnet/model/RouteDecision$Route;->NONE:Lcom/coretools/magnet/model/RouteDecision$Route;

    iput-object p1, v2, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    return-object v2

    .line 121
    :cond_0
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, v2, p1}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    .line 122
    invoke-direct {p0, v3, v2}, Lcom/coretools/magnet/engine/RouteEngine;->decideByHash(Ljava/lang/String;Lcom/coretools/magnet/model/RouteDecision;)Lcom/coretools/magnet/model/RouteDecision;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    # BEP19: magnet 的 ws= 参数就是 web seed URL，客户端 SHOULD 当作 url-list 用。
    # itorrents 生成的 .torrent 会把 url-list 丢空，这里用 ws= 兜底（实测 22:05）。
    invoke-static {v4}, Lcom/coretools/magnet/WsParam;->parse(Ljava/lang/String;)Ljava/util/List;
    move-result-object v0

    const-string v1, "WsDbg"
    const-string v2, "afterParse"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    if-eqz v0, :ws_done
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z
    move-result v1
    if-nez v1, :ws_done
    const-string v1, "WsDbg"
    const-string v2, "willInject"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    iput-object v0, p1, Lcom/coretools/magnet/model/RouteDecision;->urls:Ljava/util/List;
    sget-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->WEBSEED:Lcom/coretools/magnet/model/RouteDecision$Route;
    iput-object v0, p1, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    const-string v0, "WsInjected"
    const-string v1, "WsDbg"
    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :ws_done
    return-object p1

    :catchall_0
    move-exception p1

    .line 124
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "[fatal] "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 125
    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_1

    const-string p1, ""

    goto :goto_0

    :cond_1
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, ": "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_0
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 124
    invoke-direct {p0, v2, p1}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    .line 126
    sget-object p1, Lcom/coretools/magnet/model/RouteDecision$Route;->NONE:Lcom/coretools/magnet/model/RouteDecision$Route;

    iput-object p1, v2, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    return-object v2
.end method

.method public decideByHash(Ljava/lang/String;)Lcom/coretools/magnet/model/RouteDecision;
    .locals 3

    .line 133
    new-instance v0, Lcom/coretools/magnet/model/RouteDecision;

    invoke-direct {v0}, Lcom/coretools/magnet/model/RouteDecision;-><init>()V

    .line 134
    invoke-static {p1}, Lcom/coretools/magnet/engine/RouteEngine;->normalizeHexHash(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_0

    .line 136
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "[hash] infohash \u975e\u6cd5\uff1a"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v2, 0x50

    invoke-static {p1, v2}, Lcom/coretools/magnet/engine/RouteEngine;->cut(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, v0, p1}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    return-object v0

    .line 139
    :cond_0
    new-instance p1, Ljava/lang/StringBuilder;

    const-string v2, "[hash] infohash="

    invoke-direct {p1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, v0, p1}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    .line 141
    :try_start_0
    invoke-direct {p0, v1, v0}, Lcom/coretools/magnet/engine/RouteEngine;->decideByHash(Ljava/lang/String;Lcom/coretools/magnet/model/RouteDecision;)Lcom/coretools/magnet/model/RouteDecision;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p1

    :catchall_0
    move-exception p1

    .line 143
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "[fatal] "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, v0, p1}, Lcom/coretools/magnet/engine/RouteEngine;->log(Lcom/coretools/magnet/model/RouteDecision;Ljava/lang/String;)V

    .line 144
    sget-object p1, Lcom/coretools/magnet/model/RouteDecision$Route;->NONE:Lcom/coretools/magnet/model/RouteDecision$Route;

    iput-object p1, v0, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    return-object v0
.end method
