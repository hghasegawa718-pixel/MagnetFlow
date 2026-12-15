.class public Lcom/coretools/magnet/cred/PikpakRegistrar;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"

# interfaces
.implements Lcom/coretools/magnet/cred/AccountRegistrar;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$Mailbox;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$PowResult;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$Box;,
        Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;
    }
.end annotation


# static fields
.field private static final ALNUM:Ljava/lang/String; = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

.field private static final BASE_URL:Ljava/lang/String; = "https://user.mypikpak.com"

.field private static final CAPTCHA_ALGORITHMS:[Ljava/lang/String;

.field private static final CAPTCHA_IMG_BASE:Ljava/lang/String; = "https://ca.turing.captcha.qcloud.com"

.field private static final CHROME_VER_RE:Ljava/util/regex/Pattern;

.field private static final CLIENT_ID:Ljava/lang/String; = "YUMx5nI8ZU8Ap8pm"

.field private static final CLIENT_VERSION:Ljava/lang/String; = "2.0.0"

.field private static final CODE_RE:Ljava/util/regex/Pattern;

.field private static final CONNECT_TIMEOUT_MS:I = 0x3a98

.field private static final DEVICE_SIGN_SECRET_KEY:Ljava/lang/String; = "pikpak_device_sign_2024"

.field private static final DIGITS:Ljava/lang/String; = "0123456789"

.field private static final DRIVE_BASE_URL:Ljava/lang/String; = "https://api-drive.mypikpak.com"

.field private static final HEX:Ljava/lang/String; = "0123456789ABCDEF"

.field private static final LOCALES:[Ljava/lang/String;

.field private static final LOWER_DIGITS:Ljava/lang/String; = "abcdefghijklmnopqrstuvwxyz0123456789"

.field private static final MAILTM:Ljava/lang/String; = "https://api.mail.tm"

.field private static final MAIL_POLL_INTERVAL_MS:J = 0xbb8L

.field private static final MAIL_POLL_TRIES:I = 0x28

.field private static final PACKAGE_NAME:Ljava/lang/String; = "mypikpak.com"

.field private static final PREHANDLE_URL:Ljava/lang/String; = "https://ca.turing.captcha.qcloud.com/cap_union_prehandle"

.field private static final READ_TIMEOUT_MS:I = 0x7530

.field private static final TDC_BASE_URL:Ljava/lang/String; = "https://turing.captcha.qcloud.com"

.field private static final USER_AGENT_FALLBACK:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

.field private static final UTF8:Ljava/nio/charset/Charset;

.field private static final VERIFY_URL:Ljava/lang/String; = "https://turing.captcha.qcloud.com/cap_union_new_verify"


# instance fields
.field private final ctx:Landroid/content/Context;

.field private final modelDirOverride:Ljava/lang/String;

.field private final proxy:Ljava/net/Proxy;

.field private final rnd:Ljava/security/SecureRandom;


# direct methods
.method static constructor <clinit>()V
    .locals 15

    const-string v0, "C9qPpZLN8ucRTaTiUMWYS9cQvWOE"

    const-string v1, "+r6CQVxjzJV6LCV"

    const-string v2, "F"

    const-string v3, "pFJRC"

    const-string v4, "9WXYIDGrwTCz2OiVlgZa90qpECPD6olt"

    const-string v5, "/750aCr4lm/Sly/c"

    const-string v6, "RB+DT/gZCrbV"

    const-string v7, ""

    const-string v8, "CyLsf7hdkIRxRm215hl"

    const-string v9, "7xHvLi2tOYP0Y92b"

    const-string v10, "ZGTXXxu8E/MIWaEDB+Sm/"

    const-string v11, "1UI3"

    const-string v12, "E7fP5Pfijd+7K+t6Tg/NhuLq0eEUVChpJSkrKxpO"

    const-string v13, "ihtqpG6FMt65+Xk+tWUH2"

    const-string v14, "NhXXU9rg4XXdzo7u5o"

    .line 88
    filled-new-array/range {v0 .. v14}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/PikpakRegistrar;->CAPTCHA_ALGORITHMS:[Ljava/lang/String;

    const-string v0, "ja-JP"

    const-string v1, "ko-KR"

    const-string v2, "zh-CN"

    const-string v3, "zh-TW"

    const-string v4, "en-US"

    .line 106
    filled-new-array {v2, v3, v4, v0, v1}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/PikpakRegistrar;->LOCALES:[Ljava/lang/String;

    const-string v0, "UTF-8"

    .line 108
    invoke-static {v0}, Ljava/nio/charset/Charset;->forName(Ljava/lang/String;)Ljava/nio/charset/Charset;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    const-string v0, "\\b(\\d{6})\\b"

    .line 120
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/PikpakRegistrar;->CODE_RE:Ljava/util/regex/Pattern;

    const-string v0, "Chrome/(\\d+)\\."

    .line 121
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/PikpakRegistrar;->CHROME_VER_RE:Ljava/util/regex/Pattern;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 137
    invoke-direct {p0, v0, v0, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    const/4 v0, 0x0

    .line 141
    invoke-direct {p0, p1, v0, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Ljava/net/Proxy;)V
    .locals 1

    const/4 v0, 0x0

    .line 145
    invoke-direct {p0, p1, p2, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Ljava/net/Proxy;Ljava/lang/String;)V
    .locals 1

    .line 148
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 132
    new-instance v0, Ljava/security/SecureRandom;

    invoke-direct {v0}, Ljava/security/SecureRandom;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->rnd:Ljava/security/SecureRandom;

    .line 149
    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->ctx:Landroid/content/Context;

    .line 150
    iput-object p2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->proxy:Ljava/net/Proxy;

    .line 151
    iput-object p3, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->modelDirOverride:Ljava/lang/String;

    return-void
.end method

.method static synthetic access$300(Landroid/graphics/Bitmap;II)[F
    .locals 0

    .line 70
    invoke-static {p0, p1, p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->bitmapToChw(Landroid/graphics/Bitmap;II)[F

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$400(Ljava/util/List;)Ljava/util/List;
    .locals 0

    .line 70
    invoke-static {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->nmsKeep(Ljava/util/List;)Ljava/util/List;

    move-result-object p0

    return-object p0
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

    .line 1310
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

    .line 1311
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

.method private static bearerHeaders(Ljava/lang/String;)Ljava/util/Map;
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

    .line 1176
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    .line 1177
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "Bearer "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const-string v1, "Authorization"

    invoke-interface {v0, v1, p0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p0, "Accept"

    const-string v1, "application/json"

    .line 1178
    invoke-interface {v0, p0, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object v0
.end method

.method private static bitmapToChw(Landroid/graphics/Bitmap;II)[F
    .locals 10

    mul-int v0, p1, p2

    .line 818
    new-array v0, v0, [I

    const/4 v3, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x0

    move-object v1, p0

    move-object v2, v0

    move v4, p1

    move v7, p1

    move v8, p2

    .line 819
    invoke-virtual/range {v1 .. v8}, Landroid/graphics/Bitmap;->getPixels([IIIIIII)V

    mul-int/lit8 p0, p2, 0x3

    mul-int/2addr p0, p1

    .line 820
    new-array p0, p0, [F

    const/4 v1, 0x0

    move v2, v1

    :goto_0
    if-ge v2, p2, :cond_1

    move v3, v1

    :goto_1
    if-ge v3, p1, :cond_0

    mul-int v4, v2, p1

    add-int v5, v4, v3

    .line 823
    aget v5, v0, v5

    shr-int/lit8 v6, v5, 0x10

    and-int/lit16 v6, v6, 0xff

    shr-int/lit8 v7, v5, 0x8

    and-int/lit16 v7, v7, 0xff

    and-int/lit16 v5, v5, 0xff

    mul-int/lit8 v8, p2, 0x0

    mul-int/2addr v8, p1

    add-int/2addr v8, v4

    add-int/2addr v8, v3

    int-to-float v6, v6

    const/high16 v9, 0x437f0000    # 255.0f

    div-float/2addr v6, v9

    .line 827
    aput v6, p0, v8

    mul-int/lit8 v6, p2, 0x1

    mul-int/2addr v6, p1

    add-int/2addr v6, v4

    add-int/2addr v6, v3

    int-to-float v7, v7

    div-float/2addr v7, v9

    .line 828
    aput v7, p0, v6

    mul-int/lit8 v6, p2, 0x2

    mul-int/2addr v6, p1

    add-int/2addr v6, v4

    add-int/2addr v6, v3

    int-to-float v4, v5

    div-float/2addr v4, v9

    .line 829
    aput v4, p0, v6

    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    :cond_0
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_1
    return-object p0
.end method

.method private bodyRequest(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;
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
            "Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;"
        }
    .end annotation

    const/4 v0, 0x0

    .line 1342
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 1343
    :try_start_1
    invoke-virtual {p1, p4}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 p4, 0x1

    .line 1344
    invoke-virtual {p1, p4}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const-string p4, "Content-Type"

    .line 1345
    invoke-virtual {p1, p4, p5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string p4, "Accept"

    const-string p5, "*/*"

    .line 1346
    invoke-virtual {p1, p4, p5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 1347
    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->applyHeaders(Ljava/net/HttpURLConnection;Ljava/util/Map;)V

    .line 1348
    sget-object p2, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p3, p2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p2

    .line 1349
    array-length p3, p2

    invoke-virtual {p1, p3}, Ljava/net/HttpURLConnection;->setFixedLengthStreamingMode(I)V

    .line 1350
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1351
    :try_start_2
    invoke-virtual {p3, p2}, Ljava/io/OutputStream;->write([B)V

    .line 1352
    invoke-virtual {p3}, Ljava/io/OutputStream;->flush()V

    .line 1353
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    .line 1354
    new-instance p4, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object p5

    invoke-direct {p4, p2, p5}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;-><init>(ILjava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 1358
    invoke-static {p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/OutputStream;)V

    .line 1359
    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p4

    :catchall_0
    move-object p3, v0

    goto :goto_0

    :catchall_1
    move-object p1, v0

    move-object p3, p1

    .line 1358
    :catchall_2
    :goto_0
    invoke-static {p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/OutputStream;)V

    .line 1359
    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private static buildQuery(Ljava/util/Map;)Ljava/lang/String;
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

    .line 1067
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    .line 1069
    invoke-interface {p0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p0

    const/4 v1, 0x1

    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/Map$Entry;

    if-nez v1, :cond_0

    const/16 v1, 0x26

    .line 1070
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 1072
    :cond_0
    invoke-interface {v2}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    invoke-static {v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v1, 0x3d

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    invoke-interface {v2}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    invoke-static {v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->urlenc(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 v1, 0x0

    goto :goto_0

    .line 1074
    :cond_1
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static calculateCaptchaSign(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 902
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 903
    sget-object p1, Lcom/coretools/magnet/cred/PikpakRegistrar;->CAPTCHA_ALGORITHMS:[Ljava/lang/String;

    array-length p2, p1

    const/4 p3, 0x0

    :goto_0
    if-ge p3, p2, :cond_0

    aget-object p4, p1, p3

    .line 904
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->md5Hex(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    add-int/lit8 p3, p3, 0x1

    goto :goto_0

    .line 906
    :cond_0
    new-instance p1, Ljava/lang/StringBuilder;

    const-string p2, "1."

    invoke-direct {p1, p2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static chromeVersion(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 972
    sget-object v0, Lcom/coretools/magnet/cred/PikpakRegistrar;->CHROME_VER_RE:Ljava/util/regex/Pattern;

    if-nez p0, :cond_0

    const-string p0, ""

    :cond_0
    invoke-virtual {v0, p0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p0

    .line 973
    invoke-virtual {p0}, Ljava/util/regex/Matcher;->find()Z

    move-result v0

    if-eqz v0, :cond_1

    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p0

    goto :goto_0

    :cond_1
    const-string p0, "149"

    :goto_0
    return-object p0
.end method

.method private static closeQuietly(Ljava/io/InputStream;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 1407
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

    .line 1411
    :try_start_0
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private copyAsset(Ljava/lang/String;Ljava/io/File;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 1210
    invoke-virtual {p2}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {p2}, Ljava/io/File;->length()J

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-lez v0, :cond_0

    return-void

    .line 1211
    :cond_0
    invoke-virtual {p2}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v0

    if-eqz v0, :cond_1

    .line 1212
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_1

    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z

    :cond_1
    const/4 v0, 0x0

    .line 1216
    :try_start_0
    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->ctx:Landroid/content/Context;

    invoke-virtual {v1}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v1

    invoke-virtual {v1, p1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 1217
    :try_start_1
    new-instance v1, Ljava/io/FileOutputStream;

    invoke-direct {v1, p2}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    const/16 p2, 0x2000

    :try_start_2
    new-array p2, p2, [B

    .line 1220
    :goto_0
    invoke-virtual {p1, p2}, Ljava/io/InputStream;->read([B)I

    move-result v0

    if-lez v0, :cond_2

    const/4 v2, 0x0

    invoke-virtual {v1, p2, v2, v0}, Ljava/io/OutputStream;->write([BII)V

    goto :goto_0

    .line 1221
    :cond_2
    invoke-virtual {v1}, Ljava/io/OutputStream;->flush()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 1223
    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    .line 1224
    invoke-static {v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/OutputStream;)V

    return-void

    :catchall_0
    move-exception p2

    goto :goto_1

    :catchall_1
    move-exception p2

    move-object v1, v0

    :goto_1
    move-object v0, p1

    goto :goto_2

    :catchall_2
    move-exception p2

    move-object v1, v0

    .line 1223
    :goto_2
    invoke-static {v0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    .line 1224
    invoke-static {v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/OutputStream;)V

    .line 1225
    throw p2
.end method

.method private createMailbox()Lcom/coretools/magnet/cred/PikpakRegistrar$Mailbox;
    .locals 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "https://api.mail.tm/domains"

    const/4 v1, 0x0

    .line 1101
    invoke-direct {p0, v0, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object v0

    const/16 v2, 0xc8

    const/4 v3, 0x0

    const-string v4, "euploading.com"

    if-eqz v0, :cond_1

    .line 1102
    iget v5, v0, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    if-ne v5, v2, :cond_1

    invoke-virtual {v0}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v5

    if-eqz v5, :cond_1

    .line 1103
    invoke-virtual {v0}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v0

    const-string v5, "hydra:member"

    invoke-virtual {v0, v5}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    if-eqz v0, :cond_1

    .line 1104
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v5

    if-lez v5, :cond_1

    move v5, v3

    .line 1105
    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-ge v5, v6, :cond_1

    .line 1106
    invoke-virtual {v0, v5}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    if-eqz v6, :cond_0

    const-string v7, "isActive"

    const/4 v8, 0x1

    .line 1107
    invoke-virtual {v6, v7, v8}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v7

    if-eqz v7, :cond_0

    const-string v0, "domain"

    .line 1108
    invoke-virtual {v6, v0, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    goto :goto_1

    :cond_0
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 1115
    :cond_1
    :goto_1
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v5, "pik"

    invoke-direct {v0, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v5, "0123456789"

    const/16 v6, 0x9

    invoke-direct {p0, v5, v6}, Lcom/coretools/magnet/cred/PikpakRegistrar;->randomFrom(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, "@"

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 1116
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "Aa1"

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v5, "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

    const/16 v6, 0xa

    invoke-direct {p0, v5, v6}, Lcom/coretools/magnet/cred/PikpakRegistrar;->randomFrom(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, "!"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    move v5, v3

    :goto_2
    const-wide/16 v6, 0x7d0

    const-string v8, "password"

    const-string v9, "address"

    const/4 v10, 0x6

    if-ge v5, v10, :cond_3

    .line 1119
    filled-new-array {v9, v0, v8, v4}, [Ljava/lang/String;

    move-result-object v11

    invoke-static {v11}, Lcom/coretools/magnet/cred/PikpakRegistrar;->json([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    const-string v12, "https://api.mail.tm/accounts"

    invoke-direct {p0, v12, v1, v11}, Lcom/coretools/magnet/cred/PikpakRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object v11

    if-eqz v11, :cond_2

    .line 1120
    iget v12, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    if-eq v12, v2, :cond_3

    iget v11, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 v12, 0xc9

    if-ne v11, v12, :cond_2

    goto :goto_3

    .line 1121
    :cond_2
    invoke-static {v6, v7}, Lcom/coretools/magnet/cred/PikpakRegistrar;->sleepQuiet(J)V

    add-int/lit8 v5, v5, 0x1

    goto :goto_2

    :cond_3
    :goto_3
    if-ge v3, v10, :cond_5

    .line 1126
    filled-new-array {v9, v0, v8, v4}, [Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->json([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    const-string v11, "https://api.mail.tm/token"

    invoke-direct {p0, v11, v1, v5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object v5

    if-eqz v5, :cond_4

    .line 1127
    iget v11, v5, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    if-ne v11, v2, :cond_4

    invoke-virtual {v5}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v11

    if-eqz v11, :cond_4

    .line 1128
    invoke-virtual {v5}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v5

    const-string v11, "token"

    const-string v12, ""

    invoke-virtual {v5, v11, v12}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 1129
    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v11

    if-lez v11, :cond_4

    move-object v1, v5

    goto :goto_4

    .line 1131
    :cond_4
    invoke-static {v6, v7}, Lcom/coretools/magnet/cred/PikpakRegistrar;->sleepQuiet(J)V

    add-int/lit8 v3, v3, 0x1

    goto :goto_3

    :cond_5
    :goto_4
    if-eqz v1, :cond_6

    .line 1135
    new-instance v2, Lcom/coretools/magnet/cred/PikpakRegistrar$Mailbox;

    invoke-direct {v2, v0, v4, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Mailbox;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-object v2

    .line 1133
    :cond_6
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "mail.tm token \u5931\u8d25"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static crop(Landroid/graphics/Bitmap;IIIII)Landroid/graphics/Bitmap;
    .locals 2

    sub-int/2addr p1, p5

    const/4 v0, 0x0

    .line 836
    invoke-static {v0, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    sub-int/2addr p2, p5

    .line 837
    invoke-static {v0, p2}, Ljava/lang/Math;->max(II)I

    move-result p2

    .line 838
    invoke-virtual {p0}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v1

    add-int/2addr p3, p5

    invoke-static {v1, p3}, Ljava/lang/Math;->min(II)I

    move-result p3

    .line 839
    invoke-virtual {p0}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v1

    add-int/2addr p4, p5

    invoke-static {v1, p4}, Ljava/lang/Math;->min(II)I

    move-result p4

    if-le p3, p1, :cond_1

    if-gt p4, p2, :cond_0

    goto :goto_0

    :cond_0
    sub-int/2addr p3, p1

    sub-int/2addr p4, p2

    .line 841
    invoke-static {p0, p1, p2, p3, p4}, Landroid/graphics/Bitmap;->createBitmap(Landroid/graphics/Bitmap;IIII)Landroid/graphics/Bitmap;

    move-result-object p0

    return-object p0

    :cond_1
    :goto_0
    const/4 p1, 0x1

    .line 840
    invoke-static {p0, v0, v0, p1, p1}, Landroid/graphics/Bitmap;->createBitmap(Landroid/graphics/Bitmap;IIII)Landroid/graphics/Bitmap;

    move-result-object p0

    return-object p0
.end method

.method private static disconnect(Ljava/net/HttpURLConnection;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 1415
    :try_start_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private doRegister(Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;)Ljava/util/Map;
    .locals 13
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;",
            "Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;",
            ")",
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

    .line 179
    invoke-direct {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->randomUserAgent()Ljava/lang/String;

    move-result-object v7

    .line 180
    invoke-static {}, Lcom/coretools/magnet/cred/PikpakRegistrar;->generateDeviceId()Ljava/lang/String;

    move-result-object v8

    .line 181
    sget-object v0, Lcom/coretools/magnet/cred/PikpakRegistrar;->LOCALES:[Ljava/lang/String;

    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->rnd:Ljava/security/SecureRandom;

    array-length v2, v0

    invoke-virtual {v1, v2}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v1

    aget-object v9, v0, v1

    .line 182
    invoke-direct {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->randomPassword()Ljava/lang/String;

    move-result-object v10

    .line 185
    invoke-direct {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->createMailbox()Lcom/coretools/magnet/cred/PikpakRegistrar$Mailbox;

    move-result-object v11

    .line 186
    iget-object v12, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$Mailbox;->address:Ljava/lang/String;

    .line 189
    invoke-direct {p0, v8, v7, v9}, Lcom/coretools/magnet/cred/PikpakRegistrar;->getInitialCaptchaToken(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    move-object v0, p0

    move-object v1, v8

    move-object v2, v7

    move-object v3, v9

    move-object v5, v12

    .line 192
    invoke-direct/range {v0 .. v5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->initCaptchaTokenAction(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 195
    invoke-direct {p0, p1, p2, v7}, Lcom/coretools/magnet/cred/PikpakRegistrar;->protocolSolveCaptcha(Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;

    move-result-object p1

    .line 198
    iget-object v5, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;->ticket:Ljava/lang/String;

    iget-object v6, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;->randstr:Ljava/lang/String;

    invoke-direct/range {v0 .. v6}, Lcom/coretools/magnet/cred/PikpakRegistrar;->exchangeTicketForJwt(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    move-object v5, v12

    .line 201
    invoke-direct/range {v0 .. v5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->sendVerification(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 204
    iget-object p2, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$Mailbox;->token:Ljava/lang/String;

    invoke-direct {p0, p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->waitForCode(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 207
    invoke-direct {p0, v8, v7, p1, v4}, Lcom/coretools/magnet/cred/PikpakRegistrar;->verifyCode(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    move-object v3, v12

    move-object v6, v10

    .line 210
    invoke-direct/range {v0 .. v6}, Lcom/coretools/magnet/cred/PikpakRegistrar;->signup(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;

    move-result-object p1

    .line 212
    new-instance p2, Ljava/util/LinkedHashMap;

    invoke-direct {p2}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v0, "access_token"

    .line 213
    iget-object v1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;->accessToken:Ljava/lang/String;

    invoke-interface {p2, v0, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v0, "refresh_token"

    .line 214
    iget-object v1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;->refreshToken:Ljava/lang/String;

    invoke-interface {p2, v0, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v0, "device_id"

    .line 215
    invoke-interface {p2, v0, v8}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v0, "email"

    .line 216
    invoke-interface {p2, v0, v12}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v0, "password"

    .line 217
    invoke-interface {p2, v0, v10}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 218
    iget-object v0, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;->userId:Ljava/lang/String;

    if-eqz v0, :cond_0

    iget-object v0, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;->userId:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_0

    const-string v0, "user_id"

    .line 219
    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;->userId:Ljava/lang/String;

    invoke-interface {p2, v0, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :cond_0
    return-object p2
.end method

.method private downloadBytes(Ljava/lang/String;Ljava/lang/String;)[B
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "\u4e0b\u8f7d\u5931\u8d25 "

    const/4 v1, 0x0

    .line 1367
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object v2
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    :try_start_1
    const-string v3, "GET"

    .line 1368
    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const-string v3, "Accept"

    const-string v4, "*/*"

    .line 1369
    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v3, "Referer"

    if-nez p2, :cond_0

    const-string p2, "https://user.mypikpak.com/"

    .line 1370
    :cond_0
    invoke-virtual {v2, v3, p2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 1371
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    const/16 v3, 0xc8

    const-string v4, ": "

    if-ne p2, v3, :cond_3

    .line 1373
    :try_start_2
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v1

    .line 1374
    new-instance p2, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p2}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v0, 0x2000

    new-array v0, v0, [B

    .line 1377
    :goto_0
    invoke-virtual {v1, v0}, Ljava/io/InputStream;->read([B)I

    move-result v3

    if-lez v3, :cond_1

    const/4 v5, 0x0

    invoke-virtual {p2, v0, v5, v3}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 1378
    :cond_1
    invoke-virtual {p2}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p2

    .line 1379
    array-length v0, p2
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    const/16 v3, 0x18

    if-lt v0, v3, :cond_2

    .line 1384
    invoke-static {v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    .line 1385
    invoke-static {v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p2

    .line 1379
    :cond_2
    :try_start_3
    new-instance v0, Ljava/lang/Exception;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "\u4e0b\u8f7d\u5185\u5bb9\u8fc7\u5c0f "

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    array-length p2, p2

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 1372
    :cond_3
    new-instance v3, Ljava/lang/Exception;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v5, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v3, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v3
    :try_end_3
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    :catchall_0
    move-exception p1

    goto :goto_2

    :catch_0
    move-exception p1

    move-object p2, v1

    move-object v1, v2

    goto :goto_1

    :catchall_1
    move-exception p1

    move-object v2, v1

    goto :goto_2

    :catch_1
    move-exception p1

    move-object p2, v1

    .line 1382
    :goto_1
    :try_start_4
    new-instance v0, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "\u4e0b\u8f7d\u5931\u8d25: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :catchall_2
    move-exception p1

    move-object v2, v1

    move-object v1, p2

    .line 1384
    :goto_2
    invoke-static {v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    .line 1385
    invoke-static {v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    .line 1386
    throw p1
.end method

.method private exchangeTicketForJwt(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 287
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    .line 288
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    sget-object v2, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {v1, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v1

    invoke-static {v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->sha1([B)[B

    move-result-object v1

    const/4 v2, 0x2

    invoke-static {v1, v2}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object v1

    .line 290
    new-instance v2, Ljava/util/LinkedHashMap;

    invoke-direct {v2}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v3, "deviceid"

    .line 291
    invoke-interface {v2, v3, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v3, "captcha_token"

    .line 292
    invoke-interface {v2, v3, p4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v4, "type"

    const-string v5, "txCaptcha"

    .line 293
    invoke-interface {v2, v4, v5}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v4, "result"

    const-string v5, "0"

    .line 294
    invoke-interface {v2, v4, v5}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v4, "data"

    .line 295
    invoke-interface {v2, v4, p5}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p5, "rand_str"

    .line 296
    invoke-interface {v2, p5, p6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p5, "request_id"

    .line 297
    invoke-interface {v2, p5, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p5, "sign"

    .line 298
    invoke-interface {v2, p5, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const/4 p5, 0x0

    .line 300
    invoke-direct {p0, p1, p2, p5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->pikpakHeaders(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Ljava/util/Map;

    move-result-object p1

    const-string p2, "accept-language"

    .line 301
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "x-captcha-token"

    .line 302
    invoke-interface {p1, p2, p4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "Origin"

    const-string p3, "https://mypikpak.com"

    .line 303
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "Referer"

    const-string p3, "https://mypikpak.com/"

    .line 304
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 306
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "https://user.mypikpak.com/credit/v1/report?"

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->buildQuery(Ljava/util/Map;)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p0, p2, p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p1

    if-eqz p1, :cond_0

    .line 307
    iget p2, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 p3, 0xc8

    if-ne p2, p3, :cond_0

    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    if-eqz p2, :cond_0

    .line 308
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, ""

    invoke-virtual {p1, v3, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 309
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2

    if-lez p2, :cond_0

    invoke-virtual {p1, p4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-nez p2, :cond_0

    return-object p1

    :cond_0
    return-object p4
.end method

.method private static extractCode(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    .line 1171
    :cond_0
    sget-object v1, Lcom/coretools/magnet/cred/PikpakRegistrar;->CODE_RE:Ljava/util/regex/Pattern;

    invoke-virtual {v1, p0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p0

    .line 1172
    invoke-virtual {p0}, Ljava/util/regex/Matcher;->find()Z

    move-result v1

    if-eqz v1, :cond_1

    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v0

    :cond_1
    return-object v0
.end method

.method private fetchPrehandle(Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 453
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v1, "aid"

    const-string v2, "189981187"

    .line 454
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "protocol"

    const-string v2, "https"

    .line 455
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "accver"

    const-string v2, "1"

    .line 456
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "showtype"

    const-string v3, "popup"

    .line 457
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 458
    sget-object v1, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v1

    const/4 v3, 0x2

    invoke-static {v1, v3}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object v1

    const-string v3, "ua"

    invoke-interface {v0, v3, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "noheader"

    .line 459
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "fb"

    const-string v3, "0"

    .line 460
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "isJsVersion"

    const-string v4, "3"

    .line 461
    invoke-interface {v0, v1, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "aged"

    .line 462
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "enableAged"

    .line 463
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "enableDarkMode"

    .line 464
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "grayscale"

    .line 465
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "clientype"

    const-string v4, "2"

    .line 466
    invoke-interface {v0, v1, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "userLanguage"

    const-string v5, "zh-cn"

    .line 467
    invoke-interface {v0, v1, v5}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "cap_cd"

    const-string v6, ""

    .line 468
    invoke-interface {v0, v1, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "uid"

    .line 469
    invoke-interface {v0, v1, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "lang"

    .line 470
    invoke-interface {v0, v1, v5}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "entry_url"

    const-string v5, "https://user.mypikpak.com/captcha/v2/txCaptcha.html"

    .line 471
    invoke-interface {v0, v1, v5}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "elder_captcha"

    .line 472
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "js"

    const-string v3, "https://global.turing.captcha.gtimg.com/tgJNCap-global.203d0ca0.js"

    .line 473
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "login_appid"

    .line 474
    invoke-interface {v0, v1, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "wb"

    .line 475
    invoke-interface {v0, v1, v4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "subsid"

    .line 476
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "sess"

    .line 477
    invoke-interface {v0, v1, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 479
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "https://ca.turing.captcha.qcloud.com/cap_union_prehandle?"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {v0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->buildQuery(Ljava/util/Map;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 480
    new-instance v1, Ljava/util/HashMap;

    invoke-direct {v1}, Ljava/util/HashMap;-><init>()V

    const-string v2, "User-Agent"

    .line 481
    invoke-interface {v1, v2, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "Referer"

    const-string v2, "https://user.mypikpak.com/"

    .line 482
    invoke-interface {v1, p1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "Accept"

    const-string v2, "*/*"

    .line 483
    invoke-interface {v1, p1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 485
    invoke-direct {p0, v0, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p1

    if-eqz p1, :cond_1

    .line 486
    iget v0, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 v1, 0xc8

    if-eq v0, v1, :cond_0

    goto :goto_0

    .line 489
    :cond_0
    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->parsePrehandle(Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;

    move-result-object p1

    return-object p1

    .line 487
    :cond_1
    :goto_0
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "prehandle "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p1, :cond_2

    const-string p1, "network"

    goto :goto_1

    :cond_2
    iget p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    invoke-static {p1}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object p1

    :goto_1
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static generateDeviceId()Ljava/lang/String;
    .locals 3

    .line 910
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "-"

    const-string v2, ""

    invoke-virtual {v0, v1, v2}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method private static generateDeviceSign(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    .line 914
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    invoke-static {v0, v1}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v0

    .line 915
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "YUMx5nI8ZU8Ap8pm2.0.0mypikpak.com"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "pikpak_device_sign_2024"

    .line 916
    invoke-static {v1, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->hmacSha256Hex(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 917
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "wdi10."

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p0, "."

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 p0, 0x0

    const/16 v2, 0x20

    invoke-virtual {v0, p0, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;"
        }
    .end annotation

    const/4 v0, 0x0

    .line 1318
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :try_start_1
    const-string v1, "GET"

    .line 1319
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 1320
    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->applyHeaders(Ljava/net/HttpURLConnection;Ljava/util/Map;)V

    .line 1321
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    .line 1322
    new-instance v1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, p2, v2}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;-><init>(ILjava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 1326
    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v1

    :catchall_0
    move-object p1, v0

    :catchall_1
    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private getInitialCaptchaToken(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 229
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    invoke-static {v0, v1}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v0

    const-string v1, "YUMx5nI8ZU8Ap8pm"

    const-string v2, "2.0.0"

    const-string v3, "mypikpak.com"

    .line 230
    invoke-static {v1, v2, v3, p1, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->calculateCaptchaSign(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 232
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "captcha_sign"

    .line 233
    invoke-virtual {v5, v6, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v4, "client_version"

    .line 234
    invoke-virtual {v5, v4, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "package_name"

    .line 235
    invoke-virtual {v5, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "user_id"

    const-string v3, ""

    .line 236
    invoke-virtual {v5, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "timestamp"

    .line 237
    invoke-virtual {v5, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 239
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "client_id"

    .line 240
    invoke-virtual {v0, v2, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "action"

    const-string v2, "POST:/config/v1/drive"

    .line 241
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "device_id"

    .line 242
    invoke-virtual {v0, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "meta"

    .line 243
    invoke-virtual {v0, v1, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const/4 v1, 0x0

    .line 245
    invoke-direct {p0, p1, p2, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->pikpakHeaders(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Ljava/util/Map;

    move-result-object p1

    const-string p2, "accept-language"

    .line 246
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "Origin"

    const-string p3, "https://mypikpak.com"

    .line 247
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "Referer"

    const-string p3, "https://mypikpak.com/"

    .line 248
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "https://user.mypikpak.com/v1/shield/captcha/init"

    .line 250
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-direct {p0, p2, p1, p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p1

    if-eqz p1, :cond_3

    .line 252
    iget p2, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 p3, 0xcc

    if-ne p2, p3, :cond_0

    return-object v1

    .line 253
    :cond_0
    iget p2, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 p3, 0xc8

    if-ne p2, p3, :cond_2

    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    if-eqz p2, :cond_2

    .line 254
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, "captcha_token"

    invoke-virtual {p2, p3, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 255
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p3

    if-eqz p3, :cond_1

    return-object p2

    :cond_1
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string v0, "captcha/init \u65e0 captcha_token: "

    invoke-direct {p3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2

    .line 253
    :cond_2
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string v0, "captcha/init "

    invoke-direct {p3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget v0, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, " "

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2

    .line 251
    :cond_3
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "captcha/init \u7f51\u7edc\u5931\u8d25"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static hex([B)Ljava/lang/String;
    .locals 6

    .line 1033
    new-instance v0, Ljava/lang/StringBuilder;

    array-length v1, p0

    mul-int/lit8 v1, v1, 0x2

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 1034
    array-length v1, p0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_0

    aget-byte v3, p0, v2

    shr-int/lit8 v4, v3, 0x4

    and-int/lit8 v4, v4, 0xf

    const-string v5, "0123456789ABCDEF"

    .line 1035
    invoke-virtual {v5, v4}, Ljava/lang/String;->charAt(I)C

    move-result v4

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    and-int/lit8 v3, v3, 0xf

    invoke-virtual {v5, v3}, Ljava/lang/String;->charAt(I)C

    move-result v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 1037
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static hmacSha256Hex(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    const-string v0, "HmacSHA256"

    .line 1024
    :try_start_0
    invoke-static {v0}, Ljavax/crypto/Mac;->getInstance(Ljava/lang/String;)Ljavax/crypto/Mac;

    move-result-object v1

    .line 1025
    new-instance v2, Ljavax/crypto/spec/SecretKeySpec;

    sget-object v3, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v3}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    invoke-direct {v2, p0, v0}, Ljavax/crypto/spec/SecretKeySpec;-><init>([BLjava/lang/String;)V

    invoke-virtual {v1, v2}, Ljavax/crypto/Mac;->init(Ljava/security/Key;)V

    .line 1026
    invoke-virtual {p1, v3}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    invoke-virtual {v1, p0}, Ljavax/crypto/Mac;->doFinal([B)[B

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->hex([B)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    :catch_0
    move-exception p0

    .line 1028
    new-instance p1, Ljava/lang/RuntimeException;

    invoke-direct {p1, p0}, Ljava/lang/RuntimeException;-><init>(Ljava/lang/Throwable;)V

    throw p1
.end method

.method private initCaptchaTokenAction(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 260
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "email"

    .line 261
    invoke-virtual {v0, v1, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 263
    new-instance p5, Lorg/json/JSONObject;

    invoke-direct {p5}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "client_id"

    const-string v2, "YUMx5nI8ZU8Ap8pm"

    .line 264
    invoke-virtual {p5, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "action"

    const-string v2, "POST:/v1/auth/verification"

    .line 265
    invoke-virtual {p5, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "device_id"

    .line 266
    invoke-virtual {p5, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "meta"

    .line 267
    invoke-virtual {p5, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v0, "captcha_token"

    if-eqz p4, :cond_0

    .line 268
    invoke-virtual {p4}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_0

    .line 269
    invoke-virtual {p5, v0, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    :cond_0
    const/4 p4, 0x0

    .line 272
    invoke-direct {p0, p1, p2, p4}, Lcom/coretools/magnet/cred/PikpakRegistrar;->pikpakHeaders(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Ljava/util/Map;

    move-result-object p1

    const-string p2, "accept-language"

    .line 273
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "Origin"

    const-string p3, "https://mypikpak.com"

    .line 274
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "Referer"

    const-string p3, "https://mypikpak.com/"

    .line 275
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "https://user.mypikpak.com/v1/shield/captcha/init"

    .line 277
    invoke-virtual {p5}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-direct {p0, p2, p1, p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p1

    if-eqz p1, :cond_3

    .line 278
    iget p2, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 p3, 0xc8

    if-ne p2, p3, :cond_3

    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    if-nez p2, :cond_1

    goto :goto_0

    .line 281
    :cond_1
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, ""

    invoke-virtual {p2, v0, p3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 282
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p3

    if-eqz p3, :cond_2

    return-object p2

    :cond_2
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string p4, "captcha/init(action) \u65e0 captcha_token: "

    invoke-direct {p3, p4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2

    .line 279
    :cond_3
    :goto_0
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string p4, "captcha/init(action) "

    invoke-direct {p3, p4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p1, :cond_4

    const-string p1, "network"

    goto :goto_1

    :cond_4
    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    iget p5, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    invoke-virtual {p4, p5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p5, " "

    invoke-virtual {p4, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {p4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_1
    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2
.end method

.method private static iou(Lcom/coretools/magnet/cred/PikpakRegistrar$Box;Lcom/coretools/magnet/cred/PikpakRegistrar$Box;)F
    .locals 5

    .line 804
    iget v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x1:F

    iget v1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x1:F

    invoke-static {v0, v1}, Ljava/lang/Math;->max(FF)F

    move-result v0

    .line 805
    iget v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y1:F

    iget v2, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y1:F

    invoke-static {v1, v2}, Ljava/lang/Math;->max(FF)F

    move-result v1

    .line 806
    iget v2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x2:F

    iget v3, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x2:F

    invoke-static {v2, v3}, Ljava/lang/Math;->min(FF)F

    move-result v2

    .line 807
    iget v3, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y2:F

    iget v4, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y2:F

    invoke-static {v3, v4}, Ljava/lang/Math;->min(FF)F

    move-result v3

    sub-float/2addr v2, v0

    const/high16 v0, 0x3f800000    # 1.0f

    add-float/2addr v2, v0

    const/4 v4, 0x0

    .line 808
    invoke-static {v4, v2}, Ljava/lang/Math;->max(FF)F

    move-result v2

    sub-float/2addr v3, v1

    add-float/2addr v3, v0

    .line 809
    invoke-static {v4, v3}, Ljava/lang/Math;->max(FF)F

    move-result v1

    mul-float/2addr v2, v1

    .line 811
    iget v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x2:F

    iget v3, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x1:F

    sub-float/2addr v1, v3

    add-float/2addr v1, v0

    iget v3, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y2:F

    iget p0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y1:F

    sub-float/2addr v3, p0

    add-float/2addr v3, v0

    mul-float/2addr v1, v3

    .line 812
    iget p0, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x2:F

    iget v3, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x1:F

    sub-float/2addr p0, v3

    add-float/2addr p0, v0

    iget v3, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y2:F

    iget p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y1:F

    sub-float/2addr v3, p1

    add-float/2addr v3, v0

    mul-float/2addr p0, v3

    add-float/2addr v1, p0

    sub-float/2addr v1, v2

    div-float/2addr v2, v1

    return v2
.end method

.method private static varargs json([Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    .line 1183
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const/4 v1, 0x0

    :goto_0
    add-int/lit8 v2, v1, 0x1

    .line 1184
    array-length v3, p0

    if-ge v2, v3, :cond_0

    .line 1185
    :try_start_0
    aget-object v3, p0, v1

    aget-object v2, p0, v2

    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    add-int/lit8 v1, v1, 0x2

    goto :goto_0

    .line 1187
    :cond_0
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private matchIcons(Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;Landroid/graphics/Bitmap;Ljava/util/List;[Landroid/graphics/Bitmap;)[Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;
    .locals 17
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;",
            "Landroid/graphics/Bitmap;",
            "Ljava/util/List<",
            "[I>;[",
            "Landroid/graphics/Bitmap;",
            ")[",
            "Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v0, p3

    .line 864
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    const/4 v2, 0x0

    move v3, v2

    :goto_0
    const/4 v4, 0x2

    const/4 v5, 0x1

    const/4 v6, 0x3

    if-ge v3, v6, :cond_1

    .line 866
    aget-object v7, p4, v3

    move v8, v2

    .line 867
    :goto_1
    invoke-interface/range {p3 .. p3}, Ljava/util/List;->size()I

    move-result v9

    if-ge v8, v9, :cond_0

    .line 868
    invoke-interface {v0, v8}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v9

    check-cast v9, [I

    .line 869
    aget v11, v9, v2

    aget v12, v9, v5

    aget v13, v9, v4

    aget v14, v9, v6

    const/4 v15, 0x2

    move-object/from16 v10, p2

    invoke-static/range {v10 .. v15}, Lcom/coretools/magnet/cred/PikpakRegistrar;->crop(Landroid/graphics/Bitmap;IIIII)Landroid/graphics/Bitmap;

    move-result-object v9

    move-object/from16 v10, p1

    .line 870
    invoke-virtual {v10, v7, v9}, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;->compare(Landroid/graphics/Bitmap;Landroid/graphics/Bitmap;)F

    move-result v9

    .line 871
    new-instance v11, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;

    invoke-direct {v11, v9, v3, v8}, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;-><init>(FII)V

    invoke-interface {v1, v11}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    add-int/lit8 v8, v8, 0x1

    goto :goto_1

    :cond_0
    move-object/from16 v10, p1

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 874
    :cond_1
    new-instance v3, Lcom/coretools/magnet/cred/PikpakRegistrar$2;

    move-object/from16 v7, p0

    invoke-direct {v3, v7}, Lcom/coretools/magnet/cred/PikpakRegistrar$2;-><init>(Lcom/coretools/magnet/cred/PikpakRegistrar;)V

    invoke-static {v1, v3}, Ljava/util/Collections;->sort(Ljava/util/List;Ljava/util/Comparator;)V

    .line 880
    invoke-interface/range {p3 .. p3}, Ljava/util/List;->size()I

    move-result v3

    new-array v3, v3, [Z

    new-array v8, v6, [Z

    new-array v9, v6, [Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;

    .line 884
    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    move v10, v2

    :cond_2
    :goto_2
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v11

    if-eqz v11, :cond_4

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v11

    check-cast v11, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;

    .line 885
    iget v12, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->i:I

    aget-boolean v12, v8, v12

    if-nez v12, :cond_2

    iget v12, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->j:I

    aget-boolean v12, v3, v12

    if-eqz v12, :cond_3

    goto :goto_2

    .line 886
    :cond_3
    iget v12, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->j:I

    invoke-interface {v0, v12}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v12

    check-cast v12, [I

    .line 887
    iget v13, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->i:I

    new-instance v14, Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;

    aget v15, v12, v2

    aget v16, v12, v4

    add-int v15, v15, v16

    div-int/2addr v15, v4

    aget v16, v12, v5

    aget v12, v12, v6

    add-int v16, v16, v12

    div-int/lit8 v12, v16, 0x2

    invoke-direct {v14, v15, v12}, Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;-><init>(II)V

    aput-object v14, v9, v13

    .line 888
    iget v12, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->i:I

    aput-boolean v5, v8, v12

    .line 889
    iget v11, v11, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->j:I

    aput-boolean v5, v3, v11

    add-int/lit8 v10, v10, 0x1

    if-ne v10, v6, :cond_2

    :cond_4
    if-lt v10, v6, :cond_5

    return-object v9

    .line 893
    :cond_5
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "Siamese \u5339\u914d\u4e0d\u8db3 3"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static md5Hex(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    :try_start_0
    const-string v0, "MD5"

    .line 1006
    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    .line 1007
    sget-object v1, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->hex([B)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    :catch_0
    move-exception p0

    .line 1009
    new-instance v0, Ljava/lang/RuntimeException;

    invoke-direct {v0, p0}, Ljava/lang/RuntimeException;-><init>(Ljava/lang/Throwable;)V

    throw v0
.end method

.method private static nmsKeep(Ljava/util/List;)Ljava/util/List;
    .locals 7
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/cred/PikpakRegistrar$Box;",
            ">;)",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/cred/PikpakRegistrar$Box;",
            ">;"
        }
    .end annotation

    .line 782
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0, p0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 783
    new-instance p0, Lcom/coretools/magnet/cred/PikpakRegistrar$1;

    invoke-direct {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar$1;-><init>()V

    invoke-static {v0, p0}, Ljava/util/Collections;->sort(Ljava/util/List;Ljava/util/Comparator;)V

    .line 789
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result p0

    new-array p0, p0, [Z

    .line 790
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    const/4 v2, 0x0

    .line 791
    :goto_0
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v3

    if-ge v2, v3, :cond_4

    .line 792
    aget-boolean v3, p0, v2

    if-eqz v3, :cond_0

    goto :goto_3

    .line 793
    :cond_0
    invoke-interface {v0, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;

    .line 794
    invoke-interface {v1, v3}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    add-int/lit8 v4, v2, 0x1

    .line 795
    :goto_1
    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v5

    if-ge v4, v5, :cond_3

    .line 796
    aget-boolean v5, p0, v4

    if-eqz v5, :cond_1

    goto :goto_2

    .line 797
    :cond_1
    invoke-interface {v0, v4}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;

    invoke-static {v3, v5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->iou(Lcom/coretools/magnet/cred/PikpakRegistrar$Box;Lcom/coretools/magnet/cred/PikpakRegistrar$Box;)F

    move-result v5

    const v6, 0x3e99999a    # 0.3f

    cmpl-float v5, v5, v6

    if-lez v5, :cond_2

    const/4 v5, 0x1

    aput-boolean v5, p0, v4

    :cond_2
    :goto_2
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    :cond_3
    :goto_3
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_4
    return-object v1
.end method

.method private open(Ljava/lang/String;)Ljava/net/HttpURLConnection;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 1298
    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 1299
    iget-object p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->proxy:Ljava/net/Proxy;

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

    .line 1300
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v0, 0x7530

    .line 1301
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v0, 0x1

    .line 1302
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const/4 v0, 0x0

    .line 1303
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    const-string v0, "User-Agent"

    const-string v1, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

    .line 1304
    invoke-virtual {p1, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    return-object p1
.end method

.method private parsePrehandle(Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;
    .locals 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, ""

    if-nez p1, :cond_0

    move-object p1, v0

    goto :goto_0

    .line 493
    :cond_0
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    :goto_0
    const-string v1, "("

    .line 494
    invoke-virtual {p1, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    const/4 v2, 0x1

    if-eqz v1, :cond_1

    const-string v1, ")"

    invoke-virtual {p1, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 495
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v1

    sub-int/2addr v1, v2

    invoke-virtual {p1, v2, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p1

    goto :goto_1

    :cond_1
    const/16 v1, 0x28

    .line 497
    invoke-virtual {p1, v1}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    const/16 v3, 0x29

    .line 498
    invoke-virtual {p1, v3}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v3

    if-lez v1, :cond_2

    .line 499
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v4

    sub-int/2addr v4, v2

    if-ne v3, v4, :cond_2

    add-int/2addr v1, v2

    invoke-virtual {p1, v1, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p1

    .line 501
    :cond_2
    :goto_1
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v3, "data"

    .line 502
    invoke-virtual {v1, v3}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v3

    const/4 v4, 0x0

    if-eqz v3, :cond_c

    const-string p1, "dyn_show_info"

    .line 504
    invoke-virtual {v3, p1}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    const/4 v5, 0x0

    if-nez p1, :cond_3

    move-object v6, v5

    goto :goto_2

    :cond_3
    const-string v6, "bg_elem_cfg"

    .line 505
    invoke-virtual {p1, v6}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v6

    :goto_2
    const-string v7, "comm_captcha_cfg"

    .line 506
    invoke-virtual {v3, v7}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v3

    if-nez v6, :cond_4

    move-object v7, v0

    goto :goto_3

    :cond_4
    const-string v7, "img_url"

    .line 508
    invoke-virtual {v6, v7, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    :goto_3
    if-nez p1, :cond_5

    move-object p1, v0

    goto :goto_4

    :cond_5
    const-string v8, "sprite_url"

    .line 509
    invoke-virtual {p1, v8, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    :goto_4
    if-nez v3, :cond_6

    move-object v8, v0

    goto :goto_5

    :cond_6
    const-string v8, "tdc_path"

    .line 510
    invoke-virtual {v3, v8, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    :goto_5
    if-nez v3, :cond_7

    move-object v3, v5

    goto :goto_6

    :cond_7
    const-string v9, "pow_cfg"

    .line 511
    invoke-virtual {v3, v9}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v3

    :goto_6
    if-nez v3, :cond_8

    .line 512
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    :cond_8
    const/16 v9, 0x1e0

    const/16 v10, 0x2a0

    if-eqz v6, :cond_9

    const-string v11, "size_2d"

    .line 517
    invoke-virtual {v6, v11}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v6

    if-eqz v6, :cond_9

    .line 518
    invoke-virtual {v6}, Lorg/json/JSONArray;->length()I

    move-result v11

    const/4 v12, 0x2

    if-lt v11, v12, :cond_9

    .line 519
    invoke-virtual {v6, v4, v10}, Lorg/json/JSONArray;->optInt(II)I

    move-result v10

    .line 520
    invoke-virtual {v6, v2, v9}, Lorg/json/JSONArray;->optInt(II)I

    move-result v9

    :cond_9
    const-string v2, "http"

    .line 523
    invoke-virtual {v7, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    const-string v6, "https://ca.turing.captcha.qcloud.com"

    if-nez v4, :cond_a

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4, v6}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    .line 524
    :cond_a
    invoke-virtual {p1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_b

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v6}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 526
    :cond_b
    new-instance v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;

    invoke-direct {v2, v5}, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;-><init>(Lcom/coretools/magnet/cred/PikpakRegistrar$1;)V

    const-string v4, "sess"

    .line 527
    invoke-virtual {v1, v4, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    iput-object v4, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->sess:Ljava/lang/String;

    const-string v4, "sid"

    .line 528
    invoke-virtual {v1, v4, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    iput-object v4, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->sid:Ljava/lang/String;

    const-string v4, "subcapclass"

    .line 529
    invoke-virtual {v1, v4, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->subcapclass:Ljava/lang/String;

    .line 530
    iput-object v8, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->tdcPath:Ljava/lang/String;

    .line 531
    iput-object v3, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->powCfg:Lorg/json/JSONObject;

    .line 532
    iput-object v7, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->bgUrl:Ljava/lang/String;

    .line 533
    iput-object p1, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->spriteUrl:Ljava/lang/String;

    .line 534
    iput v10, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->bgW:I

    .line 535
    iput v9, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->bgH:I

    return-object v2

    .line 503
    :cond_c
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "prehandle \u65e0 data: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v2, 0xc8

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v3

    invoke-static {v2, v3}, Ljava/lang/Math;->min(II)I

    move-result v2

    invoke-virtual {p1, v4, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private pikpakHeaders(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Ljava/util/Map;
    .locals 8
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 921
    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->generateDeviceSign(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "Macintosh"

    .line 925
    invoke-virtual {p2, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-eqz v1, :cond_0

    const-string v1, "MacIntel"

    const-string v2, "\"macOS\""

    const-string v3, "Mac-Chrome"

    goto :goto_0

    :cond_0
    const-string v1, "X11"

    .line 927
    invoke-virtual {p2, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-eqz v1, :cond_1

    const-string v1, "Linux x86_64"

    const-string v2, "\"Linux\""

    const-string v3, "Linux-Chrome"

    goto :goto_0

    :cond_1
    const-string v1, "Win32"

    const-string v2, "\"Windows\""

    const-string v3, "PC-Chrome"

    .line 930
    :goto_0
    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->chromeVersion(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 932
    new-instance v5, Ljava/util/LinkedHashMap;

    invoke-direct {v5}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v6, "x-client-id"

    const-string v7, "YUMx5nI8ZU8Ap8pm"

    .line 933
    invoke-interface {v5, v6, v7}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v6, "x-protocol-version"

    const-string v7, "301"

    .line 934
    invoke-interface {v5, v6, v7}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v6, "x-device-id"

    .line 935
    invoke-interface {v5, v6, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "x-device-sign"

    .line 936
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "x-client-version"

    const-string v0, "1.0.0"

    .line 937
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 938
    new-instance p1, Ljava/lang/StringBuilder;

    const-string v0, "chrome%2F"

    invoke-direct {p1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, ".0.0.0"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v0, "x-device-model"

    invoke-interface {v5, v0, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "x-device-name"

    .line 939
    invoke-interface {v5, p1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "x-net-work-type"

    const-string v0, "NONE"

    .line 940
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "x-os-version"

    .line 941
    invoke-interface {v5, p1, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "x-platform-version"

    const-string v1, "1"

    .line 942
    invoke-interface {v5, p1, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "x-provider-name"

    .line 943
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "x-sdk-version"

    const-string v0, "8.1.4"

    .line 944
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 945
    new-instance p1, Ljava/lang/StringBuilder;

    const-string v0, "\"Google Chrome\";v=\""

    invoke-direct {p1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, "\", \"Chromium\";v=\""

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, "\", \"Not)A;Brand\";v=\"24\""

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v0, "sec-ch-ua"

    invoke-interface {v5, v0, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "sec-ch-ua-mobile"

    const-string v0, "?0"

    .line 946
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "sec-ch-ua-platform"

    .line 947
    invoke-interface {v5, p1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "sec-fetch-dest"

    const-string v0, "empty"

    .line 948
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "sec-fetch-mode"

    const-string v0, "cors"

    .line 949
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "sec-fetch-site"

    const-string v0, "same-site"

    .line 950
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "cache-control"

    const-string v0, "no-cache"

    .line 951
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "pragma"

    .line 952
    invoke-interface {v5, p1, v0}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "User-Agent"

    .line 953
    invoke-interface {v5, p1, p2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    if-eqz p3, :cond_2

    .line 954
    invoke-interface {v5, p3}, Ljava/util/Map;->putAll(Ljava/util/Map;)V

    :cond_2
    return-object v5
.end method

.method private postForm(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;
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
            "Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;"
        }
    .end annotation

    const-string v4, "POST"

    const-string v5, "application/x-www-form-urlencoded"

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    .line 1335
    invoke-direct/range {v0 .. v5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->bodyRequest(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p1

    return-object p1
.end method

.method private postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;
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
            "Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;"
        }
    .end annotation

    const-string v4, "POST"

    const-string v5, "application/json"

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    .line 1331
    invoke-direct/range {v0 .. v5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->bodyRequest(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p1

    return-object p1
.end method

.method private protocolSolveCaptcha(Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;
    .locals 19
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v11, p0

    move-object/from16 v7, p3

    .line 392
    invoke-direct {v11, v7}, Lcom/coretools/magnet/cred/PikpakRegistrar;->fetchPrehandle(Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;

    move-result-object v8

    .line 393
    iget-object v0, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->bgUrl:Ljava/lang/String;

    if-eqz v0, :cond_8

    iget-object v0, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->bgUrl:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-eqz v0, :cond_8

    .line 395
    iget-object v0, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->bgUrl:Ljava/lang/String;

    const-string v1, "https://user.mypikpak.com/"

    invoke-direct {v11, v0, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->downloadBytes(Ljava/lang/String;Ljava/lang/String;)[B

    move-result-object v0

    .line 396
    iget-object v2, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->spriteUrl:Ljava/lang/String;

    invoke-direct {v11, v2, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->downloadBytes(Ljava/lang/String;Ljava/lang/String;)[B

    move-result-object v1

    .line 397
    array-length v2, v0

    const/4 v3, 0x0

    invoke-static {v0, v3, v2}, Landroid/graphics/BitmapFactory;->decodeByteArray([BII)Landroid/graphics/Bitmap;

    move-result-object v0

    .line 398
    array-length v2, v1

    invoke-static {v1, v3, v2}, Landroid/graphics/BitmapFactory;->decodeByteArray([BII)Landroid/graphics/Bitmap;

    move-result-object v1

    if-eqz v0, :cond_7

    if-eqz v1, :cond_7

    const/16 v2, 0x2a0

    const/16 v4, 0x1e0

    const/4 v5, 0x1

    .line 402
    invoke-static {v0, v2, v4, v5}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;

    move-result-object v0

    move-object/from16 v2, p1

    .line 403
    invoke-virtual {v2, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->detect(Landroid/graphics/Bitmap;)Ljava/util/List;

    move-result-object v2

    if-eqz v2, :cond_5

    .line 404
    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v4

    const/4 v5, 0x3

    if-ge v4, v5, :cond_0

    goto/16 :goto_2

    .line 409
    :cond_0
    invoke-virtual {v1}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v4

    .line 410
    invoke-virtual {v1}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v6

    .line 411
    div-int/2addr v4, v5

    new-array v9, v5, [Landroid/graphics/Bitmap;

    move v10, v3

    :goto_0
    if-ge v10, v5, :cond_1

    mul-int v13, v10, v4

    const/4 v14, 0x0

    add-int/lit8 v18, v10, 0x1

    mul-int v15, v18, v4

    const/16 v17, 0x2

    move-object v12, v1

    move/from16 v16, v6

    .line 414
    invoke-static/range {v12 .. v17}, Lcom/coretools/magnet/cred/PikpakRegistrar;->crop(Landroid/graphics/Bitmap;IIIII)Landroid/graphics/Bitmap;

    move-result-object v12

    aput-object v12, v9, v10

    move/from16 v10, v18

    goto :goto_0

    :cond_1
    move-object/from16 v10, p2

    .line 418
    invoke-direct {v11, v10, v0, v2, v9}, Lcom/coretools/magnet/cred/PikpakRegistrar;->matchIcons(Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;Landroid/graphics/Bitmap;Ljava/util/List;[Landroid/graphics/Bitmap;)[Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;

    move-result-object v0

    .line 421
    iget v1, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->bgW:I

    int-to-double v1, v1

    const-wide/high16 v9, 0x4085000000000000L    # 672.0

    div-double/2addr v1, v9

    .line 422
    iget v4, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->bgH:I

    int-to-double v9, v4

    const-wide/high16 v12, 0x407e000000000000L    # 480.0

    div-double/2addr v9, v12

    .line 423
    new-instance v4, Lorg/json/JSONArray;

    invoke-direct {v4}, Lorg/json/JSONArray;-><init>()V

    :goto_1
    if-ge v3, v5, :cond_2

    .line 425
    aget-object v6, v0, v3

    iget v6, v6, Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;->x:I

    int-to-double v12, v6

    mul-double/2addr v12, v1

    invoke-static {v12, v13}, Ljava/lang/Math;->round(D)J

    move-result-wide v12

    long-to-int v6, v12

    .line 426
    aget-object v12, v0, v3

    iget v12, v12, Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;->y:I

    int-to-double v12, v12

    mul-double/2addr v12, v9

    invoke-static {v12, v13}, Ljava/lang/Math;->round(D)J

    move-result-wide v12

    long-to-int v12, v12

    .line 427
    new-instance v13, Lorg/json/JSONObject;

    invoke-direct {v13}, Lorg/json/JSONObject;-><init>()V

    add-int/lit8 v3, v3, 0x1

    const-string v14, "elem_id"

    .line 428
    invoke-virtual {v13, v14, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v14, "type"

    const-string v15, "DynAnswerType_POS"

    .line 429
    invoke-virtual {v13, v14, v15}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 430
    new-instance v14, Ljava/lang/StringBuilder;

    invoke-direct {v14}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v14, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v6, ","

    invoke-virtual {v14, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v14, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v14}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    const-string v12, "data"

    invoke-virtual {v13, v12, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 431
    invoke-virtual {v4, v13}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    goto :goto_1

    .line 433
    :cond_2
    invoke-virtual {v4}, Lorg/json/JSONArray;->toString()Ljava/lang/String;

    move-result-object v9

    .line 436
    iget-object v1, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->sess:Ljava/lang/String;

    iget-object v2, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->sid:Ljava/lang/String;

    iget-object v3, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->subcapclass:Ljava/lang/String;

    iget-object v4, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->tdcPath:Ljava/lang/String;

    iget-object v5, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->powCfg:Lorg/json/JSONObject;

    move-object/from16 v0, p0

    move-object v6, v9

    invoke-direct/range {v0 .. v6}, Lcom/coretools/magnet/cred/PikpakRegistrar;->runTdc(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;

    move-result-object v0

    .line 439
    iget-object v1, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->powCfg:Lorg/json/JSONObject;

    const-string v2, "prefix"

    const-string v3, ""

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 440
    iget-object v2, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->powCfg:Lorg/json/JSONObject;

    const-string v4, "md5"

    invoke-virtual {v2, v4, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 441
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v3

    if-eqz v3, :cond_4

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v3

    if-eqz v3, :cond_4

    .line 442
    invoke-direct {v11, v1, v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->solvePow(Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$PowResult;

    move-result-object v1

    .line 445
    iget-object v2, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->sess:Ljava/lang/String;

    iget-object v3, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->sid:Ljava/lang/String;

    iget-object v4, v8, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;->subcapclass:Ljava/lang/String;

    iget-object v5, v0, Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;->collect:Ljava/lang/String;

    iget-object v6, v0, Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;->eks:Ljava/lang/String;

    iget-object v8, v1, Lcom/coretools/magnet/cred/PikpakRegistrar$PowResult;->answer:Ljava/lang/String;

    iget-wide v12, v1, Lcom/coretools/magnet/cred/PikpakRegistrar$PowResult;->calcTime:J

    move-object/from16 v0, p0

    move-object/from16 v1, p3

    move-object v7, v9

    move-wide v9, v12

    invoke-direct/range {v0 .. v10}, Lcom/coretools/magnet/cred/PikpakRegistrar;->submitVerify(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;J)Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;

    move-result-object v0

    .line 446
    iget-boolean v1, v0, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->success:Z

    if-eqz v1, :cond_3

    .line 449
    new-instance v1, Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;

    iget-object v2, v0, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->ticket:Ljava/lang/String;

    iget-object v0, v0, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->randstr:Ljava/lang/String;

    invoke-direct {v1, v2, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    return-object v1

    .line 447
    :cond_3
    new-instance v1, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "\u9a8c\u8bc1\u7801\u63d0\u4ea4\u5931\u8d25: code="

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget v3, v0, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->errorCode:I

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v3, " "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v0, v0, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->errorMessage:Ljava/lang/String;

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1

    .line 441
    :cond_4
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "\u65e0 PoW"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 405
    :cond_5
    :goto_2
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v4, "YOLO \u68c0\u6d4b\u56fe\u6807\u4e0d\u8db3 3: "

    invoke-direct {v1, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v2, :cond_6

    goto :goto_3

    :cond_6
    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v3

    :goto_3
    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 399
    :cond_7
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "\u9a8c\u8bc1\u7801\u56fe\u7247\u89e3\u7801\u5931\u8d25"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 393
    :cond_8
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "\u65e0\u80cc\u666f\u56fe"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static quote(Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    .line 1043
    :cond_0
    sget-object v0, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    .line 1044
    new-instance v0, Ljava/lang/StringBuilder;

    array-length v1, p0

    mul-int/lit8 v1, v1, 0x3

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 1045
    array-length v1, p0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_6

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
    const/16 v4, 0x5f

    if-eq v3, v4, :cond_5

    const/16 v4, 0x2e

    if-eq v3, v4, :cond_5

    const/16 v4, 0x2d

    if-eq v3, v4, :cond_5

    const/16 v4, 0x7e

    if-ne v3, v4, :cond_4

    goto :goto_1

    :cond_4
    const/16 v4, 0x25

    .line 1051
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    shr-int/lit8 v4, v3, 0x4

    and-int/lit8 v4, v4, 0xf

    const-string v5, "0123456789ABCDEF"

    invoke-virtual {v5, v4}, Ljava/lang/String;->charAt(I)C

    move-result v4

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    and-int/lit8 v3, v3, 0xf

    invoke-virtual {v5, v3}, Ljava/lang/String;->charAt(I)C

    move-result v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    goto :goto_2

    :cond_5
    :goto_1
    int-to-char v3, v3

    .line 1049
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    :goto_2
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 1054
    :cond_6
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private randomFrom(Ljava/lang/String;I)Ljava/lang/String;
    .locals 4

    .line 1078
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, p2}, Ljava/lang/StringBuilder;-><init>(I)V

    const/4 v1, 0x0

    :goto_0
    if-ge v1, p2, :cond_0

    .line 1079
    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->rnd:Ljava/security/SecureRandom;

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v3

    invoke-virtual {v2, v3}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v2

    invoke-virtual {p1, v2}, Ljava/lang/String;->charAt(I)C

    move-result v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 1080
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private randomPassword()Ljava/lang/String;
    .locals 3

    .line 977
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "Pp"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v1, "abcdefghijklmnopqrstuvwxyz0123456789"

    const/16 v2, 0x8

    invoke-direct {p0, v1, v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->randomFrom(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "@1"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method private randomUserAgent()Ljava/lang/String;
    .locals 4

    .line 959
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->rnd:Ljava/security/SecureRandom;

    const/16 v1, 0x32

    invoke-virtual {v0, v1}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v0

    add-int/lit8 v0, v0, 0x64

    .line 960
    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->rnd:Ljava/security/SecureRandom;

    const/16 v2, 0x9c5

    invoke-virtual {v1, v2}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v1

    add-int/lit16 v1, v1, 0x1388

    .line 961
    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->rnd:Ljava/security/SecureRandom;

    const/16 v3, 0xbf

    invoke-virtual {v2, v3}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v2

    add-int/lit8 v2, v2, 0xa

    .line 962
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, ".0."

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, "."

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 963
    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->rnd:Ljava/security/SecureRandom;

    const/4 v2, 0x3

    invoke-virtual {v1, v2}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v1

    if-nez v1, :cond_0

    const-string v1, "Windows NT 10.0; Win64; x64"

    goto :goto_0

    :cond_0
    const/4 v2, 0x1

    if-ne v1, v2, :cond_1

    const-string v1, "Macintosh; Intel Mac OS X 10_15_7"

    goto :goto_0

    :cond_1
    const-string v1, "X11; Linux x86_64"

    .line 968
    :goto_0
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "Mozilla/5.0 ("

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, ") AppleWebKit/537.36 (KHTML, like Gecko) Chrome/"

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, " Safari/537.36"

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method private readAsset(Ljava/lang/String;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 574
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->ctx:Landroid/content/Context;

    if-eqz v0, :cond_3

    .line 576
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/4 v1, 0x0

    .line 578
    :try_start_0
    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->ctx:Landroid/content/Context;

    invoke-virtual {v2}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v2

    invoke-virtual {v2, p1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v1

    const/16 p1, 0x2000

    new-array p1, p1, [B

    .line 581
    :goto_0
    invoke-virtual {v1, p1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    if-lez v2, :cond_0

    const/4 v3, 0x0

    invoke-virtual {v0, p1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 582
    :cond_0
    new-instance p1, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v0

    sget-object v2, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {p1, v0, v2}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    if-eqz v1, :cond_1

    .line 584
    :try_start_1
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :catchall_0
    :cond_1
    return-object p1

    :catchall_1
    move-exception p1

    if-eqz v1, :cond_2

    :try_start_2
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 585
    :catchall_2
    :cond_2
    throw p1

    .line 574
    :cond_3
    new-instance p1, Ljava/lang/Exception;

    const-string v0, "TDC \u9700\u8981 Context \u8bfb assets/tdc_runner.html"

    invoke-direct {p1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;
    .locals 4

    const/16 v0, 0x190

    const-string v1, ""

    const/4 v2, 0x0

    if-lt p1, v0, :cond_0

    .line 1392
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

    .line 1402
    invoke-static {v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1

    .line 1394
    :cond_1
    :try_start_1
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 p1, 0x2000

    new-array p1, p1, [B

    .line 1397
    :goto_1
    invoke-virtual {v2, p1}, Ljava/io/InputStream;->read([B)I

    move-result v0

    if-lez v0, :cond_2

    const/4 v3, 0x0

    invoke-virtual {p0, p1, v3, v0}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_1

    .line 1398
    :cond_2
    new-instance p1, Ljava/lang/String;

    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    sget-object v0, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {p1, p0, v0}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 1402
    invoke-static {v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    return-object p1

    :catchall_0
    invoke-static {v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1
.end method

.method private resolveModelDir()Ljava/io/File;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 1195
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->modelDirOverride:Ljava/lang/String;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_0

    .line 1196
    new-instance v0, Ljava/io/File;

    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->modelDirOverride:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    return-object v0

    .line 1198
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->ctx:Landroid/content/Context;

    if-eqz v0, :cond_1

    .line 1201
    new-instance v0, Ljava/io/File;

    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->ctx:Landroid/content/Context;

    invoke-virtual {v1}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v1

    const-string v2, "models"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 1202
    new-instance v1, Ljava/io/File;

    const-string v2, "YOLO5/best.onnx"

    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string v2, "models/YOLO5/best.onnx"

    invoke-direct {p0, v2, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->copyAsset(Ljava/lang/String;Ljava/io/File;)V

    .line 1203
    new-instance v1, Ljava/io/File;

    const-string v2, "YOLO5/best.onnx.data"

    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string v2, "models/YOLO5/best.onnx.data"

    invoke-direct {p0, v2, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->copyAsset(Ljava/lang/String;Ljava/io/File;)V

    .line 1204
    new-instance v1, Ljava/io/File;

    const-string v2, "Siamese/IconCompare.onnx"

    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string v2, "models/Siamese/IconCompare.onnx"

    invoke-direct {p0, v2, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->copyAsset(Ljava/lang/String;Ljava/io/File;)V

    .line 1205
    new-instance v1, Ljava/io/File;

    const-string v2, "Siamese/IconCompare.onnx.data"

    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string v2, "models/Siamese/IconCompare.onnx.data"

    invoke-direct {p0, v2, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->copyAsset(Ljava/lang/String;Ljava/io/File;)V

    return-object v0

    .line 1199
    :cond_1
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "PikPak \u9700\u8981 Context \u590d\u5236\u6a21\u578b assets\uff08\u6216\u4f20 modelDir \u8986\u76d6\uff09"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private runTdc(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string p1, ""

    const-string p2, "error"

    const-string p3, "TDC \u6267\u884c\u5931\u8d25: "

    .line 546
    new-instance p5, Ljava/lang/StringBuilder;

    const-string p6, "https://turing.captcha.qcloud.com"

    invoke-direct {p5, p6}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-eqz p4, :cond_0

    invoke-virtual {p4}, Ljava/lang/String;->length()I

    move-result p6

    if-nez p6, :cond_1

    :cond_0
    const-string p4, "/tdc.js"

    :cond_1
    invoke-virtual {p5, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p4

    const-string p5, "https://user.mypikpak.com/"

    .line 547
    invoke-direct {p0, p4, p5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->downloadBytes(Ljava/lang/String;Ljava/lang/String;)[B

    move-result-object p4

    const-string p6, "tdc_runner.html"

    .line 548
    invoke-direct {p0, p6}, Lcom/coretools/magnet/cred/PikpakRegistrar;->readAsset(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p6

    .line 549
    new-instance v0, Ljava/lang/String;

    sget-object v1, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {v0, p4, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    const-string p4, "/*__TDC_JS__*/"

    invoke-virtual {p6, p4, v0}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p4

    .line 551
    new-instance p6, Lcom/coretools/magnet/cred/WebRegistrarHost;

    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar;->ctx:Landroid/content/Context;

    invoke-direct {p6, v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;-><init>(Landroid/content/Context;)V

    .line 553
    :try_start_0
    invoke-virtual {p6, p4, p5}, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadData(Ljava/lang/String;Ljava/lang/String;)Z

    const-string p4, "window.__TDC_RUN__()"

    .line 554
    invoke-virtual {p6, p4}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsEval(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    if-eqz p4, :cond_5

    .line 555
    invoke-virtual {p4}, Ljava/lang/String;->length()I

    move-result p5

    if-eqz p5, :cond_5

    .line 558
    new-instance p5, Lorg/json/JSONObject;

    invoke-direct {p5, p4}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 559
    invoke-virtual {p5, p2}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result p4

    if-eqz p4, :cond_3

    invoke-virtual {p5, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {p4}, Ljava/lang/String;->length()I

    move-result p4

    if-gtz p4, :cond_2

    goto :goto_0

    .line 560
    :cond_2
    new-instance p1, Ljava/lang/Exception;

    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p5, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1

    :cond_3
    :goto_0
    const-string p2, "collect"

    .line 562
    invoke-virtual {p5, p2, p1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    const-string p3, "info"

    .line 563
    invoke-virtual {p5, p3, p1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    .line 564
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p4

    if-eqz p4, :cond_4

    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p4

    if-eqz p4, :cond_4

    .line 567
    new-instance p4, Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;

    const-string v0, "tokenid"

    invoke-virtual {p5, v0, p1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p4, p2, p3, p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 569
    invoke-virtual {p6}, Lcom/coretools/magnet/cred/WebRegistrarHost;->destroy()V

    return-object p4

    .line 565
    :cond_4
    :try_start_1
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "TDC collect/eks \u4e3a\u7a7a"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1

    .line 556
    :cond_5
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "TDC \u65e0\u8f93\u51fa"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :catchall_0
    move-exception p1

    .line 569
    invoke-virtual {p6}, Lcom/coretools/magnet/cred/WebRegistrarHost;->destroy()V

    .line 570
    throw p1
.end method

.method private sendVerification(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 317
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "email"

    .line 318
    invoke-virtual {v0, v1, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p5, "target"

    const-string v1, "ANY"

    .line 319
    invoke-virtual {v0, p5, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p5, "usage"

    const-string v1, "REGISTER"

    .line 320
    invoke-virtual {v0, p5, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p5, "locale"

    .line 321
    invoke-virtual {v0, p5, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p5, "client_id"

    const-string v1, "YUMx5nI8ZU8Ap8pm"

    .line 322
    invoke-virtual {v0, p5, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const/4 p5, 0x0

    .line 324
    invoke-direct {p0, p1, p2, p5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->pikpakHeaders(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Ljava/util/Map;

    move-result-object p1

    const-string p2, "accept-language"

    .line 325
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "x-captcha-token"

    .line 326
    invoke-interface {p1, p2, p4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "Referer"

    const-string p3, "https://mypikpak.com/"

    .line 327
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const/4 p2, 0x1

    :goto_0
    const/4 p3, 0x3

    if-gt p2, p3, :cond_5

    const-string p4, "https://user.mypikpak.com/v1/auth/verification"

    .line 330
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p5

    invoke-direct {p0, p4, p1, p5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p4

    const-string p5, ""

    if-eqz p4, :cond_0

    .line 331
    iget v1, p4, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 v2, 0xc8

    if-ne v1, v2, :cond_0

    invoke-virtual {p4}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v1

    if-eqz v1, :cond_0

    .line 332
    invoke-virtual {p4}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "verification_id"

    invoke-virtual {v1, v2, p5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 333
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    if-lez v2, :cond_0

    return-object v1

    :cond_0
    if-nez p4, :cond_1

    goto :goto_1

    .line 335
    :cond_1
    iget-object p5, p4, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    :goto_1
    const-string p4, "too frequent"

    .line 336
    invoke-virtual {p5, p4}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p4

    if-nez p4, :cond_3

    const-string p4, "try again later"

    invoke-virtual {p5, p4}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p4

    if-eqz p4, :cond_2

    goto :goto_2

    :cond_2
    if-ge p2, p3, :cond_4

    const-wide/16 p3, 0xbb8

    int-to-long v1, p2

    mul-long/2addr v1, p3

    .line 340
    invoke-static {v1, v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->sleepQuiet(J)V

    goto :goto_3

    :cond_3
    :goto_2
    int-to-long p3, p2

    const-wide/16 v1, 0x1388

    mul-long/2addr p3, v1

    const-wide/16 v1, 0x2710

    add-long/2addr p3, v1

    .line 337
    invoke-static {p3, p4}, Lcom/coretools/magnet/cred/PikpakRegistrar;->sleepQuiet(J)V

    :cond_4
    :goto_3
    add-int/lit8 p2, p2, 0x1

    goto :goto_0

    .line 342
    :cond_5
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "\u53d1\u9001\u9a8c\u8bc1\u7801\u5931\u8d25(\u91cd\u8bd53\u6b21)"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static sha1([B)[B
    .locals 1

    :try_start_0
    const-string v0, "SHA-1"

    .line 1015
    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    .line 1016
    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    :catch_0
    move-exception p0

    .line 1018
    new-instance v0, Ljava/lang/RuntimeException;

    invoke-direct {v0, p0}, Ljava/lang/RuntimeException;-><init>(Ljava/lang/Throwable;)V

    throw v0
.end method

.method private signup(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 364
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "email"

    .line 365
    invoke-virtual {v0, v1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "verification_code"

    .line 366
    invoke-virtual {v0, p3, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "verification_token"

    .line 367
    invoke-virtual {v0, p3, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "password"

    .line 368
    invoke-virtual {v0, p3, p6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "client_id"

    const-string p4, "YUMx5nI8ZU8Ap8pm"

    .line 369
    invoke-virtual {v0, p3, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const/4 p3, 0x0

    .line 371
    invoke-direct {p0, p1, p2, p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->pikpakHeaders(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Ljava/util/Map;

    move-result-object p1

    const-string p2, "Referer"

    const-string p4, "https://mypikpak.com/"

    .line 372
    invoke-interface {p1, p2, p4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "https://user.mypikpak.com/v1/auth/signup"

    .line 374
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p4

    invoke-direct {p0, p2, p1, p4}, Lcom/coretools/magnet/cred/PikpakRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p1

    if-eqz p1, :cond_2

    .line 375
    iget p2, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 p4, 0xc8

    if-ne p2, p4, :cond_2

    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    if-nez p2, :cond_0

    goto :goto_0

    .line 378
    :cond_0
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    .line 379
    new-instance p4, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;

    invoke-direct {p4, p3}, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;-><init>(Lcom/coretools/magnet/cred/PikpakRegistrar$1;)V

    const-string p3, "token"

    const-string p5, ""

    .line 380
    invoke-virtual {p2, p3, p5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    const-string p6, "access_token"

    invoke-virtual {p2, p6, p3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    iput-object p3, p4, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;->accessToken:Ljava/lang/String;

    const-string p3, "refresh_token"

    .line 381
    invoke-virtual {p2, p3, p5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    iput-object p3, p4, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;->refreshToken:Ljava/lang/String;

    const-string p3, "sub"

    .line 382
    invoke-virtual {p2, p3, p5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    iput-object p2, p4, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;->userId:Ljava/lang/String;

    .line 383
    iget-object p2, p4, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;->accessToken:Ljava/lang/String;

    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p2

    if-eqz p2, :cond_1

    return-object p4

    :cond_1
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string p4, "signup \u65e0 access_token: "

    invoke-direct {p3, p4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2

    .line 376
    :cond_2
    :goto_0
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string p4, "signup "

    invoke-direct {p3, p4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p1, :cond_3

    const-string p1, "network"

    goto :goto_1

    :cond_3
    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    iget p5, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    invoke-virtual {p4, p5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p5, " "

    invoke-virtual {p4, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {p4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_1
    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2
.end method

.method private static sleepQuiet(J)V
    .locals 2

    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    return-void

    .line 1420
    :cond_0
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    :goto_0
    return-void
.end method

.method private solvePow(Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$PowResult;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 981
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    const-string v2, "MD5"

    .line 982
    invoke-static {v2}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v2

    .line 983
    sget-object v3, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v3}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v3

    const/4 v4, 0x0

    :goto_0
    const v5, 0x5f5e100

    if-ge v4, v5, :cond_1

    .line 986
    invoke-virtual {v2}, Ljava/security/MessageDigest;->reset()V

    .line 987
    invoke-virtual {v2, v3}, Ljava/security/MessageDigest;->update([B)V

    .line 988
    invoke-static {v4}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v5

    sget-object v6, Lcom/coretools/magnet/cred/PikpakRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {v5, v6}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v5

    invoke-virtual {v2, v5}, Ljava/security/MessageDigest;->update([B)V

    .line 989
    invoke-virtual {v2}, Ljava/security/MessageDigest;->digest()[B

    move-result-object v5

    invoke-static {v5}, Lcom/coretools/magnet/cred/PikpakRegistrar;->hex([B)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5, p2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_0

    .line 990
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    sub-long/2addr v2, v0

    .line 991
    new-instance p2, Lcom/coretools/magnet/cred/PikpakRegistrar$PowResult;

    const/4 v0, 0x0

    invoke-direct {p2, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar$PowResult;-><init>(Lcom/coretools/magnet/cred/PikpakRegistrar$1;)V

    .line 992
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, p2, Lcom/coretools/magnet/cred/PikpakRegistrar$PowResult;->answer:Ljava/lang/String;

    .line 993
    iput-wide v2, p2, Lcom/coretools/magnet/cred/PikpakRegistrar$PowResult;->calcTime:J

    return-object p2

    :cond_0
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 997
    :cond_1
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "PoW \u672a\u627e\u5230 nonce (max=100000000)"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private submitVerify(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;J)Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 590
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "sess="

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 591
    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&sid="

    .line 592
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&collect="

    .line 593
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&eks="

    .line 594
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p6}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&ans="

    .line 595
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p7}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&pow_answer="

    .line 596
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p8}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&pow_calc_time="

    .line 597
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p9, p10}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&subcapclass="

    .line 598
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p4}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&tlg="

    .line 599
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p5}, Ljava/lang/String;->length()I

    move-result p2

    invoke-static {p2}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, "&data="

    .line 600
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, ""

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p3, "&aini="

    .line 601
    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p3, "1"

    invoke-static {p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&uid="

    .line 602
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&track="

    .line 603
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&char_c="

    .line 604
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&crypted_char_c="

    .line 605
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&extra_net_req="

    .line 606
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&poll_captcha="

    .line 607
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&webg_p="

    .line 608
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&ele_ans="

    .line 609
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&ans_enc="

    .line 610
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&e_ans="

    .line 611
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&aesKey="

    .line 612
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p4, "&crypto="

    .line 613
    invoke-virtual {v0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p3, "&cap_cd="

    .line 614
    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 616
    new-instance p3, Ljava/util/HashMap;

    invoke-direct {p3}, Ljava/util/HashMap;-><init>()V

    const-string p4, "User-Agent"

    .line 617
    invoke-interface {p3, p4, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "Content-Type"

    const-string p4, "application/x-www-form-urlencoded"

    .line 618
    invoke-interface {p3, p1, p4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "Referer"

    const-string p4, "https://user.mypikpak.com/"

    .line 619
    invoke-interface {p3, p1, p4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "Origin"

    const-string p4, "https://user.mypikpak.com"

    .line 620
    invoke-interface {p3, p1, p4}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "https://turing.captcha.qcloud.com/cap_union_new_verify"

    .line 622
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p4

    invoke-direct {p0, p1, p3, p4}, Lcom/coretools/magnet/cred/PikpakRegistrar;->postForm(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p1

    .line 623
    new-instance p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;

    const/4 p4, 0x0

    invoke-direct {p3, p4}, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;-><init>(Lcom/coretools/magnet/cred/PikpakRegistrar$1;)V

    const/4 p4, -0x1

    const/4 p5, 0x0

    if-eqz p1, :cond_2

    .line 624
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p6

    if-nez p6, :cond_0

    goto :goto_0

    .line 630
    :cond_0
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p1

    const-string p6, "errorCode"

    .line 631
    invoke-virtual {p1, p6, p4}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result p4

    iput p4, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->errorCode:I

    const-string p4, "errorMessage"

    .line 632
    invoke-virtual {p1, p4, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    iput-object p4, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->errorMessage:Ljava/lang/String;

    const-string p4, "ticket"

    .line 633
    invoke-virtual {p1, p4, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    iput-object p4, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->ticket:Ljava/lang/String;

    const-string p4, "randstr"

    .line 634
    invoke-virtual {p1, p4, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->randstr:Ljava/lang/String;

    .line 635
    iget p1, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->errorCode:I

    invoke-static {p1}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object p1

    const-string p2, "0"

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_1

    iget-object p1, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->ticket:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_1

    const/4 p5, 0x1

    :cond_1
    iput-boolean p5, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->success:Z

    return-object p3

    .line 625
    :cond_2
    :goto_0
    iput-boolean p5, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->success:Z

    .line 626
    iput p4, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->errorCode:I

    if-nez p1, :cond_3

    const-string p1, "network"

    goto :goto_1

    .line 627
    :cond_3
    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    :goto_1
    iput-object p1, p3, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;->errorMessage:Ljava/lang/String;

    return-object p3
.end method

.method private tryReadCode(Ljava/lang/String;)Ljava/lang/String;
    .locals 9

    const-string v0, "https://api.mail.tm/messages"

    .line 1148
    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->bearerHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v1

    invoke-direct {p0, v0, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object v0

    const/4 v1, 0x0

    if-eqz v0, :cond_5

    .line 1149
    iget v2, v0, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 v3, 0xc8

    if-ne v2, v3, :cond_5

    invoke-virtual {v0}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v2

    if-nez v2, :cond_0

    goto/16 :goto_2

    .line 1150
    :cond_0
    invoke-virtual {v0}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v0

    const-string v2, "hydra:member"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    if-nez v0, :cond_1

    return-object v1

    :cond_1
    const/4 v2, 0x0

    .line 1152
    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-ge v2, v3, :cond_5

    .line 1153
    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v3

    if-nez v3, :cond_2

    goto :goto_1

    :cond_2
    const-string v4, "id"

    const-string v5, ""

    .line 1155
    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    const-string v6, "subject"

    .line 1156
    invoke-virtual {v3, v6, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    const-string v7, "intro"

    .line 1157
    invoke-virtual {v3, v7, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 1159
    invoke-virtual {v4}, Ljava/lang/String;->length()I

    move-result v7

    if-lez v7, :cond_3

    .line 1160
    new-instance v7, Ljava/lang/StringBuilder;

    const-string v8, "https://api.mail.tm/messages/"

    invoke-direct {v7, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v7, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->bearerHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v7

    invoke-direct {p0, v4, v7}, Lcom/coretools/magnet/cred/PikpakRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object v4

    if-eqz v4, :cond_3

    .line 1161
    invoke-virtual {v4}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v7

    if-eqz v7, :cond_3

    invoke-virtual {v4}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v4

    const-string v7, "text"

    invoke-virtual {v4, v7, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 1163
    :cond_3
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v6, " "

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->extractCode(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    if-eqz v3, :cond_4

    return-object v3

    :cond_4
    :goto_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_5
    :goto_2
    return-object v1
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

    .line 1060
    invoke-static {v1, v2}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p0

    :catch_0
    if-nez p0, :cond_1

    move-object p0, v0

    :cond_1
    return-object p0
.end method

.method private verifyCode(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 346
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "verification_id"

    .line 347
    invoke-virtual {v0, v1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "verification_code"

    .line 348
    invoke-virtual {v0, p3, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "client_id"

    const-string p4, "YUMx5nI8ZU8Ap8pm"

    .line 349
    invoke-virtual {v0, p3, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const/4 p3, 0x0

    .line 351
    invoke-direct {p0, p1, p2, p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->pikpakHeaders(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Ljava/util/Map;

    move-result-object p1

    const-string p2, "Referer"

    const-string p3, "https://mypikpak.com/"

    .line 352
    invoke-interface {p1, p2, p3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p2, "https://user.mypikpak.com/v1/auth/verification/verify"

    .line 354
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-direct {p0, p2, p1, p3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;

    move-result-object p1

    if-eqz p1, :cond_2

    .line 355
    iget p2, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    const/16 p3, 0xc8

    if-ne p2, p3, :cond_2

    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    if-nez p2, :cond_0

    goto :goto_0

    .line 358
    :cond_0
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, "verification_token"

    const-string p4, ""

    invoke-virtual {p2, p3, p4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 359
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p3

    if-eqz p3, :cond_1

    return-object p2

    :cond_1
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string p4, "verify \u65e0 verification_token: "

    invoke-direct {p3, p4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2

    .line 356
    :cond_2
    :goto_0
    new-instance p2, Ljava/lang/Exception;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string p4, "verify "

    invoke-direct {p3, p4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p1, :cond_3

    const-string p1, "network"

    goto :goto_1

    :cond_3
    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    iget v0, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    invoke-virtual {p4, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, " "

    invoke-virtual {p4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {p4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_1
    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2
.end method

.method private waitForCode(Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/4 v0, 0x0

    :goto_0
    const/16 v1, 0x28

    if-ge v0, v1, :cond_1

    .line 1140
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->tryReadCode(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_0

    return-object v1

    :cond_0
    const-wide/16 v1, 0xbb8

    .line 1142
    invoke-static {v1, v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->sleepQuiet(J)V

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 1144
    :cond_1
    new-instance p1, Ljava/lang/Exception;

    const-string v0, "\u6536\u53d6\u9a8c\u8bc1\u7801\u8d85\u65f6"

    invoke-direct {p1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
.end method


# virtual methods
.method public line()Ljava/lang/String;
    .locals 1

    const-string v0, "pikpak"

    return-object v0
.end method

.method public register()Ljava/util/Map;
    .locals 6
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

    .line 161
    invoke-direct {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->resolveModelDir()Ljava/io/File;

    move-result-object v0

    const/4 v1, 0x0

    .line 165
    :try_start_0
    new-instance v2, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;

    new-instance v3, Ljava/io/File;

    const-string v4, "YOLO5/best.onnx"

    invoke-direct {v3, v0, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v3}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v2, v3}, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;-><init>(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 166
    :try_start_1
    new-instance v3, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;

    new-instance v4, Ljava/io/File;

    const-string v5, "Siamese/IconCompare.onnx"

    invoke-direct {v4, v0, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v4}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v3, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;-><init>(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 167
    :try_start_2
    invoke-direct {p0, v2, v3}, Lcom/coretools/magnet/cred/PikpakRegistrar;->doRegister(Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;)Ljava/util/Map;

    move-result-object v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 169
    invoke-virtual {v2}, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->close()V

    .line 170
    invoke-virtual {v3}, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;->close()V

    return-object v0

    :catchall_0
    move-exception v0

    goto :goto_0

    :catchall_1
    move-exception v0

    move-object v3, v1

    :goto_0
    move-object v1, v2

    goto :goto_1

    :catchall_2
    move-exception v0

    move-object v3, v1

    :goto_1
    if-eqz v1, :cond_0

    .line 169
    invoke-virtual {v1}, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->close()V

    :cond_0
    if-eqz v3, :cond_1

    .line 170
    invoke-virtual {v3}, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;->close()V

    .line 171
    :cond_1
    throw v0
.end method
