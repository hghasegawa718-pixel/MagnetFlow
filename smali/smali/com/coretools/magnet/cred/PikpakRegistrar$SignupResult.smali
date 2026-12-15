.class final Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "SignupResult"
.end annotation


# instance fields
.field accessToken:Ljava/lang/String;

.field refreshToken:Ljava/lang/String;

.field userId:Ljava/lang/String;


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 1291
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/coretools/magnet/cred/PikpakRegistrar$1;)V
    .locals 0

    .line 1291
    invoke-direct {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar$SignupResult;-><init>()V

    return-void
.end method
