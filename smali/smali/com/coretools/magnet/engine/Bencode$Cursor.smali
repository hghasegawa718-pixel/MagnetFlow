.class final Lcom/coretools/magnet/engine/Bencode$Cursor;
.super Ljava/lang/Object;
.source "Bencode.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/Bencode;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Cursor"
.end annotation


# instance fields
.field final b:[B

.field final end:I

.field pos:I


# direct methods
.method constructor <init>([BII)V
    .locals 0

    .line 342
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 343
    iput-object p1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->b:[B

    .line 344
    iput p2, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    .line 345
    iput p3, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->end:I

    return-void
.end method


# virtual methods
.method findFrom(II)I
    .locals 1

    const/4 v0, 0x0

    .line 364
    invoke-static {v0, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    :goto_0
    iget v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->end:I

    if-ge p1, v0, :cond_1

    .line 365
    iget-object v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->b:[B

    aget-byte v0, v0, p1

    and-int/lit16 v0, v0, 0xff

    if-ne v0, p2, :cond_0

    return p1

    :cond_0
    add-int/lit8 p1, p1, 0x1

    goto :goto_0

    :cond_1
    const/4 p1, -0x1

    return p1
.end method

.method peek()I
    .locals 2

    .line 349
    iget v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    iget v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->end:I

    if-ge v0, v1, :cond_0

    iget-object v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->b:[B

    aget-byte v0, v1, v0

    and-int/lit16 v0, v0, 0xff

    goto :goto_0

    :cond_0
    const/4 v0, -0x1

    :goto_0
    return v0
.end method

.method skipWs()V
    .locals 3

    .line 353
    :goto_0
    iget v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    iget v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->end:I

    if-ge v0, v1, :cond_1

    .line 354
    iget-object v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->b:[B

    aget-byte v1, v1, v0

    const/16 v2, 0x20

    if-eq v1, v2, :cond_0

    const/16 v2, 0xa

    if-eq v1, v2, :cond_0

    const/16 v2, 0xd

    if-eq v1, v2, :cond_0

    const/16 v2, 0x9

    if-ne v1, v2, :cond_1

    :cond_0
    add-int/lit8 v0, v0, 0x1

    .line 356
    iput v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    goto :goto_0

    :cond_1
    return-void
.end method
