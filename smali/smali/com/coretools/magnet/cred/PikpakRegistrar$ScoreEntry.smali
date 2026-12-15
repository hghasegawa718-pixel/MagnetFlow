.class final Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "ScoreEntry"
.end annotation


# instance fields
.field final i:I

.field final j:I

.field final score:F


# direct methods
.method constructor <init>(FII)V
    .locals 0

    .line 849
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 850
    iput p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->score:F

    iput p2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->i:I

    iput p3, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->j:I

    return-void
.end method
