.class public Lcom/coretools/magnet/engine/SocketDownloader;
.super Ljava/lang/Object;
.source "SocketDownloader.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/engine/SocketDownloader$Conn;,
        Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;
    }
.end annotation


# static fields
.field public static final CHUNK_SIZE:I = 0x400000

.field public static final CONNECT_TIMEOUT_MS:I = 0x3a98

.field public static final DEFAULT_THREADS:I = 0xa

.field public static final MAX_BUF:I = 0x4000

.field public static final MAX_REDIRECTS:I = 0x5

.field public static final MAX_RETRY:I = 0x6

.field public static final MAX_THREADS:I = 0x8

.field public static final MIN_BUF:I = 0x2400

.field private static final NONE:Lcom/coretools/magnet/engine/DownloadListener;

.field public static final PROGRESS_INTERVAL_MS:I = 0x12c

.field public static final READ_TIMEOUT_MS:I = 0x9c40

.field private static final UA:Ljava/lang/String; = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

# 所有在用的 socket 连接：暂停/取消时全部关掉，让 read 立刻抛异常，
# 而不是等 4 个线程各自把缓冲区写完（实测会多写 8~21MB）。
.field public static final ACTIVE:Ljava/util/List;


# instance fields
.field private volatile cancelled:Z

.field private final proxy:Ljava/net/Proxy;

.field private final received:Ljava/util/concurrent/atomic/AtomicLong;

.field private volatile speed:D


# direct methods
.method static constructor <clinit>()V
    .locals 1

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    invoke-static {v0}, Ljava/util/Collections;->synchronizedList(Ljava/util/List;)Ljava/util/List;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/engine/SocketDownloader;->ACTIVE:Ljava/util/List;

    .line 631
    new-instance v0, Lcom/coretools/magnet/engine/SocketDownloader$2;

    invoke-direct {v0}, Lcom/coretools/magnet/engine/SocketDownloader$2;-><init>()V

    sput-object v0, Lcom/coretools/magnet/engine/SocketDownloader;->NONE:Lcom/coretools/magnet/engine/DownloadListener;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 66
    invoke-direct {p0, v0}, Lcom/coretools/magnet/engine/SocketDownloader;-><init>(Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 3

    .line 69
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 61
    new-instance v0, Ljava/util/concurrent/atomic/AtomicLong;

    const-wide/16 v1, 0x0

    invoke-direct {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicLong;-><init>(J)V

    iput-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    .line 70
    iput-object p1, p0, Lcom/coretools/magnet/engine/SocketDownloader;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method static synthetic access$100(Lcom/coretools/magnet/engine/SocketDownloader;)Z
    .locals 0

    .line 42
    iget-boolean p0, p0, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z

    return p0
.end method

.method static synthetic access$200(Lcom/coretools/magnet/engine/SocketDownloader;Ljava/lang/String;Ljava/io/RandomAccessFile;JJ)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 42
    invoke-direct/range {p0 .. p6}, Lcom/coretools/magnet/engine/SocketDownloader;->fetchChunk(Ljava/lang/String;Ljava/io/RandomAccessFile;JJ)V

    return-void
.end method

.method static synthetic access$300(Ljava/io/InputStream;)Ljava/lang/String;
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 42
    invoke-static {p0}, Lcom/coretools/magnet/engine/SocketDownloader;->readLine(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public static abortAll()V
    .locals 4

    sget-object v0, Lcom/coretools/magnet/engine/SocketDownloader;->ACTIVE:Ljava/util/List;

    if-nez v0, :ab_done

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v1

    const/4 v2, 0x0

    :ab_loop
    if-ge v2, v1, :ab_clear

    :try_start_0
    invoke-interface {v0, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/coretools/magnet/engine/SocketDownloader$Conn;

    if-eqz v3, :ab_next

    invoke-virtual {v3}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :ab_next
    :catchall_0
    move-exception v3

    :ab_next
    add-int/lit8 v2, v2, 0x1

    goto :ab_loop

    :ab_clear
    invoke-interface {v0}, Ljava/util/List;->clear()V

    const-string v1, "SocketDownloader"
    const-string v2, "已强制关闭所有 socket"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    :ab_done
    return-void
.end method

.method private static adaptThreads(JI)I
    .locals 2

    const-wide/32 v0, 0x800000

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    const/4 p0, 0x2

    .line 599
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

.method private static bufSize(JJ)I
    .locals 2

    .line 585
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    sub-long/2addr v0, p2

    const-wide/16 p2, 0x1

    invoke-static {p2, p3, v0, v1}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p2

    const-wide/16 v0, 0x3e8

    mul-long/2addr p0, v0

    .line 586
    div-long/2addr p0, p2

    const-wide/16 p2, 0x1c00

    mul-long/2addr p0, p2

    const-wide/32 v0, 0x200000

    .line 588
    div-long/2addr p0, v0

    invoke-static {p2, p3, p0, p1}, Ljava/lang/Math;->min(JJ)J

    move-result-wide p0

    long-to-int p0, p0

    const/16 p1, 0x2400

    add-int/2addr p0, p1

    const/16 p2, 0x4000

    .line 589
    invoke-static {p2, p0}, Ljava/lang/Math;->min(II)I

    move-result p0

    invoke-static {p1, p0}, Ljava/lang/Math;->max(II)I

    move-result p0

    return p0
.end method

.method private static clamp(I)I
    .locals 1

    if-gtz p0, :cond_0

    const/4 p0, 0x4

    return p0

    :cond_0
    const/16 v0, 0x8

    .line 594
    invoke-static {v0, p0}, Ljava/lang/Math;->min(II)I

    move-result p0

    const/4 v0, 0x1

    invoke-static {v0, p0}, Ljava/lang/Math;->max(II)I

    move-result p0

    return p0
.end method

.method private fetchChunk(Ljava/lang/String;Ljava/io/RandomAccessFile;JJ)V
    .locals 22
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    move-object/from16 v1, p0

    move-object/from16 v2, p2

    move-wide/from16 v3, p5

    long-to-int v0, v3

    .line 533
    new-array v5, v0, [B

    const/4 v7, 0x0

    const/4 v8, 0x0

    :goto_0
    int-to-long v9, v7

    cmp-long v0, v9, v3

    if-gez v0, :cond_10

    .line 537
    iget-boolean v0, v1, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z

    if-eqz v0, :cond_0

    return-void

    :cond_0
    add-long v9, p3, v9

    add-long v11, p3, v3

    const-wide/16 v13, 0x1

    sub-long/2addr v11, v13

    const/4 v14, 0x0

    .line 542
    :try_start_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v9, v10}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v9, "-"

    invoke-virtual {v0, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    move-object/from16 v9, p1

    invoke-direct {v1, v9, v0, v14}, Lcom/coretools/magnet/engine/SocketDownloader;->open(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/engine/SocketDownloader$Conn;

    move-result-object v14
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_6
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 543
    :try_start_1
    iget v0, v14, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_5
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    const/16 v10, 0xce

    if-eq v0, v10, :cond_2

    :try_start_2
    iget v0, v14, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I

    const/16 v10, 0xc8

    if-ne v0, v10, :cond_1

    goto :goto_1

    .line 544
    :cond_1
    new-instance v0, Ljava/io/IOException;

    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    const-string v11, "HTTP "

    invoke-virtual {v10, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget v11, v14, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I

    invoke-virtual {v10, v11}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v10}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v10

    invoke-direct {v0, v10}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_6
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    :cond_2
    :goto_1
    const/16 v0, 0x4000

    :try_start_3
    new-array v0, v0, [B

    .line 549
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v10
    :try_end_3
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_5
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    const-wide/16 v15, 0x0

    move-wide/from16 v17, v15

    .line 551
    :goto_2
    :try_start_4
    iget-boolean v12, v1, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z
    :try_end_4
    .catch Ljava/io/IOException; {:try_start_4 .. :try_end_4} :catch_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    if-nez v12, :cond_5

    move-object v15, v14

    int-to-long v13, v7

    cmp-long v16, v13, v3

    if-gez v16, :cond_4

    :try_start_5
    iget-object v12, v15, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->in:Ljava/io/InputStream;
    :try_end_5
    .catch Ljava/io/IOException; {:try_start_5 .. :try_end_5} :catch_2
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    move/from16 v19, v7

    move-wide/from16 v6, v17

    :try_start_6
    invoke-static {v6, v7, v10, v11}, Lcom/coretools/magnet/engine/SocketDownloader;->bufSize(JJ)I

    move-result v9
    :try_end_6
    .catch Ljava/io/IOException; {:try_start_6 .. :try_end_6} :catch_1
    .catchall {:try_start_6 .. :try_end_6} :catchall_0

    move-wide/from16 v17, v10

    const/4 v10, 0x0

    :try_start_7
    invoke-virtual {v12, v0, v10, v9}, Ljava/io/InputStream;->read([BII)I

    move-result v9

    if-lez v9, :cond_3

    int-to-long v11, v9

    sub-long v13, v3, v13

    .line 552
    invoke-static {v11, v12, v13, v14}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v11
    :try_end_7
    .catch Ljava/io/IOException; {:try_start_7 .. :try_end_7} :catch_0
    .catchall {:try_start_7 .. :try_end_7} :catchall_0

    long-to-int v9, v11

    move/from16 v11, v19

    .line 553
    :try_start_8
    invoke-static {v0, v10, v5, v11, v9}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    add-int/2addr v11, v9

    int-to-long v12, v9

    add-long/2addr v6, v12

    .line 556
    iget-object v9, v1, Lcom/coretools/magnet/engine/SocketDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v9, v12, v13}, Ljava/util/concurrent/atomic/AtomicLong;->addAndGet(J)J

    move-object/from16 v9, p1

    move-object v14, v15

    move-wide/from16 v20, v6

    move v7, v11

    move-wide/from16 v10, v17

    move-wide/from16 v17, v20

    goto :goto_2

    :cond_3
    move/from16 v11, v19

    goto :goto_4

    :catch_0
    move-exception v0

    move/from16 v11, v19

    goto/16 :goto_5

    :catch_1
    move-exception v0

    move/from16 v11, v19

    const/4 v10, 0x0

    goto :goto_5

    :catch_2
    move-exception v0

    move v11, v7

    const/4 v10, 0x0

    goto :goto_6

    :cond_4
    move v11, v7

    goto :goto_3

    :cond_5
    move v11, v7

    move-object v15, v14

    :goto_3
    const/4 v10, 0x0

    .line 558
    :goto_4
    iget-boolean v0, v1, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z
    :try_end_8
    .catch Ljava/io/IOException; {:try_start_8 .. :try_end_8} :catch_3
    .catchall {:try_start_8 .. :try_end_8} :catchall_0

    if-eqz v0, :cond_7

    if-eqz v15, :cond_6

    .line 574
    invoke-virtual {v15}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_6
    return-void

    :cond_7
    int-to-long v6, v11

    cmp-long v0, v6, v3

    if-ltz v0, :cond_8

    if-eqz v15, :cond_10

    invoke-virtual {v15}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    goto/16 :goto_c

    :cond_8
    add-int/lit8 v8, v8, 0x1

    const/4 v6, 0x6

    if-gt v8, v6, :cond_a

    const-wide/16 v6, 0x12c

    int-to-long v13, v8

    mul-long/2addr v13, v6

    .line 564
    :try_start_9
    invoke-static {v13, v14}, Lcom/coretools/magnet/engine/SocketDownloader;->sleepQuiet(J)V
    :try_end_9
    .catch Ljava/io/IOException; {:try_start_9 .. :try_end_9} :catch_3
    .catchall {:try_start_9 .. :try_end_9} :catchall_0

    if-eqz v15, :cond_9

    .line 574
    invoke-virtual {v15}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_9
    move v7, v11

    goto :goto_a

    .line 562
    :cond_a
    :try_start_a
    new-instance v0, Ljava/io/IOException;

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "\u65ad\u6d41\u91cd\u8bd5 6 \u6b21\u4ecd\u5931\u8d25\uff08\u5df2\u6536 "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6, v11}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v7, "/"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v7, "B\uff09"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-direct {v0, v6}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_a
    .catch Ljava/io/IOException; {:try_start_a .. :try_end_a} :catch_3
    .catchall {:try_start_a .. :try_end_a} :catchall_0

    :catchall_0
    move-exception v0

    move-object v14, v15

    goto :goto_b

    :catch_3
    move-exception v0

    :goto_5
    move v7, v11

    :goto_6
    move-object v14, v15

    goto :goto_9

    :catch_4
    move-exception v0

    move v11, v7

    goto :goto_7

    :catchall_1
    move-exception v0

    move-object v15, v14

    goto :goto_b

    :catch_5
    move-exception v0

    :goto_7
    move-object v15, v14

    goto :goto_8

    :catchall_2
    move-exception v0

    goto :goto_b

    :catch_6
    move-exception v0

    :goto_8
    const/4 v10, 0x0

    .line 566
    :goto_9
    :try_start_b
    iget-boolean v6, v1, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_2

    if-eqz v6, :cond_c

    if-eqz v14, :cond_b

    .line 574
    invoke-virtual {v14}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_b
    return-void

    :cond_c
    add-int/lit8 v8, v8, 0x1

    const/4 v6, 0x6

    if-gt v8, v6, :cond_e

    const-wide/16 v11, 0x1f4

    int-to-long v0, v8

    mul-long/2addr v0, v11

    .line 572
    :try_start_c
    invoke-static {v0, v1}, Lcom/coretools/magnet/engine/SocketDownloader;->sleepQuiet(J)V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_2

    if-eqz v14, :cond_d

    .line 574
    invoke-virtual {v14}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_d
    :goto_a
    move-object/from16 v1, p0

    goto/16 :goto_0

    .line 569
    :cond_e
    :try_start_d
    new-instance v1, Ljava/io/IOException;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "\u91cd\u8bd5 6 \u6b21\u4ecd\u5931\u8d25\uff08\u5df2\u6536 "

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v5, "/"

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v3, "B\uff09\uff1a"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 570
    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v1
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_2

    :goto_b
    if-eqz v14, :cond_f

    .line 574
    invoke-virtual {v14}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    .line 575
    :cond_f
    throw v0

    .line 577
    :cond_10
    :goto_c
    # 分块下载这条路径之前完全没有闸门：gate() 只加在 readBodyToFile
    # （单流模式），所以 4 线程分块下载时暂停/取消都不生效。
    # 这里在 seek+write 之前补上，暂停阻塞、取消抛 Cancelled。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->gate()V

    monitor-enter p2

    .line 578
    :try_start_e
    invoke-virtual/range {p2 .. p4}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 579
    invoke-virtual {v2, v5}, Ljava/io/RandomAccessFile;->write([B)V

    .line 580
    monitor-exit p2

    return-void

    :catchall_3
    move-exception v0

    monitor-exit p2
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_3

    throw v0
.end method

.method private open(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/engine/SocketDownloader$Conn;
    .locals 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Lcom/coretools/magnet/engine/SocketDownloader$Conn;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 144
    invoke-static {p1}, Ljava/net/URI;->create(Ljava/lang/String;)Ljava/net/URI;

    move-result-object v0

    .line 145
    invoke-virtual {v0}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_0

    const-string v1, "http"

    goto :goto_0

    :cond_0
    invoke-virtual {v0}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object v1

    sget-object v2, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {v1, v2}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v1

    :goto_0
    const-string v2, "https"

    .line 146
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    .line 147
    invoke-virtual {v0}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object v2

    if-eqz v2, :cond_f

    .line 149
    invoke-virtual {v0}, Ljava/net/URI;->getPort()I

    move-result v3

    const/16 v4, 0x1bb

    const/16 v5, 0x50

    if-lez v3, :cond_1

    invoke-virtual {v0}, Ljava/net/URI;->getPort()I

    move-result v3

    goto :goto_1

    :cond_1
    if-eqz v1, :cond_2

    move v3, v4

    goto :goto_1

    :cond_2
    move v3, v5

    .line 150
    :goto_1
    invoke-virtual {v0}, Ljava/net/URI;->getRawPath()Ljava/lang/String;

    move-result-object v6

    if-eqz v6, :cond_3

    .line 151
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v7

    if-nez v7, :cond_4

    :cond_3
    const-string v6, "/"

    .line 152
    :cond_4
    invoke-virtual {v0}, Ljava/net/URI;->getRawQuery()Ljava/lang/String;

    move-result-object v7

    if-eqz v7, :cond_5

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v6, "?"

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/net/URI;->getRawQuery()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v7, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    .line 154
    :cond_5
    new-instance v0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;

    const/4 v7, 0x0

    invoke-direct {v0, v7}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;-><init>(Lcom/coretools/magnet/engine/SocketDownloader$1;)V

    .line 156
    iget-object v7, p0, Lcom/coretools/magnet/engine/SocketDownloader;->proxy:Ljava/net/Proxy;

    const/16 v8, 0x3a98

    if-eqz v7, :cond_6

    invoke-virtual {v7}, Ljava/net/Proxy;->type()Ljava/net/Proxy$Type;

    move-result-object v7

    sget-object v9, Ljava/net/Proxy$Type;->SOCKS:Ljava/net/Proxy$Type;

    if-ne v7, v9, :cond_6

    .line 158
    new-instance p1, Ljava/net/Socket;

    iget-object v7, p0, Lcom/coretools/magnet/engine/SocketDownloader;->proxy:Ljava/net/Proxy;

    invoke-direct {p1, v7}, Ljava/net/Socket;-><init>(Ljava/net/Proxy;)V

    .line 159
    new-instance v7, Ljava/net/InetSocketAddress;

    invoke-direct {v7, v2, v3}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-virtual {p1, v7, v8}, Ljava/net/Socket;->connect(Ljava/net/SocketAddress;I)V

    goto :goto_2

    .line 160
    :cond_6
    iget-object v7, p0, Lcom/coretools/magnet/engine/SocketDownloader;->proxy:Ljava/net/Proxy;

    if-eqz v7, :cond_7

    invoke-virtual {v7}, Ljava/net/Proxy;->type()Ljava/net/Proxy$Type;

    move-result-object v7

    sget-object v9, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    if-ne v7, v9, :cond_7

    if-nez v1, :cond_7

    .line 162
    new-instance v6, Ljava/net/Socket;

    invoke-direct {v6}, Ljava/net/Socket;-><init>()V

    .line 163
    iget-object v7, p0, Lcom/coretools/magnet/engine/SocketDownloader;->proxy:Ljava/net/Proxy;

    invoke-virtual {v7}, Ljava/net/Proxy;->address()Ljava/net/SocketAddress;

    move-result-object v7

    invoke-virtual {v6, v7, v8}, Ljava/net/Socket;->connect(Ljava/net/SocketAddress;I)V

    move-object v10, v6

    move-object v6, p1

    move-object p1, v10

    goto :goto_2

    .line 165
    :cond_7
    iget-object p1, p0, Lcom/coretools/magnet/engine/SocketDownloader;->proxy:Ljava/net/Proxy;

    if-eqz p1, :cond_8

    invoke-virtual {p1}, Ljava/net/Proxy;->type()Ljava/net/Proxy$Type;

    move-result-object p1

    sget-object v7, Ljava/net/Proxy$Type;->HTTP:Ljava/net/Proxy$Type;

    if-ne p1, v7, :cond_8

    if-eqz v1, :cond_8

    .line 167
    new-instance p1, Ljava/net/Socket;

    invoke-direct {p1}, Ljava/net/Socket;-><init>()V

    .line 168
    iget-object v7, p0, Lcom/coretools/magnet/engine/SocketDownloader;->proxy:Ljava/net/Proxy;

    invoke-virtual {v7}, Ljava/net/Proxy;->address()Ljava/net/SocketAddress;

    move-result-object v7

    invoke-virtual {p1, v7, v8}, Ljava/net/Socket;->connect(Ljava/net/SocketAddress;I)V

    .line 169
    invoke-static {p1, v2, v3}, Lcom/coretools/magnet/engine/SocketDownloader;->tunnel(Ljava/net/Socket;Ljava/lang/String;I)V

    goto :goto_2

    .line 171
    :cond_8
    new-instance p1, Ljava/net/Socket;

    invoke-direct {p1}, Ljava/net/Socket;-><init>()V

    .line 172
    new-instance v7, Ljava/net/InetSocketAddress;

    invoke-direct {v7, v2, v3}, Ljava/net/InetSocketAddress;-><init>(Ljava/lang/String;I)V

    invoke-virtual {p1, v7, v8}, Ljava/net/Socket;->connect(Ljava/net/SocketAddress;I)V

    :goto_2
    const v7, 0x9c40

    .line 174
    invoke-virtual {p1, v7}, Ljava/net/Socket;->setSoTimeout(I)V

    const/4 v8, 0x1

    .line 175
    invoke-virtual {p1, v8}, Ljava/net/Socket;->setTcpNoDelay(Z)V

    if-eqz v1, :cond_9

    .line 178
    invoke-static {}, Ljavax/net/ssl/SSLSocketFactory;->getDefault()Ljavax/net/SocketFactory;

    move-result-object v9

    check-cast v9, Ljavax/net/ssl/SSLSocketFactory;

    .line 179
    invoke-virtual {v9, p1, v2, v3, v8}, Ljavax/net/ssl/SSLSocketFactory;->createSocket(Ljava/net/Socket;Ljava/lang/String;IZ)Ljava/net/Socket;

    move-result-object p1

    check-cast p1, Ljavax/net/ssl/SSLSocket;

    .line 180
    invoke-virtual {p1, v7}, Ljavax/net/ssl/SSLSocket;->setSoTimeout(I)V

    .line 182
    :try_start_0
    invoke-virtual {p1}, Ljavax/net/ssl/SSLSocket;->startHandshake()V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 187
    iput-object p1, v0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->socket:Ljava/net/Socket;

    goto :goto_3

    :catch_0
    move-exception p2

    .line 184
    invoke-virtual {p1}, Ljavax/net/ssl/SSLSocket;->close()V

    .line 185
    throw p2

    .line 189
    :cond_9
    iput-object p1, v0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->socket:Ljava/net/Socket;

    .line 193
    :goto_3
    new-instance p1, Ljava/lang/StringBuilder;

    const-string v7, "GET "

    invoke-direct {p1, v7}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    .line 194
    invoke-virtual {p1, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v6, " HTTP/1.1\r\nHost: "

    invoke-virtual {p1, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 195
    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-eqz v1, :cond_a

    if-ne v3, v4, :cond_b

    :cond_a
    if-nez v1, :cond_c

    if-eq v3, v5, :cond_c

    :cond_b
    const/16 v1, 0x3a

    .line 196
    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    invoke-virtual {p1, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    :cond_c
    const-string v1, "\r\nUser-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36\r\nAccept: */*\r\nAccept-Encoding: identity\r\nConnection: keep-alive\r\n"

    .line 197
    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "\r\n"

    if-eqz p2, :cond_d

    const-string v2, "Range: bytes="

    .line 202
    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_d
    if-eqz p3, :cond_e

    .line 204
    invoke-interface {p3}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object p2

    invoke-interface {p2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p2

    :goto_4
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    move-result p3

    if-eqz p3, :cond_e

    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Ljava/util/Map$Entry;

    .line 205
    invoke-interface {p3}, Ljava/util/Map$Entry;->getKey()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, ": "

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-interface {p3}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Ljava/lang/String;

    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    goto :goto_4

    .line 208
    :cond_e
    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 210
    iget-object p2, v0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->socket:Ljava/net/Socket;

    invoke-virtual {p2}, Ljava/net/Socket;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p2

    iput-object p2, v0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->out:Ljava/io/OutputStream;

    .line 211
    iget-object p2, v0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->out:Ljava/io/OutputStream;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p3, "UTF-8"

    invoke-virtual {p1, p3}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/io/OutputStream;->write([B)V

    .line 212
    iget-object p1, v0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->out:Ljava/io/OutputStream;

    invoke-virtual {p1}, Ljava/io/OutputStream;->flush()V

    .line 213
    new-instance p1, Ljava/io/BufferedInputStream;

    iget-object p2, v0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->socket:Ljava/net/Socket;

    invoke-virtual {p2}, Ljava/net/Socket;->getInputStream()Ljava/io/InputStream;

    move-result-object p2

    const/16 p3, 0x4000

    invoke-direct {p1, p2, p3}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;I)V

    iput-object p1, v0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->in:Ljava/io/InputStream;

    .line 214
    invoke-static {v0}, Lcom/coretools/magnet/engine/SocketDownloader;->readHead(Lcom/coretools/magnet/engine/SocketDownloader$Conn;)V

    # 注册到 ACTIVE，供 abortAll() 统一关闭。
    # v0 是待返回的 Conn，不能拿它当列表寄存器（之前写成 v0,v0，
    # 变成把列表加进自己，verifier 直接拒掉整个 SocketDownloader）。
    sget-object v9, Lcom/coretools/magnet/engine/SocketDownloader;->ACTIVE:Ljava/util/List;

    if-eqz v9, :skip_reg

    if-eqz v0, :skip_reg

    invoke-interface {v9, v0}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :skip_reg

    return-object v0

    .line 148
    :cond_f
    new-instance p2, Ljava/io/IOException;

    new-instance p3, Ljava/lang/StringBuilder;

    const-string v0, "URL \u65e0 host: "

    invoke-direct {p3, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p2, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p2
.end method

.method private static parseLong(Ljava/lang/String;)J
    .locals 7

    const-string v0, ""

    const-wide/16 v1, -0x1

    if-nez p0, :cond_0

    return-wide v1

    :cond_0
    :try_start_0
    const-string v3, "{"

    .line 615
    invoke-virtual {p0, v3, v0}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    const-string v3, "}"

    invoke-virtual {p0, v3, v0}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    const-string v3, "\""

    invoke-virtual {p0, v3, v0}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const-wide/16 v5, 0x0

    cmp-long p0, v3, v5

    if-lez p0, :cond_1

    move-wide v1, v3

    :catchall_0
    :cond_1
    return-wide v1
.end method

.method private readBodyToFile(Lcom/coretools/magnet/engine/SocketDownloader$Conn;Ljava/io/RandomAccessFile;JLcom/coretools/magnet/engine/DownloadListener;)J
    .locals 22
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    move-object/from16 v0, p0

    move-object/from16 v1, p1

    .line 451
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    const/16 v4, 0x4000

    new-array v5, v4, [B

    .line 454
    iget-boolean v6, v1, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->chunked:Z

    if-eqz v6, :cond_0

    new-instance v6, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;

    iget-object v1, v1, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->in:Ljava/io/InputStream;

    invoke-direct {v6, v1}, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;-><init>(Ljava/io/InputStream;)V

    goto :goto_0

    :cond_0
    iget-object v6, v1, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->in:Ljava/io/InputStream;

    :goto_0
    const-wide/16 v7, 0x0

    move-wide v9, v7

    :goto_1
    # 每块都过闸门：取消抛异常中断，暂停原地阻塞。
    # 之前只有 onProgress 之后才检查，而 onProgress 是每 32KB 才报一次，
    # 取消后最多还能再写 32KB 进磁盘，表现就是"取消后进度还涨几 MB"。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->gate()V

    const/4 v1, 0x0

    .line 456
    invoke-virtual {v6, v5, v1, v4}, Ljava/io/InputStream;->read([BII)I

    move-result v11

    if-lez v11, :cond_3

    .line 457
    iget-boolean v12, v0, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z

    if-eqz v12, :cond_1

    return-wide v7

    :cond_1
    move-object/from16 v12, p2

    .line 458
    # 写盘前再过一次闸门：4 个线程各自带着 socket 缓冲，
    # 只在 read 前检查的话，暂停/取消后每个线程还能再写一整块。
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->gate()V

    invoke-virtual {v12, v5, v1, v11}, Ljava/io/RandomAccessFile;->write([BII)V

    int-to-long v13, v11

    add-long/2addr v7, v13

    .line 460
    iget-object v1, v0, Lcom/coretools/magnet/engine/SocketDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v1, v7, v8}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    .line 461
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v13

    move-object v11, v5

    sub-long v4, v13, v2

    const-wide/16 v15, 0x12c

    cmp-long v15, v4, v15

    if-ltz v15, :cond_2

    sub-long v2, v7, v9

    long-to-double v2, v2

    const-wide v9, 0x408f400000000000L    # 1000.0

    mul-double/2addr v2, v9

    long-to-double v4, v4

    div-double/2addr v2, v4

    .line 463
    iput-wide v2, v0, Lcom/coretools/magnet/engine/SocketDownloader;->speed:D

    .line 466
    iget-wide v2, v0, Lcom/coretools/magnet/engine/SocketDownloader;->speed:D

    move-object/from16 v15, p5

    move-wide/from16 v16, v7

    move-wide/from16 v18, p3

    move-wide/from16 v20, v2

    invoke-interface/range {v15 .. v21}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V

    move-wide v9, v7

    move-wide v2, v13

    :cond_2
    move-object v5, v11

    const/16 v4, 0x4000

    goto :goto_1

    :cond_3
    return-wide v7
.end method

.method private static readHead(Lcom/coretools/magnet/engine/SocketDownloader$Conn;)V
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 237
    iget-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->in:Ljava/io/InputStream;

    invoke-static {v0}, Lcom/coretools/magnet/engine/SocketDownloader;->readLine(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_6

    const-string v1, " "

    const/4 v2, 0x3

    .line 240
    invoke-virtual {v0, v1, v2}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object v1

    .line 241
    array-length v2, v1

    const/4 v3, 0x2

    if-lt v2, v3, :cond_5

    const/4 v2, 0x1

    .line 243
    :try_start_0
    aget-object v1, v1, v2

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v1

    iput v1, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 248
    :cond_0
    :goto_0
    iget-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->in:Ljava/io/InputStream;

    invoke-static {v0}, Lcom/coretools/magnet/engine/SocketDownloader;->readLine(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_1

    goto :goto_1

    .line 250
    :cond_1
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_2

    :goto_1
    return-void

    :cond_2
    const/16 v1, 0x3a

    .line 251
    invoke-virtual {v0, v1}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-gtz v1, :cond_3

    goto :goto_0

    :cond_3
    const/4 v3, 0x0

    .line 253
    invoke-virtual {v0, v3, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    sget-object v4, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {v3, v4}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v3

    add-int/lit8 v1, v1, 0x1

    .line 254
    invoke-virtual {v0, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    .line 255
    iget-object v1, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->headers:Ljava/util/Map;

    invoke-interface {v1, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    .line 256
    iget-object v4, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->headers:Ljava/util/Map;

    if-nez v1, :cond_4

    move-object v1, v0

    goto :goto_2

    :cond_4
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, ","

    invoke-virtual {v5, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_2
    invoke-interface {v4, v3, v1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "transfer-encoding"

    .line 257
    invoke-virtual {v1, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_0

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {v0, v1}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "chunked"

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 258
    iput-boolean v2, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->chunked:Z

    goto :goto_0

    .line 245
    :catchall_0
    new-instance p0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "\u574f\u72b6\u6001\u7801: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 241
    :cond_5
    new-instance p0, Ljava/io/IOException;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "\u574f\u72b6\u6001\u884c: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 238
    :cond_6
    new-instance p0, Ljava/io/IOException;

    const-string v0, "\u65e0\u54cd\u5e94"

    invoke-direct {p0, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static readLine(Ljava/io/InputStream;)Ljava/lang/String;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 264
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    const/16 v1, 0x80

    invoke-direct {v0, v1}, Ljava/io/ByteArrayOutputStream;-><init>(I)V

    .line 266
    :cond_0
    invoke-virtual {p0}, Ljava/io/InputStream;->read()I

    move-result v1

    const/4 v2, -0x1

    if-eq v1, v2, :cond_3

    const/16 v3, 0xa

    if-ne v1, v3, :cond_1

    goto :goto_0

    :cond_1
    const/16 v3, 0xd

    if-eq v1, v3, :cond_2

    .line 268
    invoke-virtual {v0, v1}, Ljava/io/ByteArrayOutputStream;->write(I)V

    .line 269
    :cond_2
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v3

    const/16 v4, 0x2000

    if-le v3, v4, :cond_0

    :cond_3
    :goto_0
    if-ne v1, v2, :cond_4

    .line 271
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result p0

    if-nez p0, :cond_4

    const/4 p0, 0x0

    return-object p0

    .line 272
    :cond_4
    new-instance p0, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v0

    const-string v1, "UTF-8"

    invoke-direct {p0, v0, v1}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    return-object p0
.end method

.method private resolveRedirects(Ljava/lang/String;[J)Ljava/lang/String;
    .locals 8

    const/4 v0, 0x0

    move v1, v0

    :goto_0
    const/4 v2, 0x5

    if-ge v1, v2, :cond_9

    const/4 v2, 0x0

    :try_start_0
    const-string v3, "0-0"

    .line 115
    invoke-direct {p0, p1, v3, v2}, Lcom/coretools/magnet/engine/SocketDownloader;->open(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/engine/SocketDownloader$Conn;

    move-result-object v2

    if-eqz p2, :cond_1

    .line 116
    aget-wide v3, p2, v0

    const-wide/16 v5, 0x0

    cmp-long v3, v3, v5

    if-gtz v3, :cond_1

    const-string v3, "content-range"

    .line 117
    invoke-virtual {v2, v3}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->header(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/engine/SocketDownloader;->totalFromContentRange(Ljava/lang/String;)J

    move-result-wide v3

    cmp-long v7, v3, v5

    if-gtz v7, :cond_0

    const-string v3, "content-length"

    .line 118
    invoke-virtual {v2, v3}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->header(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/coretools/magnet/engine/SocketDownloader;->parseLong(Ljava/lang/String;)J

    move-result-wide v3

    :cond_0
    cmp-long v5, v3, v5

    if-lez v5, :cond_1

    .line 119
    aput-wide v3, p2, v0

    .line 121
    :cond_1
    iget v3, v2, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I

    const/16 v4, 0x12d

    if-eq v3, v4, :cond_4

    iget v3, v2, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I

    const/16 v4, 0x12e

    if-eq v3, v4, :cond_4

    iget v3, v2, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I

    const/16 v4, 0x12f

    if-eq v3, v4, :cond_4

    iget v3, v2, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I

    const/16 v4, 0x133

    if-eq v3, v4, :cond_4

    iget v3, v2, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    const/16 v4, 0x134

    if-ne v3, v4, :cond_2

    goto :goto_1

    :cond_2
    if-eqz v2, :cond_3

    .line 132
    invoke-virtual {v2}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_3
    return-object p1

    :cond_4
    :goto_1
    :try_start_1
    const-string v3, "location"

    .line 123
    invoke-virtual {v2, v3}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->header(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    if-eqz v3, :cond_7

    .line 124
    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v4

    if-nez v4, :cond_5

    goto :goto_2

    .line 125
    :cond_5
    new-instance v4, Ljava/net/URI;

    invoke-direct {v4, p1}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v4, v3}, Ljava/net/URI;->resolve(Ljava/lang/String;)Ljava/net/URI;

    move-result-object v3

    invoke-virtual {v3}, Ljava/net/URI;->toString()Ljava/lang/String;

    move-result-object p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz v2, :cond_6

    .line 132
    invoke-virtual {v2}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_6
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_7
    :goto_2
    if-eqz v2, :cond_8

    invoke-virtual {v2}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_8
    return-object p1

    :catchall_0
    if-eqz v2, :cond_9

    invoke-virtual {v2}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_9
    return-object p1
.end method

.method private singleStream(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 19

    move-object/from16 v7, p0

    move-object/from16 v0, p1

    move-object/from16 v8, p2

    move-object/from16 v9, p3

    const-string v10, "\u7f3a "

    const-string v11, ": "

    const-string v1, "HTTP "

    const-string v12, "\u5355\u6d41\u4e0b\u8f7d\u5f02\u5e38\uff1a"

    const/4 v13, 0x0

    const/4 v2, 0x0

    .line 408
    :try_start_0
    invoke-direct {v7, v0, v2, v2}, Lcom/coretools/magnet/engine/SocketDownloader;->open(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Lcom/coretools/magnet/engine/SocketDownloader$Conn;

    move-result-object v14
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_9

    .line 409
    :try_start_1
    iget v3, v14, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_8

    const/16 v4, 0xc8

    if-eq v3, v4, :cond_1

    :try_start_2
    iget v3, v14, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I

    const/16 v4, 0xce

    if-eq v3, v4, :cond_1

    .line 410
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget v1, v14, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->status:I

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    if-eqz v14, :cond_0

    .line 439
    invoke-virtual {v14}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_0
    return v13

    :catchall_0
    move-exception v0

    move-object v15, v2

    :goto_0
    move-object v2, v14

    goto/16 :goto_2

    :cond_1
    :try_start_3
    const-string v1, "content-length"

    .line 413
    invoke-virtual {v14, v1}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->header(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lcom/coretools/magnet/engine/SocketDownloader;->parseLong(Ljava/lang/String;)J

    move-result-wide v4

    .line 414
    invoke-interface {v9, v0, v8, v4, v5}, Lcom/coretools/magnet/engine/DownloadListener;->onStart(Ljava/lang/String;Ljava/io/File;J)V

    .line 415
    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_8

    if-eqz v0, :cond_2

    .line 416
    :try_start_4
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_2

    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 417
    :cond_2
    :try_start_5
    new-instance v15, Ljava/io/RandomAccessFile;

    const-string v0, "rw"

    invoke-direct {v15, v8, v0}, Ljava/io/RandomAccessFile;-><init>(Ljava/io/File;Ljava/lang/String;)V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_8

    move-object/from16 v1, p0

    move-object v2, v14

    move-object v3, v15

    move-wide/from16 v16, v4

    move-object/from16 v6, p3

    .line 418
    :try_start_6
    invoke-direct/range {v1 .. v6}, Lcom/coretools/magnet/engine/SocketDownloader;->readBodyToFile(Lcom/coretools/magnet/engine/SocketDownloader$Conn;Ljava/io/RandomAccessFile;JLcom/coretools/magnet/engine/DownloadListener;)J

    move-result-wide v5
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_7

    .line 420
    :try_start_7
    invoke-virtual {v15}, Ljava/io/RandomAccessFile;->getFD()Ljava/io/FileDescriptor;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/FileDescriptor;->sync()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    .line 423
    :catchall_1
    :try_start_8
    iget-boolean v0, v7, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_7

    if-eqz v0, :cond_4

    :try_start_9
    const-string v0, "\u5df2\u53d6\u6d88"

    .line 424
    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    if-eqz v14, :cond_3

    .line 439
    invoke-virtual {v14}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    .line 442
    :cond_3
    :try_start_a
    invoke-virtual {v15}, Ljava/io/RandomAccessFile;->close()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_2

    :catchall_2
    return v13

    :catchall_3
    move-exception v0

    goto :goto_0

    :cond_4
    const-wide/16 v0, 0x0

    cmp-long v0, v16, v0

    if-lez v0, :cond_6

    cmp-long v0, v5, v16

    if-eqz v0, :cond_6

    .line 428
    :try_start_b
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0, v10}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sub-long v4, v16, v5

    invoke-virtual {v0, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v1, " \u5b57\u8282\uff08\u5355\u6d41\u4e14\u670d\u52a1\u7aef\u4e0d\u652f\u6301 Range\uff0c\u65e0\u6cd5\u7eed\u4f20\uff09"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_3

    if-eqz v14, :cond_5

    .line 439
    invoke-virtual {v14}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    .line 442
    :cond_5
    :try_start_c
    invoke-virtual {v15}, Ljava/io/RandomAccessFile;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_4

    :catchall_4
    return v13

    .line 431
    :cond_6
    :try_start_d
    iget-wide v3, v7, Lcom/coretools/magnet/engine/SocketDownloader;->speed:D
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_7

    move-object/from16 v0, p3

    move-wide v1, v5

    move-wide/from16 v16, v3

    move-wide v3, v5

    move-object/from16 v18, v14

    move-wide v13, v5

    move-wide/from16 v5, v16

    :try_start_e
    invoke-interface/range {v0 .. v6}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V

    .line 432
    invoke-interface {v9, v8, v13, v14}, Lcom/coretools/magnet/engine/DownloadListener;->onDone(Ljava/io/File;J)V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_6

    if-eqz v18, :cond_7

    .line 439
    invoke-virtual/range {v18 .. v18}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    .line 442
    :cond_7
    :try_start_f
    invoke-virtual {v15}, Ljava/io/RandomAccessFile;->close()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_5

    :catchall_5
    const/4 v0, 0x1

    return v0

    :catchall_6
    move-exception v0

    goto :goto_1

    :catchall_7
    move-exception v0

    move-object/from16 v18, v14

    goto :goto_1

    :catchall_8
    move-exception v0

    move-object/from16 v18, v14

    move-object v15, v2

    :goto_1
    move-object/from16 v2, v18

    goto :goto_2

    :catchall_9
    move-exception v0

    move-object v15, v2

    .line 435
    :goto_2
    :try_start_10
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1, v12}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 436
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_8

    const-string v0, ""

    goto :goto_3

    :cond_8
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3, v11}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_3
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 435
    invoke-interface {v9, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_b

    if-eqz v2, :cond_9

    .line 439
    invoke-virtual {v2}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_9
    if-eqz v15, :cond_a

    .line 442
    :try_start_11
    invoke-virtual {v15}, Ljava/io/RandomAccessFile;->close()V
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_a

    :catchall_a
    :cond_a
    const/4 v1, 0x0

    return v1

    :catchall_b
    move-exception v0

    if-eqz v2, :cond_b

    .line 439
    invoke-virtual {v2}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->close()V

    :cond_b
    if-eqz v15, :cond_c

    .line 442
    :try_start_12
    invoke-virtual {v15}, Ljava/io/RandomAccessFile;->close()V
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_c

    .line 446
    :catchall_c
    :cond_c
    throw v0
.end method

.method private static sleepQuiet(J)V
    .locals 2

    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-gtz v0, :cond_0

    return-void

    .line 625
    :cond_0
    :try_start_0
    invoke-static {p0, p1}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 627
    :catch_0
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    :goto_0
    return-void
.end method

.method private static totalFromContentRange(Ljava/lang/String;)J
    .locals 4

    const-wide/16 v0, -0x1

    if-nez p0, :cond_0

    return-wide v0

    :cond_0
    const/16 v2, 0x2f

    .line 607
    invoke-virtual {p0, v2}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v2

    if-ltz v2, :cond_2

    .line 608
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v3

    add-int/lit8 v3, v3, -0x1

    if-ne v2, v3, :cond_1

    goto :goto_0

    :cond_1
    add-int/lit8 v2, v2, 0x1

    .line 609
    invoke-virtual {p0, v2}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/engine/SocketDownloader;->parseLong(Ljava/lang/String;)J

    move-result-wide v0

    :cond_2
    :goto_0
    return-wide v0
.end method

.method private static tunnel(Ljava/net/Socket;Ljava/lang/String;I)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 220
    invoke-virtual {p0}, Ljava/net/Socket;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v0

    .line 221
    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "CONNECT "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, ":"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v3, " HTTP/1.1\r\nHost: "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p1, "\r\n\r\n"

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "UTF-8"

    .line 223
    invoke-virtual {p1, p2}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/io/OutputStream;->write([B)V

    .line 224
    invoke-virtual {v0}, Ljava/io/OutputStream;->flush()V

    .line 225
    new-instance p1, Ljava/io/BufferedInputStream;

    invoke-virtual {p0}, Ljava/net/Socket;->getInputStream()Ljava/io/InputStream;

    move-result-object p0

    const/16 p2, 0x2000

    invoke-direct {p1, p0, p2}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;I)V

    .line 226
    invoke-static {p1}, Lcom/coretools/magnet/engine/SocketDownloader;->readLine(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_2

    const-string p2, " 200"

    .line 227
    invoke-virtual {p0, p2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p2

    if-eqz p2, :cond_2

    .line 231
    :cond_0
    invoke-static {p1}, Lcom/coretools/magnet/engine/SocketDownloader;->readLine(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_1

    .line 232
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result p0

    if-nez p0, :cond_0

    :cond_1
    return-void

    .line 228
    :cond_2
    new-instance p1, Ljava/io/IOException;

    new-instance p2, Ljava/lang/StringBuilder;

    const-string v0, "CONNECT \u5931\u8d25: "

    invoke-direct {p2, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {p1, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method


# virtual methods
.method public cancel()V
    .locals 1

    const/4 v0, 0x1

    .line 74
    iput-boolean v0, p0, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z

    return-void
.end method

.method public download(Ljava/lang/String;Ljava/io/File;JILcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 24

    # 所有直链 HTTP 统一走 IDM+ 式分段下载（WsResume）
    move-object/from16 v0, p0
    iget-object v1, v0, Lcom/coretools/magnet/engine/SocketDownloader;->proxy:Ljava/net/Proxy;

    move-object/from16 v2, p1
    move-object/from16 v3, p2
    move-wide/from16 v4, p3
    move/from16 v6, p5
    move-object/from16 v7, p6
    move-object v8, v1

    invoke-static/range {v2 .. v8}, Lcom/coretools/magnet/WsResume;->download(Ljava/lang/String;Ljava/io/File;JILcom/coretools/magnet/engine/DownloadListener;Ljava/net/Proxy;)Z

    move-result v1
    return v1

    move-object/from16 v10, p0

    move-object/from16 v0, p1

    move-object/from16 v11, p2

    if-nez p6, :cond_0

    .line 280
    sget-object v1, Lcom/coretools/magnet/engine/SocketDownloader;->NONE:Lcom/coretools/magnet/engine/DownloadListener;

    move-object v12, v1

    goto :goto_0

    :cond_0
    move-object/from16 v12, p6

    :goto_0
    const/4 v13, 0x0

    .line 281
    iput-boolean v13, v10, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z

    .line 282
    iget-object v1, v10, Lcom/coretools/magnet/engine/SocketDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    const-wide/16 v14, 0x0

    invoke-virtual {v1, v14, v15}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    const-wide/16 v7, 0x0

    .line 283
    iput-wide v7, v10, Lcom/coretools/magnet/engine/SocketDownloader;->speed:D

    if-eqz v0, :cond_11

    .line 285
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_1

    goto/16 :goto_d

    :cond_1
    if-nez v11, :cond_2

    const-string v0, "\u76ee\u6807\u6587\u4ef6\u4e3a\u7a7a"

    .line 290
    invoke-interface {v12, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    return v13

    .line 294
    :cond_2
    invoke-static/range {p5 .. p5}, Lcom/coretools/magnet/engine/SocketDownloader;->clamp(I)I

    move-result v1

    const/4 v2, 0x0

    const/4 v9, 0x1

    :try_start_0
    new-array v3, v9, [J

    const-wide/16 v4, -0x1

    aput-wide v4, v3, v13

    .line 300
    invoke-direct {v10, v0, v3}, Lcom/coretools/magnet/engine/SocketDownloader;->resolveRedirects(Ljava/lang/String;[J)Ljava/lang/String;

    move-result-object v0

    aget-wide v4, v3, v13

    cmp-long v3, v4, v14

    if-lez v3, :cond_3

    move-wide v5, v4

    goto :goto_1

    :cond_3
    move-wide/from16 v5, p3

    :goto_1
    cmp-long v3, v5, v14

    if-gtz v3, :cond_4

    .line 306
    invoke-direct {v10, v0, v11, v12}, Lcom/coretools/magnet/engine/SocketDownloader;->singleStream(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z

    move-result v0

    return v0

    .line 308
    :cond_4
    invoke-static {v5, v6, v1}, Lcom/coretools/magnet/engine/SocketDownloader;->adaptThreads(JI)I

    move-result v1

    .line 310
    invoke-interface {v12, v0, v11, v5, v6}, Lcom/coretools/magnet/engine/DownloadListener;->onStart(Ljava/lang/String;Ljava/io/File;J)V

    .line 312
    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v3

    if-eqz v3, :cond_5

    .line 313
    invoke-virtual {v3}, Ljava/io/File;->exists()Z

    move-result v4

    if-nez v4, :cond_5

    invoke-virtual {v3}, Ljava/io/File;->mkdirs()Z

    .line 315
    :cond_5
    new-instance v4, Ljava/io/RandomAccessFile;

    const-string v3, "rw"

    invoke-direct {v4, v11, v3}, Ljava/io/RandomAccessFile;-><init>(Ljava/io/File;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_d

    .line 316
    :try_start_1
    invoke-virtual {v4, v5, v6}, Ljava/io/RandomAccessFile;->setLength(J)V

    .line 319
    invoke-static {v1}, Ljava/util/concurrent/Executors;->newFixedThreadPool(I)Ljava/util/concurrent/ExecutorService;

    move-result-object v3

    .line 320
    new-instance v1, Ljava/util/concurrent/atomic/AtomicReference;

    invoke-direct {v1, v2}, Ljava/util/concurrent/atomic/AtomicReference;-><init>(Ljava/lang/Object;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_c

    move-wide/from16 v16, v14

    :goto_2
    cmp-long v2, v16, v5

    if-gez v2, :cond_6

    sub-long v7, v5, v16

    const-wide/32 v13, 0x400000

    .line 324
    :try_start_2
    invoke-static {v13, v14, v7, v8}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v7

    .line 325
    new-instance v15, Lcom/coretools/magnet/engine/SocketDownloader$1;
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    move-object/from16 v22, v1

    move-object v1, v15

    move-object/from16 v2, p0

    move-object v13, v3

    move-object v3, v0

    move-object v14, v4

    move-object/from16 v23, v12

    move-wide v11, v5

    move-wide/from16 v5, v16

    const-wide/16 v18, 0x0

    move-object/from16 p1, v0

    move v0, v9

    move-object/from16 v9, v22

    :try_start_3
    invoke-direct/range {v1 .. v9}, Lcom/coretools/magnet/engine/SocketDownloader$1;-><init>(Lcom/coretools/magnet/engine/SocketDownloader;Ljava/lang/String;Ljava/io/RandomAccessFile;JJLjava/util/concurrent/atomic/AtomicReference;)V

    invoke-interface {v13, v15}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    const-wide/32 v1, 0x400000

    add-long v16, v16, v1

    move v9, v0

    move-wide v5, v11

    move-object v3, v13

    move-object v4, v14

    move-wide/from16 v7, v18

    move-object/from16 v1, v22

    move-object/from16 v12, v23

    const/4 v13, 0x0

    const-wide/16 v14, 0x0

    move-object/from16 v0, p1

    move-object/from16 v11, p2

    goto :goto_2

    :catchall_0
    move-exception v0

    move-object v2, v14

    :goto_3
    move-object/from16 v1, v23

    goto/16 :goto_b

    :catchall_1
    move-exception v0

    move-object v14, v4

    move-object v1, v12

    move-object v2, v14

    goto/16 :goto_b

    :cond_6
    move-object/from16 v22, v1

    move-object v13, v3

    move-object v14, v4

    move-wide/from16 v18, v7

    move v0, v9

    move-object/from16 v23, v12

    move-wide v11, v5

    .line 338
    :try_start_4
    invoke-interface {v13}, Ljava/util/concurrent/ExecutorService;->shutdown()V

    .line 341
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_b

    const-wide/16 v3, 0x0

    .line 345
    :goto_4
    :try_start_5
    sget-object v5, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v6, 0x12c

    invoke-interface {v13, v6, v7, v5}, Ljava/util/concurrent/ExecutorService;->awaitTermination(JLjava/util/concurrent/TimeUnit;)Z

    move-result v5
    :try_end_5
    .catch Ljava/lang/InterruptedException; {:try_start_5 .. :try_end_5} :catch_0
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    .line 351
    :try_start_6
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v6

    .line 352
    iget-object v8, v10, Lcom/coretools/magnet/engine/SocketDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v8}, Ljava/util/concurrent/atomic/AtomicLong;->get()J

    move-result-wide v8

    invoke-static {v8, v9, v11, v12}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v8
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    move-object/from16 p1, v14

    sub-long v14, v6, v1

    const-wide/16 v16, 0x0

    cmp-long v20, v14, v16

    if-lez v20, :cond_8

    sub-long v1, v8, v3

    long-to-double v1, v1

    const-wide v3, 0x408f400000000000L    # 1000.0

    mul-double/2addr v1, v3

    long-to-double v3, v14

    div-double/2addr v1, v3

    .line 356
    :try_start_7
    iget-wide v3, v10, Lcom/coretools/magnet/engine/SocketDownloader;->speed:D

    cmpg-double v3, v3, v18

    if-gtz v3, :cond_7

    goto :goto_5

    :cond_7
    iget-wide v3, v10, Lcom/coretools/magnet/engine/SocketDownloader;->speed:D

    const-wide v14, 0x3fe6666666666666L    # 0.7

    mul-double/2addr v3, v14

    const-wide v14, 0x3fd3333333333333L    # 0.3

    mul-double/2addr v1, v14

    add-double/2addr v1, v3

    :goto_5
    iput-wide v1, v10, Lcom/coretools/magnet/engine/SocketDownloader;->speed:D

    move-wide v14, v6

    move-wide/from16 v20, v8

    goto :goto_6

    :catchall_2
    move-exception v0

    goto :goto_7

    :cond_8
    move-wide v14, v1

    move-wide/from16 v20, v3

    :goto_6
    if-eqz v5, :cond_9

    goto :goto_8

    .line 361
    :cond_9
    iget-boolean v1, v10, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z

    if-eqz v1, :cond_a

    .line 362
    invoke-interface {v13}, Ljava/util/concurrent/ExecutorService;->shutdownNow()Ljava/util/List;

    goto :goto_8

    .line 365
    :cond_a
    iget-wide v5, v10, Lcom/coretools/magnet/engine/SocketDownloader;->speed:D

    move-object/from16 v2, v23

    move-wide v3, v8

    move-wide v7, v5

    move-wide v5, v11

    invoke-interface/range {v2 .. v8}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    move-wide v1, v14

    move-wide/from16 v3, v20

    move-object/from16 v14, p1

    goto :goto_4

    :catchall_3
    move-exception v0

    move-object/from16 p1, v14

    :goto_7
    move-object/from16 v2, p1

    goto/16 :goto_3

    :catch_0
    move-object/from16 p1, v14

    .line 347
    :try_start_8
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Thread;->interrupt()V

    .line 348
    iput-boolean v0, v10, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z

    .line 368
    :goto_8
    iget-boolean v1, v10, Lcom/coretools/magnet/engine/SocketDownloader;->cancelled:Z

    if-eqz v1, :cond_b

    const-string v0, "\u5df2\u53d6\u6d88"
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_a

    move-object/from16 v1, v23

    .line 369
    :try_start_9
    invoke-interface {v1, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_9

    .line 396
    :try_start_a
    invoke-virtual/range {p1 .. p1}, Ljava/io/RandomAccessFile;->close()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_4

    :catchall_4
    const/4 v1, 0x0

    return v1

    :cond_b
    move-object/from16 v1, v23

    .line 372
    :try_start_b
    invoke-virtual/range {v22 .. v22}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    if-eqz v2, :cond_c

    .line 374
    invoke-interface {v1, v2}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_9

    .line 396
    :try_start_c
    invoke-virtual/range {p1 .. p1}, Ljava/io/RandomAccessFile;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_5

    :catchall_5
    const/4 v1, 0x0

    return v1

    .line 378
    :cond_c
    :try_start_d
    invoke-virtual/range {p1 .. p1}, Ljava/io/RandomAccessFile;->getFD()Ljava/io/FileDescriptor;

    move-result-object v2

    invoke-virtual {v2}, Ljava/io/FileDescriptor;->sync()V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_6

    .line 381
    :catchall_6
    :try_start_e
    iget-object v2, v10, Lcom/coretools/magnet/engine/SocketDownloader;->received:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-virtual {v2}, Ljava/util/concurrent/atomic/AtomicLong;->get()J

    move-result-wide v2

    cmp-long v4, v2, v11

    if-gez v4, :cond_d

    .line 383
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "\u7f3a "

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sub-long v5, v11, v2

    invoke-virtual {v0, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v2, " \u5b57\u8282"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v1, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_9

    .line 396
    :try_start_f
    invoke-virtual/range {p1 .. p1}, Ljava/io/RandomAccessFile;->close()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_7

    :catchall_7
    const/4 v1, 0x0

    return v1

    .line 386
    :cond_d
    :try_start_10
    iget-wide v7, v10, Lcom/coretools/magnet/engine/SocketDownloader;->speed:D

    move-object v2, v1

    move-wide v3, v11

    move-wide v5, v11

    invoke-interface/range {v2 .. v8}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V

    move-object/from16 v2, p2

    move-wide v4, v11

    .line 387
    invoke-interface {v1, v2, v4, v5}, Lcom/coretools/magnet/engine/DownloadListener;->onDone(Ljava/io/File;J)V
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_9

    .line 396
    :try_start_11
    invoke-virtual/range {p1 .. p1}, Ljava/io/RandomAccessFile;->close()V
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_8

    :catchall_8
    return v0

    :catchall_9
    move-exception v0

    goto :goto_a

    :catchall_a
    move-exception v0

    goto :goto_9

    :catchall_b
    move-exception v0

    move-object/from16 p1, v14

    :goto_9
    move-object/from16 v1, v23

    goto :goto_a

    :catchall_c
    move-exception v0

    move-object/from16 p1, v4

    move-object v1, v12

    :goto_a
    move-object/from16 v2, p1

    goto :goto_b

    :catchall_d
    move-exception v0

    move-object v1, v12

    .line 390
    :goto_b
    :try_start_12
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "\u4e0b\u8f7d\u5f02\u5e38\uff1a"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 391
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v4

    if-nez v4, :cond_e

    const-string v0, ""

    goto :goto_c

    :cond_e
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, ": "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_c
    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 390
    invoke-interface {v1, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_f

    if-eqz v2, :cond_f

    .line 396
    :try_start_13
    invoke-virtual {v2}, Ljava/io/RandomAccessFile;->close()V
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_e

    :catchall_e
    :cond_f
    const/4 v1, 0x0

    return v1

    :catchall_f
    move-exception v0

    if-eqz v2, :cond_10

    :try_start_14
    invoke-virtual {v2}, Ljava/io/RandomAccessFile;->close()V
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_10

    .line 400
    :catchall_10
    :cond_10
    throw v0

    :cond_11
    :goto_d
    move-object v1, v12

    const-string v0, "\u4e0b\u8f7d URL \u4e3a\u7a7a"

    .line 286
    invoke-interface {v1, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    const/4 v1, 0x0

    return v1
.end method
