.class final Lcom/coretools/magnet/cred/PikpakRegistrar$Box;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Box"
.end annotation


# instance fields
.field final cls:I

.field final conf:F

.field final x1:F

.field final x2:F

.field final y1:F

.field final y2:F


# direct methods
.method constructor <init>(FFFFFI)V
    .locals 0

    .line 775
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 776
    iput p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x1:F

    iput p2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y1:F

    iput p3, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x2:F

    iput p4, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y2:F

    iput p5, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->conf:F

    iput p6, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->cls:I

    return-void
.end method
