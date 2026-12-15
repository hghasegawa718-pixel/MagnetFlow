.class public Lcom/coretools/magnet/line/CilizhaiEngine;
.super Ljava/lang/Object;
.source "CilizhaiEngine.java"

# interfaces
.implements Lcom/coretools/magnet/engine/LineEngine;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/line/CilizhaiEngine$Resp;
    }
.end annotation


# static fields
.field private static final CONNECT_TIMEOUT_MS:I = 0x3a98

.field private static final RANDOM_CHARS:Ljava/lang/String; = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

.field private static final RATE_MS:J = 0x5dcL

.field private static final READY_DEADLINE_MS:J = 0x2710L

.field private static final READ_TIMEOUT_MS:I = 0x4e20

.field private static final RNG:Ljava/security/SecureRandom;

.field private static final USER_AGENT:Ljava/lang/String; = "Mozilla/5.0"

.field private static final UTF8:Ljava/nio/charset/Charset;

.field private static final WEB_URL:Ljava/lang/String; = "https://web.miao2021.cn/web_api/"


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

.field private lastReqMs:J

.field private proxy:Ljava/net/Proxy;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const-string v0, "UTF-8"

    .line 63
    invoke-static {v0}, Ljava/nio/charset/Charset;->forName(Ljava/lang/String;)Ljava/nio/charset/Charset;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/line/CilizhaiEngine;->UTF8:Ljava/nio/charset/Charset;

    .line 74
    new-instance v0, Ljava/security/SecureRandom;

    invoke-direct {v0}, Ljava/security/SecureRandom;-><init>()V

    sput-object v0, Lcom/coretools/magnet/line/CilizhaiEngine;->RNG:Ljava/security/SecureRandom;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 84
    invoke-direct {p0, v0}, Lcom/coretools/magnet/line/CilizhaiEngine;-><init>(Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 2

    .line 87
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 77
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->cred:Ljava/util/Map;

    const-wide/16 v0, 0x0

    .line 78
    iput-wide v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->lastReqMs:J

    const/4 v0, -0x1

    .line 81
    iput v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->activeCredIdx:I

    .line 88
    iput-object p1, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method private applyCred(I)Z
    .locals 2

    .line 108
    iget-object v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->credPool:Ljava/util/List;

    const/4 v1, 0x0

    if-eqz v0, :cond_2

    if-ltz p1, :cond_2

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    if-lt p1, v0, :cond_0

    goto :goto_0

    .line 111
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->credPool:Ljava/util/List;

    invoke-interface {v0, p1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/util/Map;

    if-nez p1, :cond_1

    return v1

    .line 115
    :cond_1
    iget-object v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->cred:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->clear()V

    .line 116
    iget-object v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->cred:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->putAll(Ljava/util/Map;)V

    const/4 p1, 0x1

    return p1

    :cond_2
    :goto_0
    return v1
.end method

.method private checkActiveCred()Z
    .locals 3

    .line 122
    invoke-direct {p0}, Lcom/coretools/magnet/line/CilizhaiEngine;->token()Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return v1

    :cond_0
    const-string v0, "user/get_user_status_big"

    const/4 v2, 0x0

    .line 125
    invoke-direct {p0, v0, v2}, Lcom/coretools/magnet/line/CilizhaiEngine;->clzReq(Ljava/lang/String;Ljava/util/Map;)Lorg/json/JSONObject;

    move-result-object v0

    if-nez v0, :cond_1

    return v1

    :cond_1
    const-string v1, "code"

    const-string v2, ""

    .line 129
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "E_INVALID_TOKEN"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    xor-int/lit8 v0, v0, 0x1

    return v0
.end method

.method private static closeQuietly(Ljava/io/InputStream;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 536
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

    .line 545
    :try_start_0
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private clzReq(Ljava/lang/String;Ljava/util/Map;)Lorg/json/JSONObject;
    .locals 7
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;)",
            "Lorg/json/JSONObject;"
        }
    .end annotation

    const-string v0, "pc"

    .line 335
    invoke-direct {p0}, Lcom/coretools/magnet/line/CilizhaiEngine;->throttle()V

    const/4 v1, 0x0

    .line 338
    :try_start_0
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "os_type"

    .line 339
    invoke-virtual {v2, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v3, "os_version"

    const-string v4, "Windows 10"

    .line 340
    invoke-virtual {v2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v3, "device_type"

    .line 341
    invoke-virtual {v2, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v0, "app_version"

    const-string v3, "1.9.2"

    .line 342
    invoke-virtual {v2, v0, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v0, "app_name"

    const-string v3, "cilizhai_pc"

    .line 343
    invoke-virtual {v2, v0, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v0, "channel"

    const-string v3, "webstore"

    .line 344
    invoke-virtual {v2, v0, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v0, "device_id"

    .line 345
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v3

    invoke-virtual {v3}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->toUpperCase()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v0, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v0, "token"

    .line 346
    invoke-direct {p0}, Lcom/coretools/magnet/line/CilizhaiEngine;->token()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v0, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v0, "request_type"

    .line 347
    invoke-virtual {v2, v0, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "timestamp"

    .line 348
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    const-wide/16 v5, 0x3e8

    div-long/2addr v3, v5

    invoke-virtual {v2, p1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    if-eqz p2, :cond_0

    .line 350
    invoke-interface {p2}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p1

    :goto_0
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    move-result p2

    if-eqz p2, :cond_0

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/util/Map$Entry;

    .line 351
    invoke-interface {p2}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    invoke-interface {p2}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object p2

    invoke-virtual {v2, v0, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    goto :goto_0

    .line 354
    :cond_0
    invoke-virtual {v2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-string p2, "https://web.miao2021.cn/web_api/"

    .line 358
    invoke-static {p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->encrypt(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p2, p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->postRaw(Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/CilizhaiEngine$Resp;

    move-result-object p1

    if-nez p1, :cond_1

    return-object v1

    .line 362
    :cond_1
    :try_start_1
    iget-object p1, p1, Lcom/coretools/magnet/line/CilizhaiEngine$Resp;->body:Ljava/lang/String;

    invoke-static {p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->decrypt(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz p1, :cond_3

    .line 366
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p2

    if-nez p2, :cond_2

    goto :goto_1

    .line 368
    :cond_2
    :try_start_2
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    return-object p2

    :catchall_0
    :cond_3
    :goto_1
    return-object v1
.end method

.method private static decrypt(Ljava/lang/String;)Ljava/lang/String;
    .locals 8

    if-eqz p0, :cond_1

    .line 449
    :try_start_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x14

    if-gt v0, v1, :cond_0

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    .line 450
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    const/16 v3, 0xf

    .line 451
    invoke-virtual {v2, v0, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v3

    sget-object v4, Lcom/coretools/magnet/line/CilizhaiEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {v3, v4}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/line/CilizhaiEngine;->sha256([B)[B

    move-result-object v3

    const/4 v5, 0x5

    .line 452
    invoke-virtual {v2, v5, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v2, v4}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v2

    invoke-static {v2}, Lcom/coretools/magnet/line/CilizhaiEngine;->sha256([B)[B

    move-result-object v2

    const/16 v5, 0x10

    invoke-static {v2, v5}, Ljava/util/Arrays;->copyOf([BI)[B

    move-result-object v2

    const-string v5, "AES/CBC/PKCS5Padding"

    .line 453
    invoke-static {v5}, Ljavax/crypto/Cipher;->getInstance(Ljava/lang/String;)Ljavax/crypto/Cipher;

    move-result-object v5

    .line 454
    new-instance v6, Ljavax/crypto/spec/SecretKeySpec;

    const-string v7, "AES"

    invoke-direct {v6, v3, v7}, Ljavax/crypto/spec/SecretKeySpec;-><init>([BLjava/lang/String;)V

    new-instance v3, Ljavax/crypto/spec/IvParameterSpec;

    invoke-direct {v3, v2}, Ljavax/crypto/spec/IvParameterSpec;-><init>([B)V

    const/4 v2, 0x2

    invoke-virtual {v5, v2, v6, v3}, Ljavax/crypto/Cipher;->init(ILjava/security/Key;Ljava/security/spec/AlgorithmParameterSpec;)V

    .line 455
    invoke-virtual {p0, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0, v0}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object p0

    invoke-virtual {v5, p0}, Ljavax/crypto/Cipher;->doFinal([B)[B

    move-result-object p0

    .line 456
    new-instance v0, Ljava/lang/String;

    invoke-direct {v0, p0, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    return-object v0

    :cond_1
    :goto_0
    const-string p0, ""
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    move-exception p0

    .line 458
    new-instance v0, Ljava/lang/RuntimeException;

    invoke-direct {v0, p0}, Ljava/lang/RuntimeException;-><init>(Ljava/lang/Throwable;)V

    throw v0
.end method

.method private static disconnect(Ljava/net/HttpURLConnection;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 554
    :try_start_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private static encrypt(Ljava/lang/String;)Ljava/lang/String;
    .locals 7

    .line 435
    :try_start_0
    invoke-static {}, Lcom/coretools/magnet/line/CilizhaiEngine;->random20()Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x0

    const/16 v2, 0xf

    .line 436
    invoke-virtual {v0, v1, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    sget-object v2, Lcom/coretools/magnet/line/CilizhaiEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {v1, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v1

    invoke-static {v1}, Lcom/coretools/magnet/line/CilizhaiEngine;->sha256([B)[B

    move-result-object v1

    const/4 v3, 0x5

    const/16 v4, 0x14

    .line 437
    invoke-virtual {v0, v3, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/line/CilizhaiEngine;->sha256([B)[B

    move-result-object v3

    const/16 v4, 0x10

    invoke-static {v3, v4}, Ljava/util/Arrays;->copyOf([BI)[B

    move-result-object v3

    const-string v4, "AES/CBC/PKCS5Padding"

    .line 438
    invoke-static {v4}, Ljavax/crypto/Cipher;->getInstance(Ljava/lang/String;)Ljavax/crypto/Cipher;

    move-result-object v4

    .line 439
    new-instance v5, Ljavax/crypto/spec/SecretKeySpec;

    const-string v6, "AES"

    invoke-direct {v5, v1, v6}, Ljavax/crypto/spec/SecretKeySpec;-><init>([BLjava/lang/String;)V

    new-instance v1, Ljavax/crypto/spec/IvParameterSpec;

    invoke-direct {v1, v3}, Ljavax/crypto/spec/IvParameterSpec;-><init>([B)V

    const/4 v3, 0x1

    invoke-virtual {v4, v3, v5, v1}, Ljavax/crypto/Cipher;->init(ILjava/security/Key;Ljava/security/spec/AlgorithmParameterSpec;)V

    .line 440
    invoke-virtual {p0, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    invoke-virtual {v4, p0}, Ljavax/crypto/Cipher;->doFinal([B)[B

    move-result-object p0

    .line 441
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 v0, 0x2

    invoke-static {p0, v0}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    move-exception p0

    .line 443
    new-instance v0, Ljava/lang/RuntimeException;

    invoke-direct {v0, p0}, Ljava/lang/RuntimeException;-><init>(Ljava/lang/Throwable;)V

    throw v0
.end method

.method private ensurePoolCred(Ljava/lang/String;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 3

    .line 197
    iget-object v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->credPool:Ljava/util/List;

    const/4 v1, 0x1

    if-eqz v0, :cond_4

    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 200
    :cond_0
    iget v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->activeCredIdx:I

    if-ltz v0, :cond_1

    iget-object v2, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->credPool:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v2

    if-ge v0, v2, :cond_1

    .line 201
    iget p1, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->activeCredIdx:I

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->applyCred(I)Z

    return v1

    .line 204
    :cond_1
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;

    move-result-object p1

    .line 205
    iget-boolean v0, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    if-nez v0, :cond_3

    if-eqz p2, :cond_2

    .line 207
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "\u78c1\u529b\u5b85 \u8d26\u53f7\u6c60\u65e0\u53ef\u7528\u8d26\u53f7\uff1a"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p2, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    :cond_2
    const/4 p1, 0x0

    return p1

    .line 211
    :cond_3
    iget p1, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->activeCredIdx:I

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->applyCred(I)Z

    :cond_4
    :goto_0
    return v1
.end method

.method private static varargs mapOf([Ljava/lang/Object;)Ljava/util/Map;
    .locals 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([",
            "Ljava/lang/Object;",
            ")",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation

    .line 467
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    const/4 v1, 0x0

    :goto_0
    add-int/lit8 v2, v1, 0x1

    .line 468
    array-length v3, p0

    if-ge v2, v3, :cond_0

    .line 469
    aget-object v3, p0, v1

    invoke-static {v3}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    aget-object v2, p0, v2

    invoke-interface {v0, v3, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    add-int/lit8 v1, v1, 0x2

    goto :goto_0

    :cond_0
    return-object v0
.end method

.method private open(Ljava/lang/String;)Ljava/net/HttpURLConnection;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 485
    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 486
    iget-object p1, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->proxy:Ljava/net/Proxy;

    if-eqz p1, :cond_0

    invoke-virtual {v0, p1}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object p1

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p1

    :goto_0
    check-cast p1, Ljava/net/HttpURLConnection;

    # 注册到 HttpAbort：准备阶段阻塞在 read 上时，interrupt() 无效，
    # 只有 disconnect() 能让它立刻抛异常，取消才能马上停。
    invoke-static {p1}, Lcom/coretools/magnet/HttpAbort;->register(Ljava/net/HttpURLConnection;)V

    const/16 v0, 0x3a98

    .line 487
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v0, 0x4e20

    .line 488
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v0, 0x1

    .line 489
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const/4 v0, 0x0

    .line 490
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    return-object p1
.end method

.method private postRaw(Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/line/CilizhaiEngine$Resp;
    .locals 4

    const/4 v0, 0x0

    .line 498
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    :try_start_1
    const-string v1, "POST"

    .line 499
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 v1, 0x1

    .line 500
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const-string v1, "Content-Type"

    const-string v2, "application/x-www-form-urlencoded"

    .line 501
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "User-Agent"

    const-string v2, "Mozilla/5.0"

    .line 502
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 503
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 504
    :try_start_2
    sget-object v2, Lcom/coretools/magnet/line/CilizhaiEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p2, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p2

    invoke-virtual {v1, p2}, Ljava/io/OutputStream;->write([B)V

    .line 505
    invoke-virtual {v1}, Ljava/io/OutputStream;->flush()V

    .line 506
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    .line 507
    new-instance v2, Lcom/coretools/magnet/line/CilizhaiEngine$Resp;

    invoke-static {p1, p2}, Lcom/coretools/magnet/line/CilizhaiEngine;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object v3

    invoke-direct {v2, p2, v3}, Lcom/coretools/magnet/line/CilizhaiEngine$Resp;-><init>(ILjava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 511
    invoke-static {v1}, Lcom/coretools/magnet/line/CilizhaiEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 512
    invoke-static {p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v2

    :catchall_0
    move-object v1, v0

    goto :goto_0

    :catchall_1
    move-object p1, v0

    move-object v1, p1

    .line 511
    :catchall_2
    :goto_0
    invoke-static {v1}, Lcom/coretools/magnet/line/CilizhaiEngine;->closeQuietly(Ljava/io/OutputStream;)V

    .line 512
    invoke-static {p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private purgeAll()V
    .locals 9

    const/4 v0, 0x0

    move v1, v0

    :goto_0
    const/16 v2, 0x14

    if-ge v1, v2, :cond_6

    const-string v3, "path"

    const-string v4, "/"

    const-string v5, "offset"

    mul-int/lit8 v2, v1, 0x64

    .line 399
    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v6

    const-string v7, "limit"

    const/16 v2, 0x64

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v8

    filled-new-array/range {v3 .. v8}, [Ljava/lang/Object;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/line/CilizhaiEngine;->mapOf([Ljava/lang/Object;)Ljava/util/Map;

    move-result-object v3

    const-string v4, "cloud/get_files_h5"

    .line 398
    invoke-direct {p0, v4, v3}, Lcom/coretools/magnet/line/CilizhaiEngine;->clzReq(Ljava/lang/String;Ljava/util/Map;)Lorg/json/JSONObject;

    move-result-object v3

    if-nez v3, :cond_0

    goto :goto_3

    :cond_0
    const-string v4, "files"

    .line 401
    invoke-virtual {v3, v4}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v3

    if-eqz v3, :cond_6

    .line 402
    invoke-virtual {v3}, Lorg/json/JSONArray;->length()I

    move-result v4

    if-nez v4, :cond_1

    goto :goto_3

    :cond_1
    move v4, v0

    .line 403
    :goto_1
    invoke-virtual {v3}, Lorg/json/JSONArray;->length()I

    move-result v5

    if-ge v4, v5, :cond_4

    .line 404
    invoke-virtual {v3, v4}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v5

    if-nez v5, :cond_2

    goto :goto_2

    :cond_2
    const-string v6, ""

    const-string v7, "fid"

    .line 406
    invoke-virtual {v5, v7, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 407
    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v6

    if-lez v6, :cond_3

    filled-new-array {v7, v5}, [Ljava/lang/Object;

    move-result-object v5

    invoke-static {v5}, Lcom/coretools/magnet/line/CilizhaiEngine;->mapOf([Ljava/lang/Object;)Ljava/util/Map;

    move-result-object v5

    const-string v6, "cloud/delete_file"

    invoke-direct {p0, v6, v5}, Lcom/coretools/magnet/line/CilizhaiEngine;->clzReq(Ljava/lang/String;Ljava/util/Map;)Lorg/json/JSONObject;

    :cond_3
    :goto_2
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    .line 409
    :cond_4
    invoke-virtual {v3}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-ge v3, v2, :cond_5

    goto :goto_3

    :cond_5
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_6
    :goto_3
    return-void
.end method

.method private static random20()Ljava/lang/String;
    .locals 5

    .line 426
    new-instance v0, Ljava/lang/StringBuilder;

    const/16 v1, 0x14

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_0

    .line 428
    sget-object v3, Lcom/coretools/magnet/line/CilizhaiEngine;->RNG:Ljava/security/SecureRandom;

    const/16 v4, 0x3e

    invoke-virtual {v3, v4}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v3

    const-string v4, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

    invoke-virtual {v4, v3}, Ljava/lang/String;->charAt(I)C

    move-result v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 430
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method private static readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;
    .locals 4

    const/16 v0, 0x190

    const-string v1, ""

    const/4 v2, 0x0

    if-lt p1, v0, :cond_0

    .line 519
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

    .line 529
    invoke-static {v2}, Lcom/coretools/magnet/line/CilizhaiEngine;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1

    .line 521
    :cond_1
    :try_start_1
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 p1, 0x2000

    new-array p1, p1, [B

    .line 524
    :goto_1
    invoke-virtual {v2, p1}, Ljava/io/InputStream;->read([B)I

    move-result v0

    if-lez v0, :cond_2

    const/4 v3, 0x0

    invoke-virtual {p0, p1, v3, v0}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_1

    .line 525
    :cond_2
    new-instance p1, Ljava/lang/String;

    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    sget-object v0, Lcom/coretools/magnet/line/CilizhaiEngine;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {p1, p0, v0}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 529
    invoke-static {v2}, Lcom/coretools/magnet/line/CilizhaiEngine;->closeQuietly(Ljava/io/InputStream;)V

    return-object p1

    :catchall_0
    invoke-static {v2}, Lcom/coretools/magnet/line/CilizhaiEngine;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1
.end method

.method private static sha256([B)[B
    .locals 1

    :try_start_0
    const-string v0, "SHA-256"

    .line 419
    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    move-exception p0

    .line 421
    new-instance v0, Ljava/lang/RuntimeException;

    invoke-direct {v0, p0}, Ljava/lang/RuntimeException;-><init>(Ljava/lang/Throwable;)V

    throw v0
.end method

.method private static sleepQuiet(J)V
    .locals 2

    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    return-void

    .line 563
    :cond_0
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 565
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    :goto_0
    return-void
.end method

.method private throttle()V
    .locals 5

    .line 328
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    .line 329
    iget-wide v2, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->lastReqMs:J

    sub-long/2addr v0, v2

    const-wide/16 v2, 0x5dc

    cmp-long v4, v0, v2

    if-gez v4, :cond_0

    sub-long/2addr v2, v0

    .line 330
    invoke-static {v2, v3}, Lcom/coretools/magnet/line/CilizhaiEngine;->sleepQuiet(J)V

    .line 331
    :cond_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    iput-wide v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->lastReqMs:J

    return-void
.end method

.method private token()Ljava/lang/String;
    .locals 2

    .line 135
    iget-object v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->cred:Ljava/util/Map;

    const-string v1, "token"

    invoke-interface {v0, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    if-eqz v0, :cond_1

    .line 136
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_0

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 v0, 0x0

    :goto_1
    return-object v0
.end method

.method private waitReady(Ljava/lang/String;)V
    .locals 5

    .line 376
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    const-wide/16 v2, 0x2710

    add-long/2addr v0, v2

    .line 380
    :goto_0
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/CilizhaiEngine;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :try_start_1
    const-string v3, "GET"

    .line 381
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const-string v3, "User-Agent"

    const-string v4, "Mozilla/5.0"

    .line 382
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v3, "Range"

    const-string v4, "bytes=0-15"

    .line 383
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 384
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    const/16 v4, 0xc8

    if-eq v3, v4, :cond_0

    const/16 v4, 0xce

    if-ne v3, v4, :cond_1

    .line 388
    :cond_0
    invoke-static {v2}, Lcom/coretools/magnet/line/CilizhaiEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    return-void

    :catchall_0
    const/4 v2, 0x0

    :catchall_1
    :cond_1
    invoke-static {v2}, Lcom/coretools/magnet/line/CilizhaiEngine;->disconnect(Ljava/net/HttpURLConnection;)V

    .line 390
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    cmp-long v2, v2, v0

    if-ltz v2, :cond_2

    return-void

    :cond_2
    const-wide/16 v2, 0x7d0

    .line 391
    invoke-static {v2, v3}, Lcom/coretools/magnet/line/CilizhaiEngine;->sleepQuiet(J)V

    goto :goto_0
.end method


# virtual methods
.method public download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 4

    # 原实现按自己的理解拼请求（form-urlencoded + request_type 猜值），
    # 服务端一路回 E_INVALID_FIELDS。协议已完整逆向，改由 CilizhaiV1 实现。
    invoke-static {p0, p1, p2, p3}, Lcom/coretools/magnet/CilizhaiV1;->run(Ljava/lang/Object;Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z

    move-result v0

    return v0
.end method

.method public name()Ljava/lang/String;
    .locals 1

    const-string v0, "cilizhai"

    return-object v0
.end method

.method public probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;
    .locals 13

    const-string p1, ""

    const-string v0, " \u7a7a\u95f4 "

    const-string v1, "\u78c1\u529b\u5b85 token \u6709\u6548"

    .line 145
    new-instance v2, Lcom/coretools/magnet/model/LineProbe;

    const-string v3, "cilizhai"

    invoke-direct {v2, v3}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    .line 146
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    const/4 v5, 0x0

    .line 148
    :try_start_0
    iget-object v6, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->credPool:Ljava/util/List;

    const/4 v7, 0x1

    if-eqz v6, :cond_3

    invoke-interface {v6}, Ljava/util/List;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_3

    move v0, v5

    .line 149
    :goto_0
    iget-object v1, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->credPool:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v1

    if-ge v0, v1, :cond_2

    .line 150
    invoke-direct {p0, v0}, Lcom/coretools/magnet/line/CilizhaiEngine;->applyCred(I)Z

    move-result v1

    if-nez v1, :cond_0

    goto :goto_2

    .line 153
    :cond_0
    invoke-direct {p0}, Lcom/coretools/magnet/line/CilizhaiEngine;->checkActiveCred()Z

    move-result v1

    if-eqz v1, :cond_1

    .line 154
    iput v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->activeCredIdx:I

    .line 155
    iput-boolean v7, v2, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 156
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "\u78c1\u529b\u5b85 token \u6709\u6548\uff08\u6c60\u5185\u7b2c "

    invoke-virtual {v1, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    add-int/2addr v0, v7

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, " \u53f7\uff09"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 191
    :goto_1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    sub-long/2addr v0, v3

    iput-wide v0, v2, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    return-object v2

    :cond_1
    :goto_2
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 160
    :cond_2
    :try_start_1
    iput-boolean v5, v2, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v0, "\u6c60\u5185\u6240\u6709\u8d26\u53f7\u5931\u6548"

    .line 161
    iput-object v0, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 165
    :cond_3
    invoke-direct {p0}, Lcom/coretools/magnet/line/CilizhaiEngine;->token()Ljava/lang/String;

    move-result-object v6

    if-nez v6, :cond_4

    .line 166
    iput-boolean v5, v2, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v0, "\u7f3a\u8d26\u53f7\u51ed\u636e"

    .line 167
    iput-object v0, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    :cond_4
    const-string v6, "user/get_user_status_big"

    const/4 v8, 0x0

    .line 170
    invoke-direct {p0, v6, v8}, Lcom/coretools/magnet/line/CilizhaiEngine;->clzReq(Ljava/lang/String;Ljava/util/Map;)Lorg/json/JSONObject;

    move-result-object v6

    if-nez v6, :cond_5

    .line 172
    iput-boolean v5, v2, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v0, "token \u63a2\u6d4b\u65e0\u54cd\u5e94\uff08\u7f51\u7edc\u5f02\u5e38\u6216\u89e3\u5bc6\u5931\u8d25\uff09"

    .line 173
    iput-object v0, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    :cond_5
    const-string v8, "E_INVALID_TOKEN"

    const-string v9, "code"

    .line 174
    invoke-virtual {v6, v9, p1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v8, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_6

    .line 175
    iput-boolean v5, v2, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v0, "token \u65e0\u6548/\u5df2\u8fc7\u671f"

    .line 176
    iput-object v0, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_1

    .line 178
    :cond_6
    iput-boolean v7, v2, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string v7, "space_used"

    const-wide/16 v8, 0x0

    .line 179
    invoke-virtual {v6, v7, v8, v9}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v10

    const-string v7, "space_size"

    .line 180
    invoke-virtual {v6, v7, v8, v9}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v6

    .line 181
    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    cmp-long v1, v6, v8

    if-lez v1, :cond_7

    .line 182
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-wide/32 v8, 0x100000

    div-long/2addr v10, v8

    invoke-virtual {v1, v10, v11}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v0, "MB/"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    div-long/2addr v6, v8

    invoke-virtual {v1, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v0, "MB"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    goto :goto_3

    :cond_7
    move-object v0, p1

    :goto_3
    invoke-virtual {v12, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto/16 :goto_1

    :catchall_0
    move-exception v0

    .line 186
    :try_start_2
    iput-boolean v5, v2, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 187
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 188
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v5

    if-nez v5, :cond_8

    goto :goto_4

    :cond_8
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, ": "

    invoke-virtual {p1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_4
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto/16 :goto_1

    :catchall_1
    move-exception p1

    .line 191
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    sub-long/2addr v0, v3

    iput-wide v0, v2, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    .line 192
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

    .line 95
    iget-object v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->cred:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->clear()V

    if-eqz p1, :cond_0

    .line 96
    iget-object v0, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->cred:Ljava/util/Map;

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

    .line 102
    iput-object p1, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->credPool:Ljava/util/List;

    const/4 p1, -0x1

    .line 103
    iput p1, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->activeCredIdx:I

    return-void
.end method

.method public setProxy(Ljava/net/Proxy;)V
    .locals 0

    .line 132
    iput-object p1, p0, Lcom/coretools/magnet/line/CilizhaiEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method
