.class public final Lcom/coretools/magnet/cred/PikpakTaskApi;
.super Ljava/lang/Object;
.source "PikpakTaskApi.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/cred/PikpakTaskApi$Task;,
        Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;,
        Lcom/coretools/magnet/cred/PikpakTaskApi$Media;,
        Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;
    }
.end annotation


# static fields
.field private static final CLIENT_ID:Ljava/lang/String; = "YUMx5nI8ZU8Ap8pm"

.field private static final DRIVE_BASE:Ljava/lang/String; = "https://api-drive.mypikpak.com"

.field public static final PHASE_COMPLETE:Ljava/lang/String; = "PHASE_TYPE_COMPLETE"

.field private static final PKG_NAME:Ljava/lang/String; = "com.pikcloud.pikpak"

.field private static final SDK_CLIENT_VER:Ljava/lang/String; = "1.0.13.101400"

.field private static final TAG:Ljava/lang/String; = "PkTaskApi"

.field public static final TYPE_DOWNLOAD:Ljava/lang/String; = "DOWNLOAD"

.field public static final TYPE_OFFLINE:Ljava/lang/String; = "offline"

.field public static final TYPE_UPLOAD:Ljava/lang/String; = "UPLOAD"

.field private static final UA_HTTP:Ljava/lang/String; = "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak"


# instance fields
.field private final accessToken:Ljava/lang/String;

.field private volatile cachedCaptcha:Ljava/lang/String;

.field private final deviceId:Ljava/lang/String;

.field private final proxy:Ljava/net/Proxy;

.field private final proxyHost:Ljava/lang/String;

.field private final proxyPort:I


# direct methods
.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)V
    .locals 1

    .line 58
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    .line 614
    iput-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->cachedCaptcha:Ljava/lang/String;

    .line 59
    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->accessToken:Ljava/lang/String;

    .line 60
    iput-object p2, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->deviceId:Ljava/lang/String;

    .line 61
    iput-object p3, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->proxyHost:Ljava/lang/String;

    .line 62
    iput p4, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->proxyPort:I

    if-eqz p3, :cond_0

    .line 63
    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_0

    if-lez p4, :cond_0

    .line 64
    new-instance p1, Ljava/net/Proxy;

    sget-object p2, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    new-instance v0, Ljava/net/InetSocketAddress;

    invoke-direct {v0, p3, p4}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-direct {p1, p2, v0}, Ljava/net/Proxy;-><init>(Ljava/net/Proxy$Type;Ljava/net/SocketAddress;)V

    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->proxy:Ljava/net/Proxy;

    goto :goto_0

    .line 67
    :cond_0
    sget-object p1, Ljava/net/Proxy;->NO_PROXY:Ljava/net/Proxy;

    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->proxy:Ljava/net/Proxy;

    :goto_0
    return-void
.end method

.method private captchaToken()Ljava/lang/String;
    .locals 3

    .line 623
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->cachedCaptcha:Ljava/lang/String;

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->cachedCaptcha:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x64

    if-le v0, v1, :cond_0

    .line 624
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->cachedCaptcha:Ljava/lang/String;

    return-object v0

    .line 626
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->deviceId:Ljava/lang/String;

    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->proxyHost:Ljava/lang/String;

    iget v2, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->proxyPort:I

    invoke-static {v0, v1, v2}, Lcom/coretools/magnet/cred/PikpakAccountHealth;->fetchCaptchaToken(Ljava/lang/String;Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->cachedCaptcha:Ljava/lang/String;

    .line 627
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->cachedCaptcha:Ljava/lang/String;

    return-object v0
.end method

.method public static parseStatus(Lorg/json/JSONObject;)Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;
    .locals 5

    .line 535
    new-instance v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;

    invoke-direct {v0}, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;-><init>()V

    const-string v1, "id"

    const-string v2, ""

    .line 536
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->id:Ljava/lang/String;

    const-string v1, "kind"

    .line 537
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->kind:Ljava/lang/String;

    const-string v1, "name"

    .line 538
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->name:Ljava/lang/String;

    const-string v1, "phase"

    .line 539
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->phase:Ljava/lang/String;

    const-string v1, "message"

    .line 540
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->message:Ljava/lang/String;

    const-string v1, "file_id"

    .line 541
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->fileId:Ljava/lang/String;

    const-string v1, "file_name"

    .line 542
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->fileName:Ljava/lang/String;

    const-string v1, "file_size"

    const-wide/16 v3, 0x0

    .line 543
    invoke-virtual {p0, v1, v3, v4}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v3

    iput-wide v3, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->fileSize:J

    const-string v1, "progress"

    const/4 v3, 0x0

    .line 544
    invoke-virtual {p0, v1, v3}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v1

    iput v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->progress:I

    const-string v1, "icon_link"

    .line 545
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->iconLink:Ljava/lang/String;

    const-string v1, "created_time"

    .line 546
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->createTime:Ljava/lang/String;

    const-string v1, "updated_time"

    .line 547
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    iput-object p0, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->updateTime:Ljava/lang/String;

    return-object v0
.end method

.method private static parseTask(Lorg/json/JSONObject;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;
    .locals 6

    .line 513
    new-instance v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;

    invoke-direct {v0}, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;-><init>()V

    const-string v1, "id"

    const-string v2, ""

    .line 514
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->id:Ljava/lang/String;

    const-string v1, "name"

    .line 515
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->name:Ljava/lang/String;

    const-string v1, "kind"

    .line 516
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->kind:Ljava/lang/String;

    const-string v1, "type"

    .line 517
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->type:Ljava/lang/String;

    const-string v1, "phase"

    .line 518
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->phase:Ljava/lang/String;

    const-string v1, "message"

    .line 519
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->message:Ljava/lang/String;

    const-string v1, "progress"

    const/4 v3, 0x0

    .line 520
    invoke-virtual {p0, v1, v3}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v1

    iput v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->progress:I

    const-string v1, "url"

    .line 521
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v4, "reference_resource"

    invoke-virtual {p0, v4, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->url:Ljava/lang/String;

    const-string v1, "parent_id"

    .line 522
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->parentId:Ljava/lang/String;

    const-string v1, "file_id"

    .line 523
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileId:Ljava/lang/String;

    const-string v1, "file_name"

    .line 524
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileName:Ljava/lang/String;

    const-string v1, "file_size"

    const-wide/16 v4, 0x0

    .line 525
    invoke-virtual {p0, v1, v4, v5}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v4

    iput-wide v4, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileSize:J

    const-string v1, "created_time"

    .line 526
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->createTime:Ljava/lang/String;

    const-string v1, "updated_time"

    .line 527
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->updateTime:Ljava/lang/String;

    const-string v1, "third_task_id"

    .line 528
    invoke-virtual {p0, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->thirdTaskId:Ljava/lang/String;

    const-string v1, "status_size"

    .line 529
    invoke-virtual {p0, v1, v3}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result p0

    iput p0, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->statusCount:I

    return-object v0
.end method

.method private request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 12

    const-string v0, "CN"

    const-string v1, "zh-CN"

    const-string v2, "application/json"

    const-string v3, " "

    const-string v4, "PkTaskApi"

    const-string v5, "Bearer "

    const/4 v6, 0x0

    .line 556
    :try_start_0
    new-instance v7, Ljava/net/URL;

    invoke-direct {v7, p2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    iget-object v8, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->proxy:Ljava/net/Proxy;

    invoke-virtual {v7, v8}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object v7

    check-cast v7, Ljava/net/HttpURLConnection;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 557
    :try_start_1
    invoke-virtual {v7, p1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/16 v8, 0x3a98

    .line 558
    invoke-virtual {v7, v8}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v8, 0x7530

    .line 559
    invoke-virtual {v7, v8}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const-string v8, "User-Agent"

    const-string v9, "ANDROID-com.pikcloud.pikpak/1.0.13.101400 com.pikcloud.pikpak"

    .line 560
    invoke-virtual {v7, v8, v9}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v8, "Accept"

    .line 561
    invoke-virtual {v7, v8, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v8, "Authorization"

    .line 562
    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v5, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->accessToken:Ljava/lang/String;

    invoke-virtual {v9, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v7, v8, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v5, "X-Client-Id"

    const-string v8, "YUMx5nI8ZU8Ap8pm"

    .line 563
    invoke-virtual {v7, v5, v8}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v5, "X-Client-Version"

    const-string v8, "1.0.0"

    .line 564
    invoke-virtual {v7, v5, v8}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v5, "X-Client-Version-Code"

    const-string v8, "10117"

    .line 566
    invoke-virtual {v7, v5, v8}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v5, "x-alt-capability"

    const-string v8, "3"

    .line 567
    invoke-virtual {v7, v5, v8}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v5, "Accept-Language"

    .line 568
    invoke-virtual {v7, v5, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v5, "X-System-Language"

    .line 569
    invoke-virtual {v7, v5, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "X-User-Region"

    .line 570
    invoke-virtual {v7, v1, v0}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v1, "Country"

    .line 571
    invoke-virtual {v7, v1, v0}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "Product_Flavor_Name"

    const-string v1, "pikpak"

    .line 572
    invoke-virtual {v7, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 573
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->deviceId:Ljava/lang/String;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_0

    const-string v0, "X-Device-Id"

    .line 574
    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->deviceId:Ljava/lang/String;

    invoke-virtual {v7, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 577
    :cond_0
    invoke-direct {p0}, Lcom/coretools/magnet/cred/PikpakTaskApi;->captchaToken()Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_1

    .line 578
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_1

    const-string v1, "X-Captcha-Token"

    .line 579
    invoke-virtual {v7, v1, v0}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_3

    :cond_1
    const-string v0, "UTF-8"

    const/4 v1, 0x1

    if-eqz p3, :cond_3

    .line 582
    :try_start_2
    invoke-virtual {v7, v1}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const-string v5, "Content-Type"

    .line 583
    invoke-virtual {v7, v5, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 584
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v2
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    .line 585
    :try_start_3
    invoke-virtual {p3, v0}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p3

    invoke-virtual {v2, p3}, Ljava/io/OutputStream;->write([B)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    if-eqz v2, :cond_3

    .line 586
    :try_start_4
    invoke-virtual {v2}, Ljava/io/OutputStream;->close()V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    goto :goto_1

    :catchall_0
    move-exception p3

    if-eqz v2, :cond_2

    .line 584
    :try_start_5
    invoke-virtual {v2}, Ljava/io/OutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception v0

    :try_start_6
    invoke-virtual {p3, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_2
    :goto_0
    throw p3

    .line 588
    :cond_3
    :goto_1
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p3

    const/16 v2, 0x190

    if-lt p3, v2, :cond_4

    .line 589
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object v5

    goto :goto_2

    :cond_4
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v5
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_0
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    :goto_2
    if-nez v5, :cond_6

    if-eqz v7, :cond_5

    .line 609
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_5
    return-object v6

    .line 591
    :cond_6
    :try_start_7
    new-instance v8, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v8}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v9, 0x2000

    new-array v9, v9, [B

    .line 594
    :goto_3
    invoke-virtual {v5, v9}, Ljava/io/InputStream;->read([B)I

    move-result v10

    if-lez v10, :cond_7

    const/4 v11, 0x0

    invoke-virtual {v8, v9, v11, v10}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_3

    .line 595
    :cond_7
    invoke-virtual {v5}, Ljava/io/InputStream;->close()V

    .line 596
    new-instance v5, Ljava/lang/String;

    invoke-virtual {v8}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v8

    invoke-direct {v5, v8, v0}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    .line 597
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v8, 0x2f

    invoke-virtual {p2, v8}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v8

    add-int/2addr v8, v1

    invoke-virtual {p2, v8}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " -> "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v4, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    if-ne p3, v2, :cond_8

    const-string p3, "captcha_invalid"

    .line 600
    invoke-virtual {v5, p3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p3

    if-eqz p3, :cond_8

    const-string p3, "captcha_invalid, clearing cached token"

    .line 601
    invoke-static {v4, p3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 602
    iput-object v6, p0, Lcom/coretools/magnet/cred/PikpakTaskApi;->cachedCaptcha:Ljava/lang/String;
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_0
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    :cond_8
    if-eqz v7, :cond_9

    .line 609
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_9
    return-object v5

    :catch_0
    move-exception p3

    goto :goto_4

    :catchall_2
    move-exception p1

    goto :goto_5

    :catch_1
    move-exception p3

    move-object v7, v6

    .line 606
    :goto_4
    :try_start_8
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, " err "

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v4, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    if-eqz v7, :cond_a

    .line 609
    invoke-virtual {v7}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_a
    return-object v6

    :catchall_3
    move-exception p1

    move-object v6, v7

    :goto_5
    if-eqz v6, :cond_b

    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 610
    :cond_b
    throw p1
.end method


# virtual methods
.method public createTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;
    .locals 11

    const-string v0, "error_code"

    const-string v1, "name"

    const-string v2, "url"

    const-string v3, "PkTaskApi"

    const-string v4, "createTask ok: "

    const-string v5, "createTask failed: "

    const/4 v6, 0x0

    if-eqz p1, :cond_9

    .line 162
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v7

    const/16 v8, 0x8

    if-ge v7, v8, :cond_0

    goto/16 :goto_2

    .line 165
    :cond_0
    :try_start_0
    new-instance v7, Lorg/json/JSONObject;

    invoke-direct {v7}, Lorg/json/JSONObject;-><init>()V

    .line 166
    invoke-virtual {v7, v2, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v8, "files"

    .line 167
    new-instance v9, Lorg/json/JSONArray;

    invoke-direct {v9}, Lorg/json/JSONArray;-><init>()V

    invoke-virtual {v7, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 170
    new-instance v8, Lorg/json/JSONObject;

    invoke-direct {v8}, Lorg/json/JSONObject;-><init>()V

    const-string v9, "kind"

    const-string v10, "drive#file"

    .line 171
    invoke-virtual {v8, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    if-eqz p3, :cond_1

    .line 172
    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result v9

    if-lez v9, :cond_1

    move-object p1, p3

    :cond_1
    invoke-virtual {v8, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "upload_type"

    const-string p3, "UPLOAD_TYPE_URL"

    .line 174
    invoke-virtual {v8, p1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 175
    invoke-virtual {v8, v2, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 178
    new-instance p1, Lorg/json/JSONObject;

    invoke-direct {p1}, Lorg/json/JSONObject;-><init>()V

    const-string p3, "require_links"

    const-string v2, "true"

    .line 179
    invoke-virtual {p1, p3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "from"

    const-string v2, "DOWNLOAD"

    .line 180
    invoke-virtual {p1, p3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p3, "params"

    .line 181
    invoke-virtual {v8, p3, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "parent_id"
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    const-string p3, ""

    if-nez p2, :cond_2

    move-object p2, p3

    .line 185
    :cond_2
    :try_start_1
    invoke-virtual {v8, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "POST"

    const-string p2, "https://api-drive.mypikpak.com/drive/v1/files"

    .line 187
    invoke-virtual {v8}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {p0, p1, p2, v2}, Lcom/coretools/magnet/cred/PikpakTaskApi;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-nez p1, :cond_3

    return-object v6

    .line 189
    :cond_3
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 190
    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_4

    .line 191
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p3, " "

    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p3, "error_description"

    const-string v0, "error"

    .line 192
    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p2, p3, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 191
    invoke-static {v3, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    return-object v6

    :cond_4
    const-string p1, "task"

    .line 196
    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    if-eqz p1, :cond_5

    .line 197
    invoke-static {p1}, Lcom/coretools/magnet/cred/PikpakTaskApi;->parseTask(Lorg/json/JSONObject;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;

    move-result-object v0

    goto :goto_0

    :cond_5
    invoke-static {p2}, Lcom/coretools/magnet/cred/PikpakTaskApi;->parseTask(Lorg/json/JSONObject;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;

    move-result-object v0

    :goto_0
    const-string v2, "file"

    .line 199
    invoke-virtual {p2, v2}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p2

    if-eqz p2, :cond_7

    .line 200
    iget-object v2, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileId:Ljava/lang/String;

    if-eqz v2, :cond_6

    iget-object v2, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileId:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v2

    if-nez v2, :cond_7

    :cond_6
    const-string v2, "id"

    .line 201
    invoke-virtual {p2, v2, p3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    iput-object v2, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileId:Ljava/lang/String;

    .line 202
    invoke-virtual {p2, v1, p3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    iput-object p3, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileName:Ljava/lang/String;

    const-string p3, "size"

    const-wide/16 v1, 0x0

    .line 203
    invoke-virtual {p2, p3, v1, v2}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide p2

    iput-wide p2, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileSize:J

    .line 205
    :cond_7
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    const-string p3, " (task nested="

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-eqz p1, :cond_8

    const/4 p1, 0x1

    goto :goto_1

    :cond_8
    const/4 p1, 0x0

    :goto_1
    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    const-string p1, ")"

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v3, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    return-object v0

    :catch_0
    move-exception p1

    .line 208
    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "createTask err "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v3, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :cond_9
    :goto_2
    return-object v6
.end method

.method public downloadMagnet(Ljava/lang/String;Ljava/lang/String;I)Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;
    .locals 3

    const/4 v0, 0x0

    .line 491
    invoke-virtual {p0, p1, p2, v0}, Lcom/coretools/magnet/cred/PikpakTaskApi;->createTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;

    move-result-object p1

    const-string p2, "PkTaskApi"

    if-nez p1, :cond_0

    const-string p1, "downloadMagnet: createTask failed"

    .line 493
    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    return-object v0

    .line 496
    :cond_0
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "downloadMagnet: created task "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, p1, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->id:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {p2, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 497
    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->id:Ljava/lang/String;

    const/16 v1, 0xbb8

    invoke-virtual {p0, p1, p3, v1}, Lcom/coretools/magnet/cred/PikpakTaskApi;->waitComplete(Ljava/lang/String;II)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;

    move-result-object p1

    if-eqz p1, :cond_4

    .line 498
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->isComplete()Z

    move-result p3

    if-nez p3, :cond_1

    goto :goto_1

    .line 502
    :cond_1
    iget-object p3, p1, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileId:Ljava/lang/String;

    if-eqz p3, :cond_3

    iget-object p3, p1, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileId:Ljava/lang/String;

    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p3

    if-nez p3, :cond_2

    goto :goto_0

    .line 506
    :cond_2
    iget-object p1, p1, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->fileId:Ljava/lang/String;

    invoke-virtual {p0, p1}, Lcom/coretools/magnet/cred/PikpakTaskApi;->getDownloadLink(Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;

    move-result-object p1

    return-object p1

    :cond_3
    :goto_0
    const-string p1, "downloadMagnet: no fileId in completed task"

    .line 503
    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    return-object v0

    .line 499
    :cond_4
    :goto_1
    new-instance p3, Ljava/lang/StringBuilder;

    const-string v1, "downloadMagnet: task not complete ("

    invoke-direct {p3, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    const-string p1, ")"

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    return-object v0
.end method

.method public getDownloadLink(Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;
    .locals 11

    const-string v0, "id"

    const-string v1, "error_code"

    const-string v2, "PkTaskApi"

    const-string v3, ""

    const-string v4, "getDownloadLink failed: "

    const-string v5, "https://api-drive.mypikpak.com/drive/v1/files/"

    const/4 v6, 0x0

    if-eqz p1, :cond_6

    .line 421
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v7

    if-nez v7, :cond_0

    goto/16 :goto_3

    .line 424
    :cond_0
    :try_start_0
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v7, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, "?usage=FETCH&_magic=2021&thumbnail_size=SIZE_LARGE"

    invoke-virtual {v7, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    const-string v7, "GET"

    .line 426
    invoke-direct {p0, v7, v5, v6}, Lcom/coretools/magnet/cred/PikpakTaskApi;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    if-nez v5, :cond_1

    return-object v6

    .line 428
    :cond_1
    new-instance v7, Lorg/json/JSONObject;

    invoke-direct {v7, v5}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 429
    invoke-virtual {v7, v1}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_2

    .line 430
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v7, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    return-object v6

    .line 433
    :cond_2
    new-instance v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;

    invoke-direct {v1}, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;-><init>()V

    .line 434
    invoke-virtual {v7, v0, p1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->fileId:Ljava/lang/String;

    const-string p1, "name"

    .line 435
    invoke-virtual {v7, p1, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->fileName:Ljava/lang/String;

    const-string p1, "size"

    const-wide/16 v4, 0x0

    .line 436
    invoke-virtual {v7, p1, v4, v5}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v4

    iput-wide v4, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->fileSize:J

    const-string p1, "mime_type"

    .line 437
    invoke-virtual {v7, p1, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->mimeType:Ljava/lang/String;

    const-string p1, "hash"

    .line 438
    invoke-virtual {v7, p1, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->hash:Ljava/lang/String;

    const-string p1, "md5_checksum"

    .line 439
    invoke-virtual {v7, p1, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->md5CheckSum:Ljava/lang/String;

    const-string p1, "web_content_link"

    .line 440
    invoke-virtual {v7, p1, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->webContentLink:Ljava/lang/String;

    const-string p1, "web_content_link_token"

    .line 441
    invoke-virtual {v7, p1, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iput-object p1, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->webContentLinkToken:Ljava/lang/String;

    const-string p1, "medias"

    .line 443
    invoke-virtual {v7, p1}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p1

    if-eqz p1, :cond_5

    const/4 v4, 0x0

    move v5, v4

    .line 445
    :goto_0
    invoke-virtual {p1}, Lorg/json/JSONArray;->length()I

    move-result v7

    if-ge v5, v7, :cond_5

    .line 446
    invoke-virtual {p1, v5}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v7

    if-nez v7, :cond_3

    goto/16 :goto_2

    .line 448
    :cond_3
    new-instance v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;

    invoke-direct {v8}, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;-><init>()V

    const-string v9, "media_id"

    .line 449
    invoke-virtual {v7, v0, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v7, v9, v10}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    iput-object v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->id:Ljava/lang/String;

    const-string v9, "link"

    .line 451
    invoke-virtual {v7, v9}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v9

    if-eqz v9, :cond_4

    const-string v10, "url"

    .line 453
    invoke-virtual {v9, v10, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    iput-object v10, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    const-string v10, "token"

    .line 454
    invoke-virtual {v9, v10, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    iput-object v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLinkToken:Ljava/lang/String;

    goto :goto_1

    :cond_4
    const-string v9, "content_link"

    .line 456
    invoke-virtual {v7, v9, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    iput-object v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    const-string v9, "content_link_token"

    .line 457
    invoke-virtual {v7, v9, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    iput-object v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLinkToken:Ljava/lang/String;

    :goto_1
    const-string v9, "resolution_name"

    .line 459
    invoke-virtual {v7, v9, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    iput-object v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->resolutionName:Ljava/lang/String;

    const-string v9, "media_name"

    .line 460
    invoke-virtual {v7, v9, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    iput-object v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->mediaName:Ljava/lang/String;

    const-string v9, "category"

    .line 461
    invoke-virtual {v7, v9, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    iput-object v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->category:Ljava/lang/String;

    const-string v9, "limit"

    .line 462
    invoke-virtual {v7, v9, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    iput-object v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->limit:Ljava/lang/String;

    const-string v9, "bit_rate"

    .line 463
    invoke-virtual {v7, v9, v4}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v9

    iput v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->bitRate:I

    const-string v9, "width"

    .line 464
    invoke-virtual {v7, v9, v4}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v9

    iput v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->width:I

    const-string v9, "height"

    .line 465
    invoke-virtual {v7, v9, v4}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v9

    iput v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->height:I

    const-string v9, "duration"

    .line 466
    invoke-virtual {v7, v9, v4}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v9

    iput v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->duration:I

    const-string v9, "frame_rate"

    .line 467
    invoke-virtual {v7, v9, v4}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v9

    iput v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->frameRate:I

    const-string v9, "is_default"

    .line 468
    invoke-virtual {v7, v9, v4}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v9

    iput-boolean v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->isDefault:Z

    const-string v9, "is_origin"

    .line 469
    invoke-virtual {v7, v9, v4}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v9

    iput-boolean v9, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->isOrigin:Z

    const-string v9, "is_visible"

    const/4 v10, 0x1

    .line 470
    invoke-virtual {v7, v9, v10}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v7

    iput-boolean v7, v8, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->isVisible:Z

    .line 471
    iget-object v7, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->medias:Ljava/util/List;

    invoke-interface {v7, v8}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :goto_2
    add-int/lit8 v5, v5, 0x1

    goto/16 :goto_0

    .line 474
    :cond_5
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "getDownloadLink ok: "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object v1

    :catch_0
    move-exception p1

    .line 477
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "getDownloadLink err "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :cond_6
    :goto_3
    return-object v6
.end method

.method public getTask(Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;
    .locals 4

    const-string v0, "https://api-drive.mypikpak.com/drive/v1/task/"

    const/4 v1, 0x0

    if-eqz p1, :cond_3

    .line 252
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-nez v2, :cond_0

    goto :goto_0

    :cond_0
    :try_start_0
    const-string v2, "GET"

    .line 254
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, v2, p1, v1}, Lcom/coretools/magnet/cred/PikpakTaskApi;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-nez p1, :cond_1

    return-object v1

    .line 256
    :cond_1
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p1, "error_code"

    .line 257
    invoke-virtual {v0, p1}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_2

    return-object v1

    .line 258
    :cond_2
    invoke-static {v0}, Lcom/coretools/magnet/cred/PikpakTaskApi;->parseTask(Lorg/json/JSONObject;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;

    move-result-object p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object p1

    :catch_0
    move-exception p1

    .line 260
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v2, "getTask err "

    invoke-direct {v0, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v0, "PkTaskApi"

    invoke-static {v0, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :cond_3
    :goto_0
    return-object v1
.end method

.method public listFiles(Ljava/lang/String;I)Lorg/json/JSONArray;
    .locals 3

    const-string v0, "https://api-drive.mypikpak.com/drive/v1/files?parent_id="

    const/4 v1, 0x0

    if-eqz p1, :cond_0

    .line 325
    :try_start_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-nez v2, :cond_1

    :cond_0
    const-string p1, "*"

    .line 326
    :cond_1
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, "&limit="

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 p1, 0x64

    .line 327
    invoke-static {p1, p2}, Ljava/lang/Math;->min(II)I

    move-result p1

    const/4 p2, 0x1

    invoke-static {p2, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "GET"

    .line 328
    invoke-direct {p0, p2, p1, v1}, Lcom/coretools/magnet/cred/PikpakTaskApi;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-nez p1, :cond_2

    return-object v1

    .line 330
    :cond_2
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p1, "error_code"

    .line 331
    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_3

    return-object v1

    :cond_3
    const-string p1, "files"

    .line 332
    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p1

    if-nez p1, :cond_4

    const-string p1, "data"

    .line 333
    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :cond_4
    return-object p1

    :catch_0
    move-exception p1

    .line 336
    new-instance p2, Ljava/lang/StringBuilder;

    const-string v0, "listFiles err "

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "PkTaskApi"

    invoke-static {p2, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    return-object v1
.end method

.method public listTasks(Ljava/lang/String;I)Ljava/util/List;
    .locals 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "I)",
            "Ljava/util/List<",
            "Lcom/coretools/magnet/cred/PikpakTaskApi$Task;",
            ">;"
        }
    .end annotation

    const-string v0, "error_code"

    const-string v1, "PkTaskApi"

    const-string v2, "listTasks failed: "

    const-string v3, "https://api-drive.mypikpak.com/drive/v1/tasks?limit="

    .line 222
    new-instance v4, Ljava/util/ArrayList;

    invoke-direct {v4}, Ljava/util/ArrayList;-><init>()V

    .line 224
    :try_start_0
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v3, 0x64

    .line 225
    invoke-static {v3, p2}, Ljava/lang/Math;->min(II)I

    move-result p2

    const/4 v3, 0x1

    invoke-static {v3, p2}, Ljava/lang/Math;->max(II)I

    move-result p2

    invoke-virtual {v5, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    if-eqz p1, :cond_0

    .line 226
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2

    if-lez p2, :cond_0

    const-string p2, "&type="

    .line 227
    invoke-virtual {v5, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_0
    const-string p2, "GET"

    .line 229
    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const/4 v5, 0x0

    invoke-direct {p0, p2, v3, v5}, Lcom/coretools/magnet/cred/PikpakTaskApi;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    if-nez p2, :cond_1

    return-object v4

    .line 231
    :cond_1
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3, p2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 232
    invoke-virtual {v3, v0}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result p2

    if-eqz p2, :cond_2

    .line 233
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v1, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    return-object v4

    :cond_2
    const-string p2, "tasks"

    .line 236
    invoke-virtual {v3, p2}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p2

    if-nez p2, :cond_3

    const-string p2, "data"

    .line 237
    invoke-virtual {v3, p2}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p2

    :cond_3
    if-nez p2, :cond_4

    return-object v4

    :cond_4
    const/4 v0, 0x0

    .line 239
    :goto_0
    invoke-virtual {p2}, Lorg/json/JSONArray;->length()I

    move-result v2

    if-ge v0, v2, :cond_6

    .line 240
    invoke-virtual {p2, v0}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    if-eqz v2, :cond_5

    .line 241
    invoke-static {v2}, Lcom/coretools/magnet/cred/PikpakTaskApi;->parseTask(Lorg/json/JSONObject;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;

    move-result-object v2

    invoke-interface {v4, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :cond_5
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 243
    :cond_6
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "listTasks("

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, ") -> "

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-interface {v4}, Ljava/util/List;->size()I

    move-result p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v1, p1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    :catch_0
    move-exception p1

    .line 245
    new-instance p2, Ljava/lang/StringBuilder;

    const-string v0, "listTasks err "

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v1, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :goto_1
    return-object v4
.end method

.method public retryTask(Ljava/lang/String;[Ljava/lang/String;)Z
    .locals 6

    const-string v0, "PkTaskApi"

    const/4 v1, 0x0

    if-eqz p1, :cond_5

    .line 293
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-nez v2, :cond_0

    goto/16 :goto_2

    .line 295
    :cond_0
    :try_start_0
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "create_type"

    const-string v4, "RETRY"

    .line 296
    invoke-virtual {v2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v3, "id"

    .line 297
    invoke-virtual {v2, v3, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "type"

    const-string v3, "offline"

    .line 298
    invoke-virtual {v2, p1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 299
    new-instance p1, Lorg/json/JSONArray;

    invoke-direct {p1}, Lorg/json/JSONArray;-><init>()V

    if-eqz p2, :cond_2

    .line 301
    array-length v3, p2

    move v4, v1

    :goto_0
    if-ge v4, v3, :cond_2

    aget-object v5, p2, v4

    if-eqz v5, :cond_1

    .line 302
    invoke-virtual {p1, v5}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    :cond_1
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    :cond_2
    const-string p2, "status_ids"

    .line 305
    invoke-virtual {v2, p2, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "params"

    .line 306
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {v2, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "POST"

    const-string p2, "https://api-drive.mypikpak.com/drive/v1/task"

    .line 308
    invoke-virtual {v2}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {p0, p1, p2, v2}, Lcom/coretools/magnet/cred/PikpakTaskApi;->request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    if-nez p1, :cond_3

    return v1

    .line 310
    :cond_3
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2, p1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string p1, "error_code"

    .line 311
    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result p1

    if-nez p1, :cond_4

    const/4 p1, 0x1

    goto :goto_1

    :cond_4
    move p1, v1

    .line 312
    :goto_1
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "retryTask -> "

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {v0, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return p1

    :catch_0
    move-exception p1

    .line 315
    new-instance p2, Ljava/lang/StringBuilder;

    const-string v2, "retryTask err "

    invoke-direct {p2, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    :cond_5
    :goto_2
    return v1
.end method

.method public waitComplete(Ljava/lang/String;II)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;
    .locals 6

    .line 267
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    int-to-long v2, p2

    const-wide/16 v4, 0x3e8

    mul-long/2addr v2, v4

    add-long/2addr v0, v2

    .line 268
    :goto_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    cmp-long v2, v2, v0

    const-string v3, "PkTaskApi"

    if-gez v2, :cond_2

    .line 269
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/cred/PikpakTaskApi;->getTask(Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;

    move-result-object v2

    if-eqz v2, :cond_1

    .line 271
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "poll: "

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v3, v4}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 272
    invoke-virtual {v2}, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->isComplete()Z

    move-result v4

    if-eqz v4, :cond_0

    return-object v2

    .line 273
    :cond_0
    invoke-virtual {v2}, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->isFailed()Z

    move-result v4

    if-eqz v4, :cond_1

    .line 274
    new-instance p1, Ljava/lang/StringBuilder;

    const-string p2, "task failed: "

    invoke-direct {p1, p2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p2, v2, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->message:Ljava/lang/String;

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v3, p1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    return-object v2

    :cond_1
    int-to-long v2, p3

    .line 278
    :try_start_0
    invoke-static {v2, v3}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    const/4 p1, 0x0

    return-object p1

    .line 280
    :cond_2
    new-instance p3, Ljava/lang/StringBuilder;

    const-string v0, "waitComplete timeout after "

    invoke-direct {p3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p2, "s"

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {v3, p2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 281
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/cred/PikpakTaskApi;->getTask(Ljava/lang/String;)Lcom/coretools/magnet/cred/PikpakTaskApi$Task;

    move-result-object p1

    return-object p1
.end method
