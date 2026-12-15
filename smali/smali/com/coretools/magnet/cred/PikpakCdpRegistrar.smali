.class public Lcom/coretools/magnet/cred/PikpakCdpRegistrar;
.super Ljava/lang/Object;
.source "PikpakCdpRegistrar.java"

# interfaces
.implements Lcom/coretools/magnet/cred/AccountRegistrar;


# static fields
.field private static final ACTIVITY_TIMEOUT_SEC:I = 0xb4

.field private static final MAIL_POLL_INTERVAL_MS:J = 0xbb8L

.field private static final MAIL_POLL_TRIES:I = 0x28


# instance fields
.field private final ctx:Landroid/content/Context;

.field private final proxy:Ljava/net/Proxy;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    const/4 v0, 0x0

    .line 30
    invoke-direct {p0, p1, v0}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;-><init>(Landroid/content/Context;Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Ljava/net/Proxy;)V
    .locals 0

    .line 33
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 34
    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->ctx:Landroid/content/Context;

    .line 35
    iput-object p2, p0, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method private static log(Ljava/lang/String;)V
    .locals 1

    if-nez p0, :cond_0

    const-string p0, "null"

    :cond_0
    const-string v0, "PikpakCdpReg"

    .line 144
    invoke-static {v0, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    return-void
.end method

.method private static randomAlnum(I)Ljava/lang/String;
    .locals 5

    .line 137
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, p0}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 138
    new-instance v1, Ljava/security/SecureRandom;

    invoke-direct {v1}, Ljava/security/SecureRandom;-><init>()V

    const/4 v2, 0x0

    :goto_0
    if-ge v2, p0, :cond_0

    const/16 v3, 0x39

    .line 139
    invoke-virtual {v1, v3}, Ljava/security/SecureRandom;->nextInt(I)I

    move-result v3

    const-string v4, "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"

    invoke-virtual {v4, v3}, Ljava/lang/String;->charAt(I)C

    move-result v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 140
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private waitForCode(Lcom/coretools/magnet/cred/TempTfMail;Ljava/lang/String;)Ljava/lang/String;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/4 v0, 0x0

    :goto_0
    const/16 v1, 0x28

    if-ge v0, v1, :cond_4

    .line 120
    invoke-virtual {p1, p2}, Lcom/coretools/magnet/cred/TempTfMail;->getMessages(Ljava/lang/String;)Ljava/util/List;

    move-result-object v1

    if-eqz v1, :cond_3

    .line 122
    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :cond_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_3

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/coretools/magnet/cred/TempTfMail$Message;

    .line 123
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v4, v2, Lcom/coretools/magnet/cred/TempTfMail$Message;->subject:Ljava/lang/String;

    const-string v5, ""

    if-nez v4, :cond_1

    move-object v4, v5

    goto :goto_1

    :cond_1
    iget-object v4, v2, Lcom/coretools/magnet/cred/TempTfMail$Message;->subject:Ljava/lang/String;

    :goto_1
    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, " "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 124
    iget-object v4, v2, Lcom/coretools/magnet/cred/TempTfMail$Message;->body:Ljava/lang/String;

    if-nez v4, :cond_2

    goto :goto_2

    :cond_2
    iget-object v5, v2, Lcom/coretools/magnet/cred/TempTfMail$Message;->body:Ljava/lang/String;

    :goto_2
    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const-string v3, "\\b(\\d{6})\\b"

    .line 126
    invoke-static {v3}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v3

    invoke-virtual {v3, v2}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v2

    .line 127
    invoke-virtual {v2}, Ljava/util/regex/Matcher;->find()Z

    move-result v3

    if-eqz v3, :cond_0

    const/4 p1, 0x1

    invoke-virtual {v2, p1}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object p1

    return-object p1

    :cond_3
    const-wide/16 v1, 0xbb8

    .line 130
    invoke-static {v1, v2}, Ljava/lang/Thread;->sleep(J)V

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 132
    :cond_4
    new-instance p1, Ljava/lang/Exception;

    const-string p2, "verification code timeout"

    invoke-direct {p1, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw p1
.end method


# virtual methods
.method public line()Ljava/lang/String;
    .locals 1

    const-string v0, "pikpak"

    return-object v0
.end method

.method public register()Ljava/util/Map;
    .locals 17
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

    move-object/from16 v0, p0

    .line 46
    new-instance v1, Lcom/coretools/magnet/cred/TempTfMail;

    iget-object v2, v0, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->proxy:Ljava/net/Proxy;

    invoke-direct {v1, v2}, Lcom/coretools/magnet/cred/TempTfMail;-><init>(Ljava/net/Proxy;)V

    .line 47
    invoke-virtual {v1}, Lcom/coretools/magnet/cred/TempTfMail;->createOutlook()Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_2

    .line 48
    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v3

    if-eqz v3, :cond_2

    .line 49
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "Pk"

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v4, 0xa

    invoke-static {v4}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->randomAlnum(I)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "@2026"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v9

    .line 50
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "mailbox="

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    const/4 v3, 0x0

    .line 53
    sput-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sTicket:Ljava/lang/String;

    .line 54
    sput-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sRandstr:Ljava/lang/String;

    .line 55
    sput-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sError:Ljava/lang/String;

    const-string v3, ""

    .line 56
    sput-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sLog:Ljava/lang/String;

    .line 57
    new-instance v3, Ljava/util/concurrent/CountDownLatch;

    const/4 v4, 0x1

    invoke-direct {v3, v4}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    sput-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sDone:Ljava/util/concurrent/CountDownLatch;

    .line 59
    new-instance v3, Landroid/content/Intent;

    iget-object v4, v0, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->ctx:Landroid/content/Context;

    const-class v5, Lcom/coretools/magnet/PikpakRegActivity;

    invoke-direct {v3, v4, v5}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const/high16 v4, 0x10000000

    .line 60
    invoke-virtual {v3, v4}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    const-string v10, "email"

    .line 61
    invoke-virtual {v3, v10, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v11, "password"

    .line 62
    invoke-virtual {v3, v11, v9}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 63
    iget-object v4, v0, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->proxy:Ljava/net/Proxy;

    if-eqz v4, :cond_0

    invoke-virtual {v4}, Ljava/net/Proxy;->type()Ljava/net/Proxy$Type;

    move-result-object v4

    sget-object v5, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    if-ne v4, v5, :cond_0

    iget-object v4, v0, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->proxy:Ljava/net/Proxy;

    .line 64
    invoke-virtual {v4}, Ljava/net/Proxy;->address()Ljava/net/SocketAddress;

    move-result-object v4

    instance-of v4, v4, Ljava/net/InetSocketAddress;

    if-eqz v4, :cond_0

    .line 65
    iget-object v4, v0, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->proxy:Ljava/net/Proxy;

    invoke-virtual {v4}, Ljava/net/Proxy;->address()Ljava/net/SocketAddress;

    move-result-object v4

    check-cast v4, Ljava/net/InetSocketAddress;

    .line 66
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4}, Ljava/net/InetSocketAddress;->getHostString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v6, ":"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/net/InetSocketAddress;->getPort()I

    move-result v4

    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    const-string v5, "proxy"

    invoke-virtual {v3, v5, v4}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 68
    :cond_0
    iget-object v4, v0, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->ctx:Landroid/content/Context;

    invoke-virtual {v4, v3}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V

    const-string v3, "activity started"

    .line 69
    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    .line 71
    sget-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sDone:Ljava/util/concurrent/CountDownLatch;

    const-wide/16 v4, 0xb4

    sget-object v6, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {v3, v4, v5, v6}, Ljava/util/concurrent/CountDownLatch;->await(JLjava/util/concurrent/TimeUnit;)Z

    move-result v3

    .line 72
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "activity done="

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    .line 73
    sget-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sLog:Ljava/lang/String;

    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    .line 75
    sget-object v12, Lcom/coretools/magnet/PikpakRegActivity;->sTicket:Ljava/lang/String;

    .line 76
    sget-object v13, Lcom/coretools/magnet/PikpakRegActivity;->sRandstr:Ljava/lang/String;

    if-eqz v12, :cond_1

    .line 77
    invoke-virtual {v12}, Ljava/lang/String;->length()I

    move-result v3

    if-eqz v3, :cond_1

    .line 80
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "ticket="

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/16 v4, 0x28

    invoke-virtual {v12}, Ljava/lang/String;->length()I

    move-result v5

    invoke-static {v4, v5}, Ljava/lang/Math;->min(II)I

    move-result v4

    const/4 v5, 0x0

    invoke-virtual {v12, v5, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    .line 83
    new-instance v14, Lcom/coretools/magnet/cred/PikpakSignin;

    iget-object v3, v0, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->proxy:Ljava/net/Proxy;

    invoke-direct {v14, v3}, Lcom/coretools/magnet/cred/PikpakSignin;-><init>(Ljava/net/Proxy;)V

    .line 84
    invoke-static {}, Lcom/coretools/magnet/cred/PikpakSignin;->newDeviceId()Ljava/lang/String;

    move-result-object v15

    const-string v5, "POST:/v1/auth/verification"

    move-object v3, v14

    move-object v4, v15

    move-object v6, v2

    move-object v7, v12

    move-object v8, v13

    .line 86
    invoke-virtual/range {v3 .. v8}, Lcom/coretools/magnet/cred/PikpakSignin;->captchaInit(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 88
    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "captcha_token(verification) len="

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    .line 90
    invoke-virtual {v14, v15, v2, v3}, Lcom/coretools/magnet/cred/PikpakSignin;->authVerification(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    .line 91
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "verification_id="

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    .line 93
    invoke-direct {v0, v1, v2}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->waitForCode(Lcom/coretools/magnet/cred/TempTfMail;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 94
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "code="

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    const-string v5, "POST:/v1/auth/verification/verify"

    move-object v3, v14

    move-object v4, v15

    move-object/from16 v16, v8

    move-object v8, v13

    .line 96
    invoke-virtual/range {v3 .. v8}, Lcom/coretools/magnet/cred/PikpakSignin;->captchaInit(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    move-object/from16 v5, v16

    move-object v6, v1

    move-object v7, v2

    .line 98
    invoke-virtual/range {v3 .. v8}, Lcom/coretools/magnet/cred/PikpakSignin;->verificationVerify(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 100
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "verification_token len="

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    const-string v5, "POST:/v1/auth/signup"

    move-object v3, v14

    move-object v4, v15

    move-object v6, v2

    move-object v7, v12

    move-object v8, v13

    .line 102
    invoke-virtual/range {v3 .. v8}, Lcom/coretools/magnet/cred/PikpakSignin;->captchaInit(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    move-object v5, v2

    move-object v6, v9

    move-object v7, v1

    .line 104
    invoke-virtual/range {v3 .. v8}, Lcom/coretools/magnet/cred/PikpakSignin;->signup(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/util/Map;

    move-result-object v1

    .line 106
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, "signup ok user_id="

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const-string v4, "user_id"

    invoke-interface {v1, v4}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/String;

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/cred/PikpakCdpRegistrar;->log(Ljava/lang/String;)V

    .line 108
    new-instance v3, Ljava/util/LinkedHashMap;

    invoke-direct {v3}, Ljava/util/LinkedHashMap;-><init>()V

    const-string v5, "access_token"

    .line 109
    invoke-interface {v1, v5}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/String;

    invoke-interface {v3, v5, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v5, "refresh_token"

    .line 110
    invoke-interface {v1, v5}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/String;

    invoke-interface {v3, v5, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v5, "device_id"

    .line 111
    invoke-interface {v3, v5, v15}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 112
    invoke-interface {v3, v10, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 113
    invoke-interface {v3, v11, v9}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 114
    invoke-interface {v1, v4}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    invoke-interface {v3, v4, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    return-object v3

    .line 78
    :cond_1
    new-instance v1, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "tianyu not passed: "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v3, Lcom/coretools/magnet/PikpakRegActivity;->sError:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1

    .line 48
    :cond_2
    new-instance v1, Ljava/lang/Exception;

    const-string v2, "temp mailbox failed"

    invoke-direct {v1, v2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1
.end method
