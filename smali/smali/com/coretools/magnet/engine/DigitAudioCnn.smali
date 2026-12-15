.class public final Lcom/coretools/magnet/engine/DigitAudioCnn;
.super Ljava/lang/Object;
.source "DigitAudioCnn.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;,
        Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;
    }
.end annotation


# static fields
.field public static final FRAME_LENGTH:I = 0x190

.field public static final HOP_LENGTH:I = 0xa0

.field public static final LABELS:[Ljava/lang/String;

.field public static final N_FFT:I = 0x200

.field public static final N_FRAMES:I = 0xf9

.field public static final N_MELS:I = 0x28

.field public static final SR:I = 0x3e80

.field public static final TARGET_SAMPLES:I = 0x9c40


# instance fields
.field private final cosTable:[F

.field private final hamming:[F

.field private final sinTable:[F


# direct methods
.method static constructor <clinit>()V
    .locals 10

    const-string v0, "\u96f6"

    const-string v1, "\u4e00"

    const-string v2, "\u4e8c"

    const-string v3, "\u4e09"

    const-string v4, "\u56db"

    const-string v5, "\u4e94"

    const-string v6, "\u516d"

    const-string v7, "\u4e03"

    const-string v8, "\u516b"

    const-string v9, "\u4e5d"

    .line 28
    filled-new-array/range {v0 .. v9}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/engine/DigitAudioCnn;->LABELS:[Ljava/lang/String;

    return-void
.end method

.method public constructor <init>()V
    .locals 9

    .line 34
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/16 v0, 0x190

    new-array v1, v0, [F

    .line 30
    iput-object v1, p0, Lcom/coretools/magnet/engine/DigitAudioCnn;->hamming:[F

    const/16 v1, 0x100

    new-array v2, v1, [F

    .line 31
    iput-object v2, p0, Lcom/coretools/magnet/engine/DigitAudioCnn;->cosTable:[F

    new-array v2, v1, [F

    .line 32
    iput-object v2, p0, Lcom/coretools/magnet/engine/DigitAudioCnn;->sinTable:[F

    const/4 v2, 0x0

    move v3, v2

    :goto_0
    if-ge v3, v0, :cond_0

    .line 36
    iget-object v4, p0, Lcom/coretools/magnet/engine/DigitAudioCnn;->hamming:[F

    const-wide v5, 0x401921fb54442d18L    # 6.283185307179586

    int-to-double v7, v3

    mul-double/2addr v7, v5

    const-wide v5, 0x4078f00000000000L    # 399.0

    div-double/2addr v7, v5

    invoke-static {v7, v8}, Ljava/lang/Math;->cos(D)D

    move-result-wide v5

    const-wide v7, 0x3fdd70a3d70a3d71L    # 0.46

    mul-double/2addr v5, v7

    const-wide v7, 0x3fe147ae147ae148L    # 0.54

    sub-double/2addr v7, v5

    double-to-float v5, v7

    aput v5, v4, v3

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    :cond_0
    :goto_1
    if-ge v2, v1, :cond_1

    .line 39
    iget-object v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn;->cosTable:[F

    const-wide v3, -0x3fe6de04abbbd2e8L    # -6.283185307179586

    int-to-double v5, v2

    mul-double/2addr v5, v3

    const-wide/high16 v3, 0x4080000000000000L    # 512.0

    div-double/2addr v5, v3

    invoke-static {v5, v6}, Ljava/lang/Math;->cos(D)D

    move-result-wide v3

    double-to-float v3, v3

    aput v3, v0, v2

    .line 40
    iget-object v0, p0, Lcom/coretools/magnet/engine/DigitAudioCnn;->sinTable:[F

    invoke-static {v5, v6}, Ljava/lang/Math;->sin(D)D

    move-result-wide v3

    double-to-float v3, v3

    aput v3, v0, v2

    add-int/lit8 v2, v2, 0x1

    goto :goto_1

    :cond_1
    return-void
.end method

.method private static clamp(II)I
    .locals 0

    if-gez p0, :cond_0

    const/4 p0, 0x0

    goto :goto_0

    :cond_0
    if-lt p0, p1, :cond_1

    add-int/lit8 p0, p1, -0x1

    :cond_1
    :goto_0
    return p0
.end method

.method private static clipInPlace([[FF)V
    .locals 8

    .line 417
    array-length v0, p0

    const/4 v1, 0x0

    move v2, v1

    :goto_0
    if-ge v2, v0, :cond_3

    aget-object v3, p0, v2

    move v4, v1

    .line 418
    :goto_1
    array-length v5, v3

    if-ge v4, v5, :cond_2

    .line 419
    aget v5, v3, v4

    cmpl-float v6, v5, p1

    if-lez v6, :cond_0

    move v5, p1

    goto :goto_2

    :cond_0
    neg-float v6, p1

    cmpg-float v7, v5, v6

    if-gez v7, :cond_1

    move v5, v6

    :cond_1
    :goto_2
    aput v5, v3, v4

    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    :cond_2
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_3
    return-void
.end method

.method private static decodeFrom(Landroid/media/MediaExtractor;)[F
    .locals 22
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    move-object/from16 v0, p0

    const/4 v1, 0x0

    move v2, v1

    .line 61
    :goto_0
    invoke-virtual/range {p0 .. p0}, Landroid/media/MediaExtractor;->getTrackCount()I

    move-result v3

    const-string v4, "mime"

    const/4 v5, 0x0

    if-ge v2, v3, :cond_1

    .line 62
    invoke-virtual {v0, v2}, Landroid/media/MediaExtractor;->getTrackFormat(I)Landroid/media/MediaFormat;

    move-result-object v3

    .line 63
    invoke-virtual {v3, v4}, Landroid/media/MediaFormat;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    if-eqz v6, :cond_0

    const-string v7, "audio/"

    .line 64
    invoke-virtual {v6, v7}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_0

    goto :goto_1

    :cond_0
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_1
    const/4 v2, -0x1

    move-object v3, v5

    :goto_1
    if-ltz v2, :cond_d

    if-eqz v3, :cond_d

    .line 74
    invoke-virtual {v0, v2}, Landroid/media/MediaExtractor;->selectTrack(I)V

    .line 75
    invoke-virtual {v3, v4}, Landroid/media/MediaFormat;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 76
    invoke-static {v2}, Landroid/media/MediaCodec;->createDecoderByType(Ljava/lang/String;)Landroid/media/MediaCodec;

    move-result-object v2

    .line 77
    invoke-virtual {v2, v3, v5, v5, v1}, Landroid/media/MediaCodec;->configure(Landroid/media/MediaFormat;Landroid/view/Surface;Landroid/media/MediaCrypto;I)V

    .line 78
    invoke-virtual {v2}, Landroid/media/MediaCodec;->start()V

    const-string v4, "sample-rate"

    .line 80
    invoke-virtual {v3, v4}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_2

    invoke-virtual {v3, v4}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v5

    goto :goto_2

    :cond_2
    const/16 v5, 0x3e80

    .line 81
    :goto_2
    new-instance v14, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;

    const-string v6, "durationUs"

    invoke-virtual {v3, v6}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_3

    .line 82
    invoke-virtual {v3, v6}, Landroid/media/MediaFormat;->getLong(Ljava/lang/String;)J

    move-result-wide v6

    long-to-double v6, v6

    const-wide v8, 0x412e848000000000L    # 1000000.0

    div-double/2addr v6, v8

    int-to-double v8, v5

    mul-double/2addr v6, v8

    goto :goto_3

    :cond_3
    const-wide/high16 v6, 0x40f0000000000000L    # 65536.0

    :goto_3
    double-to-int v6, v6

    const/16 v7, 0x1000

    .line 81
    invoke-static {v7, v6}, Ljava/lang/Math;->max(II)I

    move-result v6

    invoke-direct {v14, v6}, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;-><init>(I)V

    .line 84
    new-instance v15, Landroid/media/MediaCodec$BufferInfo;

    invoke-direct {v15}, Landroid/media/MediaCodec$BufferInfo;-><init>()V

    move/from16 v16, v1

    move/from16 v17, v16

    :goto_4
    if-nez v16, :cond_b

    const-wide/16 v10, 0x2710

    const/16 v18, 0x1

    if-nez v17, :cond_5

    .line 88
    invoke-virtual {v2, v10, v11}, Landroid/media/MediaCodec;->dequeueInputBuffer(J)I

    move-result v7

    if-ltz v7, :cond_5

    .line 90
    invoke-virtual {v2, v7}, Landroid/media/MediaCodec;->getInputBuffer(I)Ljava/nio/ByteBuffer;

    move-result-object v6

    .line 91
    invoke-virtual {v0, v6, v1}, Landroid/media/MediaExtractor;->readSampleData(Ljava/nio/ByteBuffer;I)I

    move-result v9

    if-gez v9, :cond_4

    const/4 v8, 0x0

    const/4 v9, 0x0

    const-wide/16 v19, 0x0

    const/4 v12, 0x4

    move-object v6, v2

    move-object/from16 v21, v14

    move-wide v13, v10

    move-wide/from16 v10, v19

    .line 93
    invoke-virtual/range {v6 .. v12}, Landroid/media/MediaCodec;->queueInputBuffer(IIIJI)V

    move/from16 v17, v18

    goto :goto_5

    :cond_4
    move-object/from16 v21, v14

    move-wide v13, v10

    const/4 v8, 0x0

    .line 96
    invoke-virtual/range {p0 .. p0}, Landroid/media/MediaExtractor;->getSampleTime()J

    move-result-wide v10

    const/4 v12, 0x0

    move-object v6, v2

    invoke-virtual/range {v6 .. v12}, Landroid/media/MediaCodec;->queueInputBuffer(IIIJI)V

    .line 97
    invoke-virtual/range {p0 .. p0}, Landroid/media/MediaExtractor;->advance()Z

    goto :goto_5

    :cond_5
    move-object/from16 v21, v14

    move-wide v13, v10

    .line 101
    :goto_5
    invoke-virtual {v2, v15, v13, v14}, Landroid/media/MediaCodec;->dequeueOutputBuffer(Landroid/media/MediaCodec$BufferInfo;J)I

    move-result v6

    if-ltz v6, :cond_9

    .line 103
    invoke-virtual {v2, v6}, Landroid/media/MediaCodec;->getOutputBuffer(I)Ljava/nio/ByteBuffer;

    move-result-object v7

    if-eqz v7, :cond_8

    .line 104
    iget v8, v15, Landroid/media/MediaCodec$BufferInfo;->size:I

    if-lez v8, :cond_8

    .line 105
    iget v8, v15, Landroid/media/MediaCodec$BufferInfo;->offset:I

    invoke-virtual {v7, v8}, Ljava/nio/ByteBuffer;->position(I)Ljava/nio/Buffer;

    .line 106
    iget v8, v15, Landroid/media/MediaCodec$BufferInfo;->offset:I

    iget v9, v15, Landroid/media/MediaCodec$BufferInfo;->size:I

    add-int/2addr v8, v9

    invoke-virtual {v7, v8}, Ljava/nio/ByteBuffer;->limit(I)Ljava/nio/Buffer;

    .line 107
    invoke-static {}, Ljava/nio/ByteOrder;->nativeOrder()Ljava/nio/ByteOrder;

    move-result-object v8

    invoke-virtual {v7, v8}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object v7

    invoke-virtual {v7}, Ljava/nio/ByteBuffer;->asShortBuffer()Ljava/nio/ShortBuffer;

    move-result-object v7

    .line 108
    invoke-virtual {v7}, Ljava/nio/ShortBuffer;->remaining()I

    move-result v8

    const-string v9, "channel-count"

    .line 110
    invoke-virtual {v3, v9}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_6

    invoke-virtual {v3, v9}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v9

    goto :goto_6

    :cond_6
    move/from16 v9, v18

    :goto_6
    move v10, v1

    :goto_7
    add-int v11, v10, v9

    add-int/lit8 v12, v11, -0x1

    if-ge v12, v8, :cond_8

    const/4 v12, 0x0

    move v13, v1

    :goto_8
    if-ge v13, v9, :cond_7

    add-int v14, v10, v13

    .line 113
    invoke-virtual {v7, v14}, Ljava/nio/ShortBuffer;->get(I)S

    move-result v14

    int-to-float v14, v14

    add-float/2addr v12, v14

    add-int/lit8 v13, v13, 0x1

    goto :goto_8

    :cond_7
    int-to-float v10, v9

    div-float/2addr v12, v10

    const/high16 v10, 0x47000000    # 32768.0f

    div-float/2addr v12, v10

    move-object/from16 v10, v21

    .line 114
    invoke-virtual {v10, v12}, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->add(F)V

    move v10, v11

    goto :goto_7

    :cond_8
    move-object/from16 v10, v21

    .line 117
    invoke-virtual {v2, v6, v1}, Landroid/media/MediaCodec;->releaseOutputBuffer(IZ)V

    .line 118
    iget v6, v15, Landroid/media/MediaCodec$BufferInfo;->flags:I

    and-int/lit8 v6, v6, 0x4

    if-eqz v6, :cond_a

    move/from16 v16, v18

    goto :goto_9

    :cond_9
    move-object/from16 v10, v21

    const/4 v7, -0x2

    if-ne v6, v7, :cond_a

    .line 120
    invoke-virtual {v2}, Landroid/media/MediaCodec;->getOutputFormat()Landroid/media/MediaFormat;

    move-result-object v6

    .line 121
    invoke-virtual {v6, v4}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_a

    invoke-virtual {v6, v4}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v5

    :cond_a
    :goto_9
    move-object v14, v10

    goto/16 :goto_4

    :cond_b
    move-object v10, v14

    .line 124
    invoke-virtual {v2}, Landroid/media/MediaCodec;->stop()V

    .line 125
    invoke-virtual {v2}, Landroid/media/MediaCodec;->release()V

    .line 126
    invoke-virtual/range {p0 .. p0}, Landroid/media/MediaExtractor;->release()V

    .line 129
    invoke-virtual {v10}, Lcom/coretools/magnet/engine/DigitAudioCnn$FloatList;->toArray()[F

    move-result-object v0

    const/16 v1, 0x3e80

    if-ne v5, v1, :cond_c

    return-object v0

    .line 131
    :cond_c
    invoke-static {v0, v5, v1}, Lcom/coretools/magnet/engine/DigitAudioCnn;->resample([FII)[F

    move-result-object v0

    return-object v0

    .line 71
    :cond_d
    invoke-virtual/range {p0 .. p0}, Landroid/media/MediaExtractor;->release()V

    .line 72
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "no audio track"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static decodeMp3(Landroid/content/res/AssetFileDescriptor;)[F
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 53
    new-instance v6, Landroid/media/MediaExtractor;

    invoke-direct {v6}, Landroid/media/MediaExtractor;-><init>()V

    .line 54
    invoke-virtual {p0}, Landroid/content/res/AssetFileDescriptor;->getFileDescriptor()Ljava/io/FileDescriptor;

    move-result-object v1

    invoke-virtual {p0}, Landroid/content/res/AssetFileDescriptor;->getStartOffset()J

    move-result-wide v2

    invoke-virtual {p0}, Landroid/content/res/AssetFileDescriptor;->getLength()J

    move-result-wide v4

    move-object v0, v6

    invoke-virtual/range {v0 .. v5}, Landroid/media/MediaExtractor;->setDataSource(Ljava/io/FileDescriptor;JJ)V

    .line 55
    invoke-static {v6}, Lcom/coretools/magnet/engine/DigitAudioCnn;->decodeFrom(Landroid/media/MediaExtractor;)[F

    move-result-object p0

    return-object p0
.end method

.method public static decodeMp3(Ljava/io/File;)[F
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 46
    new-instance v0, Landroid/media/MediaExtractor;

    invoke-direct {v0}, Landroid/media/MediaExtractor;-><init>()V

    .line 47
    invoke-virtual {p0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Landroid/media/MediaExtractor;->setDataSource(Ljava/lang/String;)V

    .line 48
    invoke-static {v0}, Lcom/coretools/magnet/engine/DigitAudioCnn;->decodeFrom(Landroid/media/MediaExtractor;)[F

    move-result-object p0

    return-object p0
.end method

.method private static delta([[F)[[F
    .locals 12

    .line 383
    array-length v0, p0

    const/4 v1, 0x0

    aget-object v2, p0, v1

    array-length v2, v2

    .line 384
    filled-new-array {v0, v2}, [I

    move-result-object v3

    sget-object v4, Ljava/lang/Float;->TYPE:Ljava/lang/Class;

    invoke-static {v4, v3}, Ljava/lang/reflect/Array;->newInstance(Ljava/lang/Class;[I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, [[F

    const/4 v4, 0x5

    new-array v4, v4, [F

    .line 385
    fill-array-data v4, :array_0

    move v5, v1

    :goto_0
    if-ge v5, v0, :cond_4

    move v6, v1

    :goto_1
    if-ge v6, v2, :cond_3

    const/4 v7, 0x0

    const/4 v8, -0x2

    :goto_2
    const/4 v9, 0x2

    if-gt v8, v9, :cond_2

    add-int v9, v6, v8

    if-gez v9, :cond_0

    move v9, v1

    goto :goto_3

    :cond_0
    if-lt v9, v2, :cond_1

    add-int/lit8 v9, v2, -0x1

    :cond_1
    :goto_3
    add-int/lit8 v10, v8, 0x2

    .line 392
    aget v10, v4, v10

    aget-object v11, p0, v5

    aget v9, v11, v9

    mul-float/2addr v10, v9

    add-float/2addr v7, v10

    add-int/lit8 v8, v8, 0x1

    goto :goto_2

    .line 394
    :cond_2
    aget-object v8, v3, v5

    const/high16 v9, 0x41200000    # 10.0f

    div-float/2addr v7, v9

    aput v7, v8, v6

    add-int/lit8 v6, v6, 0x1

    goto :goto_1

    :cond_3
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    :cond_4
    return-object v3

    nop

    :array_0
    .array-data 4
        -0x40000000    # -2.0f
        -0x40800000    # -1.0f
        0x0
        0x3f800000    # 1.0f
        0x40000000    # 2.0f
    .end array-data
.end method

.method private fft([F[F)V
    .locals 16

    move-object/from16 v0, p0

    const/4 v1, 0x1

    const/4 v2, 0x0

    move v3, v2

    :goto_0
    const/16 v4, 0x200

    if-ge v1, v4, :cond_2

    const/16 v4, 0x100

    :goto_1
    and-int v5, v3, v4

    if-eqz v5, :cond_0

    xor-int/2addr v3, v4

    shr-int/lit8 v4, v4, 0x1

    goto :goto_1

    :cond_0
    xor-int/2addr v3, v4

    if-ge v1, v3, :cond_1

    .line 359
    aget v4, p1, v1

    aget v5, p1, v3

    aput v5, p1, v1

    aput v4, p1, v3

    .line 360
    aget v4, p2, v1

    aget v5, p2, v3

    aput v5, p2, v1

    aput v4, p2, v3

    :cond_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_2
    const/4 v1, 0x2

    :goto_2
    if-gt v1, v4, :cond_5

    shr-int/lit8 v3, v1, 0x1

    .line 365
    div-int v5, v4, v1

    move v6, v2

    :goto_3
    if-ge v6, v4, :cond_4

    move v7, v2

    :goto_4
    if-ge v7, v3, :cond_3

    .line 368
    iget-object v8, v0, Lcom/coretools/magnet/engine/DigitAudioCnn;->cosTable:[F

    mul-int v9, v7, v5

    aget v8, v8, v9

    .line 369
    iget-object v10, v0, Lcom/coretools/magnet/engine/DigitAudioCnn;->sinTable:[F

    aget v9, v10, v9

    add-int v10, v6, v7

    add-int v11, v10, v3

    .line 371
    aget v12, p1, v11

    mul-float v13, v12, v8

    aget v14, p2, v11

    mul-float v15, v14, v9

    sub-float/2addr v13, v15

    mul-float/2addr v12, v9

    mul-float/2addr v14, v8

    add-float/2addr v12, v14

    .line 373
    aget v8, p1, v10

    sub-float/2addr v8, v13

    aput v8, p1, v11

    .line 374
    aget v8, p2, v10

    sub-float/2addr v8, v12

    aput v8, p2, v11

    .line 375
    aget v8, p1, v10

    add-float/2addr v8, v13

    aput v8, p1, v10

    .line 376
    aget v8, p2, v10

    add-float/2addr v8, v12

    aput v8, p2, v10

    add-int/lit8 v7, v7, 0x1

    goto :goto_4

    :cond_3
    add-int/2addr v6, v1

    goto :goto_3

    :cond_4
    shl-int/lit8 v1, v1, 0x1

    goto :goto_2

    :cond_5
    return-void
.end method

.method private static normalizeByStd([[F)V
    .locals 15

    move-object v0, p0

    .line 403
    array-length v1, v0

    const/4 v4, 0x0

    move v5, v4

    move v8, v5

    const-wide/16 v6, 0x0

    const-wide/16 v9, 0x0

    :goto_0
    if-ge v5, v1, :cond_1

    aget-object v11, v0, v5

    .line 404
    array-length v12, v11

    move v13, v4

    :goto_1
    if-ge v13, v12, :cond_0

    aget v14, v11, v13

    float-to-double v2, v14

    add-double/2addr v6, v2

    mul-float/2addr v14, v14

    float-to-double v2, v14

    add-double/2addr v9, v2

    add-int/lit8 v8, v8, 0x1

    add-int/lit8 v13, v13, 0x1

    goto :goto_1

    :cond_0
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    :cond_1
    int-to-double v1, v8

    div-double/2addr v6, v1

    div-double/2addr v9, v1

    mul-double/2addr v6, v6

    sub-double/2addr v9, v6

    const-wide/16 v1, 0x0

    .line 410
    invoke-static {v9, v10, v1, v2}, Ljava/lang/Math;->max(DD)D

    move-result-wide v1

    invoke-static {v1, v2}, Ljava/lang/Math;->sqrt(D)D

    move-result-wide v1

    const-wide v5, 0x3eb0c6f7a0b5ed8dL    # 1.0E-6

    add-double/2addr v1, v5

    const-wide/high16 v5, 0x3ff0000000000000L    # 1.0

    div-double/2addr v5, v1

    double-to-float v1, v5

    .line 412
    array-length v2, v0

    move v3, v4

    :goto_2
    if-ge v3, v2, :cond_3

    aget-object v5, v0, v3

    move v6, v4

    .line 413
    :goto_3
    array-length v7, v5

    if-ge v6, v7, :cond_2

    aget v7, v5, v6

    mul-float/2addr v7, v1

    aput v7, v5, v6

    add-int/lit8 v6, v6, 0x1

    goto :goto_3

    :cond_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_2

    :cond_3
    return-void
.end method

.method public static normalizeFixedLength([F)[F
    .locals 9

    .line 234
    array-length v0, p0

    .line 235
    new-array v1, v0, [F

    .line 237
    array-length v2, p0

    const-wide/16 v3, 0x0

    const/4 v5, 0x0

    move v6, v5

    :goto_0
    if-ge v6, v2, :cond_0

    aget v7, p0, v6

    float-to-double v7, v7

    add-double/2addr v3, v7

    add-int/lit8 v6, v6, 0x1

    goto :goto_0

    :cond_0
    const/4 v2, 0x1

    .line 238
    invoke-static {v0, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    int-to-double v6, v2

    div-double/2addr v3, v6

    move v2, v5

    :goto_1
    if-ge v2, v0, :cond_1

    .line 239
    aget v6, p0, v2

    float-to-double v6, v6

    sub-double/2addr v6, v3

    double-to-float v6, v6

    aput v6, v1, v2

    add-int/lit8 v2, v2, 0x1

    goto :goto_1

    .line 241
    :cond_1
    new-array p0, v0, [F

    move v2, v5

    :goto_2
    if-ge v2, v0, :cond_2

    .line 242
    aget v3, v1, v2

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v3

    aput v3, p0, v2

    add-int/lit8 v2, v2, 0x1

    goto :goto_2

    .line 243
    :cond_2
    invoke-virtual {p0}, [F->clone()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, [F

    const-wide v3, 0x4058e00000000000L    # 99.5

    invoke-static {v2, v3, v4}, Lcom/coretools/magnet/engine/DigitAudioCnn;->percentile([FD)F

    move-result v2

    const v3, 0x322bcc77    # 1.0E-8f

    cmpg-float v4, v2, v3

    if-gtz v4, :cond_4

    const/4 v2, 0x0

    move v4, v5

    :goto_3
    if-ge v4, v0, :cond_4

    .line 246
    aget v6, p0, v4

    cmpl-float v7, v6, v2

    if-lez v7, :cond_3

    move v2, v6

    :cond_3
    add-int/lit8 v4, v4, 0x1

    goto :goto_3

    :cond_4
    cmpl-float p0, v2, v3

    if-lez p0, :cond_7

    move p0, v5

    :goto_4
    if-ge p0, v0, :cond_7

    .line 251
    aget v3, v1, p0

    div-float/2addr v3, v2

    const/high16 v4, 0x3f800000    # 1.0f

    cmpl-float v6, v3, v4

    if-lez v6, :cond_5

    :goto_5
    move v3, v4

    goto :goto_6

    :cond_5
    const/high16 v4, -0x40800000    # -1.0f

    cmpg-float v6, v3, v4

    if-gez v6, :cond_6

    goto :goto_5

    .line 252
    :cond_6
    :goto_6
    aput v3, v1, p0

    add-int/lit8 p0, p0, 0x1

    goto :goto_4

    :cond_7
    const p0, 0x9c40

    new-array v2, p0, [F

    if-lt v0, p0, :cond_8

    sub-int/2addr v0, p0

    .line 257
    div-int/lit8 v0, v0, 0x2

    .line 258
    invoke-static {v1, v0, v2, v5, p0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    goto :goto_7

    :cond_8
    sub-int/2addr p0, v0

    .line 261
    div-int/lit8 p0, p0, 0x2

    .line 262
    invoke-static {v1, v5, v2, p0, v0}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    :goto_7
    return-object v2
.end method

.method public static percentile([FD)F
    .locals 6

    .line 424
    array-length v0, p0

    if-nez v0, :cond_0

    const/4 p0, 0x0

    return p0

    .line 425
    :cond_0
    invoke-virtual {p0}, [F->clone()Ljava/lang/Object;

    move-result-object p0

    check-cast p0, [F

    .line 426
    invoke-static {p0}, Ljava/util/Arrays;->sort([F)V

    const-wide/high16 v0, 0x4059000000000000L    # 100.0

    div-double/2addr p1, v0

    .line 427
    array-length v0, p0

    add-int/lit8 v0, v0, -0x1

    int-to-double v0, v0

    mul-double/2addr p1, v0

    .line 428
    invoke-static {p1, p2}, Ljava/lang/Math;->floor(D)D

    move-result-wide v0

    double-to-int v0, v0

    .line 429
    invoke-static {p1, p2}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v1

    double-to-int v1, v1

    if-ne v0, v1, :cond_1

    .line 430
    aget p0, p0, v0

    return p0

    :cond_1
    int-to-double v2, v0

    sub-double/2addr p1, v2

    .line 432
    aget v0, p0, v0

    float-to-double v2, v0

    const-wide/high16 v4, 0x3ff0000000000000L    # 1.0

    sub-double/2addr v4, p1

    mul-double/2addr v2, v4

    aget p0, p0, v1

    float-to-double v0, p0

    mul-double/2addr v0, p1

    add-double/2addr v2, v0

    double-to-float p0, v2

    return p0
.end method

.method static resample([FII)[F
    .locals 17

    move-object/from16 v0, p0

    move/from16 v1, p1

    move/from16 v2, p2

    if-eq v1, v2, :cond_5

    .line 136
    array-length v3, v0

    if-nez v3, :cond_0

    goto :goto_2

    :cond_0
    int-to-double v2, v2

    int-to-double v4, v1

    div-double v6, v2, v4

    .line 138
    array-length v1, v0

    int-to-double v8, v1

    mul-double/2addr v8, v6

    invoke-static {v8, v9}, Ljava/lang/Math;->round(D)J

    move-result-wide v8

    long-to-int v1, v8

    .line 139
    new-array v8, v1, [F

    div-double/2addr v4, v2

    .line 141
    invoke-static {v4, v5}, Ljava/lang/Math;->round(D)J

    move-result-wide v2

    long-to-int v2, v2

    const/4 v3, 0x1

    invoke-static {v3, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    const/4 v3, 0x0

    move v4, v3

    :goto_0
    if-ge v4, v1, :cond_4

    int-to-double v9, v4

    div-double/2addr v9, v6

    .line 144
    invoke-static {v9, v10}, Ljava/lang/Math;->floor(D)D

    move-result-wide v11

    double-to-int v5, v11

    int-to-double v11, v5

    sub-double/2addr v9, v11

    .line 146
    array-length v11, v0

    invoke-static {v5, v11}, Lcom/coretools/magnet/engine/DigitAudioCnn;->clamp(II)I

    move-result v11

    add-int/lit8 v12, v5, 0x1

    array-length v13, v0

    invoke-static {v12, v13}, Lcom/coretools/magnet/engine/DigitAudioCnn;->clamp(II)I

    move-result v12

    .line 147
    aget v11, v0, v11

    float-to-double v13, v11

    const-wide/high16 v15, 0x3ff0000000000000L    # 1.0

    sub-double/2addr v15, v9

    mul-double/2addr v13, v15

    aget v11, v0, v12

    float-to-double v11, v11

    mul-double/2addr v11, v9

    add-double/2addr v13, v11

    double-to-float v9, v13

    neg-int v10, v2

    .line 150
    div-int/lit8 v10, v10, 0x2

    const/4 v11, 0x0

    move v12, v3

    :goto_1
    div-int/lit8 v13, v2, 0x2

    if-gt v10, v13, :cond_2

    add-int v13, v5, v10

    if-ltz v13, :cond_1

    .line 152
    array-length v14, v0

    if-ge v13, v14, :cond_1

    .line 153
    aget v13, v0, v13

    add-float/2addr v11, v13

    add-int/lit8 v12, v12, 0x1

    :cond_1
    add-int/lit8 v10, v10, 0x1

    goto :goto_1

    :cond_2
    if-lez v12, :cond_3

    const/high16 v5, 0x3f000000    # 0.5f

    mul-float/2addr v9, v5

    int-to-float v10, v12

    div-float/2addr v11, v10

    mul-float/2addr v11, v5

    add-float/2addr v9, v11

    .line 157
    :cond_3
    aput v9, v8, v4

    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    :cond_4
    return-object v8

    :cond_5
    :goto_2
    return-object v0
.end method

.method public static segment([FI)[[I
    .locals 13

    .line 168
    div-int/lit8 v0, p1, 0x64

    const/4 v1, 0x1

    invoke-static {v1, v0}, Ljava/lang/Math;->max(II)I

    move-result v0

    .line 169
    array-length v2, p0

    div-int/2addr v2, v0

    const/4 v3, 0x0

    if-gtz v2, :cond_0

    new-array p0, v3, [[I

    return-object p0

    .line 171
    :cond_0
    new-array v4, v2, [F

    const/4 v5, 0x0

    move v6, v3

    :goto_0
    if-ge v6, v2, :cond_3

    mul-int v7, v6, v0

    const-wide/16 v8, 0x0

    move v10, v3

    :goto_1
    if-ge v10, v0, :cond_1

    add-int v11, v7, v10

    .line 177
    aget v11, p0, v11

    mul-float/2addr v11, v11

    float-to-double v11, v11

    add-double/2addr v8, v11

    add-int/lit8 v10, v10, 0x1

    goto :goto_1

    :cond_1
    int-to-double v10, v0

    div-double/2addr v8, v10

    .line 180
    invoke-static {v8, v9}, Ljava/lang/Math;->sqrt(D)D

    move-result-wide v7

    double-to-float v7, v7

    aput v7, v4, v6

    cmpl-float v8, v7, v5

    if-lez v8, :cond_2

    move v5, v7

    :cond_2
    add-int/lit8 v6, v6, 0x1

    goto :goto_0

    :cond_3
    const v6, 0x3dcccccd    # 0.1f

    mul-float/2addr v5, v6

    const v6, 0x3c23d70a    # 0.01f

    .line 183
    invoke-static {v6, v5}, Ljava/lang/Math;->max(FF)F

    move-result v5

    .line 184
    new-instance v6, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;

    const/16 v7, 0x20

    invoke-direct {v6, v7}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;-><init>(I)V

    const/4 v7, -0x1

    move v8, v3

    move v9, v7

    :goto_2
    if-ge v8, v2, :cond_7

    .line 187
    aget v10, v4, v8

    cmpl-float v10, v10, v5

    if-lez v10, :cond_4

    move v10, v1

    goto :goto_3

    :cond_4
    move v10, v3

    :goto_3
    if-eqz v10, :cond_5

    if-gez v9, :cond_5

    move v9, v8

    goto :goto_4

    :cond_5
    if-nez v10, :cond_6

    if-ltz v9, :cond_6

    mul-int/2addr v9, v0

    .line 190
    invoke-virtual {v6, v9}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->add(I)V

    mul-int v9, v8, v0

    .line 191
    invoke-virtual {v6, v9}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->add(I)V

    move v9, v7

    :cond_6
    :goto_4
    add-int/lit8 v8, v8, 0x1

    goto :goto_2

    :cond_7
    if-ltz v9, :cond_8

    mul-int/2addr v9, v0

    .line 196
    invoke-virtual {v6, v9}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->add(I)V

    .line 197
    array-length p0, p0

    invoke-virtual {v6, p0}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->add(I)V

    .line 199
    :cond_8
    invoke-virtual {v6}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->toArray()[I

    move-result-object p0

    .line 201
    new-instance v0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;

    array-length v2, p0

    invoke-direct {v0, v2}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;-><init>(I)V

    move v2, v3

    .line 202
    :goto_5
    array-length v4, p0

    const/4 v5, 0x2

    if-ge v2, v4, :cond_a

    .line 203
    aget v4, p0, v2

    add-int/lit8 v6, v2, 0x1

    aget v6, p0, v6

    .line 204
    invoke-virtual {v0}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->size()I

    move-result v7

    if-lt v7, v5, :cond_9

    .line 205
    invoke-virtual {v0}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->size()I

    move-result v7

    sub-int/2addr v7, v1

    invoke-virtual {v0, v7}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->get(I)I

    move-result v7

    .line 206
    invoke-virtual {v0}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->size()I

    move-result v8

    sub-int/2addr v8, v5

    invoke-virtual {v0, v8}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->get(I)I

    sub-int v5, v4, v7

    const-wide v7, 0x3fcc28f5c28f5c29L    # 0.22

    int-to-double v9, p1

    mul-double/2addr v9, v7

    double-to-int v7, v9

    if-ge v5, v7, :cond_9

    .line 208
    invoke-virtual {v0}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->size()I

    move-result v4

    sub-int/2addr v4, v1

    invoke-virtual {v0, v4, v6}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->set(II)V

    goto :goto_6

    .line 212
    :cond_9
    invoke-virtual {v0, v4}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->add(I)V

    .line 213
    invoke-virtual {v0, v6}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->add(I)V

    :goto_6
    add-int/lit8 v2, v2, 0x2

    goto :goto_5

    .line 215
    :cond_a
    new-instance p0, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;

    invoke-virtual {v0}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->size()I

    move-result v2

    invoke-direct {p0, v2}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;-><init>(I)V

    move v2, v3

    .line 216
    :goto_7
    invoke-virtual {v0}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->size()I

    move-result v4

    if-ge v2, v4, :cond_c

    .line 217
    invoke-virtual {v0, v2}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->get(I)I

    move-result v4

    add-int/lit8 v6, v2, 0x1

    invoke-virtual {v0, v6}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->get(I)I

    move-result v6

    sub-int v7, v6, v4

    const-wide v8, 0x3fc3333333333333L    # 0.15

    int-to-double v10, p1

    mul-double/2addr v10, v8

    double-to-int v8, v10

    if-lt v7, v8, :cond_b

    .line 219
    invoke-virtual {p0, v4}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->add(I)V

    .line 220
    invoke-virtual {p0, v6}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->add(I)V

    :cond_b
    add-int/lit8 v2, v2, 0x2

    goto :goto_7

    .line 223
    :cond_c
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->size()I

    move-result p1

    div-int/2addr p1, v5

    filled-new-array {p1, v5}, [I

    move-result-object p1

    sget-object v0, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    invoke-static {v0, p1}, Ljava/lang/reflect/Array;->newInstance(Ljava/lang/Class;[I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, [[I

    .line 224
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/DigitAudioCnn$IntList;->toArray()[I

    move-result-object p0

    move v0, v3

    .line 225
    :goto_8
    array-length v2, p1

    if-ge v0, v2, :cond_d

    .line 226
    aget-object v2, p1, v0

    mul-int/lit8 v4, v0, 0x2

    aget v5, p0, v4

    aput v5, v2, v3

    add-int/2addr v4, v1

    .line 227
    aget v4, p0, v4

    aput v4, v2, v1

    add-int/lit8 v0, v0, 0x1

    goto :goto_8

    :cond_d
    return-object p1
.end method


# virtual methods
.method public features([F)[[[F
    .locals 19

    move-object/from16 v0, p0

    move-object/from16 v1, p1

    .line 269
    array-length v2, v1

    const/16 v3, 0x190

    sub-int/2addr v2, v3

    int-to-double v4, v2

    const-wide/high16 v6, 0x4064000000000000L    # 160.0

    div-double/2addr v4, v6

    invoke-static {v4, v5}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v4

    double-to-int v2, v4

    const/4 v4, 0x1

    add-int/2addr v2, v4

    const/16 v5, 0xf9

    if-le v2, v5, :cond_0

    move v2, v5

    :cond_0
    const/16 v6, 0x28

    .line 271
    filled-new-array {v6, v2}, [I

    move-result-object v7

    sget-object v8, Ljava/lang/Float;->TYPE:Ljava/lang/Class;

    invoke-static {v8, v7}, Ljava/lang/reflect/Array;->newInstance(Ljava/lang/Class;[I)Ljava/lang/Object;

    move-result-object v7

    check-cast v7, [[F

    const/16 v8, 0x200

    new-array v9, v8, [F

    new-array v10, v8, [F

    new-array v11, v8, [F

    const/4 v13, 0x0

    :goto_0
    if-ge v13, v2, :cond_6

    mul-int/lit16 v14, v13, 0xa0

    const/4 v15, 0x0

    :goto_1
    if-ge v15, v8, :cond_2

    add-int v8, v14, v15

    .line 280
    array-length v4, v1

    const/16 v16, 0x0

    if-ge v8, v4, :cond_1

    if-ge v15, v3, :cond_1

    aget v4, v1, v8

    iget-object v8, v0, Lcom/coretools/magnet/engine/DigitAudioCnn;->hamming:[F

    aget v8, v8, v15

    mul-float/2addr v4, v8

    goto :goto_2

    :cond_1
    move/from16 v4, v16

    .line 281
    :goto_2
    aput v4, v11, v15

    .line 282
    aput v4, v9, v15

    .line 283
    aput v16, v10, v15

    add-int/lit8 v15, v15, 0x1

    const/4 v4, 0x1

    const/16 v8, 0x200

    goto :goto_1

    .line 285
    :cond_2
    invoke-direct {v0, v9, v10}, Lcom/coretools/magnet/engine/DigitAudioCnn;->fft([F[F)V

    const/16 v4, 0x101

    new-array v4, v4, [F

    const/4 v8, 0x0

    :goto_3
    const/16 v14, 0x100

    if-gt v8, v14, :cond_3

    .line 289
    aget v14, v9, v8

    mul-float/2addr v14, v14

    aget v15, v10, v8

    mul-float/2addr v15, v15

    add-float/2addr v14, v15

    const/high16 v15, 0x44000000    # 512.0f

    div-float/2addr v14, v15

    aput v14, v4, v8

    add-int/lit8 v8, v8, 0x1

    goto :goto_3

    :cond_3
    const/4 v8, 0x0

    :goto_4
    if-ge v8, v6, :cond_5

    .line 293
    sget-object v15, Lcom/coretools/magnet/engine/MelFilterbank;->FB:[[F

    aget-object v15, v15, v8

    const/4 v3, 0x0

    const-wide/16 v5, 0x0

    :goto_5
    if-gt v3, v14, :cond_4

    .line 295
    aget v17, v15, v3

    aget v18, v4, v3

    mul-float v14, v17, v18

    move/from16 v18, v13

    float-to-double v12, v14

    add-double/2addr v5, v12

    add-int/lit8 v3, v3, 0x1

    move/from16 v13, v18

    const/16 v14, 0x100

    goto :goto_5

    :cond_4
    move/from16 v18, v13

    .line 296
    aget-object v3, v7, v8

    const-wide v12, 0x3ddb7cdfd9d7bdbbL    # 1.0E-10

    invoke-static {v5, v6, v12, v13}, Ljava/lang/Math;->max(DD)D

    move-result-wide v5

    invoke-static {v5, v6}, Ljava/lang/Math;->log(D)D

    move-result-wide v5

    double-to-float v5, v5

    aput v5, v3, v18

    add-int/lit8 v8, v8, 0x1

    move/from16 v13, v18

    const/16 v3, 0x190

    const/16 v5, 0xf9

    const/16 v6, 0x28

    const/16 v14, 0x100

    goto :goto_4

    :cond_5
    move/from16 v18, v13

    add-int/lit8 v13, v18, 0x1

    const/16 v3, 0x190

    const/4 v4, 0x1

    const/16 v5, 0xf9

    const/16 v6, 0x28

    const/16 v8, 0x200

    goto/16 :goto_0

    :cond_6
    move v3, v6

    .line 301
    filled-new-array {v3, v2}, [I

    move-result-object v1

    sget-object v3, Ljava/lang/Float;->TYPE:Ljava/lang/Class;

    invoke-static {v3, v1}, Ljava/lang/reflect/Array;->newInstance(Ljava/lang/Class;[I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [[F

    const-wide/high16 v3, 0x4024000000000000L    # 10.0

    .line 302
    invoke-static {v3, v4}, Ljava/lang/Math;->log(D)D

    move-result-wide v5

    div-double/2addr v3, v5

    double-to-float v3, v3

    mul-int/lit8 v4, v2, 0x28

    .line 303
    new-array v5, v4, [F

    const/4 v6, 0x0

    const/4 v8, 0x0

    :goto_6
    const/16 v9, 0x28

    if-ge v6, v9, :cond_8

    const/4 v9, 0x0

    :goto_7
    if-ge v9, v2, :cond_7

    .line 307
    aget-object v10, v1, v6

    aget-object v11, v7, v6

    aget v11, v11, v9

    mul-float/2addr v11, v3

    aput v11, v10, v9

    add-int/lit8 v10, v8, 0x1

    .line 308
    aput v11, v5, v8

    add-int/lit8 v9, v9, 0x1

    move v8, v10

    goto :goto_7

    :cond_7
    add-int/lit8 v6, v6, 0x1

    goto :goto_6

    :cond_8
    const-wide v6, 0x4058c00000000000L    # 99.0

    .line 310
    invoke-static {v5, v6, v7}, Lcom/coretools/magnet/engine/DigitAudioCnn;->percentile([FD)F

    move-result v3

    const/4 v5, 0x0

    const-wide/16 v6, 0x0

    :goto_8
    const/16 v8, 0x28

    if-ge v5, v8, :cond_c

    const/4 v8, 0x0

    :goto_9
    if-ge v8, v2, :cond_b

    .line 314
    aget-object v9, v1, v5

    aget v10, v9, v8

    sub-float/2addr v10, v3

    const/high16 v11, 0x40400000    # 3.0f

    cmpl-float v12, v10, v11

    if-lez v12, :cond_9

    :goto_a
    move v10, v11

    goto :goto_b

    :cond_9
    const/high16 v11, -0x3d600000    # -80.0f

    cmpg-float v12, v10, v11

    if-gez v12, :cond_a

    goto :goto_a

    .line 316
    :cond_a
    :goto_b
    aput v10, v9, v8

    float-to-double v9, v10

    add-double/2addr v6, v9

    add-int/lit8 v8, v8, 0x1

    goto :goto_9

    :cond_b
    add-int/lit8 v5, v5, 0x1

    goto :goto_8

    :cond_c
    int-to-double v3, v4

    div-double/2addr v6, v3

    const/4 v5, 0x0

    const/16 v8, 0x28

    const-wide/16 v14, 0x0

    :goto_c
    if-ge v5, v8, :cond_e

    const/4 v8, 0x0

    :goto_d
    if-ge v8, v2, :cond_d

    .line 323
    aget-object v9, v1, v5

    aget v9, v9, v8

    float-to-double v9, v9

    sub-double/2addr v9, v6

    mul-double/2addr v9, v9

    add-double/2addr v14, v9

    add-int/lit8 v8, v8, 0x1

    goto :goto_d

    :cond_d
    add-int/lit8 v5, v5, 0x1

    const/16 v8, 0x28

    goto :goto_c

    :cond_e
    div-double/2addr v14, v3

    .line 326
    invoke-static {v14, v15}, Ljava/lang/Math;->sqrt(D)D

    move-result-wide v3

    double-to-float v3, v3

    const/16 v4, 0x28

    .line 327
    filled-new-array {v4, v2}, [I

    move-result-object v5

    sget-object v8, Ljava/lang/Float;->TYPE:Ljava/lang/Class;

    invoke-static {v8, v5}, Ljava/lang/reflect/Array;->newInstance(Ljava/lang/Class;[I)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, [[F

    const/4 v8, 0x0

    :goto_e
    const/high16 v9, 0x40a00000    # 5.0f

    if-ge v8, v4, :cond_12

    const/4 v4, 0x0

    :goto_f
    if-ge v4, v2, :cond_11

    .line 330
    aget-object v10, v1, v8

    aget v10, v10, v4

    double-to-float v11, v6

    sub-float/2addr v10, v11

    const v11, 0x358637bd    # 1.0E-6f

    add-float/2addr v11, v3

    div-float/2addr v10, v11

    .line 331
    aget-object v11, v5, v8

    cmpl-float v12, v10, v9

    if-lez v12, :cond_f

    move v10, v9

    goto :goto_10

    :cond_f
    const/high16 v12, -0x3f600000    # -5.0f

    cmpg-float v13, v10, v12

    if-gez v13, :cond_10

    move v10, v12

    :cond_10
    :goto_10
    aput v10, v11, v4

    add-int/lit8 v4, v4, 0x1

    goto :goto_f

    :cond_11
    add-int/lit8 v8, v8, 0x1

    const/16 v4, 0x28

    goto :goto_e

    .line 334
    :cond_12
    invoke-static {v5}, Lcom/coretools/magnet/engine/DigitAudioCnn;->delta([[F)[[F

    move-result-object v1

    .line 335
    invoke-static {v1}, Lcom/coretools/magnet/engine/DigitAudioCnn;->normalizeByStd([[F)V

    .line 336
    invoke-static {v1, v9}, Lcom/coretools/magnet/engine/DigitAudioCnn;->clipInPlace([[FF)V

    .line 337
    invoke-static {v1}, Lcom/coretools/magnet/engine/DigitAudioCnn;->delta([[F)[[F

    move-result-object v3

    .line 338
    invoke-static {v3}, Lcom/coretools/magnet/engine/DigitAudioCnn;->normalizeByStd([[F)V

    .line 339
    invoke-static {v3, v9}, Lcom/coretools/magnet/engine/DigitAudioCnn;->clipInPlace([[FF)V

    const/4 v4, 0x3

    const/16 v6, 0x28

    const/16 v7, 0xf9

    .line 342
    filled-new-array {v4, v6, v7}, [I

    move-result-object v4

    sget-object v7, Ljava/lang/Float;->TYPE:Ljava/lang/Class;

    invoke-static {v7, v4}, Ljava/lang/reflect/Array;->newInstance(Ljava/lang/Class;[I)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, [[[F

    const/4 v7, 0x0

    :goto_11
    if-ge v7, v6, :cond_13

    .line 344
    aget-object v8, v5, v7

    const/4 v9, 0x0

    aget-object v10, v4, v9

    aget-object v10, v10, v7

    invoke-static {v8, v9, v10, v9, v2}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 345
    aget-object v8, v1, v7

    const/4 v10, 0x1

    aget-object v11, v4, v10

    aget-object v11, v11, v7

    invoke-static {v8, v9, v11, v9, v2}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 346
    aget-object v8, v3, v7

    const/4 v11, 0x2

    aget-object v11, v4, v11

    aget-object v11, v11, v7

    invoke-static {v8, v9, v11, v9, v2}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    add-int/lit8 v7, v7, 0x1

    goto :goto_11

    :cond_13
    return-object v4
.end method
