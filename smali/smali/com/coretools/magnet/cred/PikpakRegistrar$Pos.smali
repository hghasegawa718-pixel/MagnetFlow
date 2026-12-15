.class final Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Pos"
.end annotation


# instance fields
.field final x:I

.field final y:I


# direct methods
.method constructor <init>(II)V
    .locals 0

    .line 857
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 858
    iput p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;->x:I

    iput p2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;->y:I

    return-void
.end method
