.class public final Lcom/coretools/magnet/cred/TeraboxRegistrar;
.super Ljava/lang/Object;
.source "TeraboxRegistrar.java"

# interfaces
.implements Lcom/coretools/magnet/cred/AccountRegistrar;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;,
        Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;,
        Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;
    }
.end annotation


# static fields
.field private static final ALNUM:Ljava/lang/String; = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

.field private static final CODE:Ljava/util/regex/Pattern;

.field private static final CODE_RETRY:I = 0x14

.field private static final CODE_SLEEP_MS:J = 0xbb8L

.field private static final HEX:[C

.field private static final HEX_UPPER:[C

.field private static final HOME:Ljava/lang/String; = "https://www.terabox.com/"

.field private static final JST:Ljava/util/regex/Pattern;

.field private static final MAIL_RETRY:I = 0x6

.field private static final MAIL_SLEEP_MS:J = 0x7d0L

.field private static final NDUS:Ljava/util/regex/Pattern;

.field private static final ORIGIN:Ljava/lang/String; = "https://www.terabox.com"

.field private static final PASSPORT:Ljava/lang/String; = "https://www.terabox.com/passport"

.field private static final PCF:Ljava/util/regex/Pattern;

.field private static final QS:Ljava/lang/String; = "app_id=250528&web=1&channel=dubox&clienttype=0"

.field private static final REFERER:Ljava/lang/String; = "https://www.terabox.com/"

.field private static final TOKEN_JS:Ljava/lang/String; = "(function(){var p=window.pcftoken||\'\',j=window.jsToken||\'\';var s=(document.documentElement&&document.documentElement.outerHTML)||\'\';var m;if(!p){m=s.match(/\"pcftoken\"\\s*:\\s*\"([^\"]+)\"/);if(m)p=m[1];}if(!j){m=s.match(/window\\.jsToken%20%3D%20a%7D%3Bfn%28%22([^%]+)%22%29/);if(m)j=m[1];}if(!j){m=s.match(/window\\.jsToken\\s*=\\s*a\\};fn\\(\"([^\"]+)\"\\)/);if(m)j=m[1];}return p+\'|\'+j;})()"

.field private static final UA:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"


# instance fields
.field private final ctx:Landroid/content/Context;

.field private final proxy:Ljava/net/Proxy;

.field private final rnd:Ljava/security/SecureRandom;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const-string v0, "\"pcftoken\"\\s*:\\s*\"([^\"]+)\""

    .line 66
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->PCF:Ljava/util/regex/Pattern;

    const-string v0, "window\\.jsToken%20%3D%20a%7D%3Bfn%28%22([^%]+)%22%29"

    .line 68
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->JST:Ljava/util/regex/Pattern;

    const-string v0, "\\b(\\d{4,6})\\b"

    .line 69
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->CODE:Ljava/util/regex/Pattern;

    const-string v0, "ndus=([^;]+)"

    .line 70
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->NDUS:Ljava/util/regex/Pattern;

    const-string v0, "0123456789abcdef"

    .line 83
    invoke-virtual {v0}, Ljava/lang/String;->toCharArray()[C

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->HEX:[C

    const-string v0, "0123456789ABCDEF"

    .line 84
    invoke-virtual {v0}, Ljava/lang/String;->toCharArray()[C

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->HEX_UPPER:[C

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 99
    invoke-direct {p0, v0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;-><init>(Landroid/content/Context;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    const/4 v0, 0x0

    .line 104
    invoke-direct {p0, p1, v0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Ljava/net/Proxy;)V
    .locals 1

    .line 108
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 91
    new-instance v0, Ljava/security/SecureRandom;

    invoke-direct {v0}, Ljava/security/SecureRandom;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->rnd:Ljava/security/SecureRandom;

    .line 109
    iput-object p1, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->ctx:Landroid/content/Context;

    .line 110
    iput-object p2, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method private static appendCookies(Ljava/net/HttpURLConnection;Ljava/lang/StringBuilder;)V
    .locals 3

    .line 656
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getHeaderFields()Ljava/util/Map;

    move-result-object p0

    .line 657
    invoke-interface {p0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :cond_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-eqz v0, :cond_3

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/util/Map$Entry;

    .line 658
    invoke-interface {v0}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v1

    if-eqz v1, :cond_0

    invoke-interface {v0}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    const-string v2, "Set-Cookie"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_0

    .line 659
    invoke-interface {v0}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    if-nez v1, :cond_1

    goto :goto_0

    .line 661
    :cond_1
    invoke-virtual {p1}, Ljava/lang/StringBuilder;->length()I

    move-result v2

    if-lez v2, :cond_2

    const-string v2, "; "

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 662
    :cond_2
    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_0

    :cond_3
    return-void
.end method

.method private static decryptAes(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 364
    invoke-static {p0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->urlsafeToStd(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 365
    invoke-static {p1}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->urlsafeToStd(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x0

    const/16 v1, 0x10

    .line 366
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    sget-object v3, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v2, v3}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v2

    .line 367
    sget-object v3, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v3}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    new-array v3, v1, [B

    .line 369
    array-length v4, p1

    invoke-static {v1, v4}, Ljava/lang/Math;->min(II)I

    move-result v4

    invoke-static {p1, v0, v3, v0, v4}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 370
    invoke-virtual {p0, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->padB64(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    const/4 p1, 0x2

    invoke-static {p0, p1}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object p0

    const-string v4, "AES/CBC/NoPadding"

    .line 372
    invoke-static {v4}, Ljavax/crypto/Cipher;->getInstance(Ljava/lang/String;)Ljavax/crypto/Cipher;

    move-result-object v4

    .line 373
    new-instance v5, Ljavax/crypto/spec/SecretKeySpec;

    const-string v6, "AES"

    invoke-direct {v5, v3, v6}, Ljavax/crypto/spec/SecretKeySpec;-><init>([BLjava/lang/String;)V

    new-instance v3, Ljavax/crypto/spec/IvParameterSpec;

    invoke-direct {v3, v2}, Ljavax/crypto/spec/IvParameterSpec;-><init>([B)V

    invoke-virtual {v4, p1, v5, v3}, Ljavax/crypto/Cipher;->init(ILjava/security/Key;Ljava/security/spec/AlgorithmParameterSpec;)V

    .line 374
    invoke-virtual {v4, p0}, Ljavax/crypto/Cipher;->doFinal([B)[B

    move-result-object p0

    .line 376
    array-length p1, p0

    const/4 v2, 0x1

    sub-int/2addr p1, v2

    aget-byte p1, p0, p1

    and-int/lit16 p1, p1, 0xff

    if-lt p1, v2, :cond_0

    if-gt p1, v1, :cond_0

    .line 377
    array-length v1, p0

    if-gt p1, v1, :cond_0

    .line 378
    array-length v1, p0

    sub-int/2addr v1, p1

    new-array p1, v1, [B

    .line 379
    invoke-static {p0, v0, p1, v0, v1}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    move-object p0, p1

    .line 382
    :cond_0
    new-instance p1, Ljava/lang/String;

    sget-object v0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {p1, p0, v0}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    return-object p1
.end method

.method private static encryptRsa(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 391
    invoke-static {p1}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->pemToDer(Ljava/lang/String;)[B

    move-result-object p1

    .line 392
    invoke-static {p1}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->parseRsaPublicKey([B)[Ljava/math/BigInteger;

    move-result-object p1

    const-string v0, "RSA"

    .line 393
    invoke-static {v0}, Ljava/security/KeyFactory;->getInstance(Ljava/lang/String;)Ljava/security/KeyFactory;

    move-result-object v0

    .line 394
    new-instance v1, Ljava/security/spec/RSAPublicKeySpec;

    const/4 v2, 0x0

    aget-object v2, p1, v2

    const/4 v3, 0x1

    aget-object p1, p1, v3

    invoke-direct {v1, v2, p1}, Ljava/security/spec/RSAPublicKeySpec;-><init>(Ljava/math/BigInteger;Ljava/math/BigInteger;)V

    invoke-virtual {v0, v1}, Ljava/security/KeyFactory;->generatePublic(Ljava/security/spec/KeySpec;)Ljava/security/PublicKey;

    move-result-object p1

    .line 396
    invoke-static {p0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->md5Hex(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 397
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0xa

    if-ge v1, v2, :cond_0

    const-string v1, "0"

    goto :goto_0

    :cond_0
    const-string v1, ""

    :goto_0
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const-string v0, "RSA/ECB/PKCS1Padding"

    .line 399
    invoke-static {v0}, Ljavax/crypto/Cipher;->getInstance(Ljava/lang/String;)Ljavax/crypto/Cipher;

    move-result-object v0

    .line 400
    invoke-virtual {v0, v3, p1}, Ljavax/crypto/Cipher;->init(ILjava/security/Key;)V

    .line 401
    sget-object p1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, p1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    invoke-virtual {v0, p0}, Ljavax/crypto/Cipher;->doFinal([B)[B

    move-result-object p0

    const/4 p1, 0x2

    .line 402
    invoke-static {p0, p1}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object p0

    const/16 p1, 0x2b

    const/16 v0, 0x2d

    .line 403
    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    const/16 p1, 0x2f

    const/16 v0, 0x5f

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private getCode(Ljava/lang/String;)Ljava/lang/String;
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/4 v0, 0x0

    move v1, v0

    :goto_0
    const/16 v2, 0x14

    const-string v3, ""

    if-ge v1, v2, :cond_1

    .line 322
    :try_start_0
    new-instance v9, Ljava/util/LinkedHashMap;

    invoke-direct {v9}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v2, "Authorization"

    .line 323
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Bearer "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-interface {v9, v2, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 324
    new-instance v5, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;

    const/4 v2, 0x0

    invoke-direct {v5, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/TeraboxRegistrar$1;)V

    const-string v6, "GET"

    const-string v7, "https://api.mail.tm/messages"

    const/4 v8, 0x0

    const/4 v10, 0x0

    move-object v4, p0

    invoke-direct/range {v4 .. v10}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->request(Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;Z)Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;

    move-result-object v2

    .line 325
    new-instance v4, Lorg/json/JSONObject;

    iget-object v2, v2, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;->body:Ljava/lang/String;

    invoke-direct {v4, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v2, "hydra:member"

    invoke-virtual {v4, v2}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v2

    if-eqz v2, :cond_0

    .line 326
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v4

    if-lez v4, :cond_0

    .line 327
    invoke-virtual {v2, v0}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    const-string v4, "subject"

    invoke-virtual {v2, v4, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 328
    sget-object v3, Lcom/coretools/magnet/cred/TeraboxRegistrar;->CODE:Ljava/util/regex/Pattern;

    invoke-static {v3, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->regex(Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 329
    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v3, :cond_0

    return-object v2

    :catchall_0
    :cond_0
    const-wide/16 v2, 0xbb8

    .line 333
    invoke-static {v2, v3}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->sleep(J)V

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_1
    return-object v3
.end method

.method private static md5Hex(Ljava/lang/String;)Ljava/lang/String;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "MD5"

    .line 462
    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    .line 463
    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->toHex([B)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private newMailTm()Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;
    .locals 23
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v7, p0

    const-string v0, "euploading.com"

    const/4 v8, 0x0

    move-object v9, v0

    move v10, v8

    :goto_0
    const-wide/16 v11, 0x7d0

    const/4 v13, 0x0

    const/4 v14, 0x6

    if-ge v10, v14, :cond_1

    .line 267
    :try_start_0
    new-instance v1, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;

    invoke-direct {v1, v13}, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/TeraboxRegistrar$1;)V

    const-string v2, "GET"

    const-string v3, "https://api.mail.tm/domains"

    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x0

    move-object/from16 v0, p0

    invoke-direct/range {v0 .. v6}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->request(Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;Z)Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;

    move-result-object v0

    .line 268
    new-instance v1, Lorg/json/JSONObject;

    iget-object v0, v0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;->body:Ljava/lang/String;

    invoke-direct {v1, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v0, "hydra:member"

    invoke-virtual {v1, v0}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 269
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1

    if-lez v1, :cond_0

    .line 270
    invoke-virtual {v0, v8}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "domain"

    invoke-virtual {v0, v1, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    .line 271
    invoke-virtual {v9}, Ljava/lang/String;->isEmpty()Z

    move-result v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v0, :cond_0

    goto :goto_1

    .line 275
    :catchall_0
    :cond_0
    invoke-static {v11, v12}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->sleep(J)V

    add-int/lit8 v10, v10, 0x1

    goto :goto_0

    .line 278
    :cond_1
    :goto_1
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "reg"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v1, 0x8

    invoke-direct {v7, v1}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->randomDigits(I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 279
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, "@"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v9

    .line 280
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "Aa1"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v1, 0x9

    invoke-direct {v7, v1}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->randomAlnum(I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "!"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    move v15, v8

    :goto_2
    const-string v6, "application/json"

    const-string v5, "Content-Type"

    const-string v4, "password"

    const-string v3, "address"

    if-ge v15, v14, :cond_4

    .line 286
    :try_start_1
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    .line 287
    invoke-virtual {v0, v3, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 288
    invoke-virtual {v0, v4, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 289
    new-instance v2, Ljava/util/LinkedHashMap;

    invoke-direct {v2}, Ljava/util/LinkedHashMap;-><init>()V

    .line 290
    invoke-interface {v2, v5, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 291
    new-instance v1, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;

    invoke-direct {v1, v13}, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/TeraboxRegistrar$1;)V

    const-string v16, "POST"

    const-string v17, "https://api.mail.tm/accounts"

    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v18

    const/16 v19, 0x0

    move-object/from16 v0, p0

    move-object/from16 v20, v2

    move-object/from16 v2, v16

    move-object v8, v3

    move-object/from16 v3, v17

    move-object v13, v4

    move-object/from16 v4, v18

    move-object/from16 v21, v5

    move-object/from16 v5, v20

    move-object/from16 v22, v6

    move/from16 v6, v19

    invoke-direct/range {v0 .. v6}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->request(Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;Z)Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;

    move-result-object v0

    .line 292
    iget v1, v0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;->code:I

    const/16 v2, 0xc8

    if-eq v1, v2, :cond_2

    iget v0, v0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;->code:I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    const/16 v1, 0xc9

    if-ne v0, v1, :cond_3

    :cond_2
    const/4 v0, 0x1

    goto :goto_3

    .line 295
    :catchall_1
    :cond_3
    invoke-static {v11, v12}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->sleep(J)V

    add-int/lit8 v15, v15, 0x1

    const/4 v8, 0x0

    const/4 v13, 0x0

    goto :goto_2

    :cond_4
    move-object v8, v3

    move-object v13, v4

    move-object/from16 v21, v5

    move-object/from16 v22, v6

    const/4 v0, 0x0

    :goto_3
    if-eqz v0, :cond_8

    const-string v15, ""

    move-object/from16 v16, v15

    const/4 v6, 0x0

    :goto_4
    if-ge v6, v14, :cond_6

    .line 303
    :try_start_2
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    .line 304
    invoke-virtual {v0, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 305
    invoke-virtual {v0, v13, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 306
    new-instance v5, Ljava/util/LinkedHashMap;

    invoke-direct {v5}, Ljava/util/LinkedHashMap;-><init>()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_4

    move-object/from16 v3, v21

    move-object/from16 v4, v22

    .line 307
    :try_start_3
    invoke-interface {v5, v3, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 308
    new-instance v1, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_3

    const/4 v2, 0x0

    :try_start_4
    invoke-direct {v1, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/TeraboxRegistrar$1;)V

    const-string v17, "POST"

    const-string v18, "https://api.mail.tm/token"

    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v19
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    const/16 v20, 0x0

    move-object/from16 v0, p0

    move-object/from16 v21, v2

    move-object/from16 v2, v17

    move-object/from16 v17, v3

    move-object/from16 v3, v18

    move-object/from16 v18, v4

    move-object/from16 v4, v19

    move/from16 v19, v6

    move/from16 v6, v20

    :try_start_5
    invoke-direct/range {v0 .. v6}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->request(Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;Z)Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;

    move-result-object v0

    .line 309
    new-instance v1, Lorg/json/JSONObject;

    iget-object v0, v0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;->body:Ljava/lang/String;

    invoke-direct {v1, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v0, "token"

    invoke-virtual {v1, v0, v15}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v16

    .line 310
    invoke-virtual/range {v16 .. v16}, Ljava/lang/String;->isEmpty()Z

    move-result v0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_5

    if-nez v0, :cond_5

    goto :goto_7

    :catchall_2
    move-object/from16 v21, v2

    move-object/from16 v17, v3

    move-object/from16 v18, v4

    move/from16 v19, v6

    goto :goto_6

    :catchall_3
    move-object/from16 v17, v3

    move-object/from16 v18, v4

    move/from16 v19, v6

    goto :goto_5

    :catchall_4
    move/from16 v19, v6

    move-object/from16 v17, v21

    move-object/from16 v18, v22

    :goto_5
    const/16 v21, 0x0

    .line 313
    :catchall_5
    :cond_5
    :goto_6
    invoke-static {v11, v12}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->sleep(J)V

    add-int/lit8 v6, v19, 0x1

    move-object/from16 v21, v17

    move-object/from16 v22, v18

    goto :goto_4

    :cond_6
    :goto_7
    move-object/from16 v0, v16

    .line 315
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_7

    .line 316
    new-instance v1, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;

    invoke-direct {v1, v9, v10, v0}, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-object v1

    .line 315
    :cond_7
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "mail.tm token\u5931\u8d25 "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 297
    :cond_8
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "mail.tm\u5efa\u53f7\u5931\u8d25 "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static padB64(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    .line 349
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/4 v1, 0x4

    rem-int/2addr v0, v1

    if-nez v0, :cond_0

    return-object p0

    .line 351
    :cond_0
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, p0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    :goto_0
    if-ge v0, v1, :cond_1

    const/16 p0, 0x3d

    .line 352
    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 353
    :cond_1
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static parseRsaPublicKey([B)[Ljava/math/BigInteger;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 425
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    const/4 v1, 0x0

    .line 426
    array-length v2, p0

    invoke-static {p0, v1, v2, v0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->walk([BIILjava/util/List;)V

    .line 427
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result p0

    const/4 v1, 0x2

    if-lt p0, v1, :cond_0

    .line 428
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result p0

    sub-int/2addr p0, v1

    invoke-interface {v0, p0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/math/BigInteger;

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v1

    add-int/lit8 v1, v1, -0x1

    invoke-interface {v0, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/math/BigInteger;

    filled-new-array {p0, v0}, [Ljava/math/BigInteger;

    move-result-object p0

    return-object p0

    .line 427
    :cond_0
    new-instance p0, Ljava/lang/Exception;

    const-string v0, "RSA\u516c\u94a5\u89e3\u6790\u5931\u8d25(INTEGER\u4e0d\u8db3)"

    invoke-direct {p0, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static passport(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 510
    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->passportUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    const-string v0, "POST"

    invoke-static {}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->passportHeadersJson()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, p2, v0, p3, v1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsFetch(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_1

    .line 511
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result p2

    if-eqz p2, :cond_1

    const-string p2, "ERR:"

    invoke-virtual {p0, p2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p2

    if-eqz p2, :cond_0

    goto :goto_0

    :cond_0
    return-object p0

    .line 512
    :cond_1
    :goto_0
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string v0, "terabox\u9875\u9762fetch\u5931\u8d25 "

    invoke-direct {p3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, " "

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-nez p0, :cond_2

    const-string p0, ""

    :cond_2
    invoke-virtual {p3, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {p2, p0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2
.end method

.method private static passportHeadersJson()Ljava/lang/String;
    .locals 1

    const-string v0, "{\'Content-Type\':\'application/x-www-form-urlencoded\',\'X-Requested-With\':\'XMLHttpRequest\'}"

    return-object v0
.end method

.method private static passportUrl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 499
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "https://www.terabox.com/passport/"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p0, "?app_id=250528&web=1&channel=dubox&clienttype=0&jsToken="

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static pemToDer(Ljava/lang/String;)[B
    .locals 5

    .line 408
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\\r?\\n"

    .line 409
    invoke-virtual {p0, v1}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p0

    array-length v1, p0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_1

    aget-object v3, p0, v2

    .line 410
    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    const-string v4, "-----"

    .line 411
    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_0

    goto :goto_1

    .line 412
    :cond_0
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :goto_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 414
    :cond_1
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->padB64(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    const/4 v0, 0x2

    invoke-static {p0, v0}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object p0

    return-object p0
.end method

.method private static quote(Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    .line 480
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    .line 481
    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    .line 482
    array-length v1, p0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_5

    aget-byte v3, p0, v2

    and-int/lit16 v3, v3, 0xff

    const/16 v4, 0x41

    if-lt v3, v4, :cond_0

    const/16 v4, 0x5a

    if-le v3, v4, :cond_4

    :cond_0
    const/16 v4, 0x61

    if-lt v3, v4, :cond_1

    const/16 v4, 0x7a

    if-le v3, v4, :cond_4

    :cond_1
    const/16 v4, 0x30

    if-lt v3, v4, :cond_2

    const/16 v4, 0x39

    if-le v3, v4, :cond_4

    :cond_2
    const/16 v4, 0x2d

    if-eq v3, v4, :cond_4

    const/16 v4, 0x5f

    if-eq v3, v4, :cond_4

    const/16 v4, 0x2e

    if-eq v3, v4, :cond_4

    const/16 v4, 0x7e

    if-ne v3, v4, :cond_3

    goto :goto_1

    :cond_3
    const/16 v4, 0x25

    .line 488
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    sget-object v4, Lcom/coretools/magnet/cred/TeraboxRegistrar;->HEX_UPPER:[C

    shr-int/lit8 v5, v3, 0x4

    aget-char v5, v4, v5

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    and-int/lit8 v3, v3, 0xf

    aget-char v3, v4, v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    goto :goto_2

    :cond_4
    :goto_1
    int-to-char v3, v3

    .line 486
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    :goto_2
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 491
    :cond_5
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private randomAlnum(I)Ljava/lang/String;
    .locals 4

    .line 529
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v1, 0x0

    :goto_0
    if-ge v1, p1, :cond_0

    .line 530
    iget-object v2, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->rnd:Ljava/security/SecureRandom;

    const/16 v3, 0x3e

    invoke-virtual {v2, v3}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v2

    const-string v3, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

    invoke-virtual {v3, v2}, Ljava/lang/String;->charAt(I)C

    move-result v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 531
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private randomDigits(I)Ljava/lang/String;
    .locals 4

    .line 523
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v1, 0x0

    :goto_0
    if-ge v1, p1, :cond_0

    .line 524
    iget-object v2, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar;->rnd:Ljava/security/SecureRandom;

    const/16 v3, 0xa

    invoke-virtual {v2, v3}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v2

    add-int/lit8 v2, v2, 0x30

    int-to-char v2, v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 525
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private static read(Ljava/io/InputStream;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    .line 670
    :cond_0
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v1, 0x2000

    new-array v1, v1, [B

    .line 673
    :goto_0
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    if-eq v2, v3, :cond_1

    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 674
    :cond_1
    new-instance p0, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v0

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {p0, v0, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    return-object p0
.end method

.method private static regex(Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    const-string v0, ""

    if-nez p1, :cond_0

    move-object p1, v0

    .line 518
    :cond_0
    invoke-virtual {p0, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p0

    .line 519
    invoke-virtual {p0}, Ljava/util/regex/Matcher;->find()Z

    move-result p1

    if-eqz p1, :cond_1

    const/4 p1, 0x1

    invoke-virtual {p0, p1}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v0

    :cond_1
    return-object v0
.end method

.method private request(Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;Z)Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;
    .locals 15
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;Z)",
            "Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object v1, p0

    const-string v0, "Content-Type"

    .line 595
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const/4 v3, 0x0

    move-object/from16 v4, p2

    move-object/from16 v5, p3

    move-object/from16 v6, p4

    move v7, v3

    .line 598
    :goto_0
    iget-object v8, v1, Lcom/coretools/magnet/cred/TeraboxRegistrar;->proxy:Ljava/net/Proxy;

    if-nez v8, :cond_0

    .line 599
    new-instance v8, Ljava/net/URL;

    invoke-direct {v8, v5}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v8}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v8

    goto :goto_1

    .line 600
    :cond_0
    new-instance v8, Ljava/net/URL;

    invoke-direct {v8, v5}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    iget-object v9, v1, Lcom/coretools/magnet/cred/TeraboxRegistrar;->proxy:Ljava/net/Proxy;

    invoke-virtual {v8, v9}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object v8

    :goto_1
    check-cast v8, Ljava/net/HttpURLConnection;

    .line 602
    :try_start_0
    invoke-virtual {v8, v4}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 603
    invoke-virtual {v8, v3}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const/16 v4, 0x4e20

    .line 604
    invoke-virtual {v8, v4}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v4, 0x7530

    .line 605
    invoke-virtual {v8, v4}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const-string v4, "User-Agent"

    const-string v9, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

    .line 606
    invoke-virtual {v8, v4, v9}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    if-eqz p5, :cond_1

    .line 608
    invoke-interface/range {p5 .. p5}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v4

    invoke-interface {v4}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v4

    :goto_2
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v9

    if-eqz v9, :cond_1

    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Ljava/util/Map$Entry;

    .line 609
    invoke-interface {v9}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v10

    check-cast v10, Ljava/lang/String;

    invoke-interface {v9}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Ljava/lang/String;

    invoke-virtual {v8, v10, v9}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    goto :goto_2

    .line 612
    :cond_1
    invoke-virtual/range {p1 .. p1}, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;->cookieHeader()Ljava/lang/String;

    move-result-object v4

    .line 613
    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v9

    if-nez v9, :cond_2

    const-string v9, "Cookie"

    invoke-virtual {v8, v9, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    :cond_2
    const/4 v4, 0x1

    if-eqz v6, :cond_4

    .line 616
    invoke-virtual {v8, v4}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    .line 617
    invoke-virtual {v8, v0}, Ljava/net/HttpURLConnection;->getRequestProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    if-nez v9, :cond_3

    const-string v9, "application/x-www-form-urlencoded"

    .line 618
    invoke-virtual {v8, v0, v9}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 620
    :cond_3
    invoke-virtual {v8}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v9

    .line 621
    sget-object v10, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v6, v10}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v6

    .line 622
    invoke-virtual {v9, v6}, Ljava/io/OutputStream;->write([B)V

    .line 623
    invoke-virtual {v9}, Ljava/io/OutputStream;->flush()V

    .line 624
    invoke-virtual {v9}, Ljava/io/OutputStream;->close()V

    .line 627
    :cond_4
    invoke-virtual {v8}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v6

    move-object/from16 v9, p1

    .line 628
    invoke-virtual {v9, v8}, Lcom/coretools/magnet/cred/TeraboxRegistrar$Session;->collect(Ljava/net/HttpURLConnection;)V

    .line 629
    invoke-static {v8, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->appendCookies(Ljava/net/HttpURLConnection;Ljava/lang/StringBuilder;)V

    const/16 v10, 0x12f

    const/16 v11, 0x12e

    const/16 v12, 0x12d

    if-eq v6, v12, :cond_6

    if-eq v6, v11, :cond_6

    if-eq v6, v10, :cond_6

    const/16 v13, 0x133

    if-eq v6, v13, :cond_6

    const/16 v13, 0x134

    if-ne v6, v13, :cond_5

    goto :goto_3

    :cond_5
    move v4, v3

    :cond_6
    :goto_3
    if-eqz p6, :cond_b

    const/4 v13, 0x5

    if-ge v7, v13, :cond_b

    if-nez v4, :cond_7

    goto :goto_6

    :cond_7
    const-string v4, "Location"

    .line 638
    invoke-virtual {v8, v4}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    if-nez v4, :cond_8

    .line 639
    new-instance v0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;

    const-string v3, ""

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v0, v6, v3, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;-><init>(ILjava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 650
    invoke-virtual {v8}, Ljava/net/HttpURLConnection;->disconnect()V

    return-object v0

    .line 640
    :cond_8
    :try_start_1
    new-instance v13, Ljava/net/URL;

    new-instance v14, Ljava/net/URL;

    invoke-direct {v14, v5}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-direct {v13, v14, v4}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    invoke-virtual {v13}, Ljava/net/URL;->toString()Ljava/lang/String;

    move-result-object v5

    if-eq v6, v10, :cond_a

    if-eq v6, v12, :cond_a

    if-ne v6, v11, :cond_9

    goto :goto_4

    :cond_9
    const-string v4, "POST"

    move-object/from16 v6, p4

    goto :goto_5

    :cond_a
    :goto_4
    const-string v4, "GET"
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    const/4 v6, 0x0

    :goto_5
    add-int/lit8 v7, v7, 0x1

    .line 650
    invoke-virtual {v8}, Ljava/net/HttpURLConnection;->disconnect()V

    goto/16 :goto_0

    :cond_b
    :goto_6
    const/16 v0, 0xc8

    if-lt v6, v0, :cond_c

    const/16 v0, 0x190

    if-ge v6, v0, :cond_c

    .line 633
    :try_start_2
    invoke-virtual {v8}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v0

    goto :goto_7

    :cond_c
    invoke-virtual {v8}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object v0

    .line 634
    :goto_7
    invoke-static {v0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->read(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object v0

    .line 635
    new-instance v3, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v3, v6, v0, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;-><init>(ILjava/lang/String;Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 650
    invoke-virtual {v8}, Ljava/net/HttpURLConnection;->disconnect()V

    return-object v3

    :catchall_0
    move-exception v0

    invoke-virtual {v8}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 651
    throw v0
.end method

.method private static sleep(J)V
    .locals 0

    .line 536
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 538
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    :goto_0
    return-void
.end method

.method private static toHex([B)Ljava/lang/String;
    .locals 6

    .line 467
    new-instance v0, Ljava/lang/StringBuilder;

    array-length v1, p0

    mul-int/lit8 v1, v1, 0x2

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 468
    array-length v1, p0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_0

    aget-byte v3, p0, v2

    .line 469
    sget-object v4, Lcom/coretools/magnet/cred/TeraboxRegistrar;->HEX:[C

    shr-int/lit8 v5, v3, 0x4

    and-int/lit8 v5, v5, 0xf

    aget-char v5, v4, v5

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    and-int/lit8 v3, v3, 0xf

    aget-char v3, v4, v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 471
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static urlsafeToStd(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const/16 v0, 0x2d

    const/16 v1, 0x2b

    .line 344
    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    const/16 v0, 0x5f

    const/16 v1, 0x2f

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static walk([BIILjava/util/List;)V
    .locals 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([BII",
            "Ljava/util/List<",
            "Ljava/math/BigInteger;",
            ">;)V"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    :goto_0
    if-ge p1, p2, :cond_7

    add-int/lit8 v0, p1, 0x1

    .line 434
    aget-byte p1, p0, p1

    and-int/lit16 p1, p1, 0xff

    add-int/lit8 v1, v0, 0x1

    .line 435
    aget-byte v0, p0, v0

    and-int/lit16 v0, v0, 0xff

    and-int/lit16 v2, v0, 0x80

    const/4 v3, 0x0

    if-nez v2, :cond_0

    goto :goto_2

    :cond_0
    and-int/lit8 v0, v0, 0x7f

    if-eqz v0, :cond_6

    const/4 v2, 0x4

    if-gt v0, v2, :cond_6

    move v2, v1

    move v1, v3

    move v4, v1

    :goto_1
    if-ge v4, v0, :cond_1

    shl-int/lit8 v1, v1, 0x8

    add-int/lit8 v5, v2, 0x1

    .line 443
    aget-byte v2, p0, v2

    and-int/lit16 v2, v2, 0xff

    or-int/2addr v1, v2

    add-int/lit8 v4, v4, 0x1

    move v2, v5

    goto :goto_1

    :cond_1
    move v0, v1

    move v1, v2

    :goto_2
    add-int v2, v1, v0

    if-gt v2, p2, :cond_5

    const/4 v4, 0x2

    if-ne p1, v4, :cond_2

    .line 449
    new-array p1, v0, [B

    .line 450
    invoke-static {p0, v1, p1, v3, v0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 451
    new-instance v0, Ljava/math/BigInteger;

    invoke-direct {v0, p1}, Ljava/math/BigInteger;-><init>([B)V

    invoke-interface {p3, v0}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_3

    :cond_2
    const/4 v0, 0x3

    if-ne p1, v0, :cond_3

    add-int/lit8 v1, v1, 0x1

    .line 453
    invoke-static {p0, v1, v2, p3}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->walk([BIILjava/util/List;)V

    goto :goto_3

    :cond_3
    and-int/lit8 p1, p1, 0x20

    if-eqz p1, :cond_4

    .line 455
    invoke-static {p0, v1, v2, p3}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->walk([BIILjava/util/List;)V

    :cond_4
    :goto_3
    move p1, v2

    goto :goto_0

    .line 447
    :cond_5
    new-instance p0, Ljava/lang/Exception;

    const-string p1, "DER\u8d8a\u754c"

    invoke-direct {p0, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p0

    .line 441
    :cond_6
    new-instance p0, Ljava/lang/Exception;

    const-string p1, "DER\u957f\u5ea6\u975e\u6cd5"

    invoke-direct {p0, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p0

    :cond_7
    return-void
.end method


# virtual methods
.method public line()Ljava/lang/String;
    .locals 1

    const-string v0, "terabox"

    return-object v0
.end method

.method public register()Ljava/util/Map;
    .locals 27
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v1, p0

    const-string v0, "&token="

    const-string v2, "data"

    const-string v3, "https://www.terabox.com/"

    const-string v4, "&psign=0"

    const-string v5, "client=web&pass_version=2.8&lang=en&clientfrom=h5&pcftoken="

    const-string v6, "CoreTools"

    const-string v7, "ndus"

    const-string v8, "code"

    const-string v9, "terabox\u9996\u9875\u52a0\u8f7d\u5931\u8d25 "

    .line 120
    iget-object v10, v1, Lcom/coretools/magnet/cred/TeraboxRegistrar;->ctx:Landroid/content/Context;

    if-eqz v10, :cond_1a

    .line 123
    invoke-virtual {v10}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v10

    if-eqz v10, :cond_0

    iget-object v10, v1, Lcom/coretools/magnet/cred/TeraboxRegistrar;->ctx:Landroid/content/Context;

    invoke-virtual {v10}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v10

    goto :goto_0

    :cond_0
    iget-object v10, v1, Lcom/coretools/magnet/cred/TeraboxRegistrar;->ctx:Landroid/content/Context;

    .line 125
    :goto_0
    new-instance v11, Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-direct {v11, v10}, Lcom/coretools/magnet/cred/WebRegistrarHost;-><init>(Landroid/content/Context;)V

    .line 127
    :try_start_0
    iget-object v10, v1, Lcom/coretools/magnet/cred/TeraboxRegistrar;->proxy:Ljava/net/Proxy;

    invoke-virtual {v11, v10}, Lcom/coretools/magnet/cred/WebRegistrarHost;->setProxy(Ljava/net/Proxy;)V

    .line 128
    invoke-virtual {v11, v3, v7}, Lcom/coretools/magnet/cred/WebRegistrarHost;->clearCookie(Ljava/lang/String;Ljava/lang/String;)V

    # 29.23: 只清 ndus 不够——百度设备 cookie（BAIDUID/BIDUPSID 等）还在时，
    # sendcode 返回 code=24 "today register suc before"（设备/浏览器今日已注册）。
    # 报告成功流程每次用全新 Chromium context（空 cookie）；这里同样清空 WebView 全部 cookie 再加载首页重新取 pcftoken/jsToken。
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;
    move-result-object v25
    const/16 v26, 0x0
    invoke-virtual/range {v25 .. v26}, Landroid/webkit/CookieManager;->removeAllCookies(Landroid/webkit/ValueCallback;)V

    .line 129
    invoke-virtual {v11, v3}, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadUrl(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_19

    .line 134
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v9
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    const-wide/16 v12, 0x3a98

    add-long/2addr v9, v12

    const-string v3, ""

    move-object v12, v3

    move-object v13, v12

    .line 135
    :goto_1
    :try_start_1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v14
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    cmp-long v14, v14, v9

    const-string v15, "(function(){var p=window.pcftoken||\'\',j=window.jsToken||\'\';var s=(document.documentElement&&document.documentElement.outerHTML)||\'\';var m;if(!p){m=s.match(/\"pcftoken\"\\s*:\\s*\"([^\"]+)\"/);if(m)p=m[1];}if(!j){m=s.match(/window\\.jsToken%20%3D%20a%7D%3Bfn%28%22([^%]+)%22%29/);if(m)j=m[1];}if(!j){m=s.match(/window\\.jsToken\\s*=\\s*a\\};fn\\(\"([^\"]+)\"\\)/);if(m)j=m[1];}return p+\'|\'+j;})()"

    move-wide/from16 v16, v9

    const/4 v9, 0x0

    const/16 v10, 0x7c

    if-gez v14, :cond_3

    .line 136
    :try_start_2
    invoke-virtual {v11, v15}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsEval(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v14

    if-eqz v14, :cond_1

    .line 137
    invoke-virtual {v14, v10}, Ljava/lang/String;->indexOf(I)I

    move-result v18

    if-ltz v18, :cond_1

    .line 138
    invoke-virtual {v14, v10}, Ljava/lang/String;->indexOf(I)I

    move-result v12

    .line 139
    invoke-virtual {v14, v9, v12}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v13

    add-int/lit8 v12, v12, 0x1

    .line 140
    invoke-virtual {v14, v12}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v12

    move-object/from16 v24, v13

    move-object v13, v12

    move-object/from16 v12, v24

    .line 142
    :cond_1
    invoke-virtual {v12}, Ljava/lang/String;->isEmpty()Z

    move-result v14

    if-nez v14, :cond_2

    invoke-virtual {v13}, Ljava/lang/String;->isEmpty()Z

    move-result v14

    if-nez v14, :cond_2

    goto :goto_2

    :cond_2
    const-wide/16 v9, 0x1f4

    .line 143
    invoke-static {v9, v10}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->sleep(J)V

    move-wide/from16 v9, v16

    goto :goto_1

    .line 145
    :cond_3
    :goto_2
    invoke-virtual {v12}, Ljava/lang/String;->isEmpty()Z

    move-result v14
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    const-string v9, " "

    const/16 v17, 0x1

    if-nez v14, :cond_16

    :try_start_3
    invoke-virtual {v13}, Ljava/lang/String;->isEmpty()Z

    move-result v14

    if-eqz v14, :cond_4

    goto/16 :goto_8

    :cond_4
    const-string v14, "[terabox] \u6d4f\u89c8\u5668\u4f1a\u8bdd\u5c31\u7eea\uff0c\u5f00\u59cb\u6ce8\u518c"

    .line 150
    invoke-static {v6, v14}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 151
    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->newMailTm()Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;

    move-result-object v14

    .line 154
    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v10, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v10, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v10, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v10}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    move-object/from16 v19, v9

    const-string v9, "getpubkey"

    .line 155
    invoke-static {v11, v9, v13, v10}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->passport(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    .line 156
    new-instance v10, Lorg/json/JSONObject;

    invoke-direct {v10, v9}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    move-object/from16 v16, v9

    const/4 v9, -0x1

    .line 157
    invoke-virtual {v10, v8, v9}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v20

    if-nez v20, :cond_15

    .line 158
    invoke-virtual {v10, v2}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v10

    if-nez v10, :cond_5

    move-object v9, v3

    goto :goto_3

    :cond_5
    const-string v9, "pp1"

    .line 159
    invoke-virtual {v10, v9, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    :goto_3
    if-nez v10, :cond_6

    move-object v10, v3

    move-object/from16 v21, v15

    goto :goto_4

    :cond_6
    move-object/from16 v21, v15

    const-string v15, "pp2"

    .line 160
    invoke-virtual {v10, v15, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 161
    :goto_4
    invoke-virtual {v9}, Ljava/lang/String;->isEmpty()Z

    move-result v15

    if-nez v15, :cond_14

    invoke-virtual {v10}, Ljava/lang/String;->isEmpty()Z

    move-result v15

    if-nez v15, :cond_14

    .line 164
    new-instance v15, Ljava/lang/StringBuilder;

    invoke-direct {v15}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v15, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-object/from16 v22, v2

    const-string v2, "&reg_source=home&email="

    invoke-virtual {v15, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v2, v14, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;->email:Ljava/lang/String;

    .line 165
    invoke-static {v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v15, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "&op_type=1&koltype=0&g_identity=&first_referer=&psign=0"

    invoke-virtual {v15, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const-string v15, "register_v4/sendcode"

    .line 167
    invoke-static {v11, v15, v13, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->passport(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 168
    new-instance v15, Lorg/json/JSONObject;

    invoke-direct {v15, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    move-object/from16 v16, v2

    const-string v2, "token"

    .line 169
    invoke-virtual {v15, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    move-object/from16 v23, v3

    const/4 v3, -0x1

    .line 170
    invoke-virtual {v15, v8, v3}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v15

    if-nez v15, :cond_13

    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_13

    const-string v3, "[terabox] sendcode \u6210\u529f\uff0c\u7b49\u5f85\u90ae\u7bb1\u9a8c\u8bc1\u7801"

    .line 174
    invoke-static {v6, v3}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 177
    iget-object v3, v14, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;->token:Ljava/lang/String;

    invoke-direct {v1, v3}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->getCode(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 178
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v15

    if-nez v15, :cond_12

    .line 181
    new-instance v15, Ljava/lang/StringBuilder;

    invoke-direct {v15}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v15, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "&g_identity=&skip_code=0&support_unify=1&code="

    invoke-virtual {v15, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v3, "register_v4/verify"

    .line 183
    invoke-static {v11, v3, v13, v1}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->passport(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 184
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3, v1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const/4 v15, -0x1

    .line 185
    invoke-virtual {v3, v8, v15}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v3

    if-nez v3, :cond_11

    const-string v1, "[terabox] verify \u6210\u529f\uff0c\u5b8c\u6210\u6ce8\u518c"

    .line 187
    invoke-static {v6, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 190
    invoke-static {v9, v10}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->decryptAes(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 191
    iget-object v3, v14, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;->password:Ljava/lang/String;

    invoke-static {v3, v1}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->encryptRsa(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 192
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, "&pwd="

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 193
    invoke-static {v1}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "register_v4/finish"

    .line 194
    invoke-static {v11, v1, v13, v0}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->passport(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 195
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const/4 v2, -0x1

    .line 196
    invoke-virtual {v1, v8, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v3

    if-nez v3, :cond_10

    const-wide/16 v1, 0x12c

    .line 201
    invoke-static {v1, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->sleep(J)V

    .line 202
    sget-object v1, Lcom/coretools/magnet/cred/TeraboxRegistrar;->NDUS:Ljava/util/regex/Pattern;

    invoke-virtual {v11}, Lcom/coretools/magnet/cred/WebRegistrarHost;->cookie()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Lcom/coretools/magnet/cred/TeraboxRegistrar;->regex(Ljava/util/regex/Pattern;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 203
    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v2
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    if-eqz v2, :cond_8

    .line 206
    :try_start_4
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    move-object/from16 v0, v23

    .line 207
    :try_start_5
    invoke-virtual {v2, v7, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 208
    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_9

    move-object/from16 v3, v22

    .line 209
    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v2

    if-nez v2, :cond_7

    move-object v1, v0

    goto :goto_5

    .line 210
    :cond_7
    invoke-virtual {v2, v7, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_5

    :catchall_0
    :cond_8
    move-object/from16 v0, v23

    .line 215
    :catchall_1
    :cond_9
    :goto_5
    :try_start_6
    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_f

    const-string v2, "https://www.terabox.com/passport/get_info?app_id=250528&web=1&channel=dubox&clienttype=0"

    const-string v3, "GET"

    const-string v4, "{}"

    const/4 v5, 0x0

    .line 216
    invoke-virtual {v11, v2, v3, v5, v4}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsFetch(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 217
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const/4 v2, -0x1

    .line 218
    invoke-virtual {v3, v8, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v4

    if-nez v4, :cond_e

    const-string v2, "[terabox] get_info \u9a8c\u8bc1\u901a\u8fc7"

    .line 221
    invoke-static {v6, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    const-string v2, "https://www.terabox.com/main"

    .line 224
    invoke-virtual {v11, v2}, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadUrl(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_d

    move-object/from16 v2, v21

    .line 227
    invoke-virtual {v11, v2}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsEval(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    if-nez v2, :cond_a

    const/4 v9, -0x1

    goto :goto_6

    :cond_a
    const/16 v3, 0x7c

    .line 228
    invoke-virtual {v2, v3}, Ljava/lang/String;->indexOf(I)I

    move-result v9

    :goto_6
    if-gez v9, :cond_b

    move-object v3, v0

    goto :goto_7

    :cond_b
    add-int/lit8 v9, v9, 0x1

    .line 229
    invoke-virtual {v2, v9}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v3

    :goto_7
    const-string v0, "(function(){var s=document.documentElement.outerHTML;var m=s.match(/\"bdstoken\"\\s*:\\s*\"([^\"]+)\"/);return m?m[1]:\'\';})()"

    .line 230
    invoke-virtual {v11, v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsEval(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    # 定位用：把抓到的 jsToken / bdstoken 打出来（失败时才知道缺哪个）
    new-instance v12, Ljava/lang/StringBuilder;
    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V
    const-string v13, "token js="
    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v12, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v13, " len="
    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v3}, Ljava/lang/String;->length()I
    move-result v13
    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    const-string v13, " bds="
    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v12, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v12
    invoke-static {v6, v12}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 232
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_c

    if-eqz v0, :cond_c

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_c

    .line 235
    new-instance v2, Ljava/util/HashMap;

    invoke-direct {v2}, Ljava/util/HashMap;-><init>()V

    .line 236
    invoke-interface {v2, v7, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "email"

    .line 237
    iget-object v4, v14, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;->email:Ljava/lang/String;

    invoke-interface {v2, v1, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "password"

    .line 238
    iget-object v4, v14, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;->password:Ljava/lang/String;

    invoke-interface {v2, v1, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "jsToken"

    .line 239
    invoke-interface {v2, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "bdstoken"

    .line 240
    invoke-interface {v2, v1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 243
    invoke-virtual {v11}, Lcom/coretools/magnet/cred/WebRegistrarHost;->destroy()V

    return-object v2

    .line 233
    :cond_c
    :try_start_7
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "\u6ce8\u518c\u6210\u529f\uff0c\u767b\u5f55\u9875\u4e0b\u8f7d\u4ee4\u724c\u63d0\u53d6\u5931\u8d25"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 225
    :cond_d
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u6ce8\u518c\u540e\u767b\u5f55\u9875\u52a0\u8f7d\u5931\u8d25 "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11}, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadError()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 219
    :cond_e
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u6ce8\u518c\u540e\u8d26\u53f7\u9a8c\u8bc1\u5931\u8d25 code="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 v2, -0x1

    invoke-virtual {v3, v8, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 215
    :cond_f
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "finish\u672a\u62ff\u5230ndus"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_10
    move-object/from16 v0, v23

    .line 197
    new-instance v2, Ljava/lang/Exception;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "finish\u5931\u8d25 code="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 v4, -0x1

    invoke-virtual {v1, v8, v4}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-object/from16 v4, v19

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "msg"

    const-string v5, "errmsg"

    .line 198
    invoke-virtual {v1, v5, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v4, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v2, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v2

    .line 185
    :cond_11
    new-instance v0, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "verify\u5931\u8d25 "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 178
    :cond_12
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u6536\u4e0d\u5230\u9a8c\u8bc1\u7801 email="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v2, v14, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;->email:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 171
    :cond_13
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "sendcode\u5931\u8d25(\u53ef\u80fd\u88abverify_v2\u62e6) "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-object/from16 v2, v16

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 161
    :cond_14
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "getpubkey\u7f3app1/pp2 "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-object/from16 v2, v16

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_15
    move-object/from16 v2, v16

    .line 157
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "getpubkey\u5931\u8d25 "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_16
    :goto_8
    move-object v4, v9

    const-string v0, "JSON.stringify({title:document.title,url:location.href})"

    .line 146
    invoke-virtual {v11, v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsEval(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 147
    new-instance v1, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "terabox\u9875\u9762\u4e0a\u4e0b\u6587\u63d0\u53d6\u5931\u8d25 pcf="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_17

    move/from16 v3, v17

    goto :goto_9

    :cond_17
    const/4 v3, 0x0

    :goto_9
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    const-string v3, " jst="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 148
    invoke-virtual {v13}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_18

    move/from16 v9, v17

    goto :goto_a

    :cond_18
    const/4 v9, 0x0

    :goto_a
    invoke-virtual {v2, v9}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1

    .line 130
    :cond_19
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v11}, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadError()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    :catchall_2
    move-exception v0

    .line 243
    invoke-virtual {v11}, Lcom/coretools/magnet/cred/WebRegistrarHost;->destroy()V

    .line 244
    throw v0

    .line 121
    :cond_1a
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "terabox\u9700\u8981Activity\u4e0a\u4e0b\u6587(WebView)\uff0c\u8bf7\u7528 new TeraboxRegistrar(ctx) \u6784\u9020"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method
