.class public Lcom/coretools/magnet/engine/HttpDownloader;
.super Ljava/lang/Object;
.source "HttpDownloader.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/engine/HttpDownloader$Probe;,
        Lcom/coretools/magnet/engine/HttpDownloader$CancelledException;
    }
.end annotation


# static fields
.field public static final CHUNK_SIZE:I = 0x400000

.field public static final CONNECT_TIMEOUT_MS:I = 0x3a98

.field public static final DEFAULT_THREADS:I = 0x4

.field public static final IO_TIMEOUT_MS:I = 0x9c40

.field public static final MAX_REDIRECTS:I = 0x5

.field public static final MAX_RETRY:I = 0x6

.field public static final MAX_THREADS:I = 0x8

.field private static final NONE:Lcom/coretools/magnet/engine/DownloadListener;

.field public static final PROGRESS_INTERVAL_MS:I = 0x12c

.field private static final USER_AGENT:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"


# instance fields
.field private volatile cancelled:Z

.field private completed:Ljava/util/BitSet;

.field private final fileLock:Ljava/lang/Object;

.field private metaFile:Ljava/io/File;

.field private final progressLock:Ljava/lang/Object;

.field private final proxy:Ljava/net/Proxy;

.field private final received:Ljava/util/concurrent/atomic/AtomicLong;

.field private volatile speed:D

.field private totalBytes:J

.field private final written:Ljava/util/concurrent/atomic/AtomicLong;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 804
    new-instance v0, Lcom/coretools/magnet/engine/HttpDownloader$2;

    invoke-direct {v0}, Lcom/coretools/magnet/engine/HttpDownloader$2;-><init>()V

    sput-object v0, Lcom/coretools/magnet/engine/HttpDownloader;->NONE:Lcom/coretools/magnet/engine/DownloadListener;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 86
    invoke-direct {p0, v0}, Lcom/coretools/magnet/engine/HttpDownloader;-><init>(Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 3

    .line 90
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 66
    new-instance v0, Ljava/util/concurrent/atomic/AtomicLong;

    const-wide/16 v1, 0x0

    invoke-direct {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicLong;-><init>(J)V

    iput-object v0, p0, Lcom/coretools/magnet/engine/HttpDownloader;->written:Ljava/util/concurrent/atomic/AtomicLong;

    .line 68
    new-instance v0, Ljava/util/concurrent/atomic/AtomicLong;

    invoke-direct {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicLong;-><init>(J)V

    iput-object v0, p0, Lcom/coretools/magnet/engine/HttpDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    .line 70
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/engine/HttpDownloader;->fileLock:Ljava/lang/Object;

    .line 78
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/engine/HttpDownloader;->progressLock:Ljava/lang/Object;

    .line 91
    iput-object p1, p0, Lcom/coretools/magnet/engine/HttpDownloader;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method static synthetic access$100(Lcom/coretools/magnet/engine/HttpDownloader;)Z
    .locals 0

    .line 43
    iget-boolean p0, p0, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    return p0
.end method

.method static synthetic access$200(Lcom/coretools/magnet/engine/HttpDownloader;Ljava/lang/String;Ljava/io/RandomAccessFile;JJ)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 43
    invoke-direct/range {p0 .. p6}, Lcom/coretools/magnet/engine/HttpDownloader;->fetchChunk(Ljava/lang/String;Ljava/io/RandomAccessFile;JJ)V

    return-void
.end method

.method static synthetic access$300(Lcom/coretools/magnet/engine/HttpDownloader;I)V
    .locals 0

    .line 43
    invoke-direct {p0, p1}, Lcom/coretools/magnet/engine/HttpDownloader;->markComplete(I)V

    return-void
.end method

.method private static adaptiveThreads(JI)I
    .locals 2

    const-wide/32 v0, 0x800000

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    const/4 p0, 0x2

    .line 713
    invoke-static {p2, p0}, Ljava/lang/Math;->min(II)I

    move-result p0

    const/4 p1, 0x1

    invoke-static {p1, p0}, Ljava/lang/Math;->max(II)I

    move-result p0

    return p0

    :cond_0
    const-wide/32 v0, 0x4000000

    cmp-long p0, p0, v0

    if-ltz p0, :cond_1

    const/16 p0, 0x8

    return p0

    :cond_1
    return p2
.end method

.method private static clampThreads(I)I
    .locals 1

    if-gtz p0, :cond_0

    const/4 p0, 0x4

    return p0

    :cond_0
    const/16 v0, 0x8

    .line 700
    invoke-static {v0, p0}, Ljava/lang/Math;->min(II)I

    move-result p0

    const/4 v0, 0x1

    invoke-static {v0, p0}, Ljava/lang/Math;->max(II)I

    move-result p0

    return p0
.end method

.method private static closeQuietly(Ljava/io/InputStream;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 779
    :try_start_0
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private static contentLength(Ljava/net/HttpURLConnection;)J
    .locals 2

    .line 669
    :try_start_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->getContentLength()I

    move-result p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    int-to-long v0, p0

    return-wide v0

    :catchall_0
    const-wide/16 v0, -0x1

    return-wide v0
.end method

.method private static disconnect(Ljava/net/HttpURLConnection;)V
    .locals 0

    if-eqz p0, :cond_0

    .line 788
    :try_start_0
    invoke-virtual {p0}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    return-void
.end method

.method private downloadRanges(Ljava/lang/String;Ljava/io/RandomAccessFile;JILcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 23
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    move-object/from16 v11, p0

    move-wide/from16 v12, p3

    move-object/from16 v0, p6

    const-wide/32 v14, 0x400000

    add-long v1, v12, v14

    const-wide/16 v3, 0x1

    sub-long/2addr v1, v3

    .line 430
    div-long/2addr v1, v14

    long-to-int v1, v1

    move/from16 v2, p5

    .line 431
    invoke-static {v2, v1}, Ljava/lang/Math;->min(II)I

    move-result v1

    const/4 v10, 0x1

    invoke-static {v10, v1}, Ljava/lang/Math;->max(II)I

    move-result v1

    .line 433
    invoke-static {v1}, Ljava/util/concurrent/Executors;->newFixedThreadPool(I)Ljava/util/concurrent/ExecutorService;

    move-result-object v9

    .line 434
    new-instance v7, Ljava/util/concurrent/atomic/AtomicReference;

    const/4 v1, 0x0

    invoke-direct {v7, v1}, Ljava/util/concurrent/atomic/AtomicReference;-><init>(Ljava/lang/Object;)V

    const-wide/16 v16, 0x0

    move-wide/from16 v18, v16

    :goto_0
    cmp-long v1, v18, v12

    if-gez v1, :cond_1

    .line 437
    div-long v1, v18, v14

    long-to-int v8, v1

    .line 439
    iget-object v1, v11, Lcom/coretools/magnet/engine/HttpDownloader;->progressLock:Ljava/lang/Object;

    monitor-enter v1

    .line 440
    :try_start_0
    iget-object v2, v11, Lcom/coretools/magnet/engine/HttpDownloader;->completed:Ljava/util/BitSet;

    invoke-virtual {v2, v8}, Ljava/util/BitSet;->get(I)Z

    move-result v2

    if-eqz v2, :cond_0

    .line 441
    monitor-exit v1

    move-object v0, v9

    move-wide v2, v14

    move-object v15, v7

    goto :goto_1

    .line 443
    :cond_0
    monitor-exit v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    sub-long v1, v12, v18

    .line 445
    invoke-static {v14, v15, v1, v2}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v20

    .line 446
    new-instance v5, Lcom/coretools/magnet/engine/HttpDownloader$1;

    move-object v1, v5

    move-object/from16 v2, p0

    move-object/from16 v3, p1

    move-object/from16 v4, p2

    move-object v14, v5

    move-wide/from16 v5, v18

    move-object v15, v7

    move/from16 v22, v8

    move-wide/from16 v7, v20

    move-object v0, v9

    move/from16 v9, v22

    move-object v10, v15

    invoke-direct/range {v1 .. v10}, Lcom/coretools/magnet/engine/HttpDownloader$1;-><init>(Lcom/coretools/magnet/engine/HttpDownloader;Ljava/lang/String;Ljava/io/RandomAccessFile;JJILjava/util/concurrent/atomic/AtomicReference;)V

    invoke-interface {v0, v14}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    const-wide/32 v2, 0x400000

    :goto_1
    add-long v18, v18, v2

    move-object v9, v0

    move-object v7, v15

    const/4 v10, 0x1

    move-object/from16 v0, p6

    move-wide v14, v2

    goto :goto_0

    :catchall_0
    move-exception v0

    .line 443
    :try_start_1
    monitor-exit v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0

    :cond_1
    move-object v15, v7

    move-object v0, v9

    .line 467
    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdown()V

    .line 470
    iget-object v1, v11, Lcom/coretools/magnet/engine/HttpDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v1}, Ljava/util/concurrent/atomic/AtomicLong;->get()J

    move-result-wide v1

    invoke-static {v1, v2, v12, v13}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v1

    .line 471
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    .line 475
    :goto_2
    :try_start_2
    sget-object v5, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v6, 0x12c

    invoke-interface {v0, v6, v7, v5}, Ljava/util/concurrent/ExecutorService;->awaitTermination(JLjava/util/concurrent/TimeUnit;)Z

    move-result v5
    :try_end_2
    .catch Ljava/lang/InterruptedException; {:try_start_2 .. :try_end_2} :catch_1

    .line 481
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v6

    .line 482
    iget-object v8, v11, Lcom/coretools/magnet/engine/HttpDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v8}, Ljava/util/concurrent/atomic/AtomicLong;->get()J

    move-result-wide v8

    invoke-static {v8, v9, v12, v13}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v8

    sub-long v12, v6, v3

    cmp-long v10, v12, v16

    if-lez v10, :cond_3

    sub-long v1, v8, v1

    long-to-double v1, v1

    const-wide v3, 0x408f400000000000L    # 1000.0

    mul-double/2addr v1, v3

    long-to-double v3, v12

    div-double/2addr v1, v3

    .line 486
    iget-wide v3, v11, Lcom/coretools/magnet/engine/HttpDownloader;->speed:D

    const-wide/16 v12, 0x0

    cmpg-double v3, v3, v12

    if-gtz v3, :cond_2

    goto :goto_3

    :cond_2
    iget-wide v3, v11, Lcom/coretools/magnet/engine/HttpDownloader;->speed:D

    const-wide v12, 0x3fe6666666666666L    # 0.7

    mul-double/2addr v3, v12

    const-wide v12, 0x3fd3333333333333L    # 0.3

    mul-double/2addr v1, v12

    add-double/2addr v1, v3

    :goto_3
    iput-wide v1, v11, Lcom/coretools/magnet/engine/HttpDownloader;->speed:D

    move-wide/from16 v18, v6

    move-wide v12, v8

    goto :goto_4

    :cond_3
    move-wide v12, v1

    move-wide/from16 v18, v3

    :goto_4
    if-eqz v5, :cond_4

    :goto_5
    const/4 v0, 0x1

    goto :goto_6

    .line 493
    :cond_4
    iget-boolean v1, v11, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-eqz v1, :cond_5

    .line 494
    invoke-interface {v0}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    .line 496
    :try_start_3
    sget-object v1, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v2, 0xbb8

    invoke-interface {v0, v2, v3, v1}, Ljava/util/concurrent/ExecutorService;->awaitTermination(JLjava/util/concurrent/TimeUnit;)Z
    :try_end_3
    .catch Ljava/lang/InterruptedException; {:try_start_3 .. :try_end_3} :catch_0

    goto :goto_5

    .line 498
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    goto :goto_5

    .line 502
    :cond_5
    iget-wide v6, v11, Lcom/coretools/magnet/engine/HttpDownloader;->speed:D

    move-object/from16 v1, p6

    move-wide v2, v8

    move-wide/from16 v4, p3

    invoke-interface/range {v1 .. v7}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V

    move-wide v1, v12

    move-wide/from16 v3, v18

    move-wide/from16 v12, p3

    goto :goto_2

    .line 477
    :catch_1
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    const/4 v0, 0x1

    .line 478
    iput-boolean v0, v11, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    .line 505
    :goto_6
    iget-boolean v1, v11, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    const/4 v2, 0x0

    if-eqz v1, :cond_6

    const-string v0, "\u5df2\u53d6\u6d88"

    move-object/from16 v1, p6

    .line 506
    invoke-interface {v1, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v2

    :cond_6
    move-object/from16 v1, p6

    .line 509
    invoke-virtual {v15}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    if-eqz v3, :cond_7

    .line 511
    invoke-interface {v1, v3}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v2

    :cond_7
    return v0
.end method

.method private downloadStream(Ljava/lang/String;Ljava/io/RandomAccessFile;JLcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 20
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    move-object/from16 v1, p0

    move-object/from16 v0, p2

    move-object/from16 v9, p5

    const-string v2, "HTTP "

    const/4 v3, 0x0

    .line 608
    :try_start_0
    invoke-direct/range {p0 .. p1}, Lcom/coretools/magnet/engine/HttpDownloader;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object v10
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 609
    :try_start_1
    invoke-virtual {v10}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v4

    const/16 v5, 0xc8

    const/4 v11, 0x0

    if-lt v4, v5, :cond_5

    const/16 v5, 0x12b

    if-le v4, v5, :cond_0

    goto/16 :goto_3

    .line 614
    :cond_0
    invoke-virtual {v10}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v12
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    const-wide/16 v2, 0x0

    .line 615
    :try_start_2
    invoke-virtual {v0, v2, v3}, Ljava/io/RandomAccessFile;->seek(J)V

    const/high16 v4, 0x10000

    new-array v13, v4, [B

    .line 618
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    move-wide v6, v4

    move-wide v4, v2

    .line 621
    :goto_0
    iget-boolean v8, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-nez v8, :cond_2

    invoke-virtual {v12, v13}, Ljava/io/InputStream;->read([B)I

    move-result v8

    if-lez v8, :cond_2

    .line 622
    invoke-virtual {v0, v13, v11, v8}, Ljava/io/RandomAccessFile;->write([BII)V

    int-to-long v14, v8

    add-long/2addr v14, v4

    .line 624
    iget-object v4, v1, Lcom/coretools/magnet/engine/HttpDownloader;->written:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v4, v14, v15}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    .line 625
    iget-object v4, v1, Lcom/coretools/magnet/engine/HttpDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v4, v14, v15}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    .line 626
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v16

    sub-long v4, v16, v6

    const-wide/16 v18, 0x12c

    cmp-long v8, v4, v18

    if-ltz v8, :cond_1

    sub-long v2, v14, v2

    long-to-double v2, v2

    const-wide v6, 0x408f400000000000L    # 1000.0

    mul-double/2addr v2, v6

    long-to-double v4, v4

    div-double/2addr v2, v4

    .line 628
    iput-wide v2, v1, Lcom/coretools/magnet/engine/HttpDownloader;->speed:D

    .line 631
    iget-wide v7, v1, Lcom/coretools/magnet/engine/HttpDownloader;->speed:D

    move-object/from16 v2, p5

    move-wide v3, v14

    move-wide/from16 v5, p3

    invoke-interface/range {v2 .. v8}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V

    move-wide v2, v14

    move-wide/from16 v6, v16

    :cond_1
    move-wide v4, v14

    goto :goto_0

    .line 634
    :cond_2
    iget-boolean v0, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-eqz v0, :cond_3

    const-string v0, "\u5df2\u53d6\u6d88"

    .line 635
    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 645
    :goto_1
    invoke-static {v12}, Lcom/coretools/magnet/engine/HttpDownloader;->closeQuietly(Ljava/io/InputStream;)V

    .line 646
    :goto_2
    invoke-static {v10}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    return v11

    :cond_3
    cmp-long v0, v4, p3

    if-eqz v0, :cond_4

    .line 639
    :try_start_3
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "\u7f3a "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sub-long v2, p3, v4

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v2, " \u5b57\u8282\uff08\u5355\u6d41\u4e14\u670d\u52a1\u7aef\u4e0d\u652f\u6301 Range\uff0c\u65e0\u6cd5\u7eed\u4f20\uff09"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    goto :goto_1

    .line 642
    :cond_4
    iget-wide v7, v1, Lcom/coretools/magnet/engine/HttpDownloader;->speed:D

    move-object/from16 v2, p5

    move-wide v3, v4

    move-wide/from16 v5, p3

    invoke-interface/range {v2 .. v8}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 645
    invoke-static {v12}, Lcom/coretools/magnet/engine/HttpDownloader;->closeQuietly(Ljava/io/InputStream;)V

    .line 646
    invoke-static {v10}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    const/4 v0, 0x1

    return v0

    :catchall_0
    move-exception v0

    move-object v3, v12

    goto :goto_4

    .line 611
    :cond_5
    :goto_3
    :try_start_4
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    .line 645
    invoke-static {v3}, Lcom/coretools/magnet/engine/HttpDownloader;->closeQuietly(Ljava/io/InputStream;)V

    goto :goto_2

    :catchall_1
    move-exception v0

    goto :goto_4

    :catchall_2
    move-exception v0

    move-object v10, v3

    :goto_4
    invoke-static {v3}, Lcom/coretools/magnet/engine/HttpDownloader;->closeQuietly(Ljava/io/InputStream;)V

    .line 646
    invoke-static {v10}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    .line 647
    throw v0
.end method

.method private fetchChunk(Ljava/lang/String;Ljava/io/RandomAccessFile;JJ)V
    .locals 17
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    move-object/from16 v1, p0

    move-wide/from16 v2, p5

    long-to-int v0, v2

    .line 524
    new-array v4, v0, [B

    const/4 v5, 0x0

    move v6, v5

    move v7, v6

    :cond_0
    :goto_0
    int-to-long v8, v6

    cmp-long v0, v8, v2

    if-gez v0, :cond_f

    .line 529
    iget-boolean v0, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-nez v0, :cond_e

    add-long v8, p3, v8

    add-long v10, p3, v2

    const-wide/16 v12, 0x1

    sub-long/2addr v10, v12

    const/4 v12, 0x6

    .line 537
    :try_start_0
    invoke-direct/range {p0 .. p1}, Lcom/coretools/magnet/engine/HttpDownloader;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object v14
    :try_end_0
    .catch Lcom/coretools/magnet/engine/HttpDownloader$CancelledException; {:try_start_0 .. :try_end_0} :catch_5
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_4
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    :try_start_1
    const-string v0, "Range"

    .line 538
    new-instance v15, Ljava/lang/StringBuilder;

    invoke-direct {v15}, Ljava/lang/StringBuilder;-><init>()V

    const-string v13, "bytes="

    invoke-virtual {v15, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v8, v9}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v13, "-"

    invoke-virtual {v15, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v15, v10, v11}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {v15}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v14, v0, v10}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 539
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v0

    const/16 v10, 0xc8

    if-ne v0, v10, :cond_2

    const-wide/16 v10, 0x0

    cmp-long v0, v8, v10

    if-nez v0, :cond_1

    goto :goto_1

    .line 543
    :cond_1
    new-instance v0, Ljava/io/IOException;

    const-string v8, "\u670d\u52a1\u7aef\u4e0d\u652f\u6301 Range\uff08\u8fd4\u56de 200\uff09\uff0c\u65e0\u6cd5\u7eed\u4f20"

    invoke-direct {v0, v8}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    :cond_2
    const/16 v8, 0xce

    if-ne v0, v8, :cond_9

    .line 549
    :goto_1
    invoke-virtual {v14}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v13
    :try_end_1
    .catch Lcom/coretools/magnet/engine/HttpDownloader$CancelledException; {:try_start_1 .. :try_end_1} :catch_3
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_2
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    const/high16 v0, 0x10000

    :try_start_2
    new-array v0, v0, [B

    .line 552
    :goto_2
    iget-boolean v8, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-nez v8, :cond_3

    int-to-long v8, v6

    cmp-long v10, v8, v2

    if-gez v10, :cond_3

    invoke-virtual {v13, v0}, Ljava/io/InputStream;->read([B)I

    move-result v10

    if-lez v10, :cond_3

    int-to-long v10, v10

    sub-long v8, v2, v8

    .line 553
    invoke-static {v10, v11, v8, v9}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v8

    long-to-int v8, v8

    .line 554
    invoke-static {v0, v5, v4, v6, v8}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    add-int/2addr v6, v8

    .line 556
    iget-object v9, v1, Lcom/coretools/magnet/engine/HttpDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    int-to-long v10, v8

    invoke-virtual {v9, v10, v11}, Ljava/util/concurrent/atomic/AtomicLong;->addAndGet(J)J

    goto :goto_2

    .line 558
    :cond_3
    iget-boolean v0, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z
    :try_end_2
    .catch Lcom/coretools/magnet/engine/HttpDownloader$CancelledException; {:try_start_2 .. :try_end_2} :catch_1
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-nez v0, :cond_8

    int-to-long v8, v6

    cmp-long v0, v8, v2

    if-ltz v0, :cond_5

    .line 583
    invoke-static {v13}, Lcom/coretools/magnet/engine/HttpDownloader;->closeQuietly(Ljava/io/InputStream;)V

    .line 586
    iget-boolean v5, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-nez v5, :cond_4

    if-gez v0, :cond_f

    .line 587
    :cond_4
    invoke-static {v14}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    goto/16 :goto_8

    :cond_5
    add-int/lit8 v7, v7, 0x1

    if-gt v7, v12, :cond_7

    const-wide/16 v8, 0x12c

    int-to-long v10, v7

    mul-long/2addr v10, v8

    .line 569
    :try_start_3
    invoke-static {v10, v11}, Lcom/coretools/magnet/engine/HttpDownloader;->sleepQuiet(J)V
    :try_end_3
    .catch Lcom/coretools/magnet/engine/HttpDownloader$CancelledException; {:try_start_3 .. :try_end_3} :catch_1
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_0
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 583
    invoke-static {v13}, Lcom/coretools/magnet/engine/HttpDownloader;->closeQuietly(Ljava/io/InputStream;)V

    .line 586
    iget-boolean v8, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-nez v8, :cond_6

    if-gez v0, :cond_0

    .line 587
    :cond_6
    :goto_3
    invoke-static {v14}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    goto/16 :goto_0

    .line 567
    :cond_7
    :try_start_4
    new-instance v0, Ljava/io/IOException;

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "\u65ad\u6d41\u91cd\u8bd5 6 \u6b21\u4ecd\u5931\u8d25\uff08\u5df2\u6536 "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v9, "/"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v9, "B\uff09"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-direct {v0, v8}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 559
    :cond_8
    new-instance v0, Lcom/coretools/magnet/engine/HttpDownloader$CancelledException;

    invoke-direct {v0}, Lcom/coretools/magnet/engine/HttpDownloader$CancelledException;-><init>()V

    throw v0
    :try_end_4
    .catch Lcom/coretools/magnet/engine/HttpDownloader$CancelledException; {:try_start_4 .. :try_end_4} :catch_1
    .catch Ljava/io/IOException; {:try_start_4 .. :try_end_4} :catch_0
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :catch_0
    move-exception v0

    goto :goto_4

    :catch_1
    move-exception v0

    move-object/from16 v16, v13

    move-object v13, v14

    goto/16 :goto_6

    .line 546
    :cond_9
    :try_start_5
    new-instance v8, Ljava/io/IOException;

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "HTTP "

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v8, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v8
    :try_end_5
    .catch Lcom/coretools/magnet/engine/HttpDownloader$CancelledException; {:try_start_5 .. :try_end_5} :catch_3
    .catch Ljava/io/IOException; {:try_start_5 .. :try_end_5} :catch_2
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    :catchall_0
    move-exception v0

    const/4 v13, 0x0

    goto :goto_7

    :catch_2
    move-exception v0

    const/4 v13, 0x0

    goto :goto_4

    :catch_3
    move-exception v0

    move-object v13, v14

    goto :goto_5

    :catchall_1
    move-exception v0

    const/4 v13, 0x0

    const/4 v14, 0x0

    goto :goto_7

    :catch_4
    move-exception v0

    const/4 v13, 0x0

    const/4 v14, 0x0

    .line 573
    :goto_4
    :try_start_6
    iget-boolean v8, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-nez v8, :cond_b

    add-int/lit8 v7, v7, 0x1

    if-gt v7, v12, :cond_a

    const-wide/16 v8, 0x1f4

    int-to-long v10, v7

    mul-long/2addr v10, v8

    .line 581
    invoke-static {v10, v11}, Lcom/coretools/magnet/engine/HttpDownloader;->sleepQuiet(J)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 583
    invoke-static {v13}, Lcom/coretools/magnet/engine/HttpDownloader;->closeQuietly(Ljava/io/InputStream;)V

    .line 586
    iget-boolean v0, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-nez v0, :cond_6

    int-to-long v8, v6

    cmp-long v0, v8, v2

    if-gez v0, :cond_0

    goto :goto_3

    .line 578
    :cond_a
    :try_start_7
    new-instance v4, Ljava/io/IOException;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "\u91cd\u8bd5 6 \u6b21\u4ecd\u5931\u8d25\uff08\u5df2\u6536 "

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v7, "/"

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v7, "B\uff09\uff1a"

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 579
    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v4, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v4

    .line 574
    :cond_b
    new-instance v0, Lcom/coretools/magnet/engine/HttpDownloader$CancelledException;

    invoke-direct {v0}, Lcom/coretools/magnet/engine/HttpDownloader$CancelledException;-><init>()V

    throw v0
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    :catchall_2
    move-exception v0

    goto :goto_7

    :catch_5
    move-exception v0

    const/4 v13, 0x0

    :goto_5
    const/16 v16, 0x0

    .line 571
    :goto_6
    :try_start_8
    throw v0
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    :catchall_3
    move-exception v0

    move-object v14, v13

    move-object/from16 v13, v16

    .line 583
    :goto_7
    invoke-static {v13}, Lcom/coretools/magnet/engine/HttpDownloader;->closeQuietly(Ljava/io/InputStream;)V

    .line 586
    iget-boolean v4, v1, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    if-nez v4, :cond_c

    int-to-long v4, v6

    cmp-long v2, v4, v2

    if-gez v2, :cond_d

    .line 587
    :cond_c
    invoke-static {v14}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    .line 589
    :cond_d
    throw v0

    .line 530
    :cond_e
    new-instance v0, Lcom/coretools/magnet/engine/HttpDownloader$CancelledException;

    invoke-direct {v0}, Lcom/coretools/magnet/engine/HttpDownloader$CancelledException;-><init>()V

    throw v0

    .line 593
    :cond_f
    :goto_8
    iget-object v5, v1, Lcom/coretools/magnet/engine/HttpDownloader;->fileLock:Ljava/lang/Object;

    monitor-enter v5

    .line 594
    :try_start_9
    invoke-virtual/range {p2 .. p4}, Ljava/io/RandomAccessFile;->seek(J)V

    move-object/from16 v6, p2

    .line 595
    invoke-virtual {v6, v4}, Ljava/io/RandomAccessFile;->write([B)V

    .line 596
    monitor-exit v5
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_4

    .line 597
    iget-object v0, v1, Lcom/coretools/magnet/engine/HttpDownloader;->written:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v0, v2, v3}, Ljava/util/concurrent/atomic/AtomicLong;->addAndGet(J)J

    return-void

    :catchall_4
    move-exception v0

    .line 596
    :try_start_a
    monitor-exit v5
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_4

    throw v0
.end method

.method private static isRedirectCode(I)Z
    .locals 1

    const/16 v0, 0x12d

    if-eq p0, v0, :cond_1

    const/16 v0, 0x12e

    if-eq p0, v0, :cond_1

    const/16 v0, 0x12f

    if-eq p0, v0, :cond_1

    const/16 v0, 0x133

    if-eq p0, v0, :cond_1

    const/16 v0, 0x134

    if-ne p0, v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p0, 0x1

    :goto_1
    return p0
.end method

.method private static loadCompleted(Ljava/io/File;J)Ljava/util/BitSet;
    .locals 9

    .line 259
    new-instance v0, Ljava/util/BitSet;

    invoke-direct {v0}, Ljava/util/BitSet;-><init>()V

    if-eqz p0, :cond_8

    .line 260
    invoke-virtual {p0}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_0

    goto/16 :goto_3

    :cond_0
    const/4 v1, 0x0

    .line 265
    :try_start_0
    new-instance v2, Ljava/io/BufferedReader;

    new-instance v3, Ljava/io/InputStreamReader;

    new-instance v4, Ljava/io/FileInputStream;

    invoke-direct {v4, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    const-string v5, "UTF-8"

    invoke-direct {v3, v4, v5}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V

    invoke-direct {v2, v3}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    .line 269
    :try_start_1
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    const-wide/16 v3, -0x1

    .line 270
    :catchall_0
    :cond_1
    :goto_0
    invoke-virtual {v2}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v5

    if-eqz v5, :cond_5

    .line 271
    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    .line 272
    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v6

    if-nez v6, :cond_2

    goto :goto_0

    :cond_2
    const/16 v6, 0x3d

    .line 273
    invoke-virtual {v5, v6}, Ljava/lang/String;->indexOf(I)I

    move-result v6

    if-gez v6, :cond_3

    goto :goto_0

    :cond_3
    const/4 v7, 0x0

    .line 275
    invoke-virtual {v5, v7, v6}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v8

    add-int/lit8 v6, v6, 0x1

    .line 276
    invoke-virtual {v5, v6}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    const-string v6, "total"

    .line 277
    invoke-virtual {v6, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    if-eqz v6, :cond_4

    .line 278
    :try_start_2
    invoke-static {v5}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v3
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_0

    :cond_4
    :try_start_3
    const-string v6, "done"

    .line 279
    invoke-virtual {v6, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_1

    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v6

    if-lez v6, :cond_1

    const-string v6, ","

    .line 280
    invoke-virtual {v5, v6}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v5

    array-length v6, v5

    :goto_1
    if-ge v7, v6, :cond_1

    aget-object v8, v5, v7
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 281
    :try_start_4
    invoke-virtual {v8}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v8

    invoke-static {v8}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v8

    invoke-static {v8}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v8

    invoke-interface {v1, v8}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    :catchall_1
    add-int/lit8 v7, v7, 0x1

    goto :goto_1

    :cond_5
    cmp-long p1, v3, p1

    if-nez p1, :cond_6

    .line 286
    :try_start_5
    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_2
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result p1

    if-eqz p1, :cond_7

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Integer;

    invoke-virtual {p1}, Ljava/lang/Integer;->intValue()I

    move-result p1

    .line 287
    invoke-virtual {v0, p1}, Ljava/util/BitSet;->set(I)V

    goto :goto_2

    .line 290
    :cond_6
    invoke-virtual {p0}, Ljava/io/File;->delete()Z
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 294
    :cond_7
    :try_start_6
    invoke-virtual {v2}, Ljava/io/BufferedReader;->close()V

    goto :goto_3

    :catchall_2
    move-object v1, v2

    :catchall_3
    if-eqz v1, :cond_8

    invoke-virtual {v1}, Ljava/io/BufferedReader;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_4

    :catchall_4
    :cond_8
    :goto_3
    return-object v0
.end method

.method private markComplete(I)V
    .locals 2

    .line 330
    iget-object v0, p0, Lcom/coretools/magnet/engine/HttpDownloader;->progressLock:Ljava/lang/Object;

    monitor-enter v0

    .line 331
    :try_start_0
    iget-object v1, p0, Lcom/coretools/magnet/engine/HttpDownloader;->completed:Ljava/util/BitSet;

    invoke-virtual {v1, p1}, Ljava/util/BitSet;->set(I)V

    .line 332
    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 333
    invoke-direct {p0}, Lcom/coretools/magnet/engine/HttpDownloader;->persistProgress()V

    return-void

    :catchall_0
    move-exception p1

    .line 332
    :try_start_1
    monitor-exit v0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method private open(Ljava/lang/String;)Ljava/net/HttpURLConnection;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 655
    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 656
    iget-object p1, p0, Lcom/coretools/magnet/engine/HttpDownloader;->proxy:Ljava/net/Proxy;

    if-eqz p1, :cond_0

    invoke-virtual {v0, p1}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object p1

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object p1

    :goto_0
    check-cast p1, Ljava/net/HttpURLConnection;

    const/16 v0, 0x3a98

    .line 657
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const v0, 0x9c40

    .line 658
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v0, 0x1

    .line 659
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const/4 v0, 0x0

    .line 660
    invoke-virtual {p1, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    const-string v0, "User-Agent"

    const-string v1, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

    .line 661
    invoke-virtual {p1, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "Accept"

    const-string v1, "*/*"

    .line 662
    invoke-virtual {p1, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v0, "Accept-Encoding"

    const-string v1, "identity"

    .line 663
    invoke-virtual {p1, v0, v1}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    return-object p1
.end method

.method private persistProgress()V
    .locals 8

    const-string v0, "total="

    .line 301
    iget-object v1, p0, Lcom/coretools/magnet/engine/HttpDownloader;->metaFile:Ljava/io/File;

    if-nez v1, :cond_0

    return-void

    .line 304
    :cond_0
    iget-object v1, p0, Lcom/coretools/magnet/engine/HttpDownloader;->progressLock:Ljava/lang/Object;

    monitor-enter v1

    .line 305
    :try_start_0
    iget-object v2, p0, Lcom/coretools/magnet/engine/HttpDownloader;->completed:Ljava/util/BitSet;

    invoke-virtual {v2}, Ljava/util/BitSet;->clone()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/BitSet;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    const/4 v3, 0x0

    .line 308
    :try_start_1
    new-instance v4, Ljava/io/BufferedWriter;

    new-instance v5, Ljava/io/OutputStreamWriter;

    new-instance v6, Ljava/io/FileOutputStream;

    iget-object v7, p0, Lcom/coretools/magnet/engine/HttpDownloader;->metaFile:Ljava/io/File;

    invoke-direct {v6, v7}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    const-string v7, "UTF-8"

    invoke-direct {v5, v6, v7}, Ljava/io/OutputStreamWriter;-><init>(Ljava/io/OutputStream;Ljava/lang/String;)V

    invoke-direct {v4, v5}, Ljava/io/BufferedWriter;-><init>(Ljava/io/Writer;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 310
    :try_start_2
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-wide v5, p0, Lcom/coretools/magnet/engine/HttpDownloader;->totalBytes:J

    invoke-virtual {v3, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v0, "\n"

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/io/BufferedWriter;->write(Ljava/lang/String;)V

    .line 311
    new-instance v0, Ljava/lang/StringBuilder;

    const-string v3, "done="

    invoke-direct {v0, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    const/4 v3, 0x0

    .line 313
    invoke-virtual {v2, v3}, Ljava/util/BitSet;->nextSetBit(I)I

    move-result v5

    const/4 v6, 0x1

    :goto_0
    if-ltz v5, :cond_2

    if-nez v6, :cond_1

    const/16 v6, 0x2c

    .line 314
    invoke-virtual {v0, v6}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 315
    :cond_1
    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    add-int/lit8 v5, v5, 0x1

    .line 313
    invoke-virtual {v2, v5}, Ljava/util/BitSet;->nextSetBit(I)I

    move-result v5

    move v6, v3

    goto :goto_0

    .line 318
    :cond_2
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/io/BufferedWriter;->write(Ljava/lang/String;)V

    const-string v0, "\n"

    .line 319
    invoke-virtual {v4, v0}, Ljava/io/BufferedWriter;->write(Ljava/lang/String;)V

    .line 320
    invoke-virtual {v4}, Ljava/io/BufferedWriter;->flush()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 323
    :try_start_3
    invoke-virtual {v4}, Ljava/io/BufferedWriter;->close()V

    goto :goto_1

    :catchall_0
    move-object v3, v4

    :catchall_1
    if-eqz v3, :cond_3

    invoke-virtual {v3}, Ljava/io/BufferedWriter;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 325
    :catchall_2
    :cond_3
    :goto_1
    :try_start_4
    monitor-exit v1

    return-void

    :catchall_3
    move-exception v0

    monitor-exit v1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    throw v0
.end method

.method private probe(Ljava/lang/String;J[Ljava/lang/String;)Lcom/coretools/magnet/engine/HttpDownloader$Probe;
    .locals 15

    const-string v1, ": "

    const-string v2, "HTTP "

    const-string v3, "Range "

    const-string v4, "HEAD "

    .line 348
    new-instance v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;

    const/4 v6, 0x0

    invoke-direct {v5, v6}, Lcom/coretools/magnet/engine/HttpDownloader$Probe;-><init>(Lcom/coretools/magnet/engine/HttpDownloader$1;)V

    move-wide/from16 v7, p2

    .line 349
    iput-wide v7, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    const/4 v7, 0x1

    const/16 v8, 0xc8

    const-wide/16 v10, 0x0

    .line 354
    :try_start_0
    invoke-direct/range {p0 .. p1}, Lcom/coretools/magnet/engine/HttpDownloader;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object v12
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    :try_start_1
    const-string v0, "HEAD"

    .line 355
    invoke-virtual {v12, v0}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 356
    invoke-virtual {v12}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v0

    if-lt v0, v8, :cond_1

    const/16 v13, 0x12b

    if-gt v0, v13, :cond_1

    .line 358
    invoke-static {v12}, Lcom/coretools/magnet/engine/HttpDownloader;->contentLength(Ljava/net/HttpURLConnection;)J

    move-result-wide v13

    cmp-long v0, v13, v10

    if-lez v0, :cond_0

    .line 360
    iput-wide v13, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->serverTotal:J

    .line 361
    iget-wide v8, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    cmp-long v0, v8, v10

    if-gtz v0, :cond_0

    .line 362
    iput-wide v13, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    :cond_0
    const-string v0, "Accept-Ranges"

    .line 365
    invoke-virtual {v12, v0}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_1

    .line 366
    sget-object v8, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {v0, v8}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    const-string v8, "bytes"

    invoke-virtual {v0, v8}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 367
    iput-boolean v7, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->rangeOk:Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_1

    :catchall_0
    move-exception v0

    goto :goto_0

    :catchall_1
    move-exception v0

    move-object v12, v6

    :goto_0
    if-eqz p4, :cond_1

    const/4 v8, 0x0

    .line 371
    :try_start_2
    aget-object v9, p4, v8

    if-nez v9, :cond_1

    .line 372
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const/4 v4, 0x0

    aput-object v0, p4, v4
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    goto :goto_1

    :catchall_2
    move-exception v0

    .line 375
    invoke-static {v12}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    .line 376
    throw v0

    .line 375
    :cond_1
    :goto_1
    invoke-static {v12}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    .line 381
    :try_start_3
    invoke-direct/range {p0 .. p1}, Lcom/coretools/magnet/engine/HttpDownloader;->open(Ljava/lang/String;)Ljava/net/HttpURLConnection;

    move-result-object v4
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_4

    :try_start_4
    const-string v0, "Range"

    const-string v8, "bytes=0-0"

    .line 382
    invoke-virtual {v4, v0, v8}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 383
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v0

    const/16 v8, 0xce

    if-ne v0, v8, :cond_2

    .line 385
    iput-boolean v7, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->rangeOk:Z

    const-string v0, "Content-Range"

    .line 386
    invoke-virtual {v4, v0}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/coretools/magnet/engine/HttpDownloader;->totalFromContentRange(Ljava/lang/String;)J

    move-result-wide v7

    cmp-long v0, v7, v10

    if-lez v0, :cond_5

    .line 388
    iput-wide v7, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->serverTotal:J

    .line 389
    iget-wide v12, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    cmp-long v0, v12, v10

    if-gtz v0, :cond_5

    .line 390
    iput-wide v7, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    goto/16 :goto_4

    :cond_2
    const/16 v7, 0xc8

    if-ne v0, v7, :cond_3

    const/4 v7, 0x0

    .line 395
    iput-boolean v7, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->rangeOk:Z

    .line 396
    invoke-static {v4}, Lcom/coretools/magnet/engine/HttpDownloader;->contentLength(Ljava/net/HttpURLConnection;)J

    move-result-wide v7

    cmp-long v0, v7, v10

    if-lez v0, :cond_5

    .line 398
    iput-wide v7, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->serverTotal:J

    .line 399
    iget-wide v12, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    cmp-long v0, v12, v10

    if-gtz v0, :cond_5

    .line 400
    iput-wide v7, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    goto :goto_4

    :cond_3
    const/16 v7, 0x190

    if-lt v0, v7, :cond_5

    if-eqz p4, :cond_5

    .line 405
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v7, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const/4 v2, 0x0

    aput-object v0, p4, v2
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_3

    goto :goto_4

    :catchall_3
    move-exception v0

    goto :goto_2

    :catchall_4
    move-exception v0

    move-object v4, v6

    :goto_2
    if-eqz p4, :cond_5

    .line 410
    :try_start_5
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 411
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_4

    const-string v0, ""

    goto :goto_3

    :cond_4
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_3
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x0

    aput-object v0, p4, v1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_5

    goto :goto_4

    :catchall_5
    move-exception v0

    .line 414
    invoke-static {v4}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    .line 415
    throw v0

    .line 414
    :cond_5
    :goto_4
    invoke-static {v4}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    .line 417
    iget-boolean v0, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->rangeOk:Z

    if-nez v0, :cond_6

    iget-wide v0, v5, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    cmp-long v0, v0, v10

    if-gtz v0, :cond_6

    return-object v6

    :cond_6
    return-object v5
.end method

.method private static resolveRedirects(Ljava/lang/String;Ljava/net/Proxy;)Ljava/lang/String;
    .locals 6

    const/4 v0, 0x0

    move v1, v0

    :goto_0
    const/4 v2, 0x5

    if-ge v1, v2, :cond_4

    const/4 v2, 0x0

    .line 737
    :try_start_0
    new-instance v3, Ljava/net/URL;

    invoke-direct {v3, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    if-eqz p1, :cond_0

    .line 738
    invoke-virtual {v3, p1}, Ljava/net/URL;->openConnection(Ljava/net/Proxy;)Ljava/net/URLConnection;

    move-result-object v4

    goto :goto_1

    :cond_0
    invoke-virtual {v3}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v4

    :goto_1
    check-cast v4, Ljava/net/HttpURLConnection;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    :try_start_1
    const-string v2, "GET"

    .line 739
    invoke-virtual {v4, v2}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    const/16 v2, 0x3a98

    .line 740
    invoke-virtual {v4, v2}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 741
    invoke-virtual {v4, v2}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 742
    invoke-virtual {v4, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    .line 743
    invoke-virtual {v4, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    const-string v2, "User-Agent"

    const-string v5, "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

    .line 744
    invoke-virtual {v4, v2, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v2, "Accept"

    const-string v5, "*/*"

    .line 745
    invoke-virtual {v4, v2, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    const-string v2, "Range"

    const-string v5, "bytes=0-0"

    .line 746
    invoke-virtual {v4, v2, v5}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 747
    invoke-virtual {v4}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v2

    .line 748
    invoke-static {v2}, Lcom/coretools/magnet/engine/HttpDownloader;->isRedirectCode(I)Z

    move-result v2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-nez v2, :cond_1

    .line 759
    invoke-static {v4}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p0

    :cond_1
    :try_start_2
    const-string v2, "Location"

    .line 751
    invoke-virtual {v4, v2}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_3

    .line 752
    invoke-virtual {v2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v5

    if-nez v5, :cond_2

    goto :goto_2

    .line 755
    :cond_2
    new-instance v5, Ljava/net/URL;

    invoke-virtual {v2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v5, v3, v2}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    invoke-virtual {v5}, Ljava/net/URL;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 759
    invoke-static {v4}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_3
    :goto_2
    invoke-static {v4}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    return-object p0

    :catchall_0
    move-object v2, v4

    :catchall_1
    invoke-static {v2}, Lcom/coretools/magnet/engine/HttpDownloader;->disconnect(Ljava/net/HttpURLConnection;)V

    :cond_4
    return-object p0
.end method

.method private static sleepQuiet(J)V
    .locals 2

    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    return-void

    .line 770
    :cond_0
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 772
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    :goto_0
    return-void
.end method

.method private static totalFromContentRange(Ljava/lang/String;)J
    .locals 6

    const-wide/16 v0, -0x1

    if-nez p0, :cond_0

    return-wide v0

    :cond_0
    const/16 v2, 0x2f

    .line 680
    invoke-virtual {p0, v2}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v2

    if-ltz v2, :cond_3

    .line 681
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v3

    add-int/lit8 v3, v3, -0x1

    if-ne v2, v3, :cond_1

    goto :goto_0

    :cond_1
    add-int/lit8 v2, v2, 0x1

    .line 684
    invoke-virtual {p0, v2}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    const-string v2, "*"

    .line 685
    invoke-virtual {v2, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    return-wide v0

    .line 689
    :cond_2
    :try_start_0
    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-wide/16 v4, 0x0

    cmp-long p0, v2, v4

    if-lez p0, :cond_3

    move-wide v0, v2

    :catchall_0
    :cond_3
    :goto_0
    return-wide v0
.end method


# virtual methods
.method public cancel()V
    .locals 1

    const/4 v0, 0x1

    .line 96
    iput-boolean v0, p0, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    return-void
.end method

.method public download(Ljava/lang/String;Ljava/io/File;JILcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 26

    move-object/from16 v8, p0

    move-object/from16 v0, p1

    move-object/from16 v9, p2

    move-wide/from16 v1, p3

    const-string v10, ""

    const-string v11, "\u843d\u76d8\u957f\u5ea6\u4e0d\u7b26\uff1a\u6587\u4ef6 "

    const-string v12, "\u7f3a "

    const-string v13, ": "

    const-string v3, "\uff1a"

    const-string v4, "\u65e0\u6cd5\u83b7\u53d6\u6587\u4ef6\u5927\u5c0f\uff08HEAD / Range \u63a2\u6d4b\u5747\u5931\u8d25\uff09"

    const-string v14, "\u4e0b\u8f7d\u5f02\u5e38\uff1a"

    if-nez p6, :cond_0

    .line 118
    sget-object v5, Lcom/coretools/magnet/engine/HttpDownloader;->NONE:Lcom/coretools/magnet/engine/DownloadListener;

    move-object v15, v5

    goto :goto_0

    :cond_0
    move-object/from16 v15, p6

    :goto_0
    const/4 v7, 0x0

    .line 119
    iput-boolean v7, v8, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    .line 120
    iget-object v5, v8, Lcom/coretools/magnet/engine/HttpDownloader;->written:Ljava/util/concurrent/atomic/AtomicLong;

    move-object/from16 v22, v13

    move-object/from16 v23, v14

    const-wide/16 v13, 0x0

    invoke-virtual {v5, v13, v14}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    .line 121
    iget-object v5, v8, Lcom/coretools/magnet/engine/HttpDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v5, v13, v14}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    const-wide/16 v5, 0x0

    .line 122
    iput-wide v5, v8, Lcom/coretools/magnet/engine/HttpDownloader;->speed:D

    .line 123
    new-instance v5, Ljava/util/BitSet;

    invoke-direct {v5}, Ljava/util/BitSet;-><init>()V

    iput-object v5, v8, Lcom/coretools/magnet/engine/HttpDownloader;->completed:Ljava/util/BitSet;

    const/4 v6, 0x0

    .line 124
    iput-object v6, v8, Lcom/coretools/magnet/engine/HttpDownloader;->metaFile:Ljava/io/File;

    if-eqz v0, :cond_14

    .line 126
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v5

    if-nez v5, :cond_1

    goto/16 :goto_8

    :cond_1
    if-nez v9, :cond_2

    const-string v0, "\u76ee\u6807\u6587\u4ef6\u4e3a\u7a7a"

    .line 131
    invoke-interface {v15, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v7

    .line 135
    :cond_2
    invoke-static/range {p5 .. p5}, Lcom/coretools/magnet/engine/HttpDownloader;->clampThreads(I)I

    move-result v5

    .line 140
    :try_start_0
    iget-object v6, v8, Lcom/coretools/magnet/engine/HttpDownloader;->proxy:Ljava/net/Proxy;

    invoke-static {v0, v6}, Lcom/coretools/magnet/engine/HttpDownloader;->resolveRedirects(Ljava/lang/String;Ljava/net/Proxy;)Ljava/lang/String;

    move-result-object v0

    const/4 v6, 0x1

    new-array v13, v6, [Ljava/lang/String;

    .line 144
    invoke-direct {v8, v0, v1, v2, v13}, Lcom/coretools/magnet/engine/HttpDownloader;->probe(Ljava/lang/String;J[Ljava/lang/String;)Lcom/coretools/magnet/engine/HttpDownloader$Probe;

    move-result-object v14
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_a

    if-nez v14, :cond_4

    .line 146
    :try_start_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    aget-object v1, v13, v7

    if-nez v1, :cond_3

    move-object v1, v10

    goto :goto_1

    .line 147
    :cond_3
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    aget-object v2, v13, v7

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_1
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 146
    invoke-interface {v15, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    return v7

    :catchall_0
    move-exception v0

    move v13, v7

    move-object/from16 v24, v10

    move-object v2, v15

    const/4 v6, 0x0

    goto/16 :goto_6

    .line 150
    :cond_4
    :try_start_2
    iget-wide v3, v14, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->serverTotal:J
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_a

    const-wide/16 v16, 0x0

    cmp-long v3, v3, v16

    if-lez v3, :cond_6

    cmp-long v3, v1, v16

    if-lez v3, :cond_5

    :try_start_3
    iget-wide v3, v14, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->serverTotal:J

    cmp-long v3, v3, v1

    if-eqz v3, :cond_6

    .line 153
    :cond_5
    iget-wide v1, v14, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->serverTotal:J

    const-wide/16 v3, 0x0

    goto :goto_2

    :cond_6
    const-wide/16 v3, 0x0

    cmp-long v13, v1, v3

    if-gtz v13, :cond_7

    .line 155
    iget-wide v1, v14, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    :cond_7
    :goto_2
    cmp-long v13, v1, v3

    if-gtz v13, :cond_8

    const-string v0, "\u670d\u52a1\u5668\u672a\u8fd4\u56de\u53ef\u7528\u7684\u5927\u5c0f\u4fe1\u606f\uff08Content-Length / Content-Range \u5747\u7f3a\u5931\uff09"

    .line 158
    invoke-interface {v15, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    return v7

    .line 161
    :cond_8
    :try_start_4
    iput-wide v1, v8, Lcom/coretools/magnet/engine/HttpDownloader;->totalBytes:J

    .line 163
    invoke-static {v1, v2, v5}, Lcom/coretools/magnet/engine/HttpDownloader;->adaptiveThreads(JI)I

    move-result v13

    .line 165
    invoke-interface {v15, v0, v9, v1, v2}, Lcom/coretools/magnet/engine/DownloadListener;->onStart(Ljava/lang/String;Ljava/io/File;J)V

    .line 168
    new-instance v4, Ljava/io/File;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, ".part"

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v4, v3}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    .line 169
    new-instance v3, Ljava/io/File;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v6, ".meta"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-direct {v3, v5}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    iput-object v3, v8, Lcom/coretools/magnet/engine/HttpDownloader;->metaFile:Ljava/io/File;

    .line 170
    invoke-static {v3, v1, v2}, Lcom/coretools/magnet/engine/HttpDownloader;->loadCompleted(Ljava/io/File;J)Ljava/util/BitSet;

    move-result-object v3

    iput-object v3, v8, Lcom/coretools/magnet/engine/HttpDownloader;->completed:Ljava/util/BitSet;

    .line 171
    invoke-virtual {v3}, Ljava/util/BitSet;->cardinality()I

    move-result v3

    int-to-long v5, v3

    const-wide/32 v18, 0x400000

    mul-long v5, v5, v18

    .line 172
    iget-object v3, v8, Lcom/coretools/magnet/engine/HttpDownloader;->written:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v3, v5, v6}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    .line 173
    iget-object v3, v8, Lcom/coretools/magnet/engine/HttpDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v3, v5, v6}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    .line 175
    invoke-virtual {v4}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v3
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_a

    if-eqz v3, :cond_9

    .line 176
    :try_start_5
    invoke-virtual {v3}, Ljava/io/File;->exists()Z

    move-result v5

    if-nez v5, :cond_9

    .line 177
    invoke-virtual {v3}, Ljava/io/File;->mkdirs()Z
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    .line 181
    :cond_9
    :try_start_6
    new-instance v6, Ljava/io/RandomAccessFile;

    const-string v3, "rw"

    invoke-direct {v6, v4, v3}, Ljava/io/RandomAccessFile;-><init>(Ljava/io/File;Ljava/lang/String;)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_a

    .line 182
    :try_start_7
    invoke-virtual {v6, v1, v2}, Ljava/io/RandomAccessFile;->setLength(J)V

    .line 185
    iget-boolean v3, v14, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->rangeOk:Z
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_9

    if-eqz v3, :cond_a

    move-wide v2, v1

    move-object/from16 v1, p0

    move-wide/from16 p3, v2

    move-object v2, v0

    move-object v3, v6

    move-object v14, v4

    move-wide/from16 v4, p3

    move-object/from16 v18, v6

    move-object/from16 v24, v10

    const/4 v10, 0x0

    const/16 v25, 0x1

    move v6, v13

    move v13, v7

    move-object v7, v15

    .line 186
    :try_start_8
    invoke-direct/range {v1 .. v7}, Lcom/coretools/magnet/engine/HttpDownloader;->downloadRanges(Ljava/lang/String;Ljava/io/RandomAccessFile;JILcom/coretools/magnet/engine/DownloadListener;)Z

    move-result v0

    goto :goto_3

    :cond_a
    move-wide/from16 p3, v1

    move-object v14, v4

    move-object/from16 v18, v6

    move v13, v7

    move-object/from16 v24, v10

    const/4 v10, 0x0

    const/16 v25, 0x1

    .line 189
    new-instance v1, Ljava/util/BitSet;

    invoke-direct {v1}, Ljava/util/BitSet;-><init>()V

    iput-object v1, v8, Lcom/coretools/magnet/engine/HttpDownloader;->completed:Ljava/util/BitSet;

    .line 190
    iget-object v1, v8, Lcom/coretools/magnet/engine/HttpDownloader;->written:Ljava/util/concurrent/atomic/AtomicLong;

    const-wide/16 v2, 0x0

    invoke-virtual {v1, v2, v3}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    .line 191
    iget-object v1, v8, Lcom/coretools/magnet/engine/HttpDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v1, v2, v3}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    move-object/from16 v1, p0

    move-object v2, v0

    move-object/from16 v3, v18

    move-wide/from16 v4, p3

    move-object v6, v15

    .line 192
    invoke-direct/range {v1 .. v6}, Lcom/coretools/magnet/engine/HttpDownloader;->downloadStream(Ljava/lang/String;Ljava/io/RandomAccessFile;JLcom/coretools/magnet/engine/DownloadListener;)Z

    move-result v0

    :goto_3
    if-nez v0, :cond_b

    .line 195
    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/engine/HttpDownloader;->persistProgress()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_8

    .line 243
    :try_start_9
    invoke-virtual/range {v18 .. v18}, Ljava/io/RandomAccessFile;->close()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_1

    :catchall_1
    return v13

    .line 201
    :cond_b
    :try_start_a
    invoke-virtual/range {v18 .. v18}, Ljava/io/RandomAccessFile;->getFD()Ljava/io/FileDescriptor;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/FileDescriptor;->sync()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_2

    .line 204
    :catchall_2
    :try_start_b
    iget-object v0, v8, Lcom/coretools/magnet/engine/HttpDownloader;->written:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicLong;->get()J

    move-result-wide v0

    .line 205
    invoke-virtual {v14}, Ljava/io/File;->length()J

    move-result-wide v2

    move-wide/from16 v4, p3

    cmp-long v6, v0, v4

    if-eqz v6, :cond_c

    .line 207
    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/engine/HttpDownloader;->persistProgress()V

    .line 208
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sub-long v6, v4, v0

    invoke-virtual {v2, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v3, " \u5b57\u8282\uff08\u5df2\u5199 "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v0, " / "

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v0, "\uff09"

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v15, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_8

    .line 243
    :try_start_c
    invoke-virtual/range {v18 .. v18}, Ljava/io/RandomAccessFile;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_3

    :catchall_3
    return v13

    :cond_c
    cmp-long v0, v2, v4

    if-eqz v0, :cond_d

    .line 212
    :try_start_d
    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/engine/HttpDownloader;->persistProgress()V

    .line 213
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v11}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v1, "B\uff0c\u671f\u671b "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v1, "B"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v15, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_8

    .line 243
    :try_start_e
    invoke-virtual/range {v18 .. v18}, Ljava/io/RandomAccessFile;->close()V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_4

    :catchall_4
    return v13

    .line 218
    :cond_d
    :try_start_f
    invoke-virtual/range {v18 .. v18}, Ljava/io/RandomAccessFile;->close()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_8

    .line 220
    :try_start_10
    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->exists()Z

    move-result v0
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_7

    if-eqz v0, :cond_e

    :try_start_11
    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->delete()Z

    move-result v0

    if-nez v0, :cond_e

    const-string v0, "\u65e0\u6cd5\u8986\u76d6\u65e7\u6587\u4ef6"

    .line 221
    invoke-interface {v15, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_5

    return v13

    :catchall_5
    move-exception v0

    move-object v6, v10

    goto :goto_4

    .line 224
    :cond_e
    :try_start_12
    invoke-virtual {v14, v9}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v0
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_7

    if-nez v0, :cond_f

    :try_start_13
    const-string v0, ".part \u6539\u540d\u5931\u8d25"

    .line 225
    invoke-interface {v15, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_5

    return v13

    .line 228
    :cond_f
    :try_start_14
    iget-object v0, v8, Lcom/coretools/magnet/engine/HttpDownloader;->metaFile:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_7

    if-eqz v0, :cond_10

    .line 229
    :try_start_15
    iget-object v0, v8, Lcom/coretools/magnet/engine/HttpDownloader;->metaFile:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->delete()Z
    :try_end_15
    .catchall {:try_start_15 .. :try_end_15} :catchall_5

    .line 231
    :cond_10
    :try_start_16
    iput-object v10, v8, Lcom/coretools/magnet/engine/HttpDownloader;->metaFile:Ljava/io/File;

    .line 232
    iget-wide v0, v8, Lcom/coretools/magnet/engine/HttpDownloader;->speed:D
    :try_end_16
    .catchall {:try_start_16 .. :try_end_16} :catchall_7

    move-object v2, v15

    move-object v15, v2

    move-wide/from16 v16, v4

    move-wide/from16 v18, v4

    move-wide/from16 v20, v0

    :try_start_17
    invoke-interface/range {v15 .. v21}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V

    .line 233
    invoke-interface {v2, v9, v4, v5}, Lcom/coretools/magnet/engine/DownloadListener;->onDone(Ljava/io/File;J)V
    :try_end_17
    .catchall {:try_start_17 .. :try_end_17} :catchall_6

    return v25

    :catchall_6
    move-exception v0

    goto :goto_5

    :catchall_7
    move-exception v0

    move-object v2, v15

    goto :goto_5

    :catchall_8
    move-exception v0

    move-object v2, v15

    move-object/from16 v6, v18

    goto :goto_6

    :catchall_9
    move-exception v0

    move-object/from16 v18, v6

    move v13, v7

    move-object/from16 v24, v10

    :goto_4
    move-object v2, v15

    goto :goto_6

    :catchall_a
    move-exception v0

    move v13, v7

    move-object/from16 v24, v10

    move-object v2, v15

    const/4 v10, 0x0

    :goto_5
    move-object v6, v10

    .line 236
    :goto_6
    :try_start_18
    invoke-direct/range {p0 .. p0}, Lcom/coretools/magnet/engine/HttpDownloader;->persistProgress()V

    .line 237
    new-instance v1, Ljava/lang/StringBuilder;

    move-object/from16 v3, v23

    invoke-direct {v1, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 238
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_11

    move-object/from16 v10, v24

    goto :goto_7

    :cond_11
    new-instance v3, Ljava/lang/StringBuilder;

    move-object/from16 v4, v22

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    :goto_7
    invoke-virtual {v1, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 237
    invoke-interface {v2, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_18
    .catchall {:try_start_18 .. :try_end_18} :catchall_c

    if-eqz v6, :cond_12

    .line 243
    :try_start_19
    invoke-virtual {v6}, Ljava/io/RandomAccessFile;->close()V
    :try_end_19
    .catchall {:try_start_19 .. :try_end_19} :catchall_b

    :catchall_b
    :cond_12
    return v13

    :catchall_c
    move-exception v0

    if-eqz v6, :cond_13

    :try_start_1a
    invoke-virtual {v6}, Ljava/io/RandomAccessFile;->close()V
    :try_end_1a
    .catchall {:try_start_1a .. :try_end_1a} :catchall_d

    .line 247
    :catchall_d
    :cond_13
    throw v0

    :cond_14
    :goto_8
    move v13, v7

    move-object v2, v15

    const-string v0, "\u4e0b\u8f7d URL \u4e3a\u7a7a"

    .line 127
    invoke-interface {v2, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v13
.end method

.method public isCancelled()Z
    .locals 1

    .line 100
    iget-boolean v0, p0, Lcom/coretools/magnet/engine/HttpDownloader;->cancelled:Z

    return v0
.end method
