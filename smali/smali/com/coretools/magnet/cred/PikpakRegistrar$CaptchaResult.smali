.class final Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "CaptchaResult"
.end annotation


# instance fields
.field final randstr:Ljava/lang/String;

.field final ticket:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 1286
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 1287
    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;->ticket:Ljava/lang/String;

    iput-object p2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$CaptchaResult;->randstr:Ljava/lang/String;

    return-void
.end method
