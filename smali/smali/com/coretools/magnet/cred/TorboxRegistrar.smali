.class public Lcom/coretools/magnet/cred/TorboxRegistrar;
.super Ljava/lang/Object;
.source "TorboxRegistrar.java"

# interfaces
.implements Lcom/coretools/magnet/cred/AccountRegistrar;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;,
        Lcom/coretools/magnet/cred/TorboxRegistrar$Mailbox;
    }
.end annotation


# static fields
.field private static final ALNUM:Ljava/lang/String; = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

.field private static final API:Ljava/lang/String; = "https://api.torbox.app/v1/api"

.field private static final AUTH:Ljava/lang/String; = "https://db.torbox.app/auth/v1"

.field private static final CONNECT_TIMEOUT_MS:I = 0x3a98

.field private static final DIGITS:Ljava/lang/String; = "0123456789"

.field private static final FALLBACK_SUPABASE_KEY:Ljava/lang/String; = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJlanhmeXRrbm5rb2VndHRldXpzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MjkxMjgzMzAsImV4cCI6MjA0NDcwNDMzMH0.vIQWcZuN6Nx3DnkmsWLK25J8BM3TTA_8Tb4GoK99MqM"

.field private static final MAILTM:Ljava/lang/String; = "https://api.mail.tm"

.field private static final MAIL_POLL_INTERVAL_MS:J = 0x1388L

.field private static final MAIL_POLL_TRIES:I = 0x14

.field private static final READ_TIMEOUT_MS:I = 0x7530

.field private static final TOKEN_RE:Ljava/util/regex/Pattern;

.field private static final USER_AGENT:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

.field private static final UTF8:Ljava/nio/charset/Charset;


# instance fields
.field private final ctx:Landroid/content/Context;

.field private final proxy:Ljava/net/Proxy;

.field private final rnd:Ljava/security/SecureRandom;

.field private final supabaseKeyOverride:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const-string v0, "UTF-8"

    .line 52
    invoke-static {v0}, Ljava/nio/charset/Charset;->forName(Ljava/lang/String;)Ljava/nio/charset/Charset;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/TorboxRegistrar;->UTF8:Ljava/nio/charset/Charset;

    const-string v0, "token=([0-9a-f\\-]{20,})"

    .line 63
    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/cred/TorboxRegistrar;->TOKEN_RE:Ljava/util/regex/Pattern;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 84
    invoke-direct {p0, v0, v0, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    const/4 v0, 0x0

    .line 92
    invoke-direct {p0, p1, v0, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Ljava/net/Proxy;)V
    .locals 1

    const/4 v0, 0x0

    .line 96
    invoke-direct {p0, p1, p2, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Ljava/net/Proxy;Ljava/lang/String;)V
    .locals 1

    .line 99
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 79
    new-instance v0, Ljava/security/SecureRandom;

    invoke-direct {v0}, Ljava/security/SecureRandom;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->rnd:Ljava/security/SecureRandom;

    .line 100
    iput-object p1, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->ctx:Landroid/content/Context;

    .line 101
    iput-object p2, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->proxy:Ljava/net/Proxy;

    .line 102
    iput-object p3, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->supabaseKeyOverride:Ljava/lang/String;

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 1

    const/4 v0, 0x0

    .line 88
    invoke-direct {p0, v0, p1, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;Ljava/lang/String;)V

    return-void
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

    .line 395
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

    .line 396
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

.method private bearerHeaders(Ljava/lang/String;)Ljava/util/Map;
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

    .line 345
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    .line 346
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "Bearer "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v1, "Authorization"

    invoke-interface {v0, v1, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "Accept"

    const-string v1, "application/json"

    .line 347
    invoke-interface {v0, p1, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object v0
.end method

.method private bearerJsonHeaders(Ljava/lang/String;)Ljava/util/Map;
    .locals 2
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

    .line 352
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->bearerHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object p1

    const-string v0, "Content-Type"

    const-string v1, "application/json"

    .line 353
    invoke-interface {p1, v0, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object p1
.end method

.method private bodyRequest(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;
    .locals 2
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
            "Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;"
        }
    .end annotation

    const/4 v0, 0x0

    .line 427
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 428
    :try_start_1
    invoke-virtual {p1, p4}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/4 p4, 0x1

    .line 429
    invoke-virtual {p1, p4}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    const-string p4, "Content-Type"

    const-string v1, "application/json"

    .line 430
    invoke-virtual {p1, p4, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 431
    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->applyHeaders(Ljava/net/HttpURLConnection;Ljava/util/Map;)V

    .line 432
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 433
    :try_start_2
    sget-object p4, Lcom/coretools/magnet/cred/TorboxRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-virtual {p3, p4}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p3

    invoke-virtual {p2, p3}, Ljava/io/OutputStream;->write([B)V

    .line 434
    invoke-virtual {p2}, Ljava/io/OutputStream;->flush()V

    .line 435
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p3

    .line 436
    new-instance p4, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    invoke-static {p1, p3}, Lcom/coretools/magnet/cred/TorboxRegistrar;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object v1

    invoke-direct {p4, p3, v1}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;-><init>(ILjava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 440
    invoke-static {p2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->closeQuietly(Ljava/io/OutputStream;)V

    .line 441
    invoke-static {p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p4

    :catchall_0
    move-object p2, v0

    goto :goto_0

    :catchall_1
    move-object p1, v0

    move-object p2, p1

    .line 440
    :catchall_2
    :goto_0
    invoke-static {p2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->closeQuietly(Ljava/io/OutputStream;)V

    .line 441
    invoke-static {p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private static closeQuietly(Ljava/io/InputStream;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 463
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

    .line 467
    :try_start_0
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private createMailbox()Lcom/coretools/magnet/cred/TorboxRegistrar$Mailbox;
    .locals 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/4 v0, 0x0

    move v1, v0

    :goto_0
    const/16 v2, 0xc8

    const-wide/16 v3, 0x7d0

    const/4 v5, 0x6

    const/4 v6, 0x0

    const-string v7, "euploading.com"

    if-ge v1, v5, :cond_1

    const-string v8, "https://api.mail.tm/domains"

    .line 213
    invoke-direct {p0, v8, v6}, Lcom/coretools/magnet/cred/TorboxRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object v8

    if-eqz v8, :cond_0

    .line 215
    :try_start_0
    iget v9, v8, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    if-ne v9, v2, :cond_0

    invoke-virtual {v8}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v9

    if-eqz v9, :cond_0

    .line 216
    invoke-virtual {v8}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v8

    const-string v9, "hydra:member"

    invoke-virtual {v8, v9}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v8

    if-eqz v8, :cond_0

    .line 217
    invoke-virtual {v8}, Lorg/json/JSONArray;->length()I

    move-result v9

    if-lez v9, :cond_0

    .line 218
    invoke-virtual {v8, v0}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v8

    const-string v9, "domain"

    invoke-virtual {v8, v9, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    .line 223
    :catchall_0
    :cond_0
    invoke-static {v3, v4}, Lcom/coretools/magnet/cred/TorboxRegistrar;->sleepQuiet(J)V

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 226
    :cond_1
    :goto_1
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v8, "reg"

    invoke-direct {v1, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v8, 0x8

    invoke-direct {p0, v8}, Lcom/coretools/magnet/cred/TorboxRegistrar;->randomDigits(I)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v1, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v8, "@"

    invoke-virtual {v1, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 227
    new-instance v7, Ljava/lang/StringBuilder;

    const-string v8, "Aa1"

    invoke-direct {v7, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v8, 0x9

    invoke-direct {p0, v8}, Lcom/coretools/magnet/cred/TorboxRegistrar;->randomAlnum(I)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v8, "!"

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    move v8, v0

    :goto_2
    const-string v9, "password"

    const-string v10, "address"

    if-ge v8, v5, :cond_3

    .line 231
    filled-new-array {v10, v1, v9, v7}, [Ljava/lang/String;

    move-result-object v11

    .line 232
    invoke-static {v11}, Lcom/coretools/magnet/cred/TorboxRegistrar;->json([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    const-string v12, "https://api.mail.tm/accounts"

    .line 231
    invoke-direct {p0, v12, v6, v11}, Lcom/coretools/magnet/cred/TorboxRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object v11

    if-eqz v11, :cond_2

    .line 233
    iget v12, v11, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    if-eq v12, v2, :cond_3

    iget v11, v11, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    const/16 v12, 0xc9

    if-ne v11, v12, :cond_2

    goto :goto_3

    .line 234
    :cond_2
    invoke-static {v3, v4}, Lcom/coretools/magnet/cred/TorboxRegistrar;->sleepQuiet(J)V

    add-int/lit8 v8, v8, 0x1

    goto :goto_2

    :cond_3
    :goto_3
    if-ge v0, v5, :cond_5

    .line 240
    filled-new-array {v10, v1, v9, v7}, [Ljava/lang/String;

    move-result-object v8

    .line 241
    invoke-static {v8}, Lcom/coretools/magnet/cred/TorboxRegistrar;->json([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    const-string v11, "https://api.mail.tm/token"

    .line 240
    invoke-direct {p0, v11, v6, v8}, Lcom/coretools/magnet/cred/TorboxRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object v8

    if-eqz v8, :cond_4

    .line 243
    :try_start_1
    iget v11, v8, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    if-ne v11, v2, :cond_4

    invoke-virtual {v8}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v11

    if-eqz v11, :cond_4

    .line 244
    invoke-virtual {v8}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v8

    const-string v11, "token"

    const-string v12, ""

    invoke-virtual {v8, v11, v12}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 245
    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v11
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    if-lez v11, :cond_4

    move-object v6, v8

    goto :goto_4

    .line 248
    :catchall_1
    :cond_4
    invoke-static {v3, v4}, Lcom/coretools/magnet/cred/TorboxRegistrar;->sleepQuiet(J)V

    add-int/lit8 v0, v0, 0x1

    goto :goto_3

    :cond_5
    :goto_4
    if-eqz v6, :cond_6

    .line 252
    new-instance v0, Lcom/coretools/magnet/cred/TorboxRegistrar$Mailbox;

    invoke-direct {v0, v1, v7, v6}, Lcom/coretools/magnet/cred/TorboxRegistrar$Mailbox;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-object v0

    .line 250
    :cond_6
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "mail.tm token \u5931\u8d25"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private static disconnect(Ljava/net/HttpURLConnection;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 471
    :try_start_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private extractToken(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const/4 v0, 0x0

    if-nez p1, :cond_0

    return-object v0

    .line 305
    :cond_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->matchToken(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_1

    return-object v1

    :cond_1
    :try_start_0
    const-string v1, "UTF-8"

    .line 308
    invoke-static {p1, v1}, Ljava/net/URLDecoder;->decode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->matchToken(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p1

    :catchall_0
    return-object v0
.end method

.method private get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;"
        }
    .end annotation

    const/4 v0, 0x0

    .line 403
    :try_start_0
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :try_start_1
    const-string v1, "GET"

    .line 404
    invoke-virtual {p1, v1}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 405
    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->applyHeaders(Ljava/net/HttpURLConnection;Ljava/util/Map;)V

    .line 406
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result p2

    .line 407
    new-instance v1, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, p2, v2}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;-><init>(ILjava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 411
    invoke-static {p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v1

    :catchall_0
    move-object p1, v0

    :catchall_1
    invoke-static {p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object v0
.end method

.method private static varargs json([Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    .line 358
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const/4 v1, 0x0

    :goto_0
    add-int/lit8 v2, v1, 0x1

    .line 359
    array-length v3, p0

    if-ge v2, v3, :cond_0

    .line 360
    :try_start_0
    aget-object v3, p0, v1

    aget-object v2, p0, v2

    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    add-int/lit8 v1, v1, 0x2

    goto :goto_0

    .line 362
    :cond_0
    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private matchToken(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 315
    sget-object v0, Lcom/coretools/magnet/cred/TorboxRegistrar;->TOKEN_RE:Ljava/util/regex/Pattern;

    invoke-virtual {v0, p1}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object p1

    .line 316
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

.method private open(Ljava/lang/String;)Ljava/net/HttpURLConnection;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 383
    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 384
    iget-object p1, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->proxy:Ljava/net/Proxy;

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

    .line 385
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const/16 v0, 0x7530

    .line 386
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v0, 0x1

    .line 387
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const/4 v0, 0x0

    .line 388
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    const-string v0, "User-Agent"

    const-string v1, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

    .line 389
    invoke-virtual {p1, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    return-object p1
.end method

.method private postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;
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
            ")",
            "Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;"
        }
    .end annotation

    const-string v0, "POST"

    .line 416
    invoke-direct {p0, p1, p2, p3, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;->bodyRequest(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object p1

    return-object p1
.end method

.method private putJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;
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
            ")",
            "Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;"
        }
    .end annotation

    const-string v0, "PUT"

    .line 420
    invoke-direct {p0, p1, p2, p3, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;->bodyRequest(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object p1

    return-object p1
.end method

.method private randomAlnum(I)Ljava/lang/String;
    .locals 4

    .line 322
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, p1}, Ljava/lang/StringBuilder;-><init>(I)V

    const/4 v1, 0x0

    :goto_0
    if-ge v1, p1, :cond_0

    .line 323
    iget-object v2, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->rnd:Ljava/security/SecureRandom;

    const/16 v3, 0x3e

    invoke-virtual {v2, v3}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v2

    const-string v3, "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

    invoke-virtual {v3, v2}, Ljava/lang/String;->charAt(I)C

    move-result v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 324
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private randomDigits(I)Ljava/lang/String;
    .locals 4

    .line 328
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, p1}, Ljava/lang/StringBuilder;-><init>(I)V

    const/4 v1, 0x0

    :goto_0
    if-ge v1, p1, :cond_0

    .line 329
    iget-object v2, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->rnd:Ljava/security/SecureRandom;

    const/16 v3, 0xa

    invoke-virtual {v2, v3}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v2

    const-string v3, "0123456789"

    invoke-virtual {v3, v2}, Ljava/lang/String;->charAt(I)C

    move-result v2

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 330
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method private readAsset(Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    .line 180
    iget-object v0, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->ctx:Landroid/content/Context;

    const/4 v1, 0x0

    if-nez v0, :cond_0

    return-object v1

    .line 183
    :cond_0
    :try_start_0
    new-instance v0, Ljava/io/BufferedReader;

    new-instance v2, Ljava/io/InputStreamReader;

    iget-object v3, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->ctx:Landroid/content/Context;

    invoke-virtual {v3}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v3

    invoke-virtual {v3, p1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object p1

    const-string v3, "UTF-8"

    invoke-direct {v2, p1, v3}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V

    invoke-direct {v0, v2}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 184
    :try_start_1
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    .line 186
    :goto_0
    invoke-virtual {v0}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_1

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v2, 0xa

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    goto :goto_0

    .line 187
    :cond_1
    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 191
    :try_start_2
    invoke-virtual {v0}, Ljava/io/BufferedReader;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :catchall_0
    return-object p1

    :catchall_1
    move-object v0, v1

    :catchall_2
    if-eqz v0, :cond_2

    :try_start_3
    invoke-virtual {v0}, Ljava/io/BufferedReader;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_3

    :catchall_3
    :cond_2
    return-object v1
.end method

.method private static readBody(Ljava/net/HttpURLConnection;I)Ljava/lang/String;
    .locals 4

    const/16 v0, 0x190

    const-string v1, ""

    const/4 v2, 0x0

    if-lt p1, v0, :cond_0

    .line 448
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

    .line 458
    invoke-static {v2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1

    .line 450
    :cond_1
    :try_start_1
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 p1, 0x2000

    new-array p1, p1, [B

    .line 453
    :goto_1
    invoke-virtual {v2, p1}, Ljava/io/InputStream;->read([B)I

    move-result v0

    if-lez v0, :cond_2

    const/4 v3, 0x0

    invoke-virtual {p0, p1, v3, v0}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_1

    .line 454
    :cond_2
    new-instance p1, Ljava/lang/String;

    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object p0

    sget-object v0, Lcom/coretools/magnet/cred/TorboxRegistrar;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {p1, p0, v0}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 458
    invoke-static {v2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    return-object p1

    :catchall_0
    invoke-static {v2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->closeQuietly(Ljava/io/InputStream;)V

    return-object v1
.end method

.method private resolveSupabaseKey()Ljava/lang/String;
    .locals 2

    .line 169
    iget-object v0, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->supabaseKeyOverride:Ljava/lang/String;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_0

    .line 170
    iget-object v0, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->supabaseKeyOverride:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    return-object v0

    :cond_0
    const-string v0, "accounts/torbox_supabase_key.txt"

    .line 172
    invoke-direct {p0, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;->readAsset(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_1

    .line 173
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_1

    return-object v0

    :cond_1
    const-string v0, "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJlanhmeXRrbm5rb2VndHRldXpzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MjkxMjgzMzAsImV4cCI6MjA0NDcwNDMzMH0.vIQWcZuN6Nx3DnkmsWLK25J8BM3TTA_8Tb4GoK99MqM"

    return-object v0
.end method

.method private static sleepQuiet(J)V
    .locals 2

    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    return-void

    .line 476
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

.method private supabaseHeaders(Ljava/lang/String;)Ljava/util/Map;
    .locals 4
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

    .line 336
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    const-string v1, "apikey"

    .line 337
    invoke-interface {v0, v1, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Content-Type"

    const-string v2, "application/json"

    .line 338
    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 339
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v3, "Bearer "

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v1, "Authorization"

    invoke-interface {v0, v1, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string p1, "Accept"

    .line 340
    invoke-interface {v0, p1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object v0
.end method

.method private tryReadVerifyToken(Ljava/lang/String;)Ljava/lang/String;
    .locals 9

    const-string v0, "https://api.mail.tm/messages"

    .line 279
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->bearerHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v1

    invoke-direct {p0, v0, v1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object v0

    const/4 v1, 0x0

    if-eqz v0, :cond_5

    .line 280
    iget v2, v0, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    const/16 v3, 0xc8

    if-ne v2, v3, :cond_5

    invoke-virtual {v0}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v2

    if-nez v2, :cond_0

    goto/16 :goto_2

    .line 281
    :cond_0
    invoke-virtual {v0}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v0

    const-string v2, "hydra:member"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->optJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    if-nez v0, :cond_1

    return-object v1

    :cond_1
    const/4 v2, 0x0

    .line 283
    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-ge v2, v3, :cond_5

    .line 284
    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->optJSONObject(I)Lorg/json/JSONObject;

    move-result-object v3

    if-nez v3, :cond_2

    goto :goto_1

    :cond_2
    const-string v4, "id"

    const-string v5, ""

    .line 286
    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    const-string v6, "subject"

    .line 287
    invoke-virtual {v3, v6, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    const-string v7, "intro"

    .line 288
    invoke-virtual {v3, v7, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 290
    invoke-virtual {v4}, Ljava/lang/String;->length()I

    move-result v7

    if-lez v7, :cond_3

    .line 291
    new-instance v7, Ljava/lang/StringBuilder;

    const-string v8, "https://api.mail.tm/messages/"

    invoke-direct {v7, v8}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v7, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->bearerHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v7

    invoke-direct {p0, v4, v7}, Lcom/coretools/magnet/cred/TorboxRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object v4

    if-eqz v4, :cond_3

    .line 292
    invoke-virtual {v4}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v7

    if-eqz v7, :cond_3

    .line 293
    invoke-virtual {v4}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v4

    const-string v7, "text"

    invoke-virtual {v4, v7, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 296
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

    invoke-direct {p0, v3}, Lcom/coretools/magnet/cred/TorboxRegistrar;->extractToken(Ljava/lang/String;)Ljava/lang/String;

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

.method private waitForToken(Lcom/coretools/magnet/cred/TempTfMail;Ljava/lang/String;)Ljava/lang/String;
    .locals 4

    const/4 v0, 0x0

    :goto_0
    const/16 v1, 0x14

    if-ge v0, v1, :cond_2

    .line 268
    :try_start_0
    invoke-virtual {p1, p2}, Lcom/coretools/magnet/cred/TempTfMail;->getMessages(Ljava/lang/String;)Ljava/util/List;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :cond_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/coretools/magnet/cred/TempTfMail$Message;

    .line 269
    iget-object v3, v2, Lcom/coretools/magnet/cred/TempTfMail$Message;->subject:Ljava/lang/String;

    iget-object v2, v2, Lcom/coretools/magnet/cred/TempTfMail$Message;->body:Ljava/lang/String;

    invoke-static {v3, v2}, Lcom/coretools/magnet/cred/TempTfMail;->extractToken(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_0

    .line 270
    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-lez v3, :cond_0

    return-object v2

    :catchall_0
    :cond_1
    const-wide/16 v1, 0x1388

    .line 273
    invoke-static {v1, v2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->sleepQuiet(J)V

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    :cond_2
    const/4 p1, 0x0

    return-object p1
.end method

.method private waitForVerifyToken(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    const/4 v0, 0x0

    :goto_0
    const/16 v1, 0x14

    if-ge v0, v1, :cond_1

    .line 257
    invoke-direct {p0, p1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->tryReadVerifyToken(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_0

    return-object v1

    :cond_0
    const-wide/16 v1, 0x1388

    .line 259
    invoke-static {v1, v2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->sleepQuiet(J)V

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    :cond_1
    const/4 p1, 0x0

    return-object p1
.end method


# virtual methods
.method public line()Ljava/lang/String;
    .locals 1

    const-string v0, "torbox"

    return-object v0
.end method

.method public register()Ljava/util/Map;
    .locals 12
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

    .line 112
    invoke-direct {p0}, Lcom/coretools/magnet/cred/TorboxRegistrar;->resolveSupabaseKey()Ljava/lang/String;

    move-result-object v0

    .line 114
    new-instance v1, Lcom/coretools/magnet/cred/TempTfMail;

    iget-object v2, p0, Lcom/coretools/magnet/cred/TorboxRegistrar;->proxy:Ljava/net/Proxy;

    invoke-direct {v1, v2}, Lcom/coretools/magnet/cred/TempTfMail;-><init>(Ljava/net/Proxy;)V

    .line 115
    invoke-virtual {v1}, Lcom/coretools/magnet/cred/TempTfMail;->createOutlook()Ljava/lang/String;

    move-result-object v2

    .line 116
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "Torbox"

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v4, 0xa

    invoke-direct {p0, v4}, Lcom/coretools/magnet/cred/TorboxRegistrar;->randomAlnum(I)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "@2026"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 119
    invoke-direct {p0, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;->supabaseHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v4

    const-string v5, "email"

    const-string v6, "password"

    filled-new-array {v5, v2, v6, v3}, [Ljava/lang/String;

    move-result-object v7

    .line 120
    invoke-static {v7}, Lcom/coretools/magnet/cred/TorboxRegistrar;->json([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    const-string v8, "https://db.torbox.app/auth/v1/signup"

    .line 119
    invoke-direct {p0, v8, v4, v7}, Lcom/coretools/magnet/cred/TorboxRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object v4

    const-string v7, " "

    const-string v8, "network"

    if-eqz v4, :cond_d

    .line 121
    iget v9, v4, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    const/16 v10, 0xc8

    if-eq v9, v10, :cond_0

    iget v9, v4, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    const/16 v11, 0xc9

    if-eq v9, v11, :cond_0

    goto/16 :goto_7

    .line 126
    :cond_0
    invoke-direct {p0, v1, v2}, Lcom/coretools/magnet/cred/TorboxRegistrar;->waitForToken(Lcom/coretools/magnet/cred/TempTfMail;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-eqz v1, :cond_c

    .line 127
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v4

    if-eqz v4, :cond_c

    .line 132
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v9, "https://db.torbox.app/auth/v1/verify?token="

    invoke-direct {v4, v9}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "&type=signup"

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {p0, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;->supabaseHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v4

    invoke-direct {p0, v1, v4}, Lcom/coretools/magnet/cred/TorboxRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object v1

    if-eqz v1, :cond_a

    .line 133
    iget v4, v1, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    if-eq v4, v10, :cond_1

    goto/16 :goto_5

    .line 138
    :cond_1
    invoke-direct {p0, v0}, Lcom/coretools/magnet/cred/TorboxRegistrar;->supabaseHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v0

    filled-new-array {v5, v2, v6, v3}, [Ljava/lang/String;

    move-result-object v1

    .line 139
    invoke-static {v1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->json([Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    const-string v4, "https://db.torbox.app/auth/v1/token?grant_type=password"

    .line 138
    invoke-direct {p0, v4, v0, v1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->postJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object v0

    if-eqz v0, :cond_8

    .line 140
    iget v1, v0, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    if-eq v1, v10, :cond_2

    goto/16 :goto_3

    .line 143
    :cond_2
    invoke-virtual {v0}, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->json()Lorg/json/JSONObject;

    move-result-object v1

    const-string v4, "access_token"

    if-nez v1, :cond_3

    const/4 v1, 0x0

    goto :goto_0

    :cond_3
    const-string v9, ""

    .line 144
    invoke-virtual {v1, v4, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 145
    :goto_0
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v9

    if-eqz v9, :cond_7

    const-string v0, "https://api.torbox.app/v1/api/user/me"

    .line 150
    invoke-direct {p0, v1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->bearerHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v9

    invoke-direct {p0, v0, v9}, Lcom/coretools/magnet/cred/TorboxRegistrar;->get(Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    move-result-object v0

    if-eqz v0, :cond_5

    .line 151
    iget v9, v0, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    if-eq v9, v10, :cond_4

    goto :goto_1

    .line 156
    :cond_4
    invoke-direct {p0, v1}, Lcom/coretools/magnet/cred/TorboxRegistrar;->bearerJsonHeaders(Ljava/lang/String;)Ljava/util/Map;

    move-result-object v0

    const-string v7, "{\"seed_torrents\":1}"

    const-string v8, "https://api.torbox.app/v1/api/user/settings/editsettings"

    invoke-direct {p0, v8, v0, v7}, Lcom/coretools/magnet/cred/TorboxRegistrar;->putJson(Ljava/lang/String;Ljava/util/Map;Ljava/lang/String;)Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;

    .line 159
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    .line 160
    invoke-interface {v0, v4, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 161
    invoke-interface {v0, v5, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 162
    invoke-interface {v0, v6, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object v0

    .line 152
    :cond_5
    :goto_1
    new-instance v1, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "user/me "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v0, :cond_6

    goto :goto_2

    :cond_6
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    iget v4, v0, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v0, v0, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    :goto_2
    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1

    .line 146
    :cond_7
    new-instance v1, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "login \u54cd\u5e94\u65e0 access_token: "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v0, v0, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1

    .line 141
    :cond_8
    :goto_3
    new-instance v1, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "login "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v0, :cond_9

    goto :goto_4

    :cond_9
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    iget v4, v0, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v0, v0, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    :goto_4
    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1

    .line 134
    :cond_a
    :goto_5
    new-instance v0, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "verify "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v1, :cond_b

    goto :goto_6

    :cond_b
    iget v1, v1, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    invoke-static {v1}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v8

    :goto_6
    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 128
    :cond_c
    new-instance v0, Ljava/lang/Exception;

    const-string v1, "\u9a8c\u8bc1\u90ae\u4ef6\u65e0 token"

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0

    .line 122
    :cond_d
    :goto_7
    new-instance v0, Ljava/lang/Exception;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "signup "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    if-nez v4, :cond_e

    goto :goto_8

    :cond_e
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    iget v3, v4, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->code:I

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v3, v4, Lcom/coretools/magnet/cred/TorboxRegistrar$Resp;->body:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    :goto_8
    invoke-virtual {v1, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v0
.end method
