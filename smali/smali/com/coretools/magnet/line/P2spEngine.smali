.class public Lcom/coretools/magnet/line/P2spEngine;
.super Ljava/lang/Object;
.source "P2spEngine.java"

# interfaces
.implements Lcom/coretools/magnet/engine/LineEngine;


# static fields
.field private static final B32_ALPHABET:Ljava/lang/String; = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"

.field private static final CONNECT_TIMEOUT_MS:I = 0x1f40

.field private static final HEX:Ljava/lang/String; = "0123456789abcdef"

.field private static final MAX_RESPONSE:I = 0x7a120

.field private static final OLD_IH:Ljava/lang/String; = "dd8255ecdc7ca55fb0bbf81323d87062db1f6d1c"

.field private static final OLD_S1:Ljava/lang/String; = "657fdce1cacb77aa885c7672623f0dafb3ecb7a3"

.field private static final OLD_S2:Ljava/lang/String; = "08e60499a3a973621fb29f1e0a773b74f815139d"

.field private static final READ_TIMEOUT_MS:I = 0x1f40

.field private static final STEP1_HOST:Ljava/lang/String; = "hub5btmain.v6.shub.sandai.net:80"

.field private static final STEP1_IPS:[Ljava/lang/String;

.field private static final STEP2_HOST:Ljava/lang/String; = "res.res.res.res:80"

.field private static final STEP2_IPS:[Ljava/lang/String;

.field private static final TPL_3C:Ljava/lang/String; = "000000000000360000000d000000372e313131312e3236302e33390100008004000000363030310d000000372e313131312e3236302e3339040000006d697569a10f100000004630333938384445424642383030345614000000dd8255ecdc7ca55fb0bbf81323d87062db1f6d1c0100000002000000010c0000005041434b4147455f4e414d4501000080237c75100000000000000000090909090909090909"

.field private static final TPL_3D:Ljava/lang/String; = "000000000000360000000d000000372e313131312e3236302e33390100008004000000363030310d000000372e313131312e3236302e3339040000006d697569e70714000000657fdce1cacb77aa885c7672623f0dafb3ecb7a3237c7510000000001400000008e60499a3a973621fb29f1e0a773b74f815139d6400000000000000ffffffff00000000ffffffff00000000ffffffff01140000001410000000463033393838444542464238303034560a010a01020000000000000004040404"

.field private static final URL_RE:Ljava/util/regex/Pattern;

.field private static final USER_AGENT:Ljava/lang/String; = "Mozilla/4.0"

.field private static volatile trustAllContext:Ljavax/net/ssl/SSLContext;


# instance fields
.field private proxy:Ljava/net/Proxy;


# direct methods
.method static constructor <clinit>()V
    .locals 4

    const-string v0, "116.132.218.191"

    const-string v1, "112.64.218.100"

    const-string v2, "112.64.218.64"

    const-string v3, "112.64.218.154"

    .line 59
    filled-new-array {v2, v3, v0, v1}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/line/P2spEngine;->STEP1_IPS:[Ljava/lang/String;

    const-string v0, "120.221.80.173"

    const-string v1, "183.192.205.217"

    .line 63
    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/line/P2spEngine;->STEP2_IPS:[Ljava/lang/String;

    const-string v0, "(?:https?|ftp)://[^\\u0000-\\u0020]{8,400}"

    .line 90
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/line/P2spEngine;->URL_RE:Ljava/util/regex/Pattern;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 99
    invoke-direct {p0, v0}, Lcom/coretools/magnet/line/P2spEngine;-><init>(Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 0

    .line 102
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 103
    iput-object p1, p0, Lcom/coretools/magnet/line/P2spEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method private static aesDecrypt([B[B)[B
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 286
    array-length v0, p0

    array-length v1, p0

    rem-int/lit8 v1, v1, 0x10

    sub-int/2addr v0, v1

    if-gtz v0, :cond_0

    const/4 p0, 0x0

    new-array p0, p0, [B

    return-object p0

    .line 290
    :cond_0
    array-length v1, p0

    if-ne v0, v1, :cond_1

    goto :goto_0

    :cond_1
    invoke-static {p0, v0}, Ljava/util/Arrays;->copyOf([BI)[B

    move-result-object p0

    :goto_0
    const/4 v0, 0x2

    .line 291
    invoke-static {p0, p1, v0}, Lcom/coretools/magnet/line/P2spEngine;->aesEcb([B[BI)[B

    move-result-object p0

    return-object p0
.end method

.method private static aesEcb([B[BI)[B
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "AES/ECB/NoPadding"

    .line 295
    invoke-static {v0}, Ljavax/crypto/Cipher;->getInstance(Ljava/lang/String;)Ljavax/crypto/Cipher;

    move-result-object v0

    .line 296
    new-instance v1, Ljavax/crypto/spec/SecretKeySpec;

    const-string v2, "AES"

    invoke-direct {v1, p1, v2}, Ljavax/crypto/spec/SecretKeySpec;-><init>([BLjava/lang/String;)V

    invoke-virtual {v0, p2, v1}, Ljavax/crypto/Cipher;->init(ILjava/security/Key;)V

    .line 297
    invoke-virtual {v0, p0}, Ljavax/crypto/Cipher;->doFinal([B)[B

    move-result-object p0

    return-object p0
.end method

.method private static aesEncrypt([B[B)[B
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 277
    array-length v0, p0

    rem-int/lit8 v0, v0, 0x10

    if-eqz v0, :cond_0

    .line 279
    array-length v1, p0

    rsub-int/lit8 v0, v0, 0x10

    add-int/2addr v1, v0

    new-array v0, v1, [B

    .line 280
    array-length v1, p0

    const/4 v2, 0x0

    invoke-static {p0, v2, v0, v2, v1}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    move-object p0, v0

    :cond_0
    const/4 v0, 0x1

    .line 282
    invoke-static {p0, p1, v0}, Lcom/coretools/magnet/line/P2spEngine;->aesEcb([B[BI)[B

    move-result-object p0

    return-object p0
.end method

.method private static base32ToHex(Ljava/lang/String;)Ljava/lang/String;
    .locals 7

    .line 328
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toUpperCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    :goto_0
    const-string v0, "="

    .line 329
    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    .line 330
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    add-int/lit8 v0, v0, -0x1

    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    goto :goto_0

    .line 333
    :cond_0
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    move v2, v1

    move v3, v2

    .line 334
    :goto_1
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v4

    const/4 v5, 0x0

    if-ge v1, v4, :cond_3

    const-string v4, "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"

    .line 335
    invoke-virtual {p0, v1}, Ljava/lang/String;->charAt(I)C

    move-result v6

    invoke-virtual {v4, v6}, Ljava/lang/String;->indexOf(I)I

    move-result v4

    if-gez v4, :cond_1

    return-object v5

    :cond_1
    shl-int/lit8 v2, v2, 0x5

    or-int/2addr v2, v4

    add-int/lit8 v3, v3, 0x5

    :goto_2
    const/16 v4, 0x8

    if-lt v3, v4, :cond_2

    add-int/lit8 v3, v3, -0x8

    shr-int v4, v2, v3

    and-int/lit16 v4, v4, 0xff

    .line 343
    invoke-virtual {v0, v4}, Ljava/io/ByteArrayOutputStream;->write(I)V

    goto :goto_2

    :cond_2
    add-int/lit8 v1, v1, 0x1

    goto :goto_1

    .line 346
    :cond_3
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    .line 347
    array-length v0, p0

    const/16 v1, 0x14

    if-ne v0, v1, :cond_4

    invoke-static {p0}, Lcom/coretools/magnet/line/P2spEngine;->hex([B)Ljava/lang/String;

    move-result-object v5

    :cond_4
    return-object v5
.end method

.method private static buildPacket(II[B)[B
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/16 v0, 0x8

    new-array v1, v0, [B

    const/4 v2, 0x0

    .line 260
    invoke-static {v1, v2, p0}, Lcom/coretools/magnet/line/P2spEngine;->putLE([BII)V

    const/4 p0, 0x4

    .line 261
    invoke-static {v1, p0, p1}, Lcom/coretools/magnet/line/P2spEngine;->putLE([BII)V

    .line 262
    invoke-static {v1}, Lcom/coretools/magnet/line/P2spEngine;->md5([B)[B

    move-result-object p0

    .line 263
    invoke-static {p2, p0}, Lcom/coretools/magnet/line/P2spEngine;->aesEncrypt([B[B)[B

    move-result-object p0

    .line 264
    array-length p1, p0

    const/16 p2, 0xc

    add-int/2addr p1, p2

    new-array p1, p1, [B

    .line 265
    invoke-static {v1, v2, p1, v2, v0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 266
    array-length v1, p0

    invoke-static {p1, v0, v1}, Lcom/coretools/magnet/line/P2spEngine;->putLE([BII)V

    .line 267
    array-length v0, p0

    invoke-static {p0, v2, p1, p2, v0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    return-object p1
.end method

.method private static extractUrls([B)Ljava/util/List;
    .locals 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([B)",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 366
    new-instance v0, Ljava/lang/String;

    sget-object v1, Ljava/nio/charset/StandardCharsets;->ISO_8859_1:Ljava/nio/charset/Charset;

    invoke-direct {v0, p0, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    .line 367
    new-instance p0, Ljava/util/ArrayList;

    invoke-direct {p0}, Ljava/util/ArrayList;-><init>()V

    .line 368
    sget-object v1, Lcom/coretools/magnet/line/P2spEngine;->URL_RE:Ljava/util/regex/Pattern;

    invoke-virtual {v1, v0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v0

    .line 369
    :cond_0
    :goto_0
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-eqz v1, :cond_3

    .line 370
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->group()Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0xff

    .line 371
    invoke-virtual {v1, v2}, Ljava/lang/String;->indexOf(I)I

    move-result v2

    const/4 v3, 0x0

    if-lez v2, :cond_1

    .line 373
    invoke-virtual {v1, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    :cond_1
    const/16 v2, 0x80

    .line 375
    invoke-virtual {v1, v2}, Ljava/lang/String;->indexOf(I)I

    move-result v2

    if-lez v2, :cond_2

    .line 377
    invoke-virtual {v1, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    .line 379
    :cond_2
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0x8

    if-lt v2, v3, :cond_0

    invoke-interface {p0, v1}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_0

    .line 380
    invoke-interface {p0, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_0

    :cond_3
    return-object p0
.end method

.method private static findSha1s([B)Ljava/util/List;
    .locals 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([B)",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 352
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    const/4 v1, 0x0

    :goto_0
    add-int/lit8 v2, v1, 0x18

    .line 353
    array-length v3, p0

    if-gt v2, v3, :cond_1

    .line 354
    aget-byte v3, p0, v1

    const/16 v4, 0x14

    if-ne v3, v4, :cond_0

    add-int/lit8 v3, v1, 0x1

    aget-byte v3, p0, v3

    if-nez v3, :cond_0

    add-int/lit8 v3, v1, 0x2

    aget-byte v3, p0, v3

    if-nez v3, :cond_0

    add-int/lit8 v3, v1, 0x3

    aget-byte v3, p0, v3

    if-nez v3, :cond_0

    add-int/lit8 v1, v1, 0x4

    .line 355
    invoke-static {p0, v1, v2}, Ljava/util/Arrays;->copyOfRange([BII)[B

    move-result-object v1

    invoke-static {v1}, Lcom/coretools/magnet/line/P2spEngine;->hex([B)Ljava/lang/String;

    move-result-object v1

    invoke-interface {v0, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    move v1, v2

    goto :goto_0

    :cond_0
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_1
    return-object v0
.end method

.method private static getLE([BI)I
    .locals 2

    .line 538
    aget-byte v0, p0, p1

    and-int/lit16 v0, v0, 0xff

    add-int/lit8 v1, p1, 0x1

    aget-byte v1, p0, v1

    and-int/lit16 v1, v1, 0xff

    shl-int/lit8 v1, v1, 0x8

    or-int/2addr v0, v1

    add-int/lit8 v1, p1, 0x2

    aget-byte v1, p0, v1

    and-int/lit16 v1, v1, 0xff

    shl-int/lit8 v1, v1, 0x10

    or-int/2addr v0, v1

    add-int/lit8 p1, p1, 0x3

    aget-byte p0, p0, p1

    and-int/lit16 p0, p0, 0xff

    shl-int/lit8 p0, p0, 0x18

    or-int/2addr p0, v0

    return p0
.end method

.method private static hex([B)Ljava/lang/String;
    .locals 6

    .line 558
    new-instance v0, Ljava/lang/StringBuilder;

    array-length v1, p0

    mul-int/lit8 v1, v1, 0x2

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 559
    array-length v1, p0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_0

    aget-byte v3, p0, v2

    shr-int/lit8 v4, v3, 0x4

    and-int/lit8 v4, v4, 0xf

    const-string v5, "0123456789abcdef"

    .line 560
    invoke-virtual {v5, v4}, Ljava/lang/String;->charAt(I)C

    move-result v4

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    and-int/lit8 v3, v3, 0xf

    invoke-virtual {v5, v3}, Ljava/lang/String;->charAt(I)C

    move-result v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 562
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static hexToBytes(Ljava/lang/String;)[B
    .locals 6

    .line 566
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    .line 567
    div-int/lit8 v1, v0, 0x2

    new-array v1, v1, [B

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v0, :cond_0

    .line 569
    div-int/lit8 v3, v2, 0x2

    add-int/lit8 v4, v2, 0x2

    invoke-virtual {p0, v2, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    const/16 v5, 0x10

    invoke-static {v2, v5}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;I)I

    move-result v2

    int-to-byte v2, v2

    aput-byte v2, v1, v3

    move v2, v4

    goto :goto_0

    :cond_0
    return-object v1
.end method

.method private httpPost(Ljava/lang/String;ILjava/lang/String;[BZ)[B
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 423
    new-instance v0, Ljava/net/URL;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    if-eqz p5, :cond_0

    const-string v2, "https://"

    goto :goto_0

    :cond_0
    const-string v2, "http://"

    :goto_0
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, ":"

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p1, "/"

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 425
    iget-object p1, p0, Lcom/coretools/magnet/line/P2spEngine;->proxy:Ljava/net/Proxy;

    if-eqz p1, :cond_1

    invoke-virtual {v0, p1}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object p1

    goto :goto_1

    :cond_1
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p1

    :goto_1
    check-cast p1, Ljava/net/HttpURLConnection;

    :try_start_0
    const-string p2, "POST"

    .line 427
    invoke-virtual {p1, p2}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 p2, 0x1

    .line 428
    invoke-virtual {p1, p2}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const/16 p2, 0x1f40

    .line 429
    invoke-virtual {p1, p2}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 430
    invoke-virtual {p1, p2}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 p2, 0x0

    .line 431
    invoke-virtual {p1, p2}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    .line 432
    invoke-virtual {p1, p2}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const-string v0, "Content-Type"

    const-string v1, "application/octet-stream"

    .line 433
    invoke-virtual {p1, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "User-Agent"

    const-string v1, "Mozilla/4.0"

    .line 434
    invoke-virtual {p1, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "Accept"

    const-string v1, "*/*"

    .line 435
    invoke-virtual {p1, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    :try_start_1
    const-string v0, "Host"

    .line 438
    invoke-virtual {p1, v0, p3}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :catchall_0
    if-eqz p5, :cond_2

    .line 442
    :try_start_2
    move-object p3, p1

    check-cast p3, Ljavax/net/ssl/HttpsURLConnection;

    .line 443
    invoke-static {}, Lcom/coretools/magnet/line/P2spEngine;->trustAllContext()Ljavax/net/ssl/SSLContext;

    move-result-object p5

    invoke-virtual {p5}, Ljavax/net/ssl/SSLContext;->getSocketFactory()Ljavax/net/ssl/SSLSocketFactory;

    move-result-object p5

    invoke-virtual {p3, p5}, Ljavax/net/ssl/HttpsURLConnection;->setSSLSocketFactory(Ljavax/net/ssl/SSLSocketFactory;)V

    .line 444
    new-instance p5, Lcom/coretools/magnet/line/P2spEngine$1;

    invoke-direct {p5, p0}, Lcom/coretools/magnet/line/P2spEngine$1;-><init>(Lcom/coretools/magnet/line/P2spEngine;)V

    invoke-virtual {p3, p5}, Ljavax/net/ssl/HttpsURLConnection;->setHostnameVerifier(Ljavax/net/ssl/HostnameVerifier;)V

    .line 451
    :cond_2
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p3

    invoke-virtual {p3, p4}, Ljava/io/OutputStream;->write([B)V

    .line 452
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p3

    invoke-virtual {p3}, Ljava/io/OutputStream;->flush()V

    .line 454
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p3

    const/16 p4, 0xc8

    if-lt p3, p4, :cond_3

    const/16 p4, 0x12c

    if-ge p3, p4, :cond_3

    .line 455
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p3

    goto :goto_2

    :cond_3
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object p3

    :goto_2
    if-nez p3, :cond_4

    new-array p2, p2, [B
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    .line 462
    :try_start_3
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    :catchall_1
    return-object p2

    :cond_4
    const p2, 0x7a120

    .line 459
    :try_start_4
    invoke-static {p3, p2}, Lcom/coretools/magnet/line/P2spEngine;->readAll(Ljava/io/InputStream;I)[B

    move-result-object p2
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    .line 462
    :try_start_5
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    :catchall_2
    return-object p2

    :catchall_3
    move-exception p2

    :try_start_6
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_4

    .line 465
    :catchall_4
    throw p2
.end method

.method private static indexOf([B[B)I
    .locals 5

    const/4 v0, 0x0

    move v1, v0

    .line 546
    :goto_0
    array-length v2, p1

    add-int/2addr v2, v1

    array-length v3, p0

    if-gt v2, v3, :cond_2

    move v2, v0

    .line 547
    :goto_1
    array-length v3, p1

    if-ge v2, v3, :cond_1

    add-int v3, v1, v2

    .line 548
    aget-byte v3, p0, v3

    aget-byte v4, p1, v2

    if-eq v3, v4, :cond_0

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_0
    add-int/lit8 v2, v2, 0x1

    goto :goto_1

    :cond_1
    return v1

    :cond_2
    const/4 p0, -0x1

    return p0
.end method

.method private static md5([B)[B
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "MD5"

    .line 272
    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    return-object p0
.end method

.method private static nameFromMagnet(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    :cond_0
    const-string v1, "[?&]dn=([^&]+)"

    .line 406
    invoke-static {v1}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p0

    .line 407
    invoke-virtual {p0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-nez v1, :cond_1

    return-object v0

    :cond_1
    const/4 v0, 0x1

    .line 411
    :try_start_0
    invoke-virtual {p0, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v1

    const-string v2, "UTF-8"

    invoke-static {v1, v2}, Ljava/net/URLDecoder;->decode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    .line 413
    :catch_0
    invoke-virtual {p0, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static orderUrls(Ljava/util/List;)Ljava/util/List;
    .locals 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;)",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 388
    new-instance v0, Ljava/util/LinkedHashSet;

    invoke-direct {v0, p0}, Ljava/util/LinkedHashSet;-><init>(Ljava/util/Collection;)V

    .line 389
    new-instance p0, Ljava/util/ArrayList;

    invoke-direct {p0}, Ljava/util/ArrayList;-><init>()V

    .line 390
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    .line 391
    invoke-virtual {v0}, Ljava/util/LinkedHashSet;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    .line 392
    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {v2, v3}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v3

    .line 395
    invoke-interface {p0, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_0

    .line 398
    :cond_1
    invoke-interface {p0, v1}, Ljava/util/List;->addAll(Ljava/util/Collection;)Z

    return-object p0
.end method

.method private static parseBtih(Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    .line 309
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    const-string v1, "(?:btih[:=]|urn:btih:)([0-9a-fA-F]{40})"

    .line 310
    invoke-static {v1}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v1

    .line 311
    invoke-virtual {v1}, Ljava/util/regex/Matcher;->find()Z

    move-result v2

    const/4 v3, 0x1

    if-eqz v2, :cond_1

    .line 312
    invoke-virtual {v1, v3}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p0

    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_1
    const-string v1, "[0-9a-fA-F]{40}"

    .line 314
    invoke-virtual {p0, v1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_2

    .line 315
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_2
    const-string v1, "btih:([A-Za-z2-7]{32})"

    .line 317
    invoke-static {v1}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p0

    .line 318
    invoke-virtual {p0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-eqz v1, :cond_3

    .line 319
    invoke-virtual {p0, v3}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/line/P2spEngine;->base32ToHex(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_3

    return-object p0

    :cond_3
    return-object v0
.end method

.method private probeSize(Ljava/lang/String;)J
    .locals 6

    const-wide/16 v0, 0x0

    const/4 v2, 0x0

    .line 472
    :try_start_0
    new-instance v3, Ljava/net/URL;

    invoke-direct {v3, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 473
    iget-object p1, p0, Lcom/coretools/magnet/line/P2spEngine;->proxy:Ljava/net/Proxy;

    if-eqz p1, :cond_0

    invoke-virtual {v3, p1}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object p1

    goto :goto_0

    :cond_0
    invoke-virtual {v3}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p1

    :goto_0
    check-cast p1, Ljava/net/HttpURLConnection;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    :try_start_1
    const-string v2, "GET"

    .line 474
    invoke-virtual {p1, v2}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/16 v2, 0x1388

    .line 475
    invoke-virtual {p1, v2}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 476
    invoke-virtual {p1, v2}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v2, 0x0

    .line 477
    invoke-virtual {p1, v2}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    const-string v2, "Range"

    const-string v3, "bytes=0-0"

    .line 478
    invoke-virtual {p1, v2, v3}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v2, "User-Agent"

    const-string v3, "Mozilla/4.0"

    .line 479
    invoke-virtual {p1, v2, v3}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 480
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v2

    const-string v3, "Content-Range"

    .line 481
    invoke-virtual {p1, v3}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    if-eqz v3, :cond_2

    const/16 v4, 0x2f

    .line 483
    invoke-virtual {v3, v4}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v4

    if-ltz v4, :cond_2

    .line 484
    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v5

    add-int/lit8 v5, v5, -0x1

    if-ge v4, v5, :cond_2

    add-int/lit8 v4, v4, 0x1

    .line 485
    invoke-virtual {v3, v4}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    const-string v4, "*"

    .line 486
    invoke-virtual {v4, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_2

    .line 487
    invoke-static {v3}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    cmp-long v5, v3, v0

    if-lez v5, :cond_2

    if-eqz p1, :cond_1

    .line 504
    :try_start_2
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :catchall_0
    :cond_1
    return-wide v3

    :cond_2
    const/16 v3, 0xc8

    if-lt v2, v3, :cond_4

    const/16 v3, 0x12c

    if-ge v2, v3, :cond_4

    .line 495
    :try_start_3
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getContentLength()I

    move-result v2
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    int-to-long v2, v2

    cmp-long v4, v2, v0

    if-lez v4, :cond_4

    if-eqz p1, :cond_3

    .line 504
    :try_start_4
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    :catchall_1
    :cond_3
    return-wide v2

    :cond_4
    if-eqz p1, :cond_5

    :try_start_5
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->disconnect()V

    goto :goto_1

    :catchall_2
    move-object v2, p1

    :catchall_3
    if-eqz v2, :cond_5

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    :catchall_4
    :cond_5
    :goto_1
    return-wide v0
.end method

.method private static putLE([BII)V
    .locals 2

    and-int/lit16 v0, p2, 0xff

    int-to-byte v0, v0

    .line 531
    aput-byte v0, p0, p1

    add-int/lit8 v0, p1, 0x1

    shr-int/lit8 v1, p2, 0x8

    and-int/lit16 v1, v1, 0xff

    int-to-byte v1, v1

    .line 532
    aput-byte v1, p0, v0

    add-int/lit8 v0, p1, 0x2

    shr-int/lit8 v1, p2, 0x10

    and-int/lit16 v1, v1, 0xff

    int-to-byte v1, v1

    .line 533
    aput-byte v1, p0, v0

    add-int/lit8 p1, p1, 0x3

    shr-int/lit8 p2, p2, 0x18

    and-int/lit16 p2, p2, 0xff

    int-to-byte p2, p2

    .line 534
    aput-byte p2, p0, p1

    return-void
.end method

.method private static readAll(Ljava/io/InputStream;I)[B
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 513
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v1, 0x4000

    new-array v1, v1, [B

    const/4 v2, 0x0

    move v3, v2

    .line 516
    :cond_0
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I

    move-result v4

    if-lez v4, :cond_1

    .line 517
    invoke-virtual {v0, v1, v2, v4}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    add-int/2addr v3, v4

    if-le v3, p1, :cond_0

    .line 523
    :cond_1
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    return-object p0
.end method

.method private step1(Ljava/lang/String;)[Ljava/lang/String;
    .locals 12
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "000000000000360000000d000000372e313131312e3236302e33390100008004000000363030310d000000372e313131312e3236302e3339040000006d697569a10f100000004630333938384445424642383030345614000000dd8255ecdc7ca55fb0bbf81323d87062db1f6d1c0100000002000000010c0000005041434b4147455f4e414d4501000080237c75100000000000000000090909090909090909"

    .line 190
    invoke-static {v0}, Lcom/coretools/magnet/line/P2spEngine;->hexToBytes(Ljava/lang/String;)[B

    move-result-object v0

    .line 191
    invoke-static {p1}, Lcom/coretools/magnet/line/P2spEngine;->hexToBytes(Ljava/lang/String;)[B

    move-result-object p1

    const-string v1, "dd8255ecdc7ca55fb0bbf81323d87062db1f6d1c"

    .line 192
    invoke-static {v1}, Lcom/coretools/magnet/line/P2spEngine;->hexToBytes(Ljava/lang/String;)[B

    move-result-object v1

    invoke-static {v0, v1}, Lcom/coretools/magnet/line/P2spEngine;->indexOf([B[B)I

    move-result v1

    if-ltz v1, :cond_4

    const/16 v2, 0x14

    const/4 v3, 0x0

    .line 196
    invoke-static {p1, v3, v0, v1, v2}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    const/16 p1, 0x3c

    const/4 v1, 0x1

    .line 198
    invoke-static {p1, v1, v0}, Lcom/coretools/magnet/line/P2spEngine;->buildPacket(II[B)[B

    move-result-object v0

    .line 199
    sget-object v2, Lcom/coretools/magnet/line/P2spEngine;->STEP1_IPS:[Ljava/lang/String;

    array-length v10, v2

    move v11, v3

    :goto_0
    if-ge v11, v10, :cond_3

    aget-object v5, v2, v11

    const/16 v6, 0x50

    const-string v7, "hub5btmain.v6.shub.sandai.net:80"

    const/4 v9, 0x0

    move-object v4, p0

    move-object v8, v0

    .line 200
    invoke-direct/range {v4 .. v9}, Lcom/coretools/magnet/line/P2spEngine;->httpPost(Ljava/lang/String;ILjava/lang/String;[BZ)[B

    move-result-object v4

    .line 201
    array-length v5, v4

    const/16 v6, 0xc

    if-ge v5, v6, :cond_0

    goto :goto_1

    .line 204
    :cond_0
    invoke-static {v4, v3}, Lcom/coretools/magnet/line/P2spEngine;->getLE([BI)I

    move-result v5

    const/16 v7, 0x8

    .line 205
    invoke-static {v4, v7}, Lcom/coretools/magnet/line/P2spEngine;->getLE([BI)I

    move-result v8

    if-ne v5, p1, :cond_2

    if-lez v8, :cond_2

    const v5, 0x186a0

    if-lt v8, v5, :cond_1

    goto :goto_1

    .line 209
    :cond_1
    invoke-static {v4, v7}, Ljava/util/Arrays;->copyOf([BI)[B

    move-result-object v5

    invoke-static {v5}, Lcom/coretools/magnet/line/P2spEngine;->md5([B)[B

    move-result-object v5

    .line 210
    array-length v7, v4

    add-int/lit8 v8, v8, 0xc

    .line 211
    invoke-static {v7, v8}, Ljava/lang/Math;->min(II)I

    move-result v7

    invoke-static {v4, v6, v7}, Ljava/util/Arrays;->copyOfRange([BII)[B

    move-result-object v4

    .line 210
    invoke-static {v4, v5}, Lcom/coretools/magnet/line/P2spEngine;->aesDecrypt([B[B)[B

    move-result-object v4

    .line 212
    invoke-static {v4}, Lcom/coretools/magnet/line/P2spEngine;->findSha1s([B)Ljava/util/List;

    move-result-object v4

    .line 213
    invoke-interface {v4}, Ljava/util/List;->size()I

    move-result v5

    const/4 v6, 0x2

    if-lt v5, v6, :cond_2

    .line 214
    invoke-interface {v4, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    invoke-interface {v4, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    filled-new-array {p1, v0}, [Ljava/lang/String;

    move-result-object p1

    return-object p1

    :cond_2
    :goto_1
    add-int/lit8 v11, v11, 0x1

    goto :goto_0

    :cond_3
    const/4 p1, 0x0

    return-object p1

    .line 194
    :cond_4
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "\u6a21\u677f\u7f3a\u5c11 infohash \u5360\u4f4d"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private step2(Ljava/lang/String;Ljava/lang/String;)Ljava/util/List;
    .locals 10
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "000000000000360000000d000000372e313131312e3236302e33390100008004000000363030310d000000372e313131312e3236302e3339040000006d697569e70714000000657fdce1cacb77aa885c7672623f0dafb3ecb7a3237c7510000000001400000008e60499a3a973621fb29f1e0a773b74f815139d6400000000000000ffffffff00000000ffffffff00000000ffffffff01140000001410000000463033393838444542464238303034560a010a01020000000000000004040404"

    .line 222
    invoke-static {v0}, Lcom/coretools/magnet/line/P2spEngine;->hexToBytes(Ljava/lang/String;)[B

    move-result-object v0

    const-string v1, "657fdce1cacb77aa885c7672623f0dafb3ecb7a3"

    .line 223
    invoke-static {v1}, Lcom/coretools/magnet/line/P2spEngine;->hexToBytes(Ljava/lang/String;)[B

    move-result-object v1

    invoke-static {v0, v1}, Lcom/coretools/magnet/line/P2spEngine;->indexOf([B[B)I

    move-result v1

    const-string v2, "08e60499a3a973621fb29f1e0a773b74f815139d"

    .line 224
    invoke-static {v2}, Lcom/coretools/magnet/line/P2spEngine;->hexToBytes(Ljava/lang/String;)[B

    move-result-object v2

    invoke-static {v0, v2}, Lcom/coretools/magnet/line/P2spEngine;->indexOf([B[B)I

    move-result v2

    if-ltz v1, :cond_4

    if-ltz v2, :cond_4

    .line 228
    invoke-static {p1}, Lcom/coretools/magnet/line/P2spEngine;->hexToBytes(Ljava/lang/String;)[B

    move-result-object p1

    const/4 v3, 0x0

    const/16 v4, 0x14

    invoke-static {p1, v3, v0, v1, v4}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 229
    invoke-static {p2}, Lcom/coretools/magnet/line/P2spEngine;->hexToBytes(Ljava/lang/String;)[B

    move-result-object p1

    invoke-static {p1, v3, v0, v2, v4}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    const/16 p1, 0x3d

    const/4 p2, 0x1

    .line 231
    invoke-static {p1, p2, v0}, Lcom/coretools/magnet/line/P2spEngine;->buildPacket(II[B)[B

    move-result-object p2

    .line 232
    sget-object v0, Lcom/coretools/magnet/line/P2spEngine;->STEP2_IPS:[Ljava/lang/String;

    array-length v1, v0

    move v2, v3

    :goto_0
    if-ge v2, v1, :cond_3

    aget-object v5, v0, v2

    const/16 v6, 0x1bb

    const-string v7, "res.res.res.res:80"

    const/4 v9, 0x1

    move-object v4, p0

    move-object v8, p2

    .line 233
    invoke-direct/range {v4 .. v9}, Lcom/coretools/magnet/line/P2spEngine;->httpPost(Ljava/lang/String;ILjava/lang/String;[BZ)[B

    move-result-object v4

    .line 234
    array-length v5, v4

    const/16 v6, 0xc

    if-ge v5, v6, :cond_0

    goto :goto_1

    .line 237
    :cond_0
    invoke-static {v4, v3}, Lcom/coretools/magnet/line/P2spEngine;->getLE([BI)I

    move-result v5

    const/16 v7, 0x8

    .line 238
    invoke-static {v4, v7}, Lcom/coretools/magnet/line/P2spEngine;->getLE([BI)I

    move-result v8

    if-ne v5, p1, :cond_2

    if-lez v8, :cond_2

    const v5, 0x30d40

    if-lt v8, v5, :cond_1

    goto :goto_1

    .line 242
    :cond_1
    invoke-static {v4, v7}, Ljava/util/Arrays;->copyOf([BI)[B

    move-result-object v5

    invoke-static {v5}, Lcom/coretools/magnet/line/P2spEngine;->md5([B)[B

    move-result-object v5

    .line 243
    array-length v7, v4

    add-int/lit8 v8, v8, 0xc

    .line 244
    invoke-static {v7, v8}, Ljava/lang/Math;->min(II)I

    move-result v7

    invoke-static {v4, v6, v7}, Ljava/util/Arrays;->copyOfRange([BII)[B

    move-result-object v4

    .line 243
    invoke-static {v4, v5}, Lcom/coretools/magnet/line/P2spEngine;->aesDecrypt([B[B)[B

    move-result-object v4

    .line 245
    invoke-static {v4}, Lcom/coretools/magnet/line/P2spEngine;->extractUrls([B)Ljava/util/List;

    move-result-object v4

    .line 246
    invoke-interface {v4}, Ljava/util/List;->isEmpty()Z

    move-result v5

    if-nez v5, :cond_2

    return-object v4

    :cond_2
    :goto_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 250
    :cond_3
    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    return-object p1

    .line 226
    :cond_4
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string p2, "\u6a21\u677f\u7f3a\u5c11 SHA1 \u5360\u4f4d"

    invoke-direct {p1, p2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static trustAllContext()Ljavax/net/ssl/SSLContext;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 577
    sget-object v0, Lcom/coretools/magnet/line/P2spEngine;->trustAllContext:Ljavax/net/ssl/SSLContext;

    if-nez v0, :cond_1

    .line 579
    const-class v1, Lcom/coretools/magnet/line/P2spEngine;

    monitor-enter v1

    .line 580
    :try_start_0
    sget-object v0, Lcom/coretools/magnet/line/P2spEngine;->trustAllContext:Ljavax/net/ssl/SSLContext;

    if-nez v0, :cond_0

    const-string v0, "TLS"

    .line 582
    invoke-static {v0}, Ljavax/net/ssl/SSLContext;->getInstance(Ljava/lang/String;)Ljavax/net/ssl/SSLContext;

    move-result-object v0

    const/4 v2, 0x1

    new-array v2, v2, [Ljavax/net/ssl/TrustManager;

    .line 583
    new-instance v3, Lcom/coretools/magnet/line/P2spEngine$2;

    invoke-direct {v3}, Lcom/coretools/magnet/line/P2spEngine$2;-><init>()V

    const/4 v4, 0x0

    aput-object v3, v2, v4

    .line 599
    new-instance v3, Ljava/security/SecureRandom;

    invoke-direct {v3}, Ljava/security/SecureRandom;-><init>()V

    const/4 v4, 0x0

    invoke-virtual {v0, v4, v2, v3}, Ljavax/net/ssl/SSLContext;->init([Ljavax/net/ssl/KeyManager;[Ljavax/net/ssl/TrustManager;Ljava/security/SecureRandom;)V

    .line 600
    sput-object v0, Lcom/coretools/magnet/line/P2spEngine;->trustAllContext:Ljavax/net/ssl/SSLContext;

    .line 603
    :cond_0
    monitor-exit v1

    goto :goto_0

    :catchall_0
    move-exception v0

    monitor-exit v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw v0

    :cond_1
    :goto_0
    return-object v0
.end method


# virtual methods
.method public download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 10
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->cancelled()Z

    move-result v9

    if-eqz v9, :P2spEngine_ok

    const/4 v9, 0x0

    return v9

    :P2spEngine_ok


    .line 155
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/line/P2spEngine;->probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;

    move-result-object p1

    .line 156
    iget-boolean v0, p1, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const/4 v1, 0x0

    if-eqz v0, :cond_4

    iget-object v0, p1, Lcom/coretools/magnet/model/LineProbe;->urls:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 163
    :cond_0
    # 同 webseed：p2sp 也没记真实文件名，卡片只能显示 infohash。
    iget-object v2, p1, Lcom/coretools/magnet/model/LineProbe;->name:Ljava/lang/String;

    if-eqz v2, :skip_nm2

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v3

    if-lez v3, :skip_nm2

    invoke-virtual {p2}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3, v2}, Lcom/coretools/magnet/TaskStore;->noteName(Ljava/lang/String;Ljava/lang/String;)V

    :skip_nm2
    new-instance v0, Lcom/coretools/magnet/engine/SocketDownloader;

    iget-object v2, p0, Lcom/coretools/magnet/line/P2spEngine;->proxy:Ljava/net/Proxy;

    invoke-direct {v0, v2}, Lcom/coretools/magnet/engine/SocketDownloader;-><init>(Ljava/net/Proxy;)V

    .line 164
    iget-object v2, p1, Lcom/coretools/magnet/model/LineProbe;->urls:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v9

    :catchall_0
    :cond_1
    invoke-interface {v9}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_2

    invoke-interface {v9}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    move-object v3, v2

    check-cast v3, Ljava/lang/String;

    .line 166
    :try_start_0
    iget-wide v5, p1, Lcom/coretools/magnet/model/LineProbe;->size:J

    const/16 v7, 0xa

    move-object v2, v0

    move-object v4, p2

    move-object v8, p3

    invoke-virtual/range {v2 .. v8}, Lcom/coretools/magnet/engine/SocketDownloader;->download(Ljava/lang/String;Ljava/io/File;JILcom/coretools/magnet/engine/DownloadListener;)Z

    move-result v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v2, :cond_1

    const/4 p1, 0x1

    return p1

    :cond_2
    if-eqz p3, :cond_3

    const-string p1, "\u6240\u6709 p2sp \u955c\u50cf\u6e90\u5747\u5931\u8d25"

    .line 174
    invoke-interface {p3, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    :cond_3
    return v1

    :cond_4
    :goto_0
    if-eqz p3, :cond_6

    .line 158
    new-instance p2, Ljava/lang/StringBuilder;

    const-string v0, "p2sp \u65e0\u53ef\u4e0b\u8f7d\u6e90"

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 159
    iget-object v0, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    if-nez v0, :cond_5

    const-string p1, ""

    goto :goto_1

    :cond_5
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v2, ": "

    invoke-direct {v0, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_1
    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 158
    invoke-interface {p3, p1}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    :cond_6
    return v1
.end method

.method public name()Ljava/lang/String;
    .locals 1

    const-string v0, "p2sp"

    return-object v0
.end method

.method public probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;
    .locals 10

    const-string v0, "P2SP \u7d22\u5f15\u547d\u4e2d "

    const-string v1, ": "

    const-string v2, "\u63a2\u6d4b\u5f02\u5e38 "

    .line 113
    new-instance v3, Lcom/coretools/magnet/model/LineProbe;

    const-string v4, "p2sp"

    invoke-direct {v3, v4}, Lcom/coretools/magnet/model/LineProbe;-><init>(Ljava/lang/String;)V

    .line 114
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    const/4 v6, 0x0

    .line 116
    :try_start_0
    invoke-static {p1}, Lcom/coretools/magnet/line/P2spEngine;->parseBtih(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    if-nez v7, :cond_0

    .line 118
    iput-boolean v6, v3, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string p1, "\u65e0\u6cd5\u89e3\u6790 infohash"

    .line 119
    iput-object p1, v3, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 149
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    sub-long/2addr v0, v4

    iput-wide v0, v3, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    return-object v3

    .line 123
    :cond_0
    :try_start_1
    invoke-direct {p0, v7}, Lcom/coretools/magnet/line/P2spEngine;->step1(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v7

    if-nez v7, :cond_1

    .line 125
    iput-boolean v6, v3, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string p1, "step1: \u65e0\u5185\u5bb9 SHA1\uff08P2SP \u7d22\u5f15\u672a\u547d\u4e2d\u6216\u8282\u70b9\u4e0d\u53ef\u8fbe\uff09"

    .line 126
    iput-object p1, v3, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_0

    .line 130
    :cond_1
    aget-object v8, v7, v6

    const/4 v9, 0x1

    aget-object v7, v7, v9

    invoke-direct {p0, v8, v7}, Lcom/coretools/magnet/line/P2spEngine;->step2(Ljava/lang/String;Ljava/lang/String;)Ljava/util/List;

    move-result-object v7

    .line 131
    invoke-interface {v7}, Ljava/util/List;->isEmpty()Z

    move-result v8

    if-eqz v8, :cond_2

    .line 132
    iput-boolean v6, v3, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    const-string p1, "step2: \u65e0\u955c\u50cf URL"

    .line 133
    iput-object p1, v3, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    goto :goto_0

    .line 137
    :cond_2
    invoke-static {v7}, Lcom/coretools/magnet/line/P2spEngine;->orderUrls(Ljava/util/List;)Ljava/util/List;

    move-result-object v7

    iput-object v7, v3, Lcom/coretools/magnet/model/LineProbe;->urls:Ljava/util/List;

    .line 138
    iput-boolean v9, v3, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 139
    invoke-static {p1}, Lcom/coretools/magnet/line/P2spEngine;->nameFromMagnet(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, v3, Lcom/coretools/magnet/model/LineProbe;->name:Ljava/lang/String;

    .line 140
    iget-object p1, v3, Lcom/coretools/magnet/model/LineProbe;->urls:Ljava/util/List;

    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_3

    const-wide/16 v7, 0x0

    goto :goto_1

    :cond_3
    iget-object p1, v3, Lcom/coretools/magnet/model/LineProbe;->urls:Ljava/util/List;

    invoke-interface {p1, v6}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    invoke-direct {p0, p1}, Lcom/coretools/magnet/line/P2spEngine;->probeSize(Ljava/lang/String;)J

    move-result-wide v7

    :goto_1
    iput-wide v7, v3, Lcom/coretools/magnet/model/LineProbe;->size:J

    .line 141
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v0, v3, Lcom/coretools/magnet/model/LineProbe;->urls:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, " \u4e2a\u955c\u50cf"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, v3, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception p1

    .line 144
    :try_start_2
    iput-boolean v6, v3, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    .line 145
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 146
    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v2

    if-nez v2, :cond_4

    const-string p1, ""

    goto :goto_2

    :cond_4
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_2
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, v3, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto/16 :goto_0

    :catchall_1
    move-exception p1

    .line 149
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    sub-long/2addr v0, v4

    iput-wide v0, v3, Lcom/coretools/magnet/model/LineProbe;->probeMs:J

    .line 150
    throw p1
.end method

.method public setProxy(Ljava/net/Proxy;)V
    .locals 0

    .line 181
    iput-object p1, p0, Lcom/coretools/magnet/line/P2spEngine;->proxy:Ljava/net/Proxy;

    return-void
.end method
