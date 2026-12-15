.class final Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;
.super Ljava/lang/Object;
.source "DigitAudioCnn.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/DigitAudioCnn;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "FloatList"
.end annotation


# instance fields
.field private a:[F

.field private n:I


# direct methods
.method constructor <init>(I)V
    .locals 1

    .line 440
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/16 v0, 0x10

    .line 441
    invoke-static {v0, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    new-array p1, p1, [F

    iput-object p1, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->a:[F

    return-void
.end method


# virtual methods
.method add(F)V
    .locals 4

    .line 445
    iget v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->n:I

    iget-object v1, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->a:[F

    array-length v2, v1

    if-ne v0, v2, :cond_0

    .line 446
    array-length v2, v1

    mul-int/lit8 v2, v2, 0x2

    new-array v2, v2, [F

    const/4 v3, 0x0

    .line 447
    invoke-static {v1, v3, v2, v3, v0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 448
    iput-object v2, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->a:[F

    .line 450
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->a:[F

    iget v1, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->n:I

    add-int/lit8 v2, v1, 0x1

    iput v2, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->n:I

    aput p1, v0, v1

    return-void
.end method

.method toArray()[F
    .locals 4

    .line 454
    iget v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->n:I

    new-array v1, v0, [F

    .line 455
    iget-object v2, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->a:[F

    const/4 v3, 0x0

    invoke-static {v2, v3, v1, v3, v0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    return-object v1
.end method
