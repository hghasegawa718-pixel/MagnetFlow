.class public Lcom/coretools/magnet/PikpakRegActivity;
.super Landroid/app/Activity;
.source "PikpakRegActivity.java"


# static fields
.field private static final CAP_CID:Ljava/lang/String; = "YUMx5nI8ZU8Ap8pm"

.field private static final CAP_DEV:Ljava/lang/String; = "9e1bfb60bbe64e7bb2df6358614e3ef3"

.field private static final CAP_PKG:Ljava/lang/String; = "drive.mypikpak.com"

.field private static final CAP_SECRET:Ljava/lang/String; = "1NIH5R1IEe2pAxZE3hv3uA"

.field private static final CAP_SIGN:Ljava/lang/String; = "3ffa1569f0cfb38b2216bb40c77e8bc7"

.field private static final CAP_TS:Ljava/lang/String; = "1796723984813"

.field private static final CAP_VER:Ljava/lang/String; = "undefined"

.field private static final PKG_NAME:Ljava/lang/String; = "com.pikcloud.pikpak"

.field private static final RV_REDIRECT_URI:Ljava/lang/String; = "xlaccsdk01://xbase.cloud/callback?state=harbor"

.field private static final SDK_CLIENT_VER:Ljava/lang/String; = "1.0.13.101400"

.field private static final SP_DEVICESIGN:Ljava/lang/String; = "xl-acc-devicesign"

.field private static final SP_DEVICE_ID:Ljava/lang/String; = "xl-acc-device-id"

.field private static final SP_NAME:Ljava/lang/String; = "pikpak_dev"

.field private static final TAG:Ljava/lang/String; = "PikpakRegAct"

.field private static final UA_HTTP:Ljava/lang/String; = "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak"

.field private static final UA_WEB:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

.field public static volatile sAccessToken:Ljava/lang/String; = null

.field public static volatile sDone:Ljava/util/concurrent/CountDownLatch; = null

.field public static volatile sEmail:Ljava/lang/String; = null

.field public static volatile sError:Ljava/lang/String; = null

.field public static volatile sIsUser:Ljava/lang/Boolean; = null

.field public static volatile sLastError:Ljava/lang/String; = null

.field public static volatile sLog:Ljava/lang/String; = ""

.field public static volatile sPassword:Ljava/lang/String;

.field public static volatile sRandstr:Ljava/lang/String;

.field public static volatile sRefreshToken:Ljava/lang/String;

.field public static volatile sStage:Ljava/lang/String;

.field public static volatile sTicket:Ljava/lang/String;

.field public static volatile sUserId:Ljava/lang/String;


# instance fields
.field private final logBuf:Ljava/lang/StringBuilder;

.field private volatile mDev:Ljava/lang/String;

.field private volatile mInitToken:Ljava/lang/String;

.field private volatile mSign:Ljava/lang/String;

.field private volatile mTs:Ljava/lang/String;

.field private netProxy:Ljava/net/Proxy;


# direct methods
.method static constructor <clinit>()V
    .locals 2

    .line 49
    new-instance v0, Ljava/util/concurrent/CountDownLatch;

    const/4 v1, 0x1

    invoke-direct {v0, v1}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sDone:Ljava/util/concurrent/CountDownLatch;

    const/4 v0, 0x0

    .line 50
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sAccessToken:Ljava/lang/String;

    .line 51
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sRefreshToken:Ljava/lang/String;

    .line 52
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sUserId:Ljava/lang/String;

    .line 53
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sEmail:Ljava/lang/String;

    .line 54
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sPassword:Ljava/lang/String;

    const-string v1, ""

    .line 55
    sput-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sStage:Ljava/lang/String;

    .line 57
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sIsUser:Ljava/lang/Boolean;

    .line 59
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sLastError:Ljava/lang/String;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 41
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    .line 88
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->logBuf:Ljava/lang/StringBuilder;

    .line 89
    sget-object v0, Ljava/net/Proxy;->NO_PROXY:Ljava/net/Proxy;

    iput-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->netProxy:Ljava/net/Proxy;

    const/4 v0, 0x0

    .line 90
    iput-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mDev:Ljava/lang/String;

    .line 91
    iput-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mTs:Ljava/lang/String;

    .line 92
    iput-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mSign:Ljava/lang/String;

    .line 93
    iput-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mInitToken:Ljava/lang/String;

    return-void
.end method

.method private L(Ljava/lang/String;)V
    .locals 1

    const-string v0, "PikpakRegAct"

    .line 172
    invoke-static {v0, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 173
    iget-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->logBuf:Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 p1, 0xa

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 174
    iget-object p1, p0, Lcom/coretools/magnet/PikpakRegActivity;->logBuf:Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    sput-object p1, Lcom/coretools/magnet/PikpakRegActivity;->sLog:Ljava/lang/String;

    return-void
.end method

.method static synthetic access$000(Lcom/coretools/magnet/PikpakRegActivity;Ljava/lang/String;)V
    .locals 0

    .line 41
    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-void
.end method

.method private authVerification(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 10

    const-string v0, "is_user"

    const-string v1, "is_user="

    const-string v2, "verification_id="

    const-string v3, "parse verification resp err "

    const-string v4, "auth/verification body="

    .line 1322
    :try_start_0
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "client_id"

    const-string v7, "YUMx5nI8ZU8Ap8pm"

    .line 1323
    invoke-virtual {v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v6, "username"

    .line 1324
    invoke-virtual {v5, v6, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v6, "user_name"

    .line 1325
    invoke-virtual {v5, v6, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    const-string v6, "email"

    const-string v7, "phone_number"

    const-string v8, ""

    if-eqz p1, :cond_0

    const/16 v9, 0x40

    .line 1326
    :try_start_1
    invoke-virtual {p1, v9}, Ljava/lang/String;->indexOf(I)I

    move-result v9

    if-ltz v9, :cond_0

    .line 1327
    invoke-virtual {v5, v6, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1328
    invoke-virtual {v5, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    goto :goto_0

    .line 1330
    :cond_0
    invoke-virtual {v5, v7, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1331
    invoke-virtual {v5, v6, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    :goto_0
    const-string v6, "locale"

    const-string v7, "zh-CN"

    .line 1333
    invoke-virtual {v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v6, "target"

    const-string v7, "NOT_USER"

    .line 1334
    invoke-virtual {v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v6, "usage"

    const-string v7, "REGISTER"

    .line 1335
    invoke-virtual {v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1339
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    const-string v7, "VERIFICATION_EMAIL"

    .line 1340
    invoke-virtual {v6, v7, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "meta"

    .line 1341
    invoke-virtual {v5, p1, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    if-eqz p2, :cond_1

    .line 1342
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_1

    const-string p1, "captcha_token"

    .line 1343
    invoke-virtual {v5, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1345
    :cond_1
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v5}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v5}, Lorg/json/JSONObject;->length()I

    move-result v6

    const/16 v7, 0xf0

    invoke-static {v7, v6}, Ljava/lang/Math;->min(II)I

    move-result v6

    const/4 v7, 0x0

    invoke-virtual {v4, v7, v6}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {p1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string p1, "https://user.mypikpak.com/v1/auth/verification"

    .line 1347
    invoke-virtual {v5}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v4

    .line 1346
    invoke-direct {p0, p1, v4, p2}, Lcom/coretools/magnet/PikpakRegActivity;->httpPostJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-eqz p1, :cond_4

    .line 1349
    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->classifyError(Ljava/lang/String;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    .line 1351
    :try_start_2
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 1353
    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_3

    .line 1354
    invoke-virtual {p2, v0, v7}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sIsUser:Ljava/lang/Boolean;

    .line 1355
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sIsUser:Ljava/lang/Boolean;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    sget-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sIsUser:Ljava/lang/Boolean;

    invoke-virtual {v1}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v1

    if-eqz v1, :cond_2

    const-string v1, " (\u90ae\u7bb1\u5df2\u6ce8\u518c, \u5e94\u8d70 signin)"

    goto :goto_1

    :cond_2
    const-string v1, " (\u53ef\u6ce8\u518c)"

    :goto_1
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :cond_3
    const-string v0, "verification_id"

    .line 1357
    invoke-virtual {p2, v0, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 1358
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p0, p2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    goto :goto_2

    :catch_0
    move-exception p2

    .line 1360
    :try_start_3
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p0, p2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_1

    :cond_4
    :goto_2
    return-object p1

    :catch_1
    move-exception p1

    .line 1365
    new-instance p2, Ljava/lang/StringBuilder;

    const-string v0, "authVerification err "

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const/4 p1, 0x0

    return-object p1
.end method

.method private captchaInitWithTicket(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 6

    .line 1279
    iget-object v5, p0, Lcom/coretools/magnet/PikpakRegActivity;->mInitToken:Ljava/lang/String;

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    move-object v4, p4

    invoke-direct/range {v0 .. v5}, Lcom/coretools/magnet/PikpakRegActivity;->captchaInitWithTicket(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private captchaInitWithTicket(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 8

    const-string v0, "init(ticket) STILL requires captcha -> token len="

    const-string v1, "init(ticket) hasUrl="

    const-string v2, "init(ticket+bodyToken) resp="

    const/4 v3, 0x0

    .line 1241
    :try_start_0
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v5, "email"
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    const-string v6, ""

    if-nez p2, :cond_0

    move-object p2, v6

    .line 1242
    :cond_0
    :try_start_1
    invoke-virtual {v4, v5, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1244
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2}, Lorg/json/JSONObject;-><init>()V

    const-string v5, "client_id"

    const-string v7, "YUMx5nI8ZU8Ap8pm"

    .line 1245
    invoke-virtual {p2, v5, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v5, "action"

    .line 1246
    invoke-virtual {p2, v5, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "device_id"

    .line 1247
    invoke-direct {p0}, Lcom/coretools/magnet/PikpakRegActivity;->curDev()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {p2, p1, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "meta"

    .line 1248
    invoke-virtual {p2, p1, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    const-string p1, "captcha_token"

    if-eqz p5, :cond_1

    .line 1250
    :try_start_2
    invoke-virtual {p5}, Ljava/lang/String;->length()I

    move-result v4

    if-lez v4, :cond_1

    .line 1251
    invoke-virtual {p2, p1, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    :cond_1
    const-string p5, "redirect_uri"

    const-string v4, "xlaccsdk01://xbase.cloud/callback?state=harbor"

    .line 1254
    invoke-virtual {p2, p5, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p5, "ticket"

    .line 1255
    invoke-virtual {p2, p5, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "randstr"

    .line 1256
    invoke-virtual {p2, p3, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "https://user.mypikpak.com/v1/shield/captcha/init"

    .line 1259
    invoke-virtual {p2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p2

    .line 1258
    invoke-direct {p0, p3, p2, v3}, Lcom/coretools/magnet/PikpakRegActivity;->httpPostJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 1260
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p2, :cond_2

    const-string p4, "null"

    goto :goto_0

    .line 1261
    :cond_2
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p4

    const/16 p5, 0x118

    invoke-static {p5, p4}, Ljava/lang/Math;->min(II)I

    move-result p4

    const/4 p5, 0x0

    invoke-virtual {p2, p5, p4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p4

    :goto_0
    invoke-virtual {p3, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    .line 1260
    invoke-direct {p0, p3}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-nez p2, :cond_3

    return-object v3

    .line 1263
    :cond_3
    new-instance p3, Lorg/json/JSONObject;

    invoke-direct {p3, p2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p4, "\"url\""

    .line 1264
    invoke-virtual {p2, p4}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p2

    .line 1265
    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p4, p2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p4

    invoke-direct {p0, p4}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 1266
    invoke-virtual {p3, p1, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-eqz p2, :cond_4

    .line 1268
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-object v3

    .line 1271
    :cond_4
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    if-nez p2, :cond_5

    goto :goto_1

    :cond_5
    move-object v3, p1

    :goto_1
    return-object v3

    :catch_0
    move-exception p1

    .line 1273
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "captchaInitWithTicket err "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-object v3
.end method

.method private captchaVerify(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 8

    const-string v0, "captcha_token"

    const-string v1, ""

    const-string v2, "captcha/verify resp="

    const-string v3, "1."

    const/4 v4, 0x0

    .line 1287
    :try_start_0
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "captcha_sign"

    .line 1288
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-direct {p0}, Lcom/coretools/magnet/PikpakRegActivity;->curSign()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v7, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v5, v6, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v3, "client_version"

    const-string v6, "undefined"

    .line 1289
    invoke-virtual {v5, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v3, "package_name"

    const-string v6, "drive.mypikpak.com"

    .line 1290
    invoke-virtual {v5, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v3, "user_id"

    .line 1291
    invoke-virtual {v5, v3, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v3, "timestamp"

    .line 1292
    invoke-direct {p0}, Lcom/coretools/magnet/PikpakRegActivity;->curTs()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v3, "username"

    .line 1293
    invoke-virtual {v5, v3, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1294
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "client_id"

    const-string v6, "YUMx5nI8ZU8Ap8pm"

    .line 1295
    invoke-virtual {p2, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v3, "action"

    .line 1296
    invoke-virtual {p2, v3, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "device_id"

    .line 1297
    invoke-direct {p0}, Lcom/coretools/magnet/PikpakRegActivity;->curDev()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p2, p1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1298
    invoke-virtual {p2, v0, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "ticket"

    .line 1299
    invoke-virtual {p2, p1, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "randstr"

    .line 1300
    invoke-virtual {p2, p1, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "meta"

    .line 1301
    invoke-virtual {p2, p1, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "https://user.mypikpak.com/v1/shield/captcha/verify"

    .line 1303
    invoke-virtual {p2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p2

    .line 1302
    invoke-direct {p0, p1, p2, p3}, Lcom/coretools/magnet/PikpakRegActivity;->httpPostJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 1304
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p1, :cond_0

    const-string p3, "null"

    goto :goto_0

    .line 1305
    :cond_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p3

    const/16 p4, 0x12c

    invoke-static {p4, p3}, Ljava/lang/Math;->min(II)I

    move-result p3

    const/4 p4, 0x0

    invoke-virtual {p1, p4, p3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p3

    :goto_0
    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 1304
    invoke-direct {p0, p2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-nez p1, :cond_1

    return-object v4

    .line 1307
    :cond_1
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 1309
    invoke-virtual {p2, v0, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 1310
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p3

    if-nez p3, :cond_2

    const-string p1, "token"

    invoke-virtual {p2, p1, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 1311
    :cond_2
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    if-nez p2, :cond_3

    goto :goto_1

    :cond_3
    move-object v4, p1

    :goto_1
    return-object v4

    :catch_0
    move-exception p1

    .line 1313
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "captchaVerify err "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-object v4
.end method

.method private classifyError(Ljava/lang/String;)V
    .locals 4

    const-string v0, ""

    const-string v1, "ERROR code="

    if-nez p1, :cond_0

    return-void

    .line 1374
    :cond_0
    :try_start_0
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p1, "error_code"

    .line 1375
    invoke-virtual {v2, p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    const-string v3, "error"

    .line 1376
    invoke-virtual {v2, v3, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 1377
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-nez v2, :cond_1

    return-void

    .line 1378
    :cond_1
    sput-object p1, Lcom/coretools/magnet/PikpakRegActivity;->sLastError:Ljava/lang/String;

    .line 1380
    invoke-virtual {p1}, Ljava/lang/String;->hashCode()I

    move-result v2

    sparse-switch v2, :sswitch_data_0

    goto/16 :goto_0

    :sswitch_0
    const-string v2, "10002011"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/16 v2, 0xc

    goto/16 :goto_1

    :sswitch_1
    const-string v2, "10002010"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/16 v2, 0xb

    goto/16 :goto_1

    :sswitch_2
    const-string v2, "10002005"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/16 v2, 0xa

    goto/16 :goto_1

    :sswitch_3
    const-string v2, "10002004"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/16 v2, 0x9

    goto :goto_1

    :sswitch_4
    const-string v2, "10002003"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/16 v2, 0x8

    goto :goto_1

    :sswitch_5
    const-string v2, "4126"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/4 v2, 0x7

    goto :goto_1

    :sswitch_6
    const-string v2, "4024"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/4 v2, 0x0

    goto :goto_1

    :sswitch_7
    const-string v2, "4002"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/4 v2, 0x2

    goto :goto_1

    :sswitch_8
    const-string v2, "4001"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/4 v2, 0x1

    goto :goto_1

    :sswitch_9
    const-string v2, "12"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/4 v2, 0x6

    goto :goto_1

    :sswitch_a
    const-string v2, "10"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/4 v2, 0x5

    goto :goto_1

    :sswitch_b
    const-string v2, "7"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/4 v2, 0x4

    goto :goto_1

    :sswitch_c
    const-string v2, "6"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    const/4 v2, 0x3

    goto :goto_1

    :cond_2
    :goto_0
    const/4 v2, -0x1

    :goto_1
    packed-switch v2, :pswitch_data_0

    const-string v2, "\u672a\u77e5\u9519\u8bef"

    goto :goto_2

    :pswitch_0
    const-string v2, "\u90ae\u7bb1/\u624b\u673a\u683c\u5f0f\u9519 \u2192 \u68c0\u67e5\u683c\u5f0f"

    goto :goto_2

    :pswitch_1
    const-string v2, "\u9a8c\u8bc1\u7801\u9519\u8bef \u2192 \u91cd\u65b0\u6536\u7801"

    goto :goto_2

    :pswitch_2
    const-string v2, "captcha_token \u5931\u8d25 \u2192 \u91cd\u8dd1\u5929\u5fa1"

    goto :goto_2

    :pswitch_3
    const-string v2, "\u5929\u5fa1\u9a8c\u8bc1\u53d6\u6d88 \u2192 \u91cd\u8dd1\u5929\u5fa1"

    goto :goto_2

    :pswitch_4
    const-string v2, "\u5929\u5fa1\u9a8c\u8bc1\u5931\u8d25 \u2192 \u91cd\u8dd1\u5929\u5fa1"

    goto :goto_2

    :pswitch_5
    const-string v2, "refresh_token \u5931\u6548 \u2192 \u91cd\u65b0\u767b\u5f55"

    goto :goto_2

    :pswitch_6
    const-string v2, "\u8bbe\u5907\u73af\u5883\u88ab\u68c0\u6d4b \u2192 \u68c0\u67e5 Referer/Origin"

    goto :goto_2

    :pswitch_7
    const-string v2, "\u64cd\u4f5c\u592a\u9891\u7e41 \u2192 \u6307\u6570\u9000\u907f"

    goto :goto_2

    :pswitch_8
    const-string v2, "\u53cd\u722c\u62e6\u622a \u2192 \u68c0\u67e5 UA (\u987b\u975e Mozilla)"

    goto :goto_2

    :pswitch_9
    const-string v2, "\u8d26\u53f7\u5df2\u5b58\u5728 \u2192 \u6362\u90ae\u7bb1"

    goto :goto_2

    :pswitch_a
    const-string v2, "ticket \u65e0\u6548/\u8fc7\u671f \u2192 \u91cd\u8dd1\u5929\u5fa1"

    goto :goto_2

    :pswitch_b
    const-string v2, "\u7f3a captcha_token \u2192 \u91cd\u8dd1\u5929\u5fa1"

    goto :goto_2

    :pswitch_c
    const-string v2, "IP \u53d7\u9650 \u2192 \u9700\u6362\u4ee3\u7406 IP\uff0c\u52ff\u91cd\u8bd5"

    .line 1396
    :goto_2
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, " err="

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, " \u2192 "

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void

    nop

    :sswitch_data_0
    .sparse-switch
        0x36 -> :sswitch_c
        0x37 -> :sswitch_b
        0x61f -> :sswitch_a
        0x621 -> :sswitch_9
        0x185d7d -> :sswitch_8
        0x185d7e -> :sswitch_7
        0x185dbe -> :sswitch_6
        0x186181 -> :sswitch_5
        0x21e92da0 -> :sswitch_4
        0x21e92da1 -> :sswitch_3
        0x21e92da2 -> :sswitch_2
        0x21e92dbc -> :sswitch_1
        0x21e92dbd -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_c
        :pswitch_b
        :pswitch_a
        :pswitch_9
        :pswitch_8
        :pswitch_7
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private clickInIframe(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;Ljava/lang/String;)V
    .locals 9

    if-eqz p4, :cond_0

    const-string v0, "(function(){var els=document.querySelectorAll(\'.tencent-captcha-dy__bubble-text\');for(var i=0;i<els.length;i++){var t=(els[i].innerText||\'\');if(t.indexOf(\'\u65e0\u969c\u788d\')>=0){var r=els[i].getBoundingClientRect();return JSON.stringify({x:r.left+r.width/2,y:r.top+r.height/2});}}return \'\';})()"

    goto :goto_0

    .line 1143
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "(function(){var el=document.querySelector(\'"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "\');if(!el)return \'\';var r=el.getBoundingClientRect();return JSON.stringify({x:r.left+r.width/2,y:r.top+r.height/2});})()"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 1147
    :goto_0
    invoke-direct {p0, p1, p2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p2

    if-eqz p2, :cond_3

    const-string v0, "\"x\""

    .line 1148
    invoke-virtual {p2, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v0

    if-gez v0, :cond_1

    goto :goto_3

    :cond_1
    const-string p3, "x"

    .line 1152
    invoke-static {p2, p3}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide p3

    const-string v0, "y"

    invoke-static {p2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v0

    const/4 p2, -0x1

    const-string v2, "(function(){var fs=[].slice.call(document.querySelectorAll(\'iframe\'));var f=null;for(var i=0;i<fs.length;i++){var s=fs[i].src||\'\';if(s.indexOf(\'txCaptcha\')>=0||s.indexOf(\'turing\')>=0){f=fs[i];break;}}if(!f)f=document.querySelector(\'#__pk_cap__\');if(!f)return \'\';var r=f.getBoundingClientRect();return JSON.stringify({ox:r.left,oy:r.top});})()"

    .line 1153
    invoke-direct {p0, p1, p2, v2}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p2

    if-eqz p2, :cond_2

    const-string v2, "ox"

    .line 1163
    invoke-virtual {p2, v2}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v3

    if-ltz v3, :cond_2

    .line 1164
    invoke-static {p2, v2}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v2

    const-string v4, "oy"

    .line 1165
    invoke-static {p2, v4}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v4

    goto :goto_1

    :cond_2
    const-wide/16 v2, 0x0

    move-wide v4, v2

    .line 1167
    :goto_1
    invoke-static {p3, p4}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p2

    invoke-static {v0, v1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v6

    invoke-static {v2, v3}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v7

    invoke-static {v4, v5}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v8

    filled-new-array {p2, v6, v7, v8}, [Ljava/lang/Object;

    move-result-object p2

    const-string v6, "click (%.0f,%.0f)+(%.0f,%.0f)"

    invoke-static {v6, p2}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p2

    invoke-direct {p0, p2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    add-double/2addr p3, v2

    double-to-float p2, p3

    add-double/2addr v0, v4

    double-to-float p3, v0

    .line 1169
    :try_start_0
    invoke-virtual {p1, p2, p3}, Lcom/coretools/magnet/engine/CdpClient;->clickAt(FF)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_2

    :catch_0
    move-exception p1

    .line 1171
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "clickAt err "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :goto_2
    return-void

    .line 1149
    :cond_3
    :goto_3
    new-instance p1, Ljava/lang/StringBuilder;

    const-string p2, "click target missing: "

    invoke-direct {p1, p2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-eqz p4, :cond_4

    const-string p3, "accessibility"

    :cond_4
    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-void
.end method

.method private curDev()Ljava/lang/String;
    .locals 4

    const-string v0, "deviceId from SP: "

    .line 102
    iget-object v1, p0, Lcom/coretools/magnet/PikpakRegActivity;->mDev:Ljava/lang/String;

    if-eqz v1, :cond_0

    iget-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mDev:Ljava/lang/String;

    return-object v0

    :cond_0
    :try_start_0
    const-string v1, "pikpak_dev"

    const/4 v2, 0x0

    .line 105
    invoke-virtual {p0, v1, v2}, Lcom/coretools/magnet/PikpakRegActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    const-string v2, "xl-acc-device-id"

    const/4 v3, 0x0

    .line 106
    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_1

    .line 107
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0x20

    if-ne v2, v3, :cond_1

    .line 108
    iput-object v1, p0, Lcom/coretools/magnet/PikpakRegActivity;->mDev:Ljava/lang/String;

    .line 109
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object v1

    :catchall_0
    :cond_1
    const-string v0, "9e1bfb60bbe64e7bb2df6358614e3ef3"

    return-object v0
.end method

.method private curDeviceSign()Ljava/lang/String;
    .locals 3

    .line 121
    invoke-direct {p0}, Lcom/coretools/magnet/PikpakRegActivity;->curDev()Ljava/lang/String;

    move-result-object v0

    .line 122
    invoke-static {v0}, Lcom/coretools/magnet/cred/PikpakDeviceSign;->compute(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 124
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "devicesign len="

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v2, " = "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {p0, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :cond_0
    return-object v0
.end method

.method private curSign()Ljava/lang/String;
    .locals 1

    .line 168
    iget-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mSign:Ljava/lang/String;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mSign:Ljava/lang/String;

    goto :goto_0

    :cond_0
    const-string v0, "3ffa1569f0cfb38b2216bb40c77e8bc7"

    :goto_0
    return-object v0
.end method

.method private curTs()Ljava/lang/String;
    .locals 1

    .line 167
    iget-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mTs:Ljava/lang/String;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mTs:Ljava/lang/String;

    goto :goto_0

    :cond_0
    const-string v0, "1796723984813"

    :goto_0
    return-object v0
.end method

.method private eval(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;
    .locals 3

    const/4 v0, 0x0

    if-gez p2, :cond_0

    :try_start_0
    const-string p2, "Runtime.evaluate"

    .line 1117
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "expression"

    invoke-virtual {v1, v2, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p3

    const-string v1, "returnByValue"

    const/4 v2, 0x1

    .line 1118
    invoke-virtual {p3, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p3

    const-string v1, "awaitPromise"

    invoke-virtual {p3, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p3

    .line 1117
    invoke-virtual {p1, p2, p3}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p1

    goto :goto_0

    .line 1119
    :cond_0
    invoke-virtual {p1, p2, p3}, Lcom/coretools/magnet/engine/CdpClient;->evalInContext(ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    :goto_0
    if-nez p1, :cond_1

    return-object v0

    .line 1121
    :cond_1
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p1, "result"

    .line 1122
    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    if-nez p1, :cond_2

    goto :goto_1

    :cond_2
    const-string p2, "value"

    .line 1123
    invoke-virtual {p1, p2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    :goto_1
    return-object v0
.end method

.method private static extractJson(Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 5

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    .line 1566
    :cond_0
    :try_start_0
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1, p0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v2, "body"

    .line 1567
    invoke-virtual {v1, v2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    const-string v3, "{"

    if-eqz v2, :cond_1

    .line 1569
    :try_start_1
    invoke-static {v2}, Lcom/coretools/magnet/PikpakRegActivity;->unquote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_1

    .line 1570
    invoke-virtual {v2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_1

    new-instance p0, Lorg/json/JSONObject;

    invoke-direct {p0, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    return-object p0

    .line 1572
    :cond_1
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p0
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    if-eqz p0, :cond_2

    return-object v1

    :catch_0
    :cond_2
    return-object v0
.end method

.method private fetchTxCaptchaUrl(Ljava/lang/String;)Ljava/lang/String;
    .locals 8

    const-string v0, "UTF-8"

    const-string v1, "YUMx5nI8ZU8Ap8pm"

    const/4 v2, 0x0

    .line 1059
    :try_start_0
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "email"

    if-nez p1, :cond_0

    const-string p1, ""

    .line 1060
    :cond_0
    invoke-virtual {v3, v4, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1061
    new-instance p1, Lorg/json/JSONObject;

    invoke-direct {p1}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "client_id"

    .line 1062
    invoke-virtual {p1, v4, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v4, "action"

    const-string v5, "POST:/v1/auth/verification"

    .line 1063
    invoke-virtual {p1, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v4, "device_id"

    .line 1064
    invoke-direct {p0}, Lcom/coretools/magnet/PikpakRegActivity;->curDev()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {p1, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v4, "meta"

    .line 1065
    invoke-virtual {p1, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1067
    new-instance v3, Ljava/net/URL;

    const-string v4, "https://user.mypikpak.com/v1/shield/captcha/init"

    invoke-direct {v3, v4}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    iget-object v4, p0, Lcom/coretools/magnet/PikpakRegActivity;->netProxy:Ljava/net/Proxy;

    .line 1068
    invoke-virtual {v3, v4}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object v3

    check-cast v3, Ljava/net/HttpURLConnection;

    const-string v4, "POST"

    .line 1069
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 v4, 0x1

    .line 1070
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const/16 v4, 0x3a98

    .line 1071
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v4, 0x61a8

    .line 1072
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const-string v4, "Content-Type"

    const-string v5, "application/json"

    .line 1073
    invoke-virtual {v3, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "User-Agent"

    const-string v5, "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak"

    .line 1074
    invoke-virtual {v3, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "Origin"

    const-string v5, "https://mypikpak.com"

    .line 1075
    invoke-virtual {v3, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "Referer"

    const-string v5, "https://mypikpak.com/"

    .line 1076
    invoke-virtual {v3, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "X-Device-Id"

    .line 1077
    invoke-direct {p0}, Lcom/coretools/magnet/PikpakRegActivity;->curDev()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v3, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "X-Client-Id"

    .line 1078
    invoke-virtual {v3, v4, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "X-Client-Version"

    const-string v4, "1.0.0"

    .line 1079
    invoke-virtual {v3, v1, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 1080
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1081
    :try_start_1
    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/io/OutputStream;->write([B)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz v1, :cond_1

    .line 1082
    :try_start_2
    invoke-virtual {v1}, Ljava/io/OutputStream;->close()V

    .line 1083
    :cond_1
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p1

    const/16 v1, 0x190

    if-lt p1, v1, :cond_2

    .line 1084
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object v1

    goto :goto_0

    :cond_2
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v1

    .line 1085
    :goto_0
    new-instance v4, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v4}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v5, 0x1000

    new-array v5, v5, [B

    .line 1088
    :goto_1
    invoke-virtual {v1, v5}, Ljava/io/InputStream;->read([B)I

    move-result v6

    const/4 v7, 0x0

    if-lez v6, :cond_3

    invoke-virtual {v4, v5, v7, v6}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_1

    .line 1089
    :cond_3
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 1090
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 1091
    new-instance v1, Ljava/lang/String;

    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v3

    invoke-direct {v1, v3, v0}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    .line 1092
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "init status="

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 1093
    new-instance p1, Lorg/json/JSONObject;

    invoke-direct {p1, v1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v0, "captcha_token"

    .line 1094
    invoke-virtual {p1, v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity;->mInitToken:Ljava/lang/String;

    .line 1095
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "mInitToken len="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v1, p0, Lcom/coretools/magnet/PikpakRegActivity;->mInitToken:Ljava/lang/String;

    if-nez v1, :cond_4

    const/4 v1, -0x1

    goto :goto_2

    :cond_4
    iget-object v1, p0, Lcom/coretools/magnet/PikpakRegActivity;->mInitToken:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    :goto_2
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "url"

    .line 1096
    invoke-virtual {p1, v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-eqz p1, :cond_a

    .line 1098
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, p1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v1, "redirect_uri="

    .line 1099
    invoke-virtual {p1, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v1

    if-gez v1, :cond_5

    const-string v1, "&redirect_uri=xlaccsdk01%3A%2F%2Fxbase.cloud%2Fcallback%3Fstate%3Dharbor"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_5
    const-string v1, "state="

    .line 1100
    invoke-virtual {p1, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v1

    if-gez v1, :cond_6

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "&state=getcaptcha"

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    invoke-virtual {v1, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_6
    const-string v1, "countryCode="

    .line 1101
    invoke-virtual {p1, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v1

    if-gez v1, :cond_7

    const-string v1, "&countryCode=US"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_7
    const-string v1, "credittype="

    .line 1102
    invoke-virtual {p1, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v1

    if-gez v1, :cond_8

    const-string v1, "&credittype=1"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_8
    const-string v1, "hl="

    .line 1103
    invoke-virtual {p1, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result p1

    if-gez p1, :cond_9

    const-string p1, "&hl=zh-CN"

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 1104
    :cond_9
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 1105
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "txUrl enriched: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v3, 0xc8

    invoke-static {v3, v1}, Ljava/lang/Math;->min(II)I

    move-result v1

    invoke-virtual {p1, v7, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    :cond_a
    return-object p1

    :catchall_0
    move-exception p1

    if-eqz v1, :cond_b

    .line 1080
    :try_start_3
    invoke-virtual {v1}, Ljava/io/OutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_3

    :catchall_1
    move-exception v0

    :try_start_4
    invoke-virtual {p1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_b
    :goto_3
    throw p1
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    :catch_0
    move-exception p1

    .line 1109
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "init err "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-object v2
.end method

.method private findPageTarget()Ljava/lang/String;
    .locals 9

    const-string v0, "/devtools/page/"

    const-string v1, ""

    const/4 v2, 0x0

    .line 1543
    :try_start_0
    new-instance v3, Lorg/json/JSONArray;

    const-string v4, "/json"

    invoke-static {v4}, Lcom/coretools/magnet/engine/CdpClient;->httpJson(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-direct {v3, v4}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V

    const/4 v4, 0x0

    move-object v5, v2

    .line 1545
    :goto_0
    invoke-virtual {v3}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-ge v4, v6, :cond_5

    .line 1546
    invoke-virtual {v3, v4}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    if-nez v6, :cond_0

    goto :goto_1

    :cond_0
    const-string v7, "webSocketDebuggerUrl"

    .line 1548
    invoke-virtual {v6, v7, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    const-string v8, "url"

    .line 1549
    invoke-virtual {v6, v8, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 1550
    invoke-virtual {v7, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v8

    if-gez v8, :cond_1

    goto :goto_1

    :cond_1
    const-string v8, ".js"

    .line 1551
    invoke-virtual {v6, v8}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v8

    if-nez v8, :cond_4

    const-string v8, "sw.js"

    invoke-virtual {v6, v8}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v8

    if-ltz v8, :cond_2

    goto :goto_1

    .line 1552
    :cond_2
    invoke-virtual {v7, v0}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v8

    invoke-virtual {v7, v8}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v7

    const-string v8, "mypikpak.com"

    .line 1553
    invoke-virtual {v6, v8}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v8

    if-ltz v8, :cond_3

    return-object v7

    :cond_3
    const-string v8, "about:blank"

    .line 1554
    invoke-virtual {v6, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-nez v6, :cond_4

    move-object v5, v7

    :cond_4
    :goto_1
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    :cond_5
    return-object v5

    :catchall_0
    move-exception v0

    .line 1558
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "findPageTarget err "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-object v2
.end method

.method private findPos(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)[D
    .locals 6

    .line 1199
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "(function(){var el=document.querySelector(\'"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p3, "\');if(!el)return \'\';var r=el.getBoundingClientRect();if(r.width<1||r.height<1)return \'\';return JSON.stringify({x:r.left+r.width/2,y:r.top+r.height/2});})()"

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    .line 1203
    invoke-direct {p0, p1, p2, p3}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    const/4 p2, 0x0

    if-eqz p1, :cond_2

    const-string p3, "\"x\""

    .line 1204
    invoke-virtual {p1, p3}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result p3

    if-gez p3, :cond_0

    goto :goto_0

    :cond_0
    const-string p3, "x"

    .line 1205
    invoke-static {p1, p3}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v0

    const-string p3, "y"

    invoke-static {p1, p3}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v2

    const-wide/16 v4, 0x0

    cmpg-double p1, v0, v4

    if-gtz p1, :cond_1

    cmpg-double p1, v2, v4

    if-gtz p1, :cond_1

    return-object p2

    :cond_1
    const/4 p1, 0x2

    new-array p1, p1, [D

    const/4 p2, 0x0

    aput-wide v0, p1, p2

    const/4 p2, 0x1

    aput-wide v2, p1, p2

    return-object p1

    :cond_2
    :goto_0
    return-object p2
.end method

.method private httpDownload(Ljava/lang/String;Ljava/io/File;)V
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/4 v0, 0x0

    const/4 v1, 0x0

    move v2, v1

    :goto_0
    const/4 v3, 0x3

    if-ge v2, v3, :cond_4

    .line 1605
    :try_start_0
    new-instance v3, Ljava/net/URL;

    invoke-direct {v3, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    iget-object v4, p0, Lcom/coretools/magnet/PikpakRegActivity;->netProxy:Ljava/net/Proxy;

    invoke-virtual {v3, v4}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object v3

    check-cast v3, Ljava/net/HttpURLConnection;

    const/16 v4, 0x4e20

    .line 1606
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const v4, 0x9c40

    .line 1607
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const-string v4, "User-Agent"

    const-string v5, "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak"

    .line 1608
    invoke-virtual {v3, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "Referer"

    const-string v5, "https://user.mypikpak.com/"

    .line 1609
    invoke-virtual {v3, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1610
    :try_start_1
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v4
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_4

    .line 1611
    :try_start_2
    new-instance v5, Ljava/io/FileOutputStream;

    invoke-direct {v5, p2}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    const/16 v6, 0x2000

    :try_start_3
    new-array v6, v6, [B

    .line 1614
    :goto_1
    invoke-virtual {v4, v6}, Ljava/io/InputStream;->read([B)I

    move-result v7

    if-lez v7, :cond_0

    invoke-virtual {v5, v6, v1, v7}, Ljava/io/FileOutputStream;->write([BII)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    goto :goto_1

    .line 1615
    :cond_0
    :try_start_4
    invoke-virtual {v5}, Ljava/io/FileOutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    if-eqz v4, :cond_1

    :try_start_5
    invoke-virtual {v4}, Ljava/io/InputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    .line 1616
    :cond_1
    :try_start_6
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 1618
    invoke-virtual {p2}, Ljava/io/File;->length()J

    move-result-wide v3

    const-wide/16 v5, 0x3e8

    cmp-long v3, v3, v5

    if-lez v3, :cond_3

    .line 1619
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "download ok attempt="

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v3, " bytes="

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/io/File;->length()J

    move-result-wide v3

    invoke-virtual {v0, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_0

    return-void

    :catchall_0
    move-exception v0

    .line 1610
    :try_start_7
    invoke-virtual {v5}, Ljava/io/FileOutputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception v5

    :try_start_8
    invoke-virtual {v0, v5}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw v0
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_2

    :catchall_2
    move-exception v0

    if-eqz v4, :cond_2

    :try_start_9
    invoke-virtual {v4}, Ljava/io/InputStream;->close()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    goto :goto_3

    :catchall_3
    move-exception v4

    :try_start_a
    invoke-virtual {v0, v4}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_2
    :goto_3
    throw v0
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_4

    :catchall_4
    move-exception v0

    .line 1616
    :try_start_b
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 1617
    throw v0
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_0

    :catch_0
    move-exception v0

    .line 1624
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "download attempt "

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v4, " failed: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {p0, v3}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-wide/16 v3, 0x5dc

    .line 1625
    :try_start_c
    invoke-static {v3, v4}, Ljava/lang/Thread;->sleep(J)V
    :try_end_c
    .catch Ljava/lang/InterruptedException; {:try_start_c .. :try_end_c} :catch_1

    :catch_1
    :cond_3
    add-int/lit8 v2, v2, 0x1

    goto/16 :goto_0

    :cond_4
    if-nez v0, :cond_5

    return-void

    .line 1628
    :cond_5
    throw v0
.end method

.method private httpPostJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 5

    const-string v0, "UTF-8"

    .line 1404
    :try_start_0
    new-instance v1, Ljava/net/URL;

    invoke-direct {v1, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    iget-object p1, p0, Lcom/coretools/magnet/PikpakRegActivity;->netProxy:Ljava/net/Proxy;

    invoke-virtual {v1, p1}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object p1

    check-cast p1, Ljava/net/HttpURLConnection;

    const-string v1, "POST"

    .line 1405
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 v1, 0x1

    .line 1406
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const/16 v1, 0x3a98

    .line 1407
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v1, 0x61a8

    .line 1408
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const-string v1, "Content-Type"

    const-string v2, "application/json"

    .line 1409
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "User-Agent"

    const-string v2, "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak"

    .line 1410
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "Origin"

    const-string v2, "https://mypikpak.com"

    .line 1411
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "Referer"

    const-string v2, "https://mypikpak.com/"

    .line 1412
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "X-Device-Id"

    .line 1413
    invoke-direct {p0}, Lcom/coretools/magnet/PikpakRegActivity;->curDev()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "X-Client-Id"

    const-string v2, "YUMx5nI8ZU8Ap8pm"

    .line 1414
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "X-Client-Version"

    const-string v2, "1.0.0"

    .line 1415
    invoke-virtual {p1, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    if-eqz p3, :cond_0

    .line 1416
    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_0

    const-string v1, "X-Captcha-Token"

    .line 1417
    invoke-virtual {p1, v1, p3}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 1419
    :cond_0
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 1420
    :try_start_1
    invoke-virtual {p2, v0}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p2

    invoke-virtual {p3, p2}, Ljava/io/OutputStream;->write([B)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz p3, :cond_1

    .line 1421
    :try_start_2
    invoke-virtual {p3}, Ljava/io/OutputStream;->close()V

    .line 1422
    :cond_1
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    const/16 p3, 0x190

    if-lt p2, p3, :cond_2

    .line 1423
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object p3

    goto :goto_0

    :cond_2
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p3

    .line 1424
    :goto_0
    new-instance v1, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v1}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v2, 0x1000

    new-array v2, v2, [B

    .line 1427
    :goto_1
    invoke-virtual {p3, v2}, Ljava/io/InputStream;->read([B)I

    move-result v3

    const/4 v4, 0x0

    if-lez v3, :cond_3

    invoke-virtual {v1, v2, v4, v3}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_1

    .line 1428
    :cond_3
    invoke-virtual {p3}, Ljava/io/InputStream;->close()V

    .line 1429
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 1430
    new-instance p1, Ljava/lang/String;

    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p3

    invoke-direct {p1, p3, v0}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    .line 1431
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "httpPostJson "

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p2, " "

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2

    const/16 v0, 0xc8

    invoke-static {v0, p2}, Ljava/lang/Math;->min(II)I

    move-result p2

    invoke-virtual {p1, v4, p2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p0, p2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    return-object p1

    :catchall_0
    move-exception p1

    if-eqz p3, :cond_4

    .line 1419
    :try_start_3
    invoke-virtual {p3}, Ljava/io/OutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception p2

    :try_start_4
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_4
    :goto_2
    throw p1
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    :catch_0
    move-exception p1

    .line 1434
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "httpPostJson err "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const/4 p1, 0x0

    return-object p1
.end method

.method private jsClickSelector(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)V
    .locals 3

    .line 1191
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "(function(){var el=document.querySelector(\'"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "\');if(!el)return \'notfound\';try{el.click();return \'clicked\';}catch(e){return \'err:\'+e;}})()"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 1194
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "jsClickSelector "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p3, " -> "

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-direct {p0, p1, p2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-void
.end method

.method private jsClickText(Lcom/coretools/magnet/engine/CdpClient;Ljava/lang/String;)V
    .locals 3

    .line 1177
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "(function(){var t="

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {p2}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, ";var all=[].slice.call(document.querySelectorAll(\'*\')).filter(function(e){return (e.innerText||\'\').trim()===t;});if(!all.length)return \'notfound\';var el=all[all.length-1];var target=el.closest?el.closest(\'button,a,[role=button]\')||el:el;try{target.click();return \'clicked:\'+target.tagName;}catch(e){return \'err:\'+e;}})()"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 1186
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "jsClickText "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p2, " -> "

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 p2, -0x1

    invoke-direct {p0, p1, p2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-void
.end method

.method private static jsonDouble(Ljava/lang/String;Ljava/lang/String;)D
    .locals 5

    const-string v0, "\""

    const-wide/16 v1, 0x0

    .line 1588
    :try_start_0
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result p1

    if-gez p1, :cond_0

    return-wide v1

    :cond_0
    const/16 v0, 0x3a

    .line 1590
    invoke-virtual {p0, v0, p1}, Ljava/lang/String;->indexOf(II)I

    move-result p1

    add-int/lit8 p1, p1, 0x1

    move v0, p1

    .line 1591
    :goto_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v3

    if-ge v0, v3, :cond_2

    .line 1592
    invoke-virtual {p0, v0}, Ljava/lang/String;->charAt(I)C

    move-result v3

    invoke-static {v3}, Ljava/lang/Character;->isDigit(C)Z

    move-result v3

    if-nez v3, :cond_1

    invoke-virtual {p0, v0}, Ljava/lang/String;->charAt(I)C

    move-result v3

    const/16 v4, 0x2e

    if-eq v3, v4, :cond_1

    invoke-virtual {p0, v0}, Ljava/lang/String;->charAt(I)C

    move-result v3

    const/16 v4, 0x2d

    if-ne v3, v4, :cond_2

    :cond_1
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 1595
    :cond_2
    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/Double;->parseDouble(Ljava/lang/String;)D

    move-result-wide p0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-wide p0

    :catch_0
    return-wide v1
.end method

.method private static newDeviceId()Ljava/lang/String;
    .locals 5

    const-string v0, "|"

    :try_start_0
    const-string v1, "MD5"

    .line 158
    invoke-static {v1}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v1

    .line 159
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v3, Landroid/os/Build;->FINGERPRINT:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sget-object v3, Landroid/os/Build;->SERIAL:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 160
    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v3

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {}, Ljava/lang/Math;->random()D

    move-result-wide v3

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(D)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v2, "UTF-8"

    .line 161
    invoke-virtual {v0, v2}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object v0

    .line 162
    invoke-static {v0}, Lcom/coretools/magnet/cred/PikpakDeviceSign;->hexLower([B)Ljava/lang/String;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object v0

    :catchall_0
    const-string v0, "9e1bfb60bbe64e7bb2df6358614e3ef3"

    return-object v0
.end method

.method private runFlow()V
    .locals 32
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v7, p0

    const-string v0, "proxy="

    const-string v1, "http://"

    const-string v2, "tempMailbox="

    .line 210
    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getIntent()Landroid/content/Intent;

    move-result-object v3

    const-string v4, "proxy"

    invoke-virtual {v3, v4}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const/4 v4, 0x1

    const/4 v8, 0x0

    if-eqz v3, :cond_0

    const-string v5, ":"

    .line 211
    invoke-virtual {v3, v5}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v6

    if-eqz v6, :cond_0

    .line 213
    :try_start_0
    invoke-virtual {v3, v5}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v6

    .line 214
    new-instance v9, Landroidx/webkit/ProxyConfig$Builder;

    invoke-direct {v9}, Landroidx/webkit/ProxyConfig$Builder;-><init>()V

    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    aget-object v1, v6, v8

    invoke-virtual {v10, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v10, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    aget-object v1, v6, v4

    invoke-virtual {v10, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v10}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 215
    invoke-virtual {v9, v1}, Landroidx/webkit/ProxyConfig$Builder;->addProxyRule(Ljava/lang/String;)Landroidx/webkit/ProxyConfig$Builder;

    move-result-object v1

    invoke-virtual {v1}, Landroidx/webkit/ProxyConfig$Builder;->build()Landroidx/webkit/ProxyConfig;

    move-result-object v1

    .line 216
    new-instance v5, Ljava/util/concurrent/CountDownLatch;

    invoke-direct {v5, v4}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    .line 217
    invoke-static {}, Landroidx/webkit/ProxyController;->getInstance()Landroidx/webkit/ProxyController;

    move-result-object v9

    new-instance v10, Lcom/coretools/magnet/PikpakRegActivity$2;

    invoke-direct {v10, v7}, Lcom/coretools/magnet/PikpakRegActivity$2;-><init>(Lcom/coretools/magnet/PikpakRegActivity;)V

    new-instance v11, Lcom/coretools/magnet/PikpakRegActivity$3;

    invoke-direct {v11, v7, v5}, Lcom/coretools/magnet/PikpakRegActivity$3;-><init>(Lcom/coretools/magnet/PikpakRegActivity;Ljava/util/concurrent/CountDownLatch;)V

    invoke-virtual {v9, v1, v10, v11}, Landroidx/webkit/ProxyController;->setProxyOverride(Landroidx/webkit/ProxyConfig;Ljava/util/concurrent/Executor;Ljava/lang/Runnable;)V

    .line 222
    sget-object v1, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v9, 0xa

    invoke-virtual {v5, v9, v10, v1}, Ljava/util/concurrent/CountDownLatch;->await(JLjava/util/concurrent/TimeUnit;)Z

    move-result v1

    .line 223
    new-instance v5, Ljava/net/Proxy;

    sget-object v9, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    new-instance v10, Ljava/net/InetSocketAddress;

    aget-object v11, v6, v8

    aget-object v6, v6, v4

    .line 224
    invoke-static {v6}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v6

    invoke-direct {v10, v11, v6}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-direct {v5, v9, v10}, Ljava/net/Proxy;-><init>(Ljava/net/Proxy$Type;Ljava/net/SocketAddress;)V

    iput-object v5, v7, Lcom/coretools/magnet/PikpakRegActivity;->netProxy:Ljava/net/Proxy;

    .line 225
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, " ok="

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5, v1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    const-string v0, " netProxy="

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v0, v7, Lcom/coretools/magnet/PikpakRegActivity;->netProxy:Ljava/net/Proxy;

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception v0

    .line 227
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "proxy set failed: "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :cond_0
    :goto_0
    const-wide/16 v5, 0xbb8

    .line 230
    invoke-static {v5, v6}, Ljava/lang/Thread;->sleep(J)V

    .line 232
    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    const-string v1, "email"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_2

    .line 233
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v0

    if-nez v0, :cond_1

    goto :goto_2

    :cond_1
    :goto_1
    move-object v9, v1

    goto :goto_4

    .line 235
    :cond_2
    :goto_2
    :try_start_1
    new-instance v0, Lcom/coretools/magnet/cred/TempTfMail;

    iget-object v3, v7, Lcom/coretools/magnet/PikpakRegActivity;->netProxy:Ljava/net/Proxy;

    invoke-direct {v0, v3}, Lcom/coretools/magnet/cred/TempTfMail;-><init>(Ljava/net/Proxy;)V

    invoke-virtual {v0}, Lcom/coretools/magnet/cred/TempTfMail;->createOutlook()Ljava/lang/String;

    move-result-object v1

    .line 236
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    goto :goto_3

    :catch_0
    move-exception v0

    .line 238
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "tempMailbox err "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :goto_3
    if-eqz v1, :cond_3

    .line 240
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v0

    if-nez v0, :cond_1

    .line 241
    :cond_3
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "probe"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    const-wide/32 v9, 0xf4240

    rem-long/2addr v1, v9

    invoke-virtual {v0, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v1, "@euploading.com"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_1

    .line 244
    :goto_4
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "email="

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 245
    sput-object v9, Lcom/coretools/magnet/PikpakRegActivity;->sEmail:Ljava/lang/String;

    .line 248
    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    const-string v1, "signDev"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 249
    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getIntent()Landroid/content/Intent;

    move-result-object v1

    const-string v2, "signTs"

    invoke-virtual {v1, v2}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 250
    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getIntent()Landroid/content/Intent;

    move-result-object v2

    const-string v3, "signVal"

    invoke-virtual {v2, v3}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const/16 v3, 0x8

    if-eqz v0, :cond_4

    .line 251
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v10

    if-le v10, v3, :cond_4

    iput-object v0, v7, Lcom/coretools/magnet/PikpakRegActivity;->mDev:Ljava/lang/String;

    .line 252
    :cond_4
    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    const/4 v10, 0x0

    if-eqz v0, :cond_5

    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    const-string v11, "clear_dev"

    invoke-virtual {v0, v11, v8}, Landroid/content/Intent;->getBooleanExtra(Ljava/lang/String;Z)Z

    move-result v0

    if-eqz v0, :cond_5

    .line 253
    invoke-direct {v7, v10}, Lcom/coretools/magnet/PikpakRegActivity;->saveDeviceId(Ljava/lang/String;)V

    goto :goto_5

    .line 254
    :cond_5
    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    if-eqz v0, :cond_6

    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    const-string v11, "new_dev"

    invoke-virtual {v0, v11}, Landroid/content/Intent;->hasExtra(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_6

    .line 255
    invoke-static {}, Lcom/coretools/magnet/PikpakRegActivity;->newDeviceId()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->saveDeviceId(Ljava/lang/String;)V

    :cond_6
    :goto_5
    const/4 v11, 0x5

    if-eqz v1, :cond_7

    .line 257
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v0

    if-le v0, v11, :cond_7

    iput-object v1, v7, Lcom/coretools/magnet/PikpakRegActivity;->mTs:Ljava/lang/String;

    :cond_7
    const/16 v12, 0x14

    if-eqz v2, :cond_8

    .line 258
    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v0

    if-le v0, v12, :cond_8

    iput-object v2, v7, Lcom/coretools/magnet/PikpakRegActivity;->mSign:Ljava/lang/String;

    .line 259
    :cond_8
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "sign source: dev="

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->curDev()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " ts="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->curTs()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, " sign="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 260
    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->curSign()Ljava/lang/String;

    move-result-object v2

    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->curSign()Ljava/lang/String;

    move-result-object v13

    invoke-virtual {v13}, Ljava/lang/String;->length()I

    move-result v13

    const/16 v14, 0xc

    invoke-static {v14, v13}, Ljava/lang/Math;->min(II)I

    move-result v13

    invoke-virtual {v2, v8, v13}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "..."

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 259
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "PkTest12345@2026"

    .line 263
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sPassword:Ljava/lang/String;

    move v2, v8

    move-object v13, v10

    :goto_6
    const/4 v0, 0x6

    const-wide/16 v14, 0x7d0

    if-ge v2, v0, :cond_a

    if-nez v13, :cond_a

    .line 272
    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->findPageTarget()Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_9

    .line 274
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v12, "attempt "

    invoke-direct {v0, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v12, ": no target, wait"

    invoke-virtual {v0, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 275
    invoke-static {v14, v15}, Ljava/lang/Thread;->sleep(J)V

    goto :goto_8

    .line 279
    :cond_9
    :try_start_2
    invoke-static {}, Lcom/coretools/magnet/engine/CdpClient;->connect()Lcom/coretools/magnet/engine/CdpClient;

    move-result-object v12

    .line 280
    invoke-virtual {v12, v0}, Lcom/coretools/magnet/engine/CdpClient;->websocketHandshake(Ljava/lang/String;)V

    const-string v11, "Runtime.enable"

    .line 281
    invoke-virtual {v12, v11, v10}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    const-string v11, "Page.enable"

    .line 282
    invoke-virtual {v12, v11, v10}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_2

    .line 284
    :try_start_3
    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    const-string v13, "cdp connected (attempt "

    invoke-virtual {v11, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v13, ") target="

    invoke-virtual {v11, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_1

    move-object v13, v12

    goto :goto_8

    :catch_1
    move-exception v0

    move-object v13, v12

    goto :goto_7

    :catch_2
    move-exception v0

    .line 286
    :goto_7
    new-instance v11, Ljava/lang/StringBuilder;

    const-string v12, "attempt "

    invoke-direct {v11, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v11, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v12, " handshake fail: "

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v11, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v11}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 287
    invoke-static {v14, v15}, Ljava/lang/Thread;->sleep(J)V

    :goto_8
    add-int/lit8 v2, v2, 0x1

    const/4 v11, 0x5

    const/16 v12, 0x14

    goto :goto_6

    :cond_a
    if-nez v13, :cond_b

    const-string v0, "cdp connect failed"

    .line 290
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sError:Ljava/lang/String;

    return-void

    .line 293
    :cond_b
    :try_start_4
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "width"

    const/16 v11, 0x500

    .line 294
    invoke-virtual {v0, v2, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v2, "height"

    const/16 v11, 0x384

    .line 295
    invoke-virtual {v0, v2, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v2, "deviceScaleFactor"

    .line 296
    invoke-virtual {v0, v2, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v2, "mobile"

    .line 297
    invoke-virtual {v0, v2, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    const-string v2, "Emulation.setDeviceMetricsOverride"

    .line 298
    invoke-virtual {v13, v2, v0}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_3

    :catch_3
    const-wide/16 v11, 0x5dc

    .line 300
    invoke-static {v11, v12}, Ljava/lang/Thread;->sleep(J)V

    const-string v0, "(function(){var o=[];o.push(\'hasWeakRef=\'+(typeof WeakRef));o.push(\'header=\'+(document.querySelector(\'header\')?\'yes\':\'no\'));o.push(\'signUpIn=\'+(document.querySelector(\'.sign-up-in\')?\'yes\':\'no\'));o.push(\'app=\'+(document.querySelector(\'#app\')?\'yes:\'+document.querySelector(\'#app\').innerHTML.length:\'no\'));o.push(\'btns=\'+document.querySelectorAll(\'button\').length);o.push(\'elems=\'+document.querySelectorAll(\'*\').length);var t=[...document.querySelectorAll(\'*\')].filter(function(e){(e.innerText||\'\').trim()===\'\u767b\u5f55/\u6ce8\u518c\';});o.push(\'loginText=\'+t.length);return o.join(\' \');})()"

    const/4 v2, -0x1

    .line 303
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 314
    new-instance v8, Ljava/lang/StringBuilder;

    const-string v4, "VUE "

    invoke-direct {v8, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "vueOk=true"

    .line 316
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "Path A: driving UI"

    .line 320
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "\u767b\u5f55"

    const-string v4, "\u514d\u8d39\u5c1d\u8bd5"

    const-string v8, "\u767b\u5f55/\u6ce8\u518c"

    .line 322
    filled-new-array {v8, v0, v4}, [Ljava/lang/String;

    move-result-object v0

    const/4 v4, 0x0

    :goto_9
    const/4 v8, 0x3

    if-ge v4, v8, :cond_d

    aget-object v8, v0, v4

    .line 323
    invoke-direct {v7, v13, v8}, Lcom/coretools/magnet/PikpakRegActivity;->jsClickText(Lcom/coretools/magnet/engine/CdpClient;Ljava/lang/String;)V

    const-wide/16 v19, 0x9c4

    .line 324
    invoke-static/range {v19 .. v20}, Ljava/lang/Thread;->sleep(J)V

    const-string v14, "!!document.querySelector(\'.icon-email\')"

    .line 325
    invoke-direct {v7, v13, v2, v14}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v14

    const-string v15, "true"

    .line 326
    invoke-virtual {v15, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v14

    if-eqz v14, :cond_c

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v4, "dialog opened via "

    invoke-direct {v0, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    goto :goto_a

    :cond_c
    add-int/lit8 v4, v4, 0x1

    const-wide/16 v14, 0x7d0

    goto :goto_9

    :cond_d
    :goto_a
    const-string v0, ".icon-email"

    .line 328
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->jsClickSelector(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)V

    .line 329
    invoke-static {v5, v6}, Ljava/lang/Thread;->sleep(J)V

    const/4 v0, 0x0

    :goto_b
    const/16 v4, 0xf

    if-ge v0, v4, :cond_f

    const-string v4, "(function(){var e=document.querySelector(\'input[placeholder*=\u90ae\u7bb1]\');var p=document.querySelector(\'input[type=password]\');return (e?1:0)+\',\'+(p?1:0);})()"

    .line 334
    invoke-direct {v7, v13, v2, v4}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v4

    if-eqz v4, :cond_e

    const-string v5, "1,1"

    .line 338
    invoke-virtual {v4, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_e

    const-string v0, "found"

    goto :goto_c

    :cond_e
    const-wide/16 v4, 0x2bc

    .line 339
    invoke-static {v4, v5}, Ljava/lang/Thread;->sleep(J)V

    add-int/lit8 v0, v0, 0x1

    goto :goto_b

    :cond_f
    const-string v0, "pending"

    :goto_c
    const-string v4, "inputs "

    .line 341
    invoke-virtual {v4, v0}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "(function(){var e=document.querySelector(\'input[placeholder*=\u90ae\u7bb1]\');if(!e)return \'nil\';e.focus();e.click();return (document.activeElement===e)?\'focused\':\'notfocused\';})()"

    .line 344
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 348
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "emailFocus "

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-wide/16 v4, 0x190

    .line 349
    invoke-static {v4, v5}, Ljava/lang/Thread;->sleep(J)V

    .line 350
    invoke-direct {v7, v13, v9}, Lcom/coretools/magnet/PikpakRegActivity;->typeTextViaCdp(Lcom/coretools/magnet/engine/CdpClient;Ljava/lang/String;)I

    move-result v0

    .line 351
    new-instance v6, Ljava/lang/StringBuilder;

    const-string v8, "email typed "

    invoke-direct {v6, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, "/"

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9}, Ljava/lang/String;->length()I

    move-result v0

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-wide/16 v14, 0x258

    .line 352
    invoke-static {v14, v15}, Ljava/lang/Thread;->sleep(J)V

    const-string v0, "(function(){var p=document.querySelector(\'input[type=password]\');if(!p)return \'nil\';p.focus();p.click();return (document.activeElement===p)?\'focused\':\'notfocused\';})()"

    .line 354
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 358
    new-instance v6, Ljava/lang/StringBuilder;

    const-string v8, "pwdFocus "

    invoke-direct {v6, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 359
    invoke-static {v4, v5}, Ljava/lang/Thread;->sleep(J)V

    const-string v0, "PkTest12345@2026"

    .line 360
    invoke-direct {v7, v13, v0}, Lcom/coretools/magnet/PikpakRegActivity;->typeTextViaCdp(Lcom/coretools/magnet/engine/CdpClient;Ljava/lang/String;)I

    move-result v0

    .line 361
    new-instance v6, Ljava/lang/StringBuilder;

    const-string v8, "pwd typed "

    invoke-direct {v6, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 362
    invoke-static {v14, v15}, Ljava/lang/Thread;->sleep(J)V

    const-string v0, "(function(){var e=document.querySelector(\'input[placeholder*=\u90ae\u7bb1]\');var p=document.querySelector(\'input[type=password]\');return \'e=\'+(e?e.value.length:-1)+\' p=\'+(p?p.value.length:-1);})()"

    .line 363
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 367
    new-instance v6, Ljava/lang/StringBuilder;

    const-string v8, "filled "

    invoke-direct {v6, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-wide/16 v14, 0x320

    .line 368
    invoke-static {v14, v15}, Ljava/lang/Thread;->sleep(J)V

    .line 374
    :try_start_5
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "maxTotalBufferSize"

    const/high16 v8, 0xa00000

    .line 375
    invoke-virtual {v0, v6, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v6, "maxResourceBufferSize"

    const/high16 v8, 0x500000

    .line 376
    invoke-virtual {v0, v6, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    const-string v6, "Network.enable"

    .line 377
    invoke-virtual {v13, v6, v0}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    const-string v0, "Network.enable ok"

    .line 378
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_4

    goto :goto_d

    :catch_4
    move-exception v0

    .line 380
    new-instance v6, Ljava/lang/StringBuilder;

    const-string v8, "Network.enable err "

    invoke-direct {v6, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :goto_d
    const-string v0, "(function(){try{if(window.__PK_SIG__)return \'already\';window.__PK_SIG__=null;var XO=XMLHttpRequest.prototype.open;var XS=XMLHttpRequest.prototype.send;XMLHttpRequest.prototype.open=function(m,u){this.__u=u;return XO.apply(this,arguments);};XMLHttpRequest.prototype.send=function(b){  try{if((this.__u||\'\').indexOf(\'captcha/init\')>=0&&b){window.__PK_SIG__=String(b);}}catch(e){}  return XS.apply(this,arguments);};if(window.fetch){var OF=window.fetch;window.fetch=function(a,b){try{  var u=typeof a===\'string\'?a:(a&&a.url)||\'\';  var bd=b&&b.body;  if(String(u).indexOf(\'captcha/init\')>=0&&bd){window.__PK_SIG__=String(bd);}}catch(e){}return OF.apply(this,arguments);};}return \'hooked\';}catch(e){return \'ERR:\'+e;}})()"

    .line 384
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 402
    new-instance v6, Ljava/lang/StringBuilder;

    const-string v8, "sigHook "

    invoke-direct {v6, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "\u767b\u5f55"

    .line 404
    invoke-direct {v7, v13, v0}, Lcom/coretools/magnet/PikpakRegActivity;->jsClickText(Lcom/coretools/magnet/engine/CdpClient;Ljava/lang/String;)V

    const-wide/16 v14, 0x1770

    .line 405
    invoke-static {v14, v15}, Ljava/lang/Thread;->sleep(J)V

    const/4 v0, 0x0

    :goto_e
    const-wide/16 v14, 0x3e8

    const/16 v6, 0x1e

    if-ge v0, v6, :cond_11

    const-string v8, "(function(){var fs=[].slice.call(document.querySelectorAll(\'iframe\'));for(var i=0;i<fs.length;i++){var s=fs[i].src||\'\';if(s.indexOf(\'txCaptcha\')>=0||s.indexOf(\'turing\')>=0)return \'y\';}return \'n\';})()"

    .line 410
    invoke-direct {v7, v13, v2, v8}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v8

    const-string v10, "y"

    .line 414
    invoke-virtual {v10, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_10

    new-instance v8, Ljava/lang/StringBuilder;

    const-string v10, "captcha iframe created by PikPak at "

    invoke-direct {v8, v10}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, "s"

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const/4 v0, 0x1

    goto :goto_f

    .line 415
    :cond_10
    invoke-static {v14, v15}, Ljava/lang/Thread;->sleep(J)V

    add-int/lit8 v0, v0, 0x1

    const/4 v10, 0x0

    goto :goto_e

    :cond_11
    const/4 v0, 0x0

    :goto_f
    if-nez v0, :cond_12

    const-string v0, "WARN: PikPak did not create captcha iframe"

    .line 417
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 423
    :cond_12
    invoke-virtual {v13, v4, v5}, Lcom/coretools/magnet/engine/CdpClient;->pumpEvents(J)Ljava/util/List;

    move-result-object v0

    .line 424
    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_10
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v8

    const-string v10, "params"

    const-string v4, "method"

    const-string v5, "url"

    const-string v11, ""

    if-eqz v8, :cond_18

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Lorg/json/JSONObject;

    .line 425
    invoke-virtual {v8, v4, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    const-string v14, "Network.requestWillBeSent"

    .line 426
    invoke-virtual {v14, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_14

    :cond_13
    :goto_11
    const-wide/16 v4, 0x190

    const-wide/16 v11, 0x5dc

    const-wide/16 v14, 0x3e8

    goto :goto_10

    .line 427
    :cond_14
    invoke-virtual {v8, v10}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v8

    if-nez v8, :cond_15

    const/4 v8, 0x0

    goto :goto_12

    :cond_15
    const-string v12, "request"

    .line 428
    invoke-virtual {v8, v12}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v8

    :goto_12
    if-nez v8, :cond_16

    goto :goto_11

    .line 430
    :cond_16
    invoke-virtual {v8, v5, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    if-eqz v12, :cond_13

    const-string v14, "captcha/init"

    .line 431
    invoke-virtual {v12, v14}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v12

    if-gez v12, :cond_17

    goto :goto_11

    :cond_17
    const-string v12, "postData"

    .line 432
    invoke-virtual {v8, v12, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    if-eqz v8, :cond_13

    .line 433
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    const/16 v14, 0xa

    if-le v12, v14, :cond_13

    const-string v12, "captcha_sign"

    invoke-virtual {v8, v12}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v12

    if-ltz v12, :cond_13

    .line 435
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v12, "NET_SIG captured len="

    invoke-direct {v0, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    invoke-virtual {v0, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    goto :goto_13

    :cond_18
    const/4 v8, 0x0

    :goto_13
    if-nez v8, :cond_1a

    const-string v0, "window.__PK_SIG__||\'\'"

    .line 440
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 441
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v12, "sigBody(JS hook) len="

    invoke-direct {v0, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v8, :cond_19

    move v12, v2

    goto :goto_14

    :cond_19
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    :goto_14
    invoke-virtual {v0, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    goto :goto_15

    .line 443
    :cond_1a
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v12, "sigBody(NET) len="

    invoke-direct {v0, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    invoke-virtual {v0, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :goto_15
    if-eqz v8, :cond_20

    const-string v0, "{"

    .line 445
    invoke-virtual {v8, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_20

    .line 448
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v12, "SIG_BODY_FULL="

    invoke-direct {v0, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 450
    :try_start_6
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, v8}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v8, "device_id"

    .line 451
    invoke-virtual {v0, v8, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    const-string v12, "meta"

    .line 452
    invoke-virtual {v0, v12}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v12

    if-eqz v12, :cond_1c

    .line 454
    new-instance v14, Ljava/lang/StringBuilder;

    invoke-direct {v14}, Ljava/lang/StringBuilder;-><init>()V

    .line 455
    invoke-virtual {v12}, Lorg/json/JSONObject;->keys()Ljava/util/Iterator;

    move-result-object v15

    .line 456
    :goto_16
    invoke-interface {v15}, Ljava/util/Iterator;->hasNext()Z

    move-result v23

    if-eqz v23, :cond_1b

    .line 457
    invoke-interface {v15}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v23

    move-object/from16 v6, v23

    check-cast v6, Ljava/lang/String;

    .line 458
    invoke-virtual {v14, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v2, 0x3d

    invoke-virtual {v14, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    invoke-virtual {v12, v6, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v14, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "; "

    invoke-virtual {v14, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 v2, -0x1

    const/16 v6, 0x1e

    goto :goto_16

    .line 460
    :cond_1b
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "SIG_META_KEYS="

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v14}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v7, v2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 462
    :cond_1c
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "SIG_ACTION="

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v6, "action"

    invoke-virtual {v0, v6, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-nez v12, :cond_1d

    move-object v0, v11

    goto :goto_17

    :cond_1d
    const-string v0, "timestamp"

    .line 463
    invoke-virtual {v12, v0, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    :goto_17
    if-nez v12, :cond_1e

    move-object v2, v11

    goto :goto_18

    :cond_1e
    const-string v2, "captcha_sign"

    .line 464
    invoke-virtual {v12, v2, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    :goto_18
    const-string v6, "1."

    .line 465
    invoke-virtual {v2, v6}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_1f

    const/4 v6, 0x2

    invoke-virtual {v2, v6}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v2

    .line 466
    :cond_1f
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v6

    if-le v6, v3, :cond_20

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v3

    const/4 v6, 0x5

    if-le v3, v6, :cond_20

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v3

    const/16 v6, 0x14

    if-le v3, v6, :cond_20

    .line 467
    iput-object v8, v7, Lcom/coretools/magnet/PikpakRegActivity;->mDev:Ljava/lang/String;

    iput-object v0, v7, Lcom/coretools/magnet/PikpakRegActivity;->mTs:Ljava/lang/String;

    iput-object v2, v7, Lcom/coretools/magnet/PikpakRegActivity;->mSign:Ljava/lang/String;

    .line 468
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "FRESH_SIGN dev="

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, " sign="

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_5

    goto :goto_19

    :catch_5
    move-exception v0

    .line 470
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "sig parse err "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 474
    :cond_20
    :goto_19
    invoke-direct {v7, v9}, Lcom/coretools/magnet/PikpakRegActivity;->fetchTxCaptchaUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_21

    const-string v0, "captcha/init(verification) failed"

    .line 475
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sError:Ljava/lang/String;

    return-void

    :cond_21
    const-string v1, "verification txUrl ready"

    .line 476
    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 477
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "(function(){var fs=[].slice.call(document.querySelectorAll(\'iframe\'));for(var i=0;i<fs.length;i++){var s=fs[i].src||\'\';if(s.indexOf(\'txCaptcha\')>=0||s.indexOf(\'turing\')>=0){  fs[i].src="

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 481
    invoke-static {v0}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, ";  return \'swapped:\'+fs[i].id;}}return \'no-iframe\';})()"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v2, -0x1

    .line 477
    invoke-direct {v7, v13, v2, v1}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 484
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "iframe src swap -> "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v7, v2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-eqz v1, :cond_22

    const-string v2, "no-iframe"

    .line 486
    invoke-virtual {v1, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-eqz v1, :cond_22

    .line 489
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "(function(){try{var old=document.getElementById(\'__pk_wrap__\');if(old)old.remove();var wrap=document.createElement(\'div\');wrap.id=\'__pk_wrap__\';wrap.className=\'iframe-wrap-area\';wrap.style.cssText=\'position:fixed;left:0;top:0;width:100vw;height:100vh;z-index:2147483647;display:flex;background:#fff\';var box=document.createElement(\'div\');box.className=\'iframe-box\';box.style.cssText=\'position:absolute;left:0;top:0;width:100%;height:100%;display:block\';var f=document.createElement(\'iframe\');f.id=\'__pk_cap__\';f.setAttribute(\'frameborder\',\'0\');f.setAttribute(\'scrolling\',\'auto\');f.style.cssText=\'width:100%;height:100%\';f.src="

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 501
    invoke-static {v0}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v0, ";box.appendChild(f);wrap.appendChild(box);document.body.appendChild(wrap);return \'self-created\';}catch(e){return \'err:\'+e;}})()"

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const/4 v1, -0x1

    .line 489
    invoke-direct {v7, v13, v1, v0}, Lcom/coretools/magnet/PikpakRegActivity;->eval(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 504
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "self iframe -> "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :cond_22
    const-wide/16 v0, 0x2328

    .line 506
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    const-wide/16 v0, 0x1770

    .line 531
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    .line 534
    invoke-virtual {v13}, Lcom/coretools/magnet/engine/CdpClient;->clearEvents()V

    const/4 v0, 0x0

    const/16 v1, 0x1e

    const/4 v2, -0x1

    :goto_1a
    if-ge v0, v1, :cond_29

    if-gez v2, :cond_29

    const-wide/16 v14, 0x3e8

    .line 537
    invoke-virtual {v13, v14, v15}, Lcom/coretools/magnet/engine/CdpClient;->pumpEvents(J)Ljava/util/List;

    move-result-object v1

    .line 538
    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :cond_23
    :goto_1b
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_28

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lorg/json/JSONObject;

    const-string v6, "Runtime.executionContextCreated"

    .line 539
    invoke-virtual {v3, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v6, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-nez v6, :cond_24

    goto :goto_1b

    .line 540
    :cond_24
    invoke-virtual {v3, v10}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v3

    if-nez v3, :cond_25

    const/4 v3, 0x0

    goto :goto_1c

    :cond_25
    const-string v6, "context"

    .line 541
    invoke-virtual {v3, v6}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v3

    :goto_1c
    if-nez v3, :cond_26

    goto :goto_1b

    :cond_26
    const-string v6, "origin"

    .line 543
    invoke-virtual {v3, v6, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    const-string v8, "user.mypikpak.com"

    .line 544
    invoke-virtual {v6, v8}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v8

    if-nez v8, :cond_27

    const-string v8, "turing"

    invoke-virtual {v6, v8}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v8

    if-eqz v8, :cond_23

    :cond_27
    const-string v1, "id"

    .line 545
    invoke-virtual {v3, v1}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v1

    .line 546
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "ctx#"

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v3, " origin="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v7, v2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    move v2, v1

    :cond_28
    add-int/lit8 v0, v0, 0x1

    const/16 v1, 0x1e

    goto :goto_1a

    :cond_29
    if-gez v2, :cond_2a

    const-string v0, "no iframe ctx"

    .line 551
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sError:Ljava/lang/String;

    return-void

    :cond_2a
    const/4 v0, 0x0

    :goto_1d
    const/16 v1, 0x3c

    if-ge v0, v1, :cond_2c

    const-string v1, "(function(){try{var p=HTMLMediaElement.prototype.play;HTMLMediaElement.prototype.play=function(){try{this.muted=true;this.volume=0}catch(e){} return p.apply(this,arguments)}}catch(e){} return !!document.querySelector(\'.tencent-captcha-dy__robot-left-checkBox\')})()"

    .line 556
    invoke-direct {v7, v13, v2, v1}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v3, "String(document.body.innerHTML.length)"

    .line 558
    invoke-direct {v7, v13, v2, v3}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const-string v6, "window.innerWidth + \'x\' + window.innerHeight"

    .line 559
    invoke-direct {v7, v13, v2, v6}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v6

    const-string v8, "(function(){var c=document.querySelector(\'.tencent-captcha-dy__robot-left-checkBox\');if(!c)return \'nil\';var r=c.getBoundingClientRect();return Math.round(r.left)+\':\'+Math.round(r.top)+\':\'+Math.round(r.width)+\':\'+Math.round(r.height)+\':\'+c.offsetWidth;})()"

    .line 560
    invoke-direct {v7, v13, v2, v8}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v8

    const-string v12, "(function(){var c=document.querySelector(\'.tencent-captcha-dy__robot-left-checkBox\');if(!c)return \'nil\';var s=getComputedStyle(c);return s.display+\'/\'+s.visibility+\'/\'+s.opacity;})()"

    .line 565
    invoke-direct {v7, v13, v2, v12}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v12

    const-string v14, "(function(){var o=[];var de=document.documentElement, bd=document.body;o.push(\'de=\'+de.clientWidth+\'x\'+de.clientHeight);o.push(\'bd=\'+(bd?bd.clientWidth+\'x\'+bd.clientHeight+\' offH=\'+bd.offsetHeight:\'nil\'));var c1=document.querySelector(\'#captcha-container\');if(c1){var r1=c1.getBoundingClientRect();o.push(\'capC=\'+Math.round(r1.width)+\'x\'+Math.round(r1.height));}else o.push(\'capC=nil\');var c2=document.querySelector(\'.tencent-captcha-dy__robot-box\');if(c2){var r2=c2.getBoundingClientRect();var s2=getComputedStyle(c2);o.push(\'robotBox=\'+Math.round(r2.width)+\'x\'+Math.round(r2.height)+\' pos=\'+s2.position+\' top=\'+s2.top);}else o.push(\'robotBox=nil\');var c3=document.querySelector(\'.tencent-captcha-dy__warp\')||document.querySelector(\'.re-captcha\');if(c3){var r3=c3.getBoundingClientRect();o.push(\'warp=\'+Math.round(r3.width)+\'x\'+Math.round(r3.height));}else o.push(\'warp=nil\');return o.join(\' | \');})()"

    .line 568
    invoke-direct {v7, v13, v2, v14}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v14

    .line 584
    new-instance v15, Ljava/lang/StringBuilder;

    move-object/from16 v16, v9

    const-string v9, "hasEl="

    invoke-direct {v15, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v15, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v9, " bodyLen="

    invoke-virtual {v15, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, " win="

    invoke-virtual {v15, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, " rect="

    invoke-virtual {v15, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, " disp="

    invoke-virtual {v15, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, " | "

    invoke-virtual {v15, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 586
    new-instance v6, Ljava/lang/StringBuilder;

    const-string v9, "probe["

    invoke-direct {v6, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v9, "] "

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v7, v3}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v3, "true"

    .line 587
    invoke-virtual {v3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2b

    if-eqz v8, :cond_2b

    const-string v1, ":0"

    invoke-virtual {v8, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_2b

    goto :goto_1e

    :cond_2b
    const-wide/16 v8, 0x3e8

    .line 588
    invoke-static {v8, v9}, Ljava/lang/Thread;->sleep(J)V

    add-int/lit8 v0, v0, 0x1

    move-object/from16 v9, v16

    goto/16 :goto_1d

    :cond_2c
    move-object/from16 v16, v9

    :goto_1e
    const-string v0, "(function(){var f=document.querySelector(\'#__pk_cap__\');if(!f)return \'no-iframe\';var r=f.getBoundingClientRect();return Math.round(r.left)+\',\'+Math.round(r.top)+\' \'+Math.round(r.width)+\'x\'+Math.round(r.height);})()"

    const/4 v1, -0x1

    .line 590
    invoke-direct {v7, v13, v1, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 595
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "iframeRect "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "(function(){var o=[];function walk(el,d){  if(!el||d>6)return;  var t=el.tagName; var c=(el.className||\'\').toString();  if(typeof c!==\'string\')c=\'\';  var r=el.getBoundingClientRect(); var s=getComputedStyle(el);  var vis=(s.display!==\'none\'&&s.visibility!==\'hidden\');  if(c.indexOf(\'tencent\')>=0||t===\'DIV\'&&d<=3||c.indexOf(\'captcha\')>=0){    o.push((\'  \'.repeat(d))+t+\'.\'+c.slice(0,40)+\' [\'+Math.round(r.width)+\'x\'+Math.round(r.height)+\'] \'+s.display+\'/\'+s.visibility+\'/\'+s.opacity);  }  var ch=el.children; for(var i=0;i<ch.length&&i<6;i++) walk(ch[i],d+1);}walk(document.body,0);return o.slice(0,40).join(\'\n\');})()"

    .line 598
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 613
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "DOM:\n"

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "(function(){var out=[];[\'#captcha-container\',\'.tencent-captcha-dy__robot-box\',\'.tencent-captcha-dy__robot-left-wrapper\'].forEach(function(sel){  var el=document.querySelector(sel); if(!el){out.push(sel+\'=nil\');return;}  var r=el.getBoundingClientRect();  if(r.width<2||r.height<2){    try{ el.style.display=\'block\'; el.style.visibility=\'visible\'; el.style.opacity=\'1\';      if(!el.style.minHeight) el.style.minHeight=\'200px\';      if(!el.style.minWidth) el.style.minWidth=\'250px\';      el.style.position=\'relative\'; }catch(e){}    var r2=el.getBoundingClientRect();    out.push(sel+\': \'+Math.round(r.width)+\'x\'+Math.round(r.height)+\' -> \'+Math.round(r2.width)+\'x\'+Math.round(r2.height));  } else { out.push(sel+\': already \'+Math.round(r.width)+\'x\'+Math.round(r.height)); }});return out.join(\' | \');})()"

    .line 616
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 631
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "forceExpand: "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-wide/16 v8, 0x5dc

    .line 632
    invoke-static {v8, v9}, Ljava/lang/Thread;->sleep(J)V

    const-string v0, "(function(){var c=document.querySelector(\'.tencent-captcha-dy__robot-left-checkBox\');if(!c)return \'nil\';var r=c.getBoundingClientRect();return Math.round(r.left)+\':\'+Math.round(r.top)+\':\'+Math.round(r.width)+\':\'+Math.round(r.height)+\':off=\'+c.offsetWidth;})()"

    .line 635
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 639
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "checkboxAfterExpand: "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, ".tencent-captcha-dy__robot-left-checkBox"

    const/4 v1, 0x0

    .line 642
    invoke-direct {v7, v13, v2, v0, v1}, Lcom/coretools/magnet/PikpakRegActivity;->clickInIframe(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;Ljava/lang/String;)V

    const-wide/16 v0, 0xfa0

    .line 643
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    const-wide/16 v8, 0x7d0

    .line 646
    invoke-static {v8, v9}, Ljava/lang/Thread;->sleep(J)V

    const-string v0, "(function(){var o=[];o.push(\'text=\'+(document.body.innerText||\'\').replace(/\\s+/g,\' \').slice(0,160));var sels=[\'.tencent-captcha-dy__bubble-text\',\'.tencent-captcha-dy__audio-v2-input\',\'.tencent-captcha-dy__verify-confirm-btn\',\'.tencent-captcha-dy__header-text\',\'.tencent-captcha-dy__full-header-middle\',\'.tencent-captcha-dy__click-type-wrap\',\'.tencent-captcha-dy__warp\',\'audio\',\'canvas\',\'.tencent-captcha-dy__robot-box\'];sels.forEach(function(s){var els=document.querySelectorAll(s);var info=[];for(var i=0;i<els.length&&i<4;i++){var e=els[i];var r=e.getBoundingClientRect();var cs=getComputedStyle(e);info.push(Math.round(r.left)+\',\'+Math.round(r.top)+\' \'+Math.round(r.width)+\'x\'+Math.round(r.height)+\'/\'+cs.display+\'/\'+cs.visibility+\'/\'+cs.opacity+\'/\'+(e.innerText||\'\').trim().slice(0,18));}o.push(s+\'[\'+els.length+\']: \'+(info.length?info.join(\' ; \'):\'none\'));});return o.join(\' || \');})()"

    .line 647
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 661
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "UI_STATE: "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "(function(){var out=[];var els=[].slice.call(document.querySelectorAll(\'.tencent-captcha-dy__bubble-text\'));for(var i=0;i<els.length;i++){  var e=els[i];var t=(e.innerText||\'\');  if(t.indexOf(\'\u65e0\u969c\u788d\')<0)continue;  var p1=e.parentElement,p2=p1?p1.parentElement:null,p3=p2?p2.parentElement:null;  [e,p1,p2,p3].forEach(function(x){if(!x)return;    try{x.style.display=\'block\';x.style.visibility=\'visible\';x.style.opacity=\'1\';      x.style.position=\'fixed\';x.style.zIndex=\'2147483647\';      x.style.width=\'auto\';x.style.height=\'auto\';x.style.minWidth=\'60px\';      x.style.minHeight=\'20px\';x.style.left=\'10px\';x.style.top=\'10px\';    }catch(err){}});  var r=e.getBoundingClientRect();  out.push(\'rect=\'+Math.round(r.left)+\',\'+Math.round(r.top)+\' \'+Math.round(r.width)+\'x\'+Math.round(r.height));}return out.join(\' ; \')||\'notfound\';})()"

    .line 665
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 682
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "accFix: "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-wide/16 v0, 0x4b0

    .line 683
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    const-string v0, "(function(){var els=[].slice.call(document.querySelectorAll(\'.tencent-captcha-dy__bubble-text\'));for(var i=0;i<els.length;i++){var t=(els[i].innerText||\'\');if(t.indexOf(\'\u65e0\u969c\u788d\')>=0){var r=els[i].getBoundingClientRect();return JSON.stringify({x:r.left+r.width/2,y:r.top+r.height/2,w:Math.round(r.width),h:Math.round(r.height)});}}return \'\';})()"

    .line 685
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 692
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "accPos2: "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-eqz v0, :cond_2f

    const-string v1, "\"x\""

    .line 695
    invoke-virtual {v0, v1}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v1

    if-ltz v1, :cond_2f

    const-string v1, "x"

    .line 696
    invoke-static {v0, v1}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v8

    const-string v1, "y"

    invoke-static {v0, v1}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v14

    const-string v1, "w"

    .line 697
    invoke-static {v0, v1}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v19

    const-string v1, "h"

    invoke-static {v0, v1}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v0

    const-wide/high16 v21, 0x3ff0000000000000L    # 1.0

    cmpl-double v3, v19, v21

    if-lez v3, :cond_2e

    const-wide/high16 v21, 0x3ff0000000000000L    # 1.0

    cmpl-double v3, v0, v21

    if-lez v3, :cond_2e

    const-string v3, "(function(){var fs=[].slice.call(document.querySelectorAll(\'iframe\'));for(var i=0;i<fs.length;i++){var s=fs[i].src||\'\';if(s.indexOf(\'txCaptcha\')>=0||s.indexOf(\'turing\')>=0){var r=fs[i].getBoundingClientRect();return JSON.stringify({ox:r.left,oy:r.top});}}return \'\';})()"

    const/4 v6, -0x1

    .line 699
    invoke-direct {v7, v13, v6, v3}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v3

    if-eqz v3, :cond_2d

    const-string v12, "ox"

    .line 706
    invoke-virtual {v3, v12}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v12

    if-ltz v12, :cond_2d

    const-string v12, "ox"

    .line 707
    invoke-static {v3, v12}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v21

    const-string v12, "oy"

    .line 708
    invoke-static {v3, v12}, Lcom/coretools/magnet/PikpakRegActivity;->jsonDouble(Ljava/lang/String;Ljava/lang/String;)D

    move-result-wide v24

    goto :goto_1f

    :cond_2d
    const-wide/16 v21, 0x0

    const-wide/16 v24, 0x0

    .line 710
    :goto_1f
    invoke-static {v8, v9}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v26

    invoke-static {v14, v15}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v27

    invoke-static/range {v21 .. v22}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v28

    invoke-static/range {v24 .. v25}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v29

    invoke-static/range {v19 .. v20}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v30

    invoke-static {v0, v1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v31

    filled-new-array/range {v26 .. v31}, [Ljava/lang/Object;

    move-result-object v0

    const-string v1, "clickAccessibility (%.0f,%.0f)+(%.0f,%.0f) size=%.0fx%.0f"

    invoke-static {v1, v0}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    add-double v8, v8, v21

    double-to-float v0, v8

    add-double v14, v14, v24

    double-to-float v1, v14

    .line 712
    :try_start_7
    invoke-virtual {v13, v0, v1}, Lcom/coretools/magnet/engine/CdpClient;->clickAt(FF)V
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_6

    const/4 v0, 0x1

    goto :goto_21

    :catch_6
    move-exception v0

    move-object v1, v0

    .line 715
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v3, "clickAcc err "

    invoke-direct {v0, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    goto :goto_20

    :cond_2e
    const/4 v6, -0x1

    const-string v0, "accessibility bubble still 0-size after force-show"

    .line 718
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    goto :goto_20

    :cond_2f
    const/4 v6, -0x1

    :goto_20
    const/4 v0, 0x0

    :goto_21
    if-nez v0, :cond_30

    const-string v0, "(function(){var els=[].slice.call(document.querySelectorAll(\'.tencent-captcha-dy__bubble-text\'));for(var i=0;i<els.length;i++){var t=(els[i].innerText||\'\');if(t.indexOf(\'\u65e0\u969c\u788d\')>=0){try{els[i].click();return \'jsclicked\';}catch(e){return \'err:\'+e;}}}return \'notfound\';})()"

    .line 723
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 729
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "accJsClick -> "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :cond_30
    const-wide/16 v0, 0x1388

    .line 731
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    const-string v0, "(function(){var a=document.querySelector(\'audio\');return a?a.src:\'\';})()"

    .line 733
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_60

    const-string v1, "http"

    .line 735
    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_31

    goto/16 :goto_3f

    :cond_31
    const-string v1, "audio ok"

    .line 739
    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 741
    new-instance v1, Ljava/io/File;

    invoke-virtual/range {p0 .. p0}, Lcom/coretools/magnet/PikpakRegActivity;->getCacheDir()Ljava/io/File;

    move-result-object v3

    const-string v8, "pk_cap.mp3"

    invoke-direct {v1, v3, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 742
    invoke-direct {v7, v0, v1}, Lcom/coretools/magnet/PikpakRegActivity;->httpDownload(Ljava/lang/String;Ljava/io/File;)V

    .line 743
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v3, "audioBytes="

    invoke-direct {v0, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v8

    invoke-virtual {v0, v8, v9}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 746
    new-instance v3, Lcom/coretools/magnet/engine/DigitCnnOnnx;

    invoke-direct {v3, v7}, Lcom/coretools/magnet/engine/DigitCnnOnnx;-><init>(Landroid/content/Context;)V

    .line 747
    :try_start_8
    invoke-static {v1}, Lcom/coretools/magnet/engine/DigitAudioCnn;->decodeMp3(Ljava/io/File;)[F

    move-result-object v0

    const/16 v1, 0x3e80

    .line 748
    invoke-static {v0, v1}, Lcom/coretools/magnet/engine/DigitAudioCnn;->segment([FI)[[I

    move-result-object v1

    .line 749
    new-instance v8, Lcom/coretools/magnet/engine/DigitAudioCnn;

    invoke-direct {v8}, Lcom/coretools/magnet/engine/DigitAudioCnn;-><init>()V

    .line 750
    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    .line 751
    array-length v12, v1

    const/4 v14, 0x0

    :goto_22
    if-ge v14, v12, :cond_33

    aget-object v15, v1, v14

    const/4 v6, 0x1

    .line 752
    aget v18, v15, v6

    const/16 v17, 0x0

    aget v15, v15, v17

    move-object/from16 v19, v1

    sub-int v1, v18, v15

    if-ge v1, v6, :cond_32

    move/from16 v20, v12

    goto :goto_23

    :cond_32
    sub-int v1, v18, v15

    .line 753
    new-array v6, v1, [F

    move/from16 v20, v12

    const/4 v12, 0x0

    .line 754
    invoke-static {v0, v15, v6, v12, v1}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 755
    invoke-static {v6}, Lcom/coretools/magnet/engine/DigitAudioCnn;->normalizeFixedLength([F)[F

    move-result-object v1

    invoke-virtual {v8, v1}, Lcom/coretools/magnet/engine/DigitAudioCnn;->features([F)[[[F

    move-result-object v1

    invoke-virtual {v3, v1}, Lcom/coretools/magnet/engine/DigitCnnOnnx;->predictDigit([[[F)[I

    move-result-object v1

    aget v1, v1, v12

    invoke-virtual {v9, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    :goto_23
    add-int/lit8 v14, v14, 0x1

    move-object/from16 v1, v19

    move/from16 v12, v20

    const/4 v6, -0x1

    goto :goto_22

    .line 757
    :cond_33
    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    .line 758
    invoke-virtual {v3}, Lcom/coretools/magnet/engine/DigitCnnOnnx;->close()V

    .line 759
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "digits="

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 760
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    const/4 v3, 0x4

    if-ge v1, v3, :cond_34

    const-string v0, "digits too short"

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sError:Ljava/lang/String;

    return-void

    :cond_34
    const-string v1, "String(document.querySelectorAll(\'input\').length)"

    .line 763
    invoke-direct {v7, v13, v2, v1}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v3, "String(document.querySelectorAll(\'[contenteditable]\').length)"

    .line 764
    invoke-direct {v7, v13, v2, v3}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const-string v6, "String(document.querySelectorAll(\'[class*=audio-v2-input]\').length)"

    .line 765
    invoke-direct {v7, v13, v2, v6}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v6

    const-string v8, "String(document.querySelectorAll(\'canvas\').length)"

    .line 766
    invoke-direct {v7, v13, v2, v8}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 767
    new-instance v9, Ljava/lang/StringBuilder;

    const-string v12, "counts in="

    invoke-direct {v9, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v9, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " edit="

    invoke-virtual {v9, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " audioIn="

    invoke-virtual {v9, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " canvas="

    invoke-virtual {v9, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v1, "(function(){var a=document.querySelectorAll(\'input\');var o=[];for(var i=0;i<a.length&&i<8;i++){o.push((a[i].className||\'\').toString().slice(0,34));}return o.join(\' ; \');})()"

    .line 768
    invoke-direct {v7, v13, v2, v1}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 772
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v6, "inputClasses: "

    invoke-direct {v3, v6}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v1, "(function(){var h=document.body.innerHTML||\'\';var k=h.indexOf(\'audio-v2\');if(k<0)k=h.indexOf(\'captcha-container\');return k<0?h.slice(0,300):h.slice(Math.max(0,k-100),k+400);})()"

    .line 773
    invoke-direct {v7, v13, v2, v1}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 777
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v6, "htmlSnip: "

    invoke-direct {v3, v6}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v1, "(function(){var a=document.querySelectorAll(\'.tencent-captcha-dy__audio-v2-input\');if(!a.length)return \'nil\';a[0].focus();a[0].click();return (document.activeElement===a[0])?\'focused\':\'nofocus\';})()"

    .line 780
    invoke-direct {v7, v13, v2, v1}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 784
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v6, "digitFocus "

    invoke-direct {v3, v6}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-wide/16 v8, 0x190

    .line 785
    invoke-static {v8, v9}, Ljava/lang/Thread;->sleep(J)V

    .line 786
    invoke-direct {v7, v13, v0}, Lcom/coretools/magnet/PikpakRegActivity;->typeTextViaCdp(Lcom/coretools/magnet/engine/CdpClient;Ljava/lang/String;)I

    move-result v1

    .line 787
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v6, "digits typed "

    invoke-direct {v3, v6}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v1, "/"

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-wide/16 v0, 0x2bc

    .line 788
    invoke-static {v0, v1}, Ljava/lang/Thread;->sleep(J)V

    const-string v0, "(function(){var a=document.querySelectorAll(\'.tencent-captcha-dy__audio-v2-input\');var s=\'\';for(var i=0;i<a.length;i++)s+=(a[i].value||\'?\');return s;})()"

    .line 789
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 792
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "digitValues "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "(function(){try{if(window.__PK_HOOK__)return \'already\';window.__PK_HOOK__=true;window.__PK_VERIFY__=null;window.__PK_SENT__=[];function rec(u,d){try{window.__PK_SENT__.push(String(u).slice(0,70));}catch(e){};  try{if(String(u).indexOf(\'verify\')>=0){window.__PK_VERIFY__=String(d||\'\');}}catch(e){}}var XO=XMLHttpRequest.prototype.open;var XS=XMLHttpRequest.prototype.send;XMLHttpRequest.prototype.open=function(m,u){this.__u=u;return XO.apply(this,arguments);};XMLHttpRequest.prototype.send=function(){var s=this;  this.addEventListener(\'load\',function(){rec(s.__u||\'\',s.responseText);});  return XS.apply(this,arguments);};if(window.fetch){var F=window.fetch;window.fetch=function(i,o){  var u=(typeof i===\'string\')?i:((i&&i.url)||\'\');  var p=F.apply(this,arguments);  p.then(function(r){try{r.clone().text().then(function(t){rec(u,t);});}catch(e){}});  return p;};}if(navigator.sendBeacon){var B=navigator.sendBeacon.bind(navigator);  navigator.sendBeacon=function(u,d){rec(u,String(d||\'\'));return B(u,d);};}return \'hooked\';}catch(e){return \'ERR:\'+e;}})()"

    .line 817
    invoke-direct {v7, v13, v2, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 818
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "hookInject -> "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 820
    invoke-virtual {v13}, Lcom/coretools/magnet/engine/CdpClient;->clearEvents()V

    :try_start_9
    const-string v0, "Network.enable"
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_7

    const/4 v1, 0x0

    .line 821
    :try_start_a
    invoke-virtual {v13, v0, v1}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;
    :try_end_a
    .catch Ljava/lang/Exception; {:try_start_a .. :try_end_a} :catch_8

    goto :goto_24

    :catch_7
    const/4 v1, 0x0

    :catch_8
    :goto_24
    const-string v0, ".tencent-captcha-dy__verify-confirm-btn"

    .line 822
    invoke-direct {v7, v13, v2, v0, v1}, Lcom/coretools/magnet/PikpakRegActivity;->clickInIframe(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;Ljava/lang/String;)V

    const-string v0, "clicked confirm"

    .line 823
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const/4 v0, 0x0

    :goto_25
    const/4 v1, 0x6

    if-ge v0, v1, :cond_36

    const-wide/16 v8, 0x5dc

    .line 827
    invoke-static {v8, v9}, Ljava/lang/Thread;->sleep(J)V

    const-string v1, "(function(){var o=[];o.push(\'txt=\'+(document.body?document.body.innerText.replace(/\\s+/g,\' \').slice(0,120):\'\'));o.push(\'verify=\'+(window.__PK_VERIFY__?String(window.__PK_VERIFY__).slice(0,120):\'nil\'));o.push(\'sentN=\'+(window.__PK_SENT__?window.__PK_SENT__.length:0));if(window.__PK_SENT__&&window.__PK_SENT__.length){o.push(\'last=\'+window.__PK_SENT__[window.__PK_SENT__.length-1]);}return o.join(\' | \');})()"

    .line 828
    invoke-direct {v7, v13, v2, v1}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 835
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v6, "afterConfirm["

    invoke-direct {v3, v6}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v6, "] "

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v7, v3}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-eqz v1, :cond_35

    const-string v3, "verify="

    .line 836
    invoke-virtual {v1, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v3

    if-eqz v3, :cond_35

    const-string v3, "verify=nil"

    invoke-virtual {v1, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_35

    goto :goto_26

    :cond_35
    add-int/lit8 v0, v0, 0x1

    goto :goto_25

    .line 843
    :cond_36
    :goto_26
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    const-wide/32 v8, 0xc350

    add-long/2addr v0, v8

    const/4 v3, 0x0

    .line 844
    :cond_37
    :goto_27
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v8

    cmp-long v6, v8, v0

    const-string v9, "captcha_token="

    if-gez v6, :cond_45

    const-wide/16 v14, 0x4b0

    .line 845
    invoke-static {v14, v15}, Ljava/lang/Thread;->sleep(J)V

    const-wide/16 v14, 0x12c

    .line 853
    invoke-virtual {v13, v14, v15}, Lcom/coretools/magnet/engine/CdpClient;->pumpEvents(J)Ljava/util/List;

    move-result-object v6

    .line 854
    invoke-interface {v6}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v6

    :cond_38
    :goto_28
    invoke-interface {v6}, Ljava/util/Iterator;->hasNext()Z

    move-result v12

    if-eqz v12, :cond_42

    invoke-interface {v6}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v12

    check-cast v12, Lorg/json/JSONObject;

    .line 855
    invoke-virtual {v12, v4, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v14

    const-string v15, "Page.frameRequestedNavigation"

    .line 856
    invoke-virtual {v15, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v15

    const-string v8, "Page.frameNavigated"

    .line 857
    invoke-virtual {v8, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-nez v15, :cond_39

    if-nez v8, :cond_39

    goto :goto_28

    .line 859
    :cond_39
    invoke-virtual {v12, v10}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v8

    if-eqz v15, :cond_3b

    if-nez v8, :cond_3a

    :goto_29
    move-object v8, v11

    goto :goto_2b

    .line 862
    :cond_3a
    invoke-virtual {v8, v5, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    goto :goto_2b

    :cond_3b
    if-nez v8, :cond_3c

    const/4 v8, 0x0

    goto :goto_2a

    :cond_3c
    const-string v12, "frame"

    .line 864
    invoke-virtual {v8, v12}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v8

    :goto_2a
    if-nez v8, :cond_3d

    goto :goto_29

    .line 865
    :cond_3d
    invoke-virtual {v8, v5, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 867
    :goto_2b
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    if-nez v12, :cond_3e

    goto :goto_28

    .line 868
    :cond_3e
    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    if-eqz v15, :cond_3f

    const-string v14, "frameReq "

    goto :goto_2c

    :cond_3f
    const-string v14, "frameNav "

    :goto_2c
    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v14, 0xb4

    .line 869
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v15

    invoke-static {v14, v15}, Ljava/lang/Math;->min(II)I

    move-result v14

    const/4 v15, 0x0

    invoke-virtual {v8, v15, v14}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    .line 868
    invoke-direct {v7, v12}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 870
    invoke-virtual {v8, v9}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v12

    if-nez v12, :cond_40

    const-string v12, "xlaccsdk01"

    invoke-virtual {v8, v12}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v12

    if-nez v12, :cond_40

    goto :goto_28

    .line 871
    :cond_40
    new-instance v12, Ljava/lang/StringBuilder;

    const-string v14, "REDIRECT HIT "

    invoke-direct {v12, v14}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v14, 0xc8

    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v15

    invoke-static {v14, v15}, Ljava/lang/Math;->min(II)I

    move-result v14

    const/4 v15, 0x0

    invoke-virtual {v8, v15, v14}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    invoke-direct {v7, v12}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 872
    invoke-virtual {v8, v9}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v12

    if-ltz v12, :cond_38

    add-int/lit8 v12, v12, 0xe

    .line 874
    invoke-virtual {v8, v12}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v8

    const/16 v12, 0x26

    .line 875
    invoke-virtual {v8, v12}, Ljava/lang/String;->indexOf(I)I

    move-result v12

    if-lez v12, :cond_41

    const/4 v14, 0x0

    .line 876
    invoke-virtual {v8, v14, v12}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v8

    .line 880
    :cond_41
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    const/16 v14, 0x28

    if-le v12, v14, :cond_38

    .line 882
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v12, "REDIRECT_TOKEN len="

    invoke-direct {v3, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    invoke-virtual {v3, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v12, " head="

    invoke-virtual {v3, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v12, 0x14

    const/4 v14, 0x0

    invoke-virtual {v8, v14, v12}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v15

    invoke-virtual {v3, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v7, v3}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    move-object v3, v8

    goto/16 :goto_28

    :cond_42
    const-string v6, "(function(){if(window.__PK_VERIFY__)return window.__PK_VERIFY__;if(window.__PK_HOOK__)return \'@waited\';return \'@nohook\';})()"

    .line 887
    invoke-direct {v7, v13, v2, v6}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v6

    if-nez v6, :cond_43

    goto/16 :goto_27

    :cond_43
    const-string v8, "@waited"

    .line 891
    invoke-virtual {v8, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-nez v8, :cond_37

    const-string v8, "@nohook"

    invoke-virtual {v8, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v8

    if-eqz v8, :cond_44

    goto/16 :goto_27

    .line 893
    :cond_44
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "verifyRaw="

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0x140

    invoke-static {v2, v1}, Ljava/lang/Math;->min(II)I

    move-result v1

    const/4 v2, 0x0

    invoke-virtual {v6, v2, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    goto :goto_2d

    :cond_45
    const/4 v6, 0x0

    :goto_2d
    if-nez v3, :cond_51

    .line 899
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    const-wide/16 v14, 0x2ee0

    add-long/2addr v0, v14

    .line 900
    :cond_46
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v14

    cmp-long v2, v14, v0

    if-gez v2, :cond_51

    if-nez v3, :cond_51

    const-wide/16 v14, 0x320

    .line 901
    invoke-static {v14, v15}, Ljava/lang/Thread;->sleep(J)V

    const-wide/16 v14, 0x12c

    .line 902
    invoke-virtual {v13, v14, v15}, Lcom/coretools/magnet/engine/CdpClient;->pumpEvents(J)Ljava/util/List;

    move-result-object v2

    .line 903
    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :cond_47
    :goto_2e
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v8

    if-eqz v8, :cond_46

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Lorg/json/JSONObject;

    .line 904
    invoke-virtual {v8, v4, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    const-string v14, "Page.frameRequestedNavigation"

    .line 905
    invoke-virtual {v14, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v14

    const-string v15, "Page.frameNavigated"

    .line 906
    invoke-virtual {v15, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v14, :cond_48

    if-nez v12, :cond_48

    goto :goto_2e

    .line 908
    :cond_48
    invoke-virtual {v8, v10}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v8

    if-eqz v14, :cond_4a

    if-nez v8, :cond_49

    :goto_2f
    move-object v8, v11

    goto :goto_31

    .line 911
    :cond_49
    invoke-virtual {v8, v5, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    goto :goto_31

    :cond_4a
    if-nez v8, :cond_4b

    const/4 v8, 0x0

    goto :goto_30

    :cond_4b
    const-string v12, "frame"

    .line 913
    invoke-virtual {v8, v12}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v8

    :goto_30
    if-nez v8, :cond_4c

    goto :goto_2f

    .line 914
    :cond_4c
    invoke-virtual {v8, v5, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 916
    :goto_31
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    if-nez v12, :cond_4d

    goto :goto_2e

    .line 917
    :cond_4d
    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    if-eqz v14, :cond_4e

    const-string v14, "frameReq2 "

    goto :goto_32

    :cond_4e
    const-string v14, "frameNav2 "

    :goto_32
    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v14, 0xb4

    .line 918
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v15

    invoke-static {v14, v15}, Ljava/lang/Math;->min(II)I

    move-result v14

    const/4 v15, 0x0

    invoke-virtual {v8, v15, v14}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    .line 917
    invoke-direct {v7, v12}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 919
    invoke-virtual {v8, v9}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v12

    if-nez v12, :cond_4f

    const-string v12, "xlaccsdk01"

    invoke-virtual {v8, v12}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v12

    if-nez v12, :cond_4f

    goto :goto_2e

    .line 920
    :cond_4f
    new-instance v12, Ljava/lang/StringBuilder;

    const-string v14, "REDIRECT HIT2 "

    invoke-direct {v12, v14}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v14, 0xc8

    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v15

    invoke-static {v14, v15}, Ljava/lang/Math;->min(II)I

    move-result v14

    const/4 v15, 0x0

    invoke-virtual {v8, v15, v14}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    invoke-direct {v7, v12}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 921
    invoke-virtual {v8, v9}, Ljava/lang/String;->indexOf(Ljava/lang/String;)I

    move-result v12

    if-ltz v12, :cond_47

    add-int/lit8 v12, v12, 0xe

    .line 923
    invoke-virtual {v8, v12}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v8

    const/16 v12, 0x26

    .line 924
    invoke-virtual {v8, v12}, Ljava/lang/String;->indexOf(I)I

    move-result v12

    if-lez v12, :cond_50

    const/4 v14, 0x0

    .line 925
    invoke-virtual {v8, v14, v12}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v8

    .line 926
    :cond_50
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    const/16 v14, 0x28

    if-le v12, v14, :cond_47

    .line 928
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v12, "REDIRECT_TOKEN2 len="

    invoke-direct {v3, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v12

    invoke-virtual {v3, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v7, v3}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    move-object v3, v8

    goto/16 :goto_2e

    :cond_51
    move-object v0, v3

    .line 934
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "redirectToken="

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v8, "null"

    if-nez v0, :cond_52

    move-object v2, v8

    goto :goto_33

    .line 935
    :cond_52
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0x1e

    invoke-static {v3, v2}, Ljava/lang/Math;->min(II)I

    move-result v2

    const/4 v3, 0x0

    invoke-virtual {v0, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    :goto_33
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 934
    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-eqz v6, :cond_5d

    .line 937
    invoke-static {v6}, Lcom/coretools/magnet/PikpakRegActivity;->extractJson(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v1

    if-eqz v1, :cond_5c

    const-string v2, "errorCode"

    .line 939
    invoke-virtual {v1, v2, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 940
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "errorCode="

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v7, v3}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v3, "0"

    .line 941
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_5c

    const-string v2, "ticket"

    .line 942
    invoke-virtual {v1, v2, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    const-string v2, "randstr"

    .line 943
    invoke-virtual {v1, v2, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 944
    sput-object v9, Lcom/coretools/magnet/PikpakRegActivity;->sTicket:Ljava/lang/String;

    .line 945
    sput-object v10, Lcom/coretools/magnet/PikpakRegActivity;->sRandstr:Ljava/lang/String;

    const-string v1, "tianyu_passed"

    .line 946
    sput-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sStage:Ljava/lang/String;

    if-eqz v9, :cond_5c

    .line 947
    invoke-virtual {v9}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_5c

    if-eqz v0, :cond_53

    move-object v1, v0

    goto :goto_34

    :cond_53
    const/4 v1, 0x0

    :goto_34
    if-nez v1, :cond_54

    :try_start_b
    const-string v2, "POST:/v1/auth/verification"

    .line 952
    iget-object v6, v7, Lcom/coretools/magnet/PikpakRegActivity;->mInitToken:Ljava/lang/String;
    :try_end_b
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_b} :catch_9

    move-object/from16 v1, p0

    const/4 v12, -0x1

    move-object/from16 v3, v16

    move-object v4, v9

    move-object v5, v10

    :try_start_c
    invoke-direct/range {v1 .. v6}, Lcom/coretools/magnet/PikpakRegActivity;->captchaInitWithTicket(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    goto :goto_35

    :catch_9
    move-exception v0

    const/4 v12, -0x1

    goto/16 :goto_3c

    :cond_54
    const/4 v12, -0x1

    .line 955
    :goto_35
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "verifiedToken len="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-nez v1, :cond_55

    move v3, v12

    goto :goto_36

    :cond_55
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v3

    :goto_36
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v3, " source="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-eqz v0, :cond_56

    const-string v0, "redirect"

    goto :goto_37

    :cond_56
    const-string v0, "captchaVerify"

    .line 956
    :goto_37
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 955
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-eqz v1, :cond_5e

    const-string v0, "token_ready"

    .line 958
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sStage:Ljava/lang/String;

    move-object/from16 v14, v16

    .line 959
    invoke-direct {v7, v14, v1}, Lcom/coretools/magnet/PikpakRegActivity;->authVerification(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0
    :try_end_c
    .catch Ljava/lang/Exception; {:try_start_c .. :try_end_c} :catch_d

    if-eqz v0, :cond_57

    .line 963
    :try_start_d
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v0, "verification_id"

    invoke-virtual {v2, v0, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_d} :catch_a

    goto :goto_38

    :catch_a
    :cond_57
    const/4 v0, 0x0

    .line 966
    :goto_38
    :try_start_e
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "verification_id="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v7, v2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 967
    sget-object v2, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    sget-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sIsUser:Ljava/lang/Boolean;

    invoke-virtual {v2, v3}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_59

    const-string v0, "already_registered"

    .line 969
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sStage:Ljava/lang/String;

    const-string v0, "\u90ae\u7bb1\u5df2\u6ce8\u518c\uff0c\u8f6c signin \u6d41\u7a0b"

    .line 970
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v2, "POST:/v1/auth/signin"

    .line 971
    iget-object v6, v7, Lcom/coretools/magnet/PikpakRegActivity;->mInitToken:Ljava/lang/String;

    move-object/from16 v1, p0

    move-object v3, v14

    move-object v4, v9

    move-object v5, v10

    invoke-direct/range {v1 .. v6}, Lcom/coretools/magnet/PikpakRegActivity;->captchaInitWithTicket(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 973
    sget-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sPassword:Ljava/lang/String;

    invoke-direct {v7, v14, v1, v0}, Lcom/coretools/magnet/PikpakRegActivity;->signin(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 974
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "signin -> "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-nez v0, :cond_58

    goto :goto_39

    .line 975
    :cond_58
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0x140

    invoke-static {v3, v2}, Ljava/lang/Math;->min(II)I

    move-result v2

    const/4 v3, 0x0

    invoke-virtual {v0, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v8

    :goto_39
    invoke-virtual {v1, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 974
    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_e
    .catch Ljava/lang/Exception; {:try_start_e .. :try_end_e} :catch_d

    if-eqz v0, :cond_5e

    .line 978
    :try_start_f
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v0, "access_token"

    const/4 v2, 0x0

    .line 979
    invoke-virtual {v1, v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sAccessToken:Ljava/lang/String;

    const-string v0, "refresh_token"

    .line 980
    invoke-virtual {v1, v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sRefreshToken:Ljava/lang/String;

    const-string v0, "sub"

    const-string v3, "user_id"

    .line 981
    invoke-virtual {v1, v3, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sUserId:Ljava/lang/String;

    .line 982
    sget-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sAccessToken:Ljava/lang/String;

    if-eqz v0, :cond_5e

    sget-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sAccessToken:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_5e

    const-string v0, "signin_ok"

    .line 983
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sStage:Ljava/lang/String;

    .line 984
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "SIGNIN_OK user="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sget-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sUserId:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " tokenLen="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sget-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sAccessToken:Ljava/lang/String;

    .line 985
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 984
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    invoke-static {v7}, Lcom/coretools/magnet/PoolDump;->dump(Landroid/content/Context;)V
    :try_end_f
    .catch Ljava/lang/Exception; {:try_start_f .. :try_end_f} :catch_b

    goto/16 :goto_3d

    :catch_b
    move-exception v0

    .line 987
    :try_start_10
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "signin parse err "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    goto/16 :goto_3d

    :cond_59
    if-eqz v0, :cond_5e

    .line 989
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    if-lez v2, :cond_5e

    const-string v2, "mail_sent"

    .line 990
    sput-object v2, Lcom/coretools/magnet/PikpakRegActivity;->sStage:Ljava/lang/String;

    .line 991
    invoke-direct {v7, v14}, Lcom/coretools/magnet/PikpakRegActivity;->waitForMailCode(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 992
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "mailCode="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v7, v3}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-eqz v2, :cond_5e

    const-string v3, "code_received"

    .line 994
    sput-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sStage:Ljava/lang/String;

    .line 995
    invoke-direct {v7, v0, v2, v14, v1}, Lcom/coretools/magnet/PikpakRegActivity;->verificationVerify(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 996
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "verificationToken len="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-nez v0, :cond_5a

    move v2, v12

    goto :goto_3a

    :cond_5a
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    :goto_3a
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    if-eqz v0, :cond_5e

    const-string v1, "verified"

    .line 998
    sput-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sStage:Ljava/lang/String;

    const-string v1, "POST:/v1/auth/signup"

    .line 999
    invoke-direct {v7, v1, v14, v9, v10}, Lcom/coretools/magnet/PikpakRegActivity;->captchaInitWithTicket(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 1001
    sget-object v2, Lcom/coretools/magnet/PikpakRegActivity;->sPassword:Ljava/lang/String;

    invoke-direct {v7, v14, v2, v0, v1}, Lcom/coretools/magnet/PikpakRegActivity;->signup(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 1002
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "signup -> "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-nez v0, :cond_5b

    goto :goto_3b

    .line 1003
    :cond_5b
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0x140

    invoke-static {v3, v2}, Ljava/lang/Math;->min(II)I

    move-result v2

    const/4 v3, 0x0

    invoke-virtual {v0, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v8

    :goto_3b
    invoke-virtual {v1, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 1002
    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_10
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_10} :catch_d

    if-eqz v0, :cond_5e

    .line 1006
    :try_start_11
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v0, "access_token"

    const/4 v2, 0x0

    .line 1007
    invoke-virtual {v1, v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sAccessToken:Ljava/lang/String;

    const-string v0, "refresh_token"

    .line 1008
    invoke-virtual {v1, v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sRefreshToken:Ljava/lang/String;

    const-string v0, "sub"

    const-string v3, "user_id"

    .line 1009
    invoke-virtual {v1, v3, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sUserId:Ljava/lang/String;

    .line 1010
    sget-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sAccessToken:Ljava/lang/String;

    if-eqz v0, :cond_5e

    sget-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sAccessToken:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_5e

    const-string v0, "signup_ok"

    .line 1011
    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sStage:Ljava/lang/String;

    .line 1012
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "SIGNUP_OK user="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sget-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sUserId:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " tokenLen="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sget-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sAccessToken:Ljava/lang/String;

    .line 1013
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 1012
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    invoke-static {v7}, Lcom/coretools/magnet/PoolDump;->dump(Landroid/content/Context;)V
    :try_end_11
    .catch Ljava/lang/Exception; {:try_start_11 .. :try_end_11} :catch_c

    goto :goto_3d

    :catch_c
    move-exception v0

    .line 1015
    :try_start_12
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "signup parse err "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V
    :try_end_12
    .catch Ljava/lang/Exception; {:try_start_12 .. :try_end_12} :catch_d

    goto :goto_3d

    :catch_d
    move-exception v0

    .line 1022
    :goto_3c
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "signup flow err "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    goto :goto_3d

    :cond_5c
    const/4 v12, -0x1

    goto :goto_3d

    :cond_5d
    const/4 v12, -0x1

    const-string v0, "no __PK_VERIFY__ captured in 40s"

    .line 1028
    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :cond_5e
    :goto_3d
    const-string v0, "(function(){var ks=Object.keys(localStorage||{});for(var i=0;i<ks.length;i++){if(/access_token/i.test(ks[i])){return (localStorage.getItem(ks[i])||\'\').slice(0,120);}}return \'\';})()"

    .line 1032
    invoke-direct {v7, v13, v12, v0}, Lcom/coretools/magnet/PikpakRegActivity;->value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_5f

    .line 1037
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0x14

    if-le v1, v2, :cond_5f

    .line 1038
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "FOUND_TOKEN "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v2, 0x3c

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v3

    invoke-static {v2, v3}, Ljava/lang/Math;->min(II)I

    move-result v2

    const/4 v3, 0x0

    invoke-virtual {v0, v3, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v7, v1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 1039
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "localStorage token len="

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v7, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 1041
    :cond_5f
    :try_start_13
    invoke-virtual {v13}, Lcom/coretools/magnet/engine/CdpClient;->close()V
    :try_end_13
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_13} :catch_e

    :catch_e
    return-void

    :catchall_1
    move-exception v0

    move-object v1, v0

    .line 746
    :try_start_14
    invoke-virtual {v3}, Lcom/coretools/magnet/engine/DigitCnnOnnx;->close()V
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_2

    goto :goto_3e

    :catchall_2
    move-exception v0

    move-object v2, v0

    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3e
    throw v1

    .line 736
    :cond_60
    :goto_3f
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "no audio: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sError:Ljava/lang/String;

    return-void
.end method

.method private saveDeviceId(Ljava/lang/String;)V
    .locals 5

    const-string v0, "deviceId SAVED: "

    :try_start_0
    const-string v1, "pikpak_dev"

    const/4 v2, 0x0

    .line 136
    invoke-virtual {p0, v1, v2}, Lcom/coretools/magnet/PikpakRegActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    .line 137
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-string v2, "xl-acc-devicesign"

    const-string v3, "xl-acc-device-id"

    if-eqz p1, :cond_2

    .line 138
    :try_start_1
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v4

    if-nez v4, :cond_0

    goto :goto_0

    .line 143
    :cond_0
    invoke-interface {v1, v3, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 144
    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakDeviceSign;->compute(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    if-eqz v3, :cond_1

    .line 145
    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 146
    :cond_1
    iput-object p1, p0, Lcom/coretools/magnet/PikpakRegActivity;->mDev:Ljava/lang/String;

    .line 147
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    goto :goto_1

    .line 139
    :cond_2
    :goto_0
    invoke-interface {v1, v3}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1, v2}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    const/4 p1, 0x0

    .line 140
    iput-object p1, p0, Lcom/coretools/magnet/PikpakRegActivity;->mDev:Ljava/lang/String;

    const-string p1, "deviceId CLEARED (\u6362\u8bbe\u5907\u8eab\u4efd)"

    .line 141
    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    .line 149
    :goto_1
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_2

    :catchall_0
    move-exception p1

    .line 151
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "saveDeviceId err "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :goto_2
    return-void
.end method

.method private signin(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    .line 1465
    :try_start_0
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "client_id"

    const-string v2, "YUMx5nI8ZU8Ap8pm"

    .line 1466
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "client_secret"

    const-string v2, "1NIH5R1IEe2pAxZE3hv3uA"

    .line 1467
    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "username"

    .line 1468
    invoke-virtual {v0, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "password"

    .line 1469
    invoke-virtual {v0, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    if-eqz p3, :cond_0

    .line 1470
    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_0

    const-string p1, "captcha_token"

    .line 1471
    invoke-virtual {v0, p1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    :cond_0
    const-string p1, "https://user.mypikpak.com/v1/auth/signin"

    .line 1474
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p2

    .line 1473
    invoke-direct {p0, p1, p2, p3}, Lcom/coretools/magnet/PikpakRegActivity;->httpPostJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-eqz p1, :cond_1

    .line 1475
    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->classifyError(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :cond_1
    return-object p1

    :catch_0
    move-exception p1

    .line 1478
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "signin err "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const/4 p1, 0x0

    return-object p1
.end method

.method private signup(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 9

    const-string v0, "signup body="

    const-string v1, "pk"

    .line 1515
    :try_start_0
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 1516
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    invoke-static {}, Ljava/lang/Math;->random()D

    move-result-wide v5

    const-wide v7, 0x416fffffe0000000L    # 1.6777215E7

    mul-double/2addr v5, v7

    double-to-long v5, v5

    xor-long/2addr v3, v5

    .line 1515
    invoke-static {v3, v4}, Ljava/lang/Long;->toHexString(J)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 1517
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    const/4 v3, 0x0

    const/16 v4, 0x18

    if-le v2, v4, :cond_0

    invoke-virtual {v1, v3, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    .line 1518
    :cond_0
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "client_id"

    const-string v5, "YUMx5nI8ZU8Ap8pm"

    .line 1519
    invoke-virtual {v2, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v4, "client_secret"

    const-string v5, "1NIH5R1IEe2pAxZE3hv3uA"

    .line 1520
    invoke-virtual {v2, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v4, "username"

    .line 1521
    invoke-virtual {v2, v4, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v1, "email"

    .line 1522
    invoke-virtual {v2, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "password"

    .line 1523
    invoke-virtual {v2, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "locale"

    const-string p2, "zh-CN"

    .line 1524
    invoke-virtual {v2, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    if-eqz p3, :cond_1

    .line 1525
    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_1

    const-string p1, "verification_token"

    .line 1526
    invoke-virtual {v2, p1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    :cond_1
    if-eqz p4, :cond_2

    .line 1528
    invoke-virtual {p4}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_2

    const-string p1, "captcha_token"

    .line 1529
    invoke-virtual {v2, p1, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1531
    :cond_2
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v2}, Lorg/json/JSONObject;->length()I

    move-result p3

    const/16 v0, 0x118

    invoke-static {v0, p3}, Ljava/lang/Math;->min(II)I

    move-result p3

    invoke-virtual {p2, v3, p3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string p1, "https://user.mypikpak.com/v1/auth/signup"

    .line 1533
    invoke-virtual {v2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p2

    .line 1532
    invoke-direct {p0, p1, p2, p4}, Lcom/coretools/magnet/PikpakRegActivity;->httpPostJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p1

    :catch_0
    move-exception p1

    .line 1535
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "signup err "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const/4 p1, 0x0

    return-object p1
.end method

.method private typeTextViaCdp(Lcom/coretools/magnet/engine/CdpClient;Ljava/lang/String;)I
    .locals 8

    const-string v0, "Input.dispatchKeyEvent"

    const-string v1, "key"

    const-string v2, "type"

    const/4 v3, 0x0

    move v4, v3

    .line 1213
    :goto_0
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result v5

    if-ge v3, v5, :cond_0

    .line 1214
    invoke-virtual {p2, v3}, Ljava/lang/String;->charAt(I)C

    move-result v5

    invoke-static {v5}, Ljava/lang/String;->valueOf(C)Ljava/lang/String;

    move-result-object v5

    .line 1216
    :try_start_0
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    const-string v7, "keyDown"

    .line 1217
    invoke-virtual {v6, v2, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "text"

    .line 1218
    invoke-virtual {v6, v7, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v7, "unmodifiedText"

    .line 1219
    invoke-virtual {v6, v7, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1220
    invoke-virtual {v6, v1, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1221
    invoke-virtual {p1, v0, v6}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    .line 1222
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    const-string v7, "keyUp"

    .line 1223
    invoke-virtual {v6, v2, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1224
    invoke-virtual {v6, v1, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 1225
    invoke-virtual {p1, v0, v6}, Lcom/coretools/magnet/engine/CdpClient;->call(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    add-int/lit8 v4, v4, 0x1

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :catch_0
    move-exception p1

    .line 1228
    new-instance p2, Ljava/lang/StringBuilder;

    const-string v0, "type err at "

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, ": "

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :cond_0
    return v4
.end method

.method private static unquote(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    if-nez p0, :cond_0

    const/4 p0, 0x0

    return-object p0

    .line 1579
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    const-string v0, "\""

    .line 1580
    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/4 v2, 0x2

    if-lt v1, v2, :cond_1

    .line 1581
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/4 v2, 0x1

    sub-int/2addr v1, v2

    invoke-virtual {p0, v2, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    const-string v1, "\\/"

    const-string v2, "/"

    invoke-virtual {p0, v1, v2}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    const-string v1, "\\\""

    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    :cond_1
    return-object p0
.end method

.method private value(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;
    .locals 0

    .line 1130
    invoke-direct {p0, p1, p2, p3}, Lcom/coretools/magnet/PikpakRegActivity;->eval(Lcom/coretools/magnet/engine/CdpClient;ILjava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lcom/coretools/magnet/PikpakRegActivity;->unquote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private verificationVerify(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    const/4 v0, 0x0

    .line 1486
    :try_start_0
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "client_id"

    const-string v3, "YUMx5nI8ZU8Ap8pm"

    .line 1487
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "client_secret"

    const-string v3, "1NIH5R1IEe2pAxZE3hv3uA"

    .line 1488
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v2, "verification_id"

    .line 1489
    invoke-virtual {v1, v2, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "verification_code"

    .line 1490
    invoke-virtual {v1, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "username"

    .line 1491
    invoke-virtual {v1, p1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    if-eqz p4, :cond_0

    .line 1492
    invoke-virtual {p4}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_0

    const-string p1, "captcha_token"

    .line 1493
    invoke-virtual {v1, p1, p4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    :cond_0
    const-string p1, "https://user.mypikpak.com/v1/auth/verification/verify"

    .line 1496
    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p2

    .line 1495
    invoke-direct {p0, p1, p2, p4}, Lcom/coretools/magnet/PikpakRegActivity;->httpPostJson(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-nez p1, :cond_1

    return-object v0

    .line 1498
    :cond_1
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p1, "verification_token"

    .line 1499
    invoke-virtual {p2, p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p1

    :catch_0
    move-exception p1

    .line 1501
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "verificationVerify err "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    return-object v0
.end method

.method private waitForMailCode(Ljava/lang/String;)Ljava/lang/String;
    .locals 7

    .line 1441
    new-instance v0, Lcom/coretools/magnet/cred/TempTfMail;

    iget-object v1, p0, Lcom/coretools/magnet/PikpakRegActivity;->netProxy:Ljava/net/Proxy;

    invoke-direct {v0, v1}, Lcom/coretools/magnet/cred/TempTfMail;-><init>(Ljava/net/Proxy;)V

    const/4 v1, 0x0

    :goto_0
    const/16 v2, 0x28

    if-ge v1, v2, :cond_4

    .line 1444
    :try_start_0
    invoke-virtual {v0, p1}, Lcom/coretools/magnet/cred/TempTfMail;->getMessages(Ljava/lang/String;)Ljava/util/List;

    move-result-object v2

    if-eqz v2, :cond_3

    .line 1446
    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :cond_0
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_3

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/coretools/magnet/cred/TempTfMail$Message;

    .line 1447
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v5, v3, Lcom/coretools/magnet/cred/TempTfMail$Message;->subject:Ljava/lang/String;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    const-string v6, ""

    if-nez v5, :cond_1

    move-object v5, v6

    goto :goto_1

    :cond_1
    :try_start_1
    iget-object v5, v3, Lcom/coretools/magnet/cred/TempTfMail$Message;->subject:Ljava/lang/String;

    :goto_1
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, " "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 1448
    iget-object v5, v3, Lcom/coretools/magnet/cred/TempTfMail$Message;->body:Ljava/lang/String;

    if-nez v5, :cond_2

    goto :goto_2

    :cond_2
    iget-object v6, v3, Lcom/coretools/magnet/cred/TempTfMail$Message;->body:Ljava/lang/String;

    :goto_2
    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "\\b(\\d{6})\\b"

    .line 1450
    invoke-static {v4}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v3

    .line 1451
    invoke-virtual {v3}, Ljava/util/regex/Matcher;->find()Z

    move-result v4

    if-eqz v4, :cond_0

    const/4 v2, 0x1

    invoke-virtual {v3, v2}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p1
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    return-object p1

    :catch_0
    move-exception v2

    .line 1455
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "mail poll err "

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {p0, v2}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    :cond_3
    const-wide/16 v2, 0xbb8

    .line 1457
    :try_start_2
    invoke-static {v2, v3}, Ljava/lang/Thread;->sleep(J)V
    :try_end_2
    .catch Ljava/lang/InterruptedException; {:try_start_2 .. :try_end_2} :catch_1

    :catch_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_4
    const/4 p1, 0x0

    return-object p1
.end method


# virtual methods
.method synthetic lambda$onCreate$0$com-coretools-magnet-PikpakRegActivity()V
    .locals 3

    .line 0
    const-string v0, "FATAL "

    .line 197
    :try_start_0
    invoke-direct {p0}, Lcom/coretools/magnet/PikpakRegActivity;->runFlow()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 203
    :goto_0
    sget-object v0, Lcom/coretools/magnet/PikpakRegActivity;->sDone:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    goto :goto_1

    :catchall_0
    move-exception v0

    goto :goto_2

    :catch_0
    move-exception v1

    .line 199
    :try_start_1
    invoke-static {v1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    sput-object v2, Lcom/coretools/magnet/PikpakRegActivity;->sError:Ljava/lang/String;

    .line 200
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lcom/coretools/magnet/PikpakRegActivity;->L(Ljava/lang/String;)V

    const-string v0, "PikpakRegAct"

    const-string v2, "fatal"

    .line 201
    invoke-static {v0, v2, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    :goto_1
    return-void

    .line 203
    :goto_2
    sget-object v1, Lcom/coretools/magnet/PikpakRegActivity;->sDone:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v1}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    .line 204
    throw v0
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 3

    .line 179
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    const/4 p1, 0x1

    .line 180
    invoke-static {p1}, Landroid/webkit/WebView;->setWebContentsDebuggingEnabled(Z)V

    .line 181
    new-instance v0, Landroid/webkit/WebView;

    invoke-direct {v0, p0}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    .line 182
    invoke-virtual {v0}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    invoke-virtual {v1, p1}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 183
    invoke-virtual {v0}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    const-string v2, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setUserAgentString(Ljava/lang/String;)V

    .line 184
    invoke-virtual {v0}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    invoke-virtual {v1, p1}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    .line 185
    new-instance p1, Lcom/coretools/magnet/PikpakRegActivity$1;

    invoke-direct {p1, p0}, Lcom/coretools/magnet/PikpakRegActivity$1;-><init>(Lcom/coretools/magnet/PikpakRegActivity;)V

    invoke-virtual {v0, p1}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    .line 190
    invoke-virtual {p0, v0}, Lcom/coretools/magnet/PikpakRegActivity;->setContentView(Landroid/view/View;)V

    const-string p1, "https://mypikpak.com/zh-CN"

    .line 193
    invoke-virtual {v0, p1}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    .line 195
    new-instance p1, Ljava/lang/Thread;

    new-instance v0, Lcom/coretools/magnet/PikpakRegActivity$$ExternalSyntheticLambda0;

    invoke-direct {v0, p0}, Lcom/coretools/magnet/PikpakRegActivity$$ExternalSyntheticLambda0;-><init>(Lcom/coretools/magnet/PikpakRegActivity;)V

    invoke-direct {p1, v0}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    .line 205
    invoke-virtual {p1}, Ljava/lang/Thread;->start()V

    return-void
.end method
