.class final Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "VerifyResult"
.end annotation


# instance fields
.field errorCode:I

.field errorMessage:Ljava/lang/String;

.field randstr:Ljava/lang/String;

.field success:Z

.field ticket:Ljava/lang/String;


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 1274
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/coretools/magnet/cred/PikpakRegistrar$1;)V
    .locals 0

    .line 1274
    invoke-direct {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar$VerifyResult;-><init>()V

    return-void
.end method
