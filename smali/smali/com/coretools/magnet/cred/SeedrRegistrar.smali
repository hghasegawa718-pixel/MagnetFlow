.class public final Lcom/coretools/magnet/cred/SeedrRegistrar;
.super Ljava/lang/Object;
.source "SeedrRegistrar.java"

# interfaces
.implements Lcom/coretools/magnet/cred/AccountRegistrar;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/cred/SeedrRegistrar$Mailbox;,
        Lcom/coretools/magnet/cred/SeedrRegistrar$Session;,
        Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;
    }
.end annotation


# static fields
.field private static final ACTIVATE_TOKEN_RE:Ljava/util/regex/Pattern;

.field private static final ACT_MAIL_SLEEP_MS:J = 0x1388L

.field private static final ACT_MAIL_TRIES:I = 0x18

.field private static final ALNUM:Ljava/lang/String; = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

.field private static final API:Ljava/lang/String; = "https://www.seedr.cc/api/v0.1"

.field private static final DIGITS:Ljava/lang/String; = "0123456789"

.field private static final MAILTM:Ljava/lang/String; = "https://api.mail.tm"

.field private static final ORIGIN:Ljava/lang/String; = "https://www.seedr.cc"

.field private static final REFERER_HOME:Ljava/lang/String; = "https://www.seedr.cc/"

.field private static final REFERER_SIGNUP:Ljava/lang/String; = "https://www.seedr.cc/auth/pages/signup"

.field private static final SIGNUP_PAGE:Ljava/lang/String; = "https://www.seedr.cc/auth/pages/signup"

.field private static final SITEKEY:Ljava/lang/String; = "0x4AAAAAAA_AMaPbAL-aEd6c"

.field private static final TS_LOAD_SLEEP_MS:J = 0x7d0L

.field private static final TS_LOAD_TRIES:I = 0xf

.field private static final TS_TOKEN_SLEEP_MS:J = 0x7d0L

.field private static final TS_TOKEN_TRIES:I = 0xf

.field private static final UA:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

.field private static final UTF8:Ljava/nio/charset/Charset;


# instance fields
.field private final ctx:Landroid/content/Context;

.field private final rnd:Ljava/security/SecureRandom;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const-string v0, "UTF-8"

    .line 77
    invoke-static {v0}, Ljava/nio/charset/Charset;->forName(Ljava/lang/String;)Ljava/nio/charset/Charset;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/SeedrRegistrar;->UTF8:Ljava/nio/charset/Charset;

    const-string v0, "token=([0-9a-f]{16,})"

    .line 89
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/SeedrRegistrar;->ACTIVATE_TOKEN_RE:Ljava/util/regex/Pattern;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    .line 104
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 102
    new-instance v0, Ljava/security/SecureRandom;

    invoke-direct {v0}, Ljava/security/SecureRandom;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/cred/SeedrRegistrar;->rnd:Ljava/security/SecureRandom;

    .line 105
    iput-object p1, p0, Lcom/coretools/magnet/cred/SeedrRegistrar;->ctx:Landroid/content/Context;

    return-void
.end method

.method private static activateHeaders()Ljava/util/Map;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 387
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v1, "Origin"

    const-string v2, "https://www.seedr.cc"

    .line 388
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Referer"

    const-string v2, "https://www.seedr.cc/"

    .line 389
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object v0
.end method

.method private activateSeedr(Lcom/coretools/magnet/cred/SeedrRegistrar$Mailbox;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/4 v0, 0x0

    :goto_0
    const/16 v1, 0x18

    if-ge v0, v1, :cond_3

    .line 245
    iget-object v1, p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Mailbox;->token:Ljava/lang/String;

    invoke-direct {p0, v1}, Lcom/coretools/magnet/cred/SeedrRegistrar;->tryReadActivateToken(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_2

    .line 247
    new-instance p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;

    const/4 v0, 0x0

    invoke-direct {p1, v0}, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/SeedrRegistrar$1;)V

    .line 248
    invoke-static {}, Lcom/coretools/magnet/cred/SeedrRegistrar;->activateHeaders()Ljava/util/Map;

    move-result-object v0

    const-string v2, "token"

    filled-new-array {v2, v1}, [Ljava/lang/String;

    move-result-object v1

    .line 249
    invoke-static {v1}, Lcom/coretools/magnet/cred/SeedrRegistrar;->json([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v2, "https://www.seedr.cc/api/v0.1/auth/activate"

    .line 248
    invoke-static {p1, v2, v0, v1}, Lcom/coretools/magnet/cred/SeedrRegistrar;->postJson(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object p1

    if-eqz p1, :cond_0

    .line 250
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v0

    invoke-static {v0}, Lcom/coretools/magnet/cred/SeedrRegistrar;->isSuccess(Lorg/json/JSONObject;)Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 251
    :cond_0
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "\u6fc0\u6d3b\u5931\u8d25 "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p1, :cond_1

    const-string p1, "network"

    goto :goto_1

    :cond_1
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    iget v3, p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->code:I

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v3, " "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object p1, p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    :goto_1
    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_2
    const-wide/16 v1, 0x1388

    .line 253
    invoke-static {v1, v2}, Lcom/coretools/magnet/cred/SeedrRegistrar;->sleep(J)V

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 255
    :cond_3
    new-instance p1, Ljava/lang/Exception;

    const-string v0, "\u7b49\u6fc0\u6d3b\u90ae\u4ef6\u8d85\u65f6\uff08mail.tm \u53ef\u80fd\u88ab Seedr \u57df\u540d\u9ed1\u540d\u5355\u62d2\u6536\uff09"

    invoke-direct {p1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static clearGlobalProxy()V
    .locals 1

    const-string v0, "http.proxyHost"

    .line 420
    invoke-static {v0}, Ljava/lang/System;->clearProperty(Ljava/lang/String;)Ljava/lang/String;

    const-string v0, "http.proxyPort"

    .line 421
    invoke-static {v0}, Ljava/lang/System;->clearProperty(Ljava/lang/String;)Ljava/lang/String;

    const-string v0, "https.proxyHost"

    .line 422
    invoke-static {v0}, Ljava/lang/System;->clearProperty(Ljava/lang/String;)Ljava/lang/String;

    const-string v0, "https.proxyPort"

    .line 423
    invoke-static {v0}, Ljava/lang/System;->clearProperty(Ljava/lang/String;)Ljava/lang/String;

    const-string v0, "socksProxyHost"

    .line 424
    invoke-static {v0}, Ljava/lang/System;->clearProperty(Ljava/lang/String;)Ljava/lang/String;

    const-string v0, "socksProxyPort"

    .line 425
    invoke-static {v0}, Ljava/lang/System;->clearProperty(Ljava/lang/String;)Ljava/lang/String;

    const-string v0, "http.nonProxyHosts"

    .line 426
    invoke-static {v0}, Ljava/lang/System;->clearProperty(Ljava/lang/String;)Ljava/lang/String;

    return-void
.end method

.method private createMailbox()Lcom/coretools/magnet/cred/SeedrRegistrar$Mailbox;
    .locals 18
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v0, p0

    const/4 v1, 0x0

    move v2, v1

    :goto_0
    const-wide/16 v3, 0x7d0

    const/4 v5, 0x6

    const-string v6, ""

    const/4 v7, 0x0

    if-ge v2, v5, :cond_3

    .line 327
    :try_start_0
    new-instance v8, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;

    invoke-direct {v8, v7}, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/SeedrRegistrar$1;)V

    const-string v9, "https://api.mail.tm/domains"

    invoke-static {v8, v9, v7}, Lcom/coretools/magnet/cred/SeedrRegistrar;->get(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object v8

    if-nez v8, :cond_0

    move-object v8, v7

    goto :goto_1

    .line 328
    :cond_0
    invoke-virtual {v8}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v8

    :goto_1
    if-nez v8, :cond_1

    move-object v8, v7

    goto :goto_2

    :cond_1
    const-string v9, "hydra:member"

    .line 329
    invoke-virtual {v8, v9}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v8

    :goto_2
    if-eqz v8, :cond_2

    .line 330
    invoke-virtual {v8}, Lorg/json/JSONArray;->length()I

    move-result v9

    if-lez v9, :cond_2

    .line 331
    invoke-virtual {v8, v1}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v8

    const-string v9, "domain"

    invoke-virtual {v8, v9, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 332
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v9
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-lez v9, :cond_2

    goto :goto_3

    .line 336
    :catchall_0
    :cond_2
    invoke-static {v3, v4}, Lcom/coretools/magnet/cred/SeedrRegistrar;->sleep(J)V

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_3
    const-string v8, "euploading.com"

    .line 339
    :goto_3
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v9, "reg"

    invoke-direct {v2, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v9, 0x8

    invoke-direct {v0, v9}, Lcom/coretools/magnet/cred/SeedrRegistrar;->randomDigits(I)Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v2, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v9, "@"

    invoke-virtual {v2, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 340
    new-instance v8, Ljava/lang/StringBuilder;

    const-string v9, "Aa1"

    invoke-direct {v8, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v9, 0x9

    invoke-direct {v0, v9}, Lcom/coretools/magnet/cred/SeedrRegistrar;->randomAlnum(I)Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v9, "!"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    move v9, v1

    :goto_4
    const-string v11, "password"

    const-string v13, "address"

    const/4 v14, 0x4

    const-string v15, "application/json"

    const-string v3, "Content-Type"

    const/4 v4, 0x1

    if-ge v9, v5, :cond_6

    .line 346
    :try_start_1
    new-instance v5, Ljava/util/LinkedHashMap;

    invoke-direct {v5}, Ljava/util/LinkedHashMap;-><init>()V

    .line 347
    invoke-interface {v5, v3, v15}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 348
    new-instance v10, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;

    invoke-direct {v10, v7}, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/SeedrRegistrar$1;)V

    const-string v7, "https://api.mail.tm/accounts"

    new-array v12, v14, [Ljava/lang/String;

    aput-object v13, v12, v1

    aput-object v2, v12, v4

    const/16 v17, 0x2

    aput-object v11, v12, v17

    const/16 v16, 0x3

    aput-object v8, v12, v16

    .line 349
    invoke-static {v12}, Lcom/coretools/magnet/cred/SeedrRegistrar;->json([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    .line 348
    invoke-static {v10, v7, v5, v12}, Lcom/coretools/magnet/cred/SeedrRegistrar;->postJson(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object v5

    if-eqz v5, :cond_5

    .line 350
    iget v7, v5, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->code:I

    const/16 v10, 0xc8

    if-eq v7, v10, :cond_4

    iget v5, v5, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->code:I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    const/16 v7, 0xc9

    if-ne v5, v7, :cond_5

    :cond_4
    move v5, v4

    goto :goto_5

    :catchall_1
    :cond_5
    const-wide/16 v3, 0x7d0

    .line 353
    invoke-static {v3, v4}, Lcom/coretools/magnet/cred/SeedrRegistrar;->sleep(J)V

    add-int/lit8 v9, v9, 0x1

    const-wide/16 v3, 0x7d0

    const/4 v5, 0x6

    const/4 v7, 0x0

    goto :goto_4

    :cond_6
    move v5, v1

    :goto_5
    if-eqz v5, :cond_c

    move v5, v1

    :goto_6
    const/4 v7, 0x6

    if-ge v5, v7, :cond_a

    .line 361
    :try_start_2
    new-instance v9, Ljava/util/LinkedHashMap;

    invoke-direct {v9}, Ljava/util/LinkedHashMap;-><init>()V

    .line 362
    invoke-interface {v9, v3, v15}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 363
    new-instance v10, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;

    const/4 v12, 0x0

    invoke-direct {v10, v12}, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/SeedrRegistrar$1;)V

    const-string v7, "https://api.mail.tm/token"

    new-array v12, v14, [Ljava/lang/String;

    aput-object v13, v12, v1

    aput-object v2, v12, v4
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_3

    const/16 v17, 0x2

    :try_start_3
    aput-object v11, v12, v17
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    const/16 v16, 0x3

    :try_start_4
    aput-object v8, v12, v16

    .line 364
    invoke-static {v12}, Lcom/coretools/magnet/cred/SeedrRegistrar;->json([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    .line 363
    invoke-static {v10, v7, v9, v12}, Lcom/coretools/magnet/cred/SeedrRegistrar;->postJson(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object v7

    if-nez v7, :cond_7

    :goto_7
    move-object v7, v6

    goto :goto_8

    .line 365
    :cond_7
    invoke-virtual {v7}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v9

    if-nez v9, :cond_8

    goto :goto_7

    :cond_8
    invoke-virtual {v7}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v7

    const-string v9, "token"

    invoke-virtual {v7, v9, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 366
    :goto_8
    invoke-virtual {v7}, Ljava/lang/String;->length()I

    move-result v9
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_4

    if-lez v9, :cond_9

    move-object v6, v7

    goto :goto_a

    :catchall_2
    const/16 v16, 0x3

    goto :goto_9

    :catchall_3
    const/16 v16, 0x3

    const/16 v17, 0x2

    :catchall_4
    :cond_9
    :goto_9
    const-wide/16 v9, 0x7d0

    .line 369
    invoke-static {v9, v10}, Lcom/coretools/magnet/cred/SeedrRegistrar;->sleep(J)V

    add-int/lit8 v5, v5, 0x1

    goto :goto_6

    .line 371
    :cond_a
    :goto_a
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v1

    if-eqz v1, :cond_b

    .line 372
    new-instance v1, Lcom/coretools/magnet/cred/SeedrRegistrar$Mailbox;

    invoke-direct {v1, v2, v8, v6}, Lcom/coretools/magnet/cred/SeedrRegistrar$Mailbox;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-object v1

    .line 371
    :cond_b
    new-instance v1, Ljava/lang/Exception;

    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "mail.tm token \u5931\u8d25 "

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1

    .line 355
    :cond_c
    new-instance v1, Ljava/lang/Exception;

    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "mail.tm \u5efa\u53f7\u5931\u8d25 "

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1
.end method

.method private extractActivateToken(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const/4 v0, 0x0

    if-nez p1, :cond_0

    return-object v0

    .line 292
    :cond_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/SeedrRegistrar;->matchActivateToken(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_1

    return-object v1

    :cond_1
    :try_start_0
    const-string v1, "UTF-8"

    .line 295
    invoke-static {p1, v1}, Ljava/net/URLDecoder;->decode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/SeedrRegistrar;->matchActivateToken(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p1

    :catchall_0
    return-object v0
.end method

.method private static get(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/coretools/magnet/cred/SeedrRegistrar$Session;",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "GET"

    const/4 v1, 0x0

    .line 501
    invoke-static {p0, v0, p1, v1, p2}, Lcom/coretools/magnet/cred/SeedrRegistrar;->request(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object p0

    return-object p0
.end method

.method private getTurnstileToken()Ljava/lang/String;
    .locals 8

    .line 154
    new-instance v0, Lcom/coretools/magnet/cred/WebRegistrarHost;

    iget-object v1, p0, Lcom/coretools/magnet/cred/SeedrRegistrar;->ctx:Landroid/content/Context;

    invoke-direct {v0, v1}, Lcom/coretools/magnet/cred/WebRegistrarHost;-><init>(Landroid/content/Context;)V

    :try_start_0
    const-string v1, "https://www.seedr.cc/auth/pages/signup"

    .line 156
    invoke-virtual {v0, v1}, Lcom/coretools/magnet/cred/WebRegistrarHost;->loadUrl(Ljava/lang/String;)Z

    const/4 v1, 0x0

    move v2, v1

    :goto_0
    const-wide/16 v3, 0x7d0

    const/16 v5, 0xf

    if-ge v2, v5, :cond_1

    const-string v6, "typeof window.turnstile"

    .line 161
    invoke-virtual {v0, v6}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsEval(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    const-string v7, "object"

    .line 162
    invoke-virtual {v7, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_0

    const/4 v2, 0x1

    goto :goto_1

    .line 166
    :cond_0
    invoke-static {v3, v4}, Lcom/coretools/magnet/cred/SeedrRegistrar;->sleep(J)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_1
    move v2, v1

    :goto_1
    const-string v6, ""

    if-nez v2, :cond_2

    .line 190
    invoke-virtual {v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->destroy()V

    return-object v6

    :cond_2
    :try_start_1
    const-string v2, "(function(){var d=document.createElement(\'div\');d.id=\'myTS\';d.setAttribute(\'data-sitekey\',\'0x4AAAAAAA_AMaPbAL-aEd6c\');document.body.appendChild(d);window.__TS_TOKEN__=\'\';window.turnstile.render(\'#myTS\',{sitekey:\'0x4AAAAAAA_AMaPbAL-aEd6c\',callback:function(t){window.__TS_TOKEN__=t;}});return \'ok\';})()"

    .line 179
    invoke-virtual {v0, v2}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsEval(Ljava/lang/String;)Ljava/lang/String;

    move-object v2, v6

    :goto_2
    if-ge v1, v5, :cond_4

    .line 184
    invoke-static {v3, v4}, Lcom/coretools/magnet/cred/SeedrRegistrar;->sleep(J)V

    const-string v2, "window.__TS_TOKEN__ || \'\'"

    .line 185
    invoke-virtual {v0, v2}, Lcom/coretools/magnet/cred/WebRegistrarHost;->jsEval(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_3

    .line 186
    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v7
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-lez v7, :cond_3

    goto :goto_3

    :cond_3
    add-int/lit8 v1, v1, 0x1

    goto :goto_2

    :cond_4
    :goto_3
    if-nez v2, :cond_5

    goto :goto_4

    :cond_5
    move-object v6, v2

    .line 190
    :goto_4
    invoke-virtual {v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->destroy()V

    return-object v6

    :catchall_0
    move-exception v1

    invoke-virtual {v0}, Lcom/coretools/magnet/cred/WebRegistrarHost;->destroy()V

    .line 191
    throw v1
.end method

.method private static isSuccess(Lorg/json/JSONObject;)Z
    .locals 7

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return v0

    :cond_0
    const-string v1, "success"

    .line 407
    invoke-virtual {p0, v1}, Lorg/json/JSONObject;->opt(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    if-nez p0, :cond_1

    return v0

    .line 409
    :cond_1
    instance-of v1, p0, Ljava/lang/Boolean;

    if-eqz v1, :cond_2

    check-cast p0, Ljava/lang/Boolean;

    invoke-virtual {p0}, Ljava/lang/Boolean;->booleanValue()Z

    move-result p0

    return p0

    .line 410
    :cond_2
    instance-of v1, p0, Ljava/lang/Number;

    const/4 v2, 0x1

    if-eqz v1, :cond_4

    check-cast p0, Ljava/lang/Number;

    invoke-virtual {p0}, Ljava/lang/Number;->doubleValue()D

    move-result-wide v3

    const-wide/16 v5, 0x0

    cmpl-double p0, v3, v5

    if-eqz p0, :cond_3

    move v0, v2

    :cond_3
    return v0

    .line 411
    :cond_4
    invoke-static {p0}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    const-string v1, "true"

    .line 412
    invoke-virtual {v1, p0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_5

    const-string v1, "1"

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_6

    :cond_5
    move v0, v2

    :cond_6
    return v0
.end method

.method private static varargs json([Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    .line 394
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const/4 v1, 0x0

    :goto_0
    add-int/lit8 v2, v1, 0x1

    .line 395
    array-length v3, p0

    if-ge v2, v3, :cond_0

    .line 397
    :try_start_0
    aget-object v3, p0, v1

    aget-object v2, p0, v2

    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    add-int/lit8 v1, v1, 0x2

    goto :goto_0

    .line 401
    :cond_0
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private matchActivateToken(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 302
    sget-object v0, Lcom/coretools/magnet/cred/SeedrRegistrar;->ACTIVATE_TOKEN_RE:Ljava/util/regex/Pattern;

    invoke-virtual {v0, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p1

    .line 303
    invoke-virtual {p1}, Ljava/util/regex/Matcher;->find()Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    return-object p1
.end method

.method private static postJson(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/coretools/magnet/cred/SeedrRegistrar$Session;",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Ljava/lang/String;",
            ")",
            "Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "POST"

    .line 506
    invoke-static {p0, v0, p1, p3, p2}, Lcom/coretools/magnet/cred/SeedrRegistrar;->request(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object p0

    return-object p0
.end method

.method private randomAlnum(I)Ljava/lang/String;
    .locals 4

    .line 430
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, p1}, Ljava/lang/StringBuilder;-><init>(I)V

    const/4 v1, 0x0

    :goto_0
    if-ge v1, p1, :cond_0

    .line 431
    iget-object v2, p0, Lcom/coretools/magnet/cred/SeedrRegistrar;->rnd:Ljava/security/SecureRandom;

    const/16 v3, 0x3e

    invoke-virtual {v2, v3}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v2

    const-string v3, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

    invoke-virtual {v3, v2}, Ljava/lang/String;->charAt(I)C

    move-result v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 432
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private randomDigits(I)Ljava/lang/String;
    .locals 4

    .line 436
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, p1}, Ljava/lang/StringBuilder;-><init>(I)V

    const/4 v1, 0x0

    :goto_0
    if-ge v1, p1, :cond_0

    .line 437
    iget-object v2, p0, Lcom/coretools/magnet/cred/SeedrRegistrar;->rnd:Ljava/security/SecureRandom;

    const/16 v3, 0xa

    invoke-virtual {v2, v3}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v2

    const-string v3, "0123456789"

    invoke-virtual {v3, v2}, Ljava/lang/String;->charAt(I)C

    move-result v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 438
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

    .line 572
    :cond_0
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v1, 0x2000

    new-array v1, v1, [B

    .line 575
    :goto_0
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    if-eq v2, v3, :cond_1

    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 576
    :cond_1
    new-instance p0, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v0

    sget-object v1, Lcom/coretools/magnet/cred/SeedrRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {p0, v0, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    return-object p0
.end method

.method private registerSeedr(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 199
    new-instance v0, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/SeedrRegistrar$1;)V

    .line 200
    invoke-static {}, Lcom/coretools/magnet/cred/SeedrRegistrar;->signupHeaders()Ljava/util/Map;

    move-result-object v2

    const-string v3, "https://www.seedr.cc/auth/pages/signup"

    .line 203
    invoke-static {v0, v3, v2}, Lcom/coretools/magnet/cred/SeedrRegistrar;->get(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    const-string v3, "https://www.seedr.cc/api/v0.1/auth/ptok"

    .line 206
    invoke-static {v0, v3, v2}, Lcom/coretools/magnet/cred/SeedrRegistrar;->get(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object v3

    const-string v4, ""

    if-eqz v3, :cond_0

    .line 208
    invoke-virtual {v3}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v5

    if-eqz v5, :cond_0

    invoke-virtual {v3}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v5

    const-string v6, "sbvt"

    invoke-virtual {v5, v6, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    goto :goto_0

    :cond_0
    move-object v5, v4

    .line 209
    :goto_0
    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v6

    const-string v7, "network"

    if-nez v6, :cond_2

    .line 210
    new-instance p1, Ljava/lang/Exception;

    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "\u83b7\u53d6 sbvt \u5931\u8d25 "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v3, :cond_1

    goto :goto_1

    :cond_1
    iget-object v7, v3, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->body:Ljava/lang/String;

    :goto_1
    invoke-virtual {p2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1

    .line 214
    :cond_2
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "username"

    .line 215
    invoke-virtual {v3, v6, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "password"

    .line 216
    invoke-virtual {v3, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "optin"

    const-string p2, "1"

    .line 217
    invoke-virtual {v3, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "accept_terms"

    const-string p2, "on"

    .line 218
    invoke-virtual {v3, p1, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "seedr_sbvt"

    .line 219
    invoke-virtual {v3, p1, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "cf-turnstile-response"

    .line 220
    invoke-virtual {v3, p1, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string p1, "https://www.seedr.cc/api/v0.1/auth/create/verify"

    .line 221
    invoke-virtual {v3}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {v0, p1, v2, p2}, Lcom/coretools/magnet/cred/SeedrRegistrar;->postJson(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object p1

    if-nez p1, :cond_3

    move-object p2, v1

    goto :goto_2

    .line 222
    :cond_3
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p2

    :goto_2
    invoke-static {p2}, Lcom/coretools/magnet/cred/SeedrRegistrar;->isSuccess(Lorg/json/JSONObject;)Z

    move-result p2

    const-string p3, " "

    if-nez p2, :cond_5

    .line 223
    new-instance p2, Ljava/lang/Exception;

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "create/verify \u5931\u8d25 "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p1, :cond_4

    goto :goto_3

    :cond_4
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget v2, p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->code:I

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object p1, p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    :goto_3
    invoke-virtual {v0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2

    .line 227
    :cond_5
    new-instance p1, Lorg/json/JSONObject;

    invoke-direct {p1}, Lorg/json/JSONObject;-><init>()V

    const-string p2, "try_login"

    const/4 v3, 0x1

    .line 228
    invoke-virtual {p1, p2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    const-string p2, "https://www.seedr.cc/api/v0.1/auth/create"

    .line 229
    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p2, v2, p1}, Lcom/coretools/magnet/cred/SeedrRegistrar;->postJson(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object p1

    if-nez p1, :cond_6

    goto :goto_4

    .line 230
    :cond_6
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v1

    .line 231
    :goto_4
    invoke-static {v1}, Lcom/coretools/magnet/cred/SeedrRegistrar;->isSuccess(Lorg/json/JSONObject;)Z

    move-result p2

    if-nez p2, :cond_8

    .line 232
    new-instance p2, Ljava/lang/Exception;

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "create \u5931\u8d25 "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez p1, :cond_7

    goto :goto_5

    :cond_7
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget v2, p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->code:I

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object p1, p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    :goto_5
    invoke-virtual {v0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p2

    :cond_8
    const-string p1, "user_id"

    .line 234
    invoke-virtual {v1, p1, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 235
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result p3

    if-nez p3, :cond_9

    const-wide/16 p2, 0x0

    invoke-virtual {v1, p1, p2, p3}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide p1

    invoke-static {p1, p2}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object p2

    :cond_9
    return-object p2
.end method

.method private static request(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;
    .locals 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/coretools/magnet/cred/SeedrRegistrar$Session;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const-string v0, "Content-Type"

    const/4 v1, 0x0

    move v2, v1

    .line 518
    :goto_0
    new-instance v3, Ljava/net/URL;

    invoke-direct {v3, p2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    sget-object v4, Ljava/net/Proxy;->NO_PROXY:Ljava/net/Proxy;

    invoke-virtual {v3, v4}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object v3

    check-cast v3, Ljava/net/HttpURLConnection;

    .line 520
    :try_start_0
    invoke-virtual {v3, p1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 521
    invoke-virtual {v3, v1}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const/16 v4, 0x4e20

    .line 522
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v4, 0x7530

    .line 523
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 524
    invoke-virtual {v3, v1}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    const-string v4, "User-Agent"

    const-string v5, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

    .line 525
    invoke-virtual {v3, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v4, "Accept"

    const-string v5, "*/*"

    .line 526
    invoke-virtual {v3, v4, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    if-eqz p4, :cond_0

    .line 528
    invoke-interface {p4}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v4

    invoke-interface {v4}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v4

    :goto_1
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-eqz v5, :cond_0

    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/util/Map$Entry;

    .line 529
    invoke-interface {v5}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/String;

    invoke-interface {v5}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    invoke-virtual {v3, v6, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    goto :goto_1

    .line 532
    :cond_0
    invoke-virtual {p0}, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;->cookieHeader()Ljava/lang/String;

    move-result-object v4

    .line 533
    invoke-virtual {v4}, Ljava/lang/String;->length()I

    move-result v5

    if-lez v5, :cond_1

    const-string v5, "Cookie"

    invoke-virtual {v3, v5, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    :cond_1
    const/4 v4, 0x1

    if-eqz p3, :cond_3

    .line 536
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    .line 537
    invoke-virtual {v3, v0}, Ljava/net/HttpURLConnection;->getRequestProperty(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    if-nez v5, :cond_2

    const-string v5, "application/json"

    .line 538
    invoke-virtual {v3, v0, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 540
    :cond_2
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v5

    .line 541
    sget-object v6, Lcom/coretools/magnet/cred/SeedrRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p3, v6}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/io/OutputStream;->write([B)V

    .line 542
    invoke-virtual {v5}, Ljava/io/OutputStream;->flush()V

    .line 543
    invoke-virtual {v5}, Ljava/io/OutputStream;->close()V

    .line 546
    :cond_3
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v5

    .line 547
    invoke-virtual {p0, v3}, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;->collect(Ljava/net/HttpURLConnection;)V

    const/16 v6, 0x12f

    const/16 v7, 0x12e

    const/16 v8, 0x12d

    if-eq v5, v8, :cond_5

    if-eq v5, v7, :cond_5

    if-eq v5, v6, :cond_5

    const/16 v9, 0x133

    if-eq v5, v9, :cond_5

    const/16 v9, 0x134

    if-ne v5, v9, :cond_4

    goto :goto_2

    :cond_4
    move v4, v1

    :cond_5
    :goto_2
    if-eqz v4, :cond_a

    const/4 v4, 0x5

    if-lt v2, v4, :cond_6

    goto :goto_3

    :cond_6
    const-string v4, "Location"

    .line 556
    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    if-nez v4, :cond_7

    .line 557
    new-instance p0, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    const-string p1, ""

    invoke-direct {p0, v5, p1}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;-><init>(ILjava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 565
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V

    return-object p0

    .line 558
    :cond_7
    :try_start_1
    new-instance v9, Ljava/net/URL;

    new-instance v10, Ljava/net/URL;

    invoke-direct {v10, p2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-direct {v9, v10, v4}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    invoke-virtual {v9}, Ljava/net/URL;->toString()Ljava/lang/String;

    move-result-object p2

    if-eq v5, v8, :cond_8

    if-eq v5, v7, :cond_8

    if-ne v5, v6, :cond_9

    :cond_8
    const-string p1, "GET"
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    const/4 p3, 0x0

    :cond_9
    add-int/lit8 v2, v2, 0x1

    .line 565
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V

    goto/16 :goto_0

    :cond_a
    :goto_3
    const/16 p0, 0xc8

    if-lt v5, p0, :cond_b

    const/16 p0, 0x190

    if-ge v5, p0, :cond_b

    .line 552
    :try_start_2
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p0

    goto :goto_4

    :cond_b
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object p0

    .line 553
    :goto_4
    new-instance p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    invoke-static {p0}, Lcom/coretools/magnet/cred/SeedrRegistrar;->read(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object p0

    invoke-direct {p1, v5, p0}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;-><init>(ILjava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 565
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V

    return-object p1

    :catchall_0
    move-exception p0

    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 566
    throw p0
.end method

.method private static signupHeaders()Ljava/util/Map;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 380
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v1, "Origin"

    const-string v2, "https://www.seedr.cc"

    .line 381
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Referer"

    const-string v2, "https://www.seedr.cc/auth/pages/signup"

    .line 382
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object v0
.end method

.method private static sleep(J)V
    .locals 0

    .line 443
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 445
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    :goto_0
    return-void
.end method

.method private tryReadActivateToken(Ljava/lang/String;)Ljava/lang/String;
    .locals 14

    const-string v0, "\n"

    const-string v1, "html"

    const-string v2, "text"

    const-string v3, ""

    const-string v4, "Bearer "

    const/4 v5, 0x0

    .line 260
    :try_start_0
    new-instance v6, Ljava/util/LinkedHashMap;

    invoke-direct {v6}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v7, "Authorization"

    .line 261
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v8, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {v6, v7, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 262
    new-instance p1, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;

    invoke-direct {p1, v5}, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/SeedrRegistrar$1;)V

    const-string v4, "https://api.mail.tm/messages"

    invoke-static {p1, v4, v6}, Lcom/coretools/magnet/cred/SeedrRegistrar;->get(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object p1

    if-nez p1, :cond_0

    move-object p1, v5

    goto :goto_0

    .line 263
    :cond_0
    invoke-virtual {p1}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object p1

    :goto_0
    if-nez p1, :cond_1

    move-object p1, v5

    goto :goto_1

    :cond_1
    const-string v4, "hydra:member"

    .line 264
    invoke-virtual {p1, v4}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p1

    :goto_1
    if-nez p1, :cond_2

    return-object v5

    :cond_2
    const/4 v4, 0x0

    .line 266
    :goto_2
    invoke-virtual {p1}, Lorg/json/JSONArray;->length()I

    move-result v7

    if-ge v4, v7, :cond_7

    .line 267
    invoke-virtual {p1, v4}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v7

    if-nez v7, :cond_3

    goto :goto_4

    :cond_3
    const-string v8, "id"

    .line 269
    invoke-virtual {v7, v8, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 270
    invoke-virtual {v7, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    .line 271
    invoke-virtual {v7, v1, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    const-string v11, "intro"

    .line 272
    invoke-virtual {v7, v11, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 273
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v11

    if-lez v11, :cond_5

    .line 274
    new-instance v11, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;

    invoke-direct {v11, v5}, Lcom/coretools/magnet/cred/SeedrRegistrar$Session;-><init>(Lcom/coretools/magnet/cred/SeedrRegistrar$1;)V

    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    const-string v13, "https://api.mail.tm/messages/"

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-static {v11, v8, v6}, Lcom/coretools/magnet/cred/SeedrRegistrar;->get(Lcom/coretools/magnet/cred/SeedrRegistrar$Session;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;

    move-result-object v8

    if-nez v8, :cond_4

    move-object v8, v5

    goto :goto_3

    .line 275
    :cond_4
    invoke-virtual {v8}, Lcom/coretools/magnet/cred/SeedrRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v8

    :goto_3
    if-eqz v8, :cond_5

    .line 277
    invoke-virtual {v8, v2, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    .line 278
    invoke-virtual {v8, v1, v10}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 282
    :cond_5
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-direct {p0, v7}, Lcom/coretools/magnet/cred/SeedrRegistrar;->extractActivateToken(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v7, :cond_6

    return-object v7

    :cond_6
    :goto_4
    add-int/lit8 v4, v4, 0x1

    goto :goto_2

    :catchall_0
    :cond_7
    return-object v5
.end method


# virtual methods
.method public line()Ljava/lang/String;
    .locals 1

    const-string v0, "seedr"

    return-object v0
.end method

.method public register()Ljava/util/Map;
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

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 115
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    if-eq v0, v1, :cond_2

    .line 120
    invoke-static {}, Lcom/coretools/magnet/cred/SeedrRegistrar;->clearGlobalProxy()V

    .line 123
    invoke-direct {p0}, Lcom/coretools/magnet/cred/SeedrRegistrar;->createMailbox()Lcom/coretools/magnet/cred/SeedrRegistrar$Mailbox;

    move-result-object v0

    .line 124
    iget-object v1, v0, Lcom/coretools/magnet/cred/SeedrRegistrar$Mailbox;->address:Ljava/lang/String;

    .line 125
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "Seedr"

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v3, 0xc

    invoke-direct {p0, v3}, Lcom/coretools/magnet/cred/SeedrRegistrar;->randomAlnum(I)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, "@2026"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 128
    invoke-direct {p0}, Lcom/coretools/magnet/cred/SeedrRegistrar;->getTurnstileToken()Ljava/lang/String;

    move-result-object v3

    if-eqz v3, :cond_1

    .line 129
    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v4

    if-eqz v4, :cond_1

    .line 134
    invoke-direct {p0, v1, v2, v3}, Lcom/coretools/magnet/cred/SeedrRegistrar;->registerSeedr(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    if-eqz v3, :cond_0

    .line 135
    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v4

    if-eqz v4, :cond_0

    .line 140
    invoke-direct {p0, v0}, Lcom/coretools/magnet/cred/SeedrRegistrar;->activateSeedr(Lcom/coretools/magnet/cred/SeedrRegistrar$Mailbox;)V

    .line 142
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v4, "email"

    .line 143
    invoke-interface {v0, v4, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "password"

    .line 144
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "uid"

    .line 145
    invoke-interface {v0, v1, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object v0

    .line 136
    :cond_0
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "Seedr \u6ce8\u518c\u672a\u8fd4\u56de user_id"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 130
    :cond_1
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "Turnstile token \u5931\u8d25\uff08\u9700\u771f\u5b9e IP\u3001\u5173 VPN/\u4ee3\u7406\uff09"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 116
    :cond_2
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "SeedrRegistrar.register() \u5fc5\u987b\u5728\u540e\u53f0\u7ebf\u7a0b\u8c03\u7528"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method
