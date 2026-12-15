.class final Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "TdcResult"
.end annotation


# instance fields
.field final collect:Ljava/lang/String;

.field final eks:Ljava/lang/String;

.field final tokenid:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 1264
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 1265
    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;->collect:Ljava/lang/String;

    iput-object p2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;->eks:Ljava/lang/String;

    iput-object p3, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$TdcResult;->tokenid:Ljava/lang/String;

    return-void
.end method
