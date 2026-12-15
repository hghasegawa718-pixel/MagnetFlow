.class final Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;
.super Ljava/lang/Object;
.source "DigitAudioCnn.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/DigitAudioCnn;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "IntList"
.end annotation


# instance fields
.field private a:[I

.field private n:I


# direct methods
.method constructor <init>(I)V
    .locals 1

    .line 465
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/16 v0, 0x8

    .line 466
    invoke-static {v0, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    new-array p1, p1, [I

    iput-object p1, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->a:[I

    return-void
.end method


# virtual methods
.method add(I)V
    .locals 4

    .line 470
    iget v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->n:I

    iget-object v1, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->a:[I

    array-length v2, v1

    if-ne v0, v2, :cond_0

    .line 471
    array-length v2, v1

    mul-int/lit8 v2, v2, 0x2

    new-array v2, v2, [I

    const/4 v3, 0x0

    .line 472
    invoke-static {v1, v3, v2, v3, v0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 473
    iput-object v2, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->a:[I

    .line 475
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->a:[I

    iget v1, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->n:I

    add-int/lit8 v2, v1, 0x1

    iput v2, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->n:I

    aput p1, v0, v1

    return-void
.end method

.method get(I)I
    .locals 1

    .line 479
    iget-object v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->a:[I

    aget p1, v0, p1

    return p1
.end method

.method set(II)V
    .locals 1

    .line 483
    iget-object v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->a:[I

    aput p2, v0, p1

    return-void
.end method

.method size()I
    .locals 1

    .line 487
    iget v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->n:I

    return v0
.end method

.method toArray()[I
    .locals 4

    .line 491
    iget v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->n:I

    new-array v1, v0, [I

    .line 492
    iget-object v2, p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->a:[I

    const/4 v3, 0x0

    invoke-static {v2, v3, v1, v3, v0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    return-object v1
.end method
