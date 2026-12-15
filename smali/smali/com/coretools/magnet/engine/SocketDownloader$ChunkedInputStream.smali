.class final Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;
.super Ljava/io/InputStream;
.source "SocketDownloader.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/SocketDownloader;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "ChunkedInputStream"
.end annotation


# instance fields
.field private eof:Z

.field private final in:Ljava/io/InputStream;

.field private remaining:J


# direct methods
.method constructor <init>(Ljava/io/InputStream;)V
    .locals 0

    .line 478
    invoke-direct {p0}, Ljava/io/InputStream;-><init>()V

    .line 479
    iput-object p1, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->in:Ljava/io/InputStream;

    return-void
.end method


# virtual methods
.method public read()I
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    const/4 v0, 0x1

    new-array v1, v0, [B

    const/4 v2, 0x0

    .line 485
    invoke-virtual {p0, v1, v2, v0}, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->read([BII)I

    move-result v0

    if-gtz v0, :cond_0

    const/4 v0, -0x1

    goto :goto_0

    :cond_0
    aget-byte v0, v1, v2

    and-int/lit16 v0, v0, 0xff

    :goto_0
    return v0
.end method

.method public read([BII)I
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 491
    iget-boolean v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->eof:Z

    const/4 v1, -0x1

    if-eqz v0, :cond_0

    return v1

    .line 492
    :cond_0
    iget-wide v2, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->remaining:J

    const-wide/16 v4, 0x0

    cmp-long v0, v2, v4

    const/4 v2, 0x1

    if-nez v0, :cond_4

    .line 493
    iget-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->in:Ljava/io/InputStream;

    invoke-static {v0}, Lcom/coretools/magnet/engine/SocketDownloader;->access$300(Ljava/io/InputStream;)Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_1

    .line 495
    iput-boolean v2, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->eof:Z

    return v1

    .line 498
    :cond_1
    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    const/16 v3, 0x3b

    .line 499
    invoke-virtual {v0, v3}, Ljava/lang/String;->indexOf(I)I

    move-result v3

    if-ltz v3, :cond_2

    const/4 v6, 0x0

    .line 500
    invoke-virtual {v0, v6, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v0

    .line 501
    :cond_2
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v3

    if-nez v3, :cond_3

    .line 502
    iput-boolean v2, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->eof:Z

    return v1

    :cond_3
    const/16 v3, 0x10

    .line 506
    :try_start_0
    invoke-static {v0, v3}, Ljava/lang/Long;->parseLong(Ljava/lang/String;I)J

    move-result-wide v6

    iput-wide v6, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->remaining:J
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    cmp-long v0, v6, v4

    if-gtz v0, :cond_4

    .line 512
    iput-boolean v2, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->eof:Z

    .line 513
    iget-object p1, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->in:Ljava/io/InputStream;

    invoke-static {p1}, Lcom/coretools/magnet/engine/SocketDownloader;->access$300(Ljava/io/InputStream;)Ljava/lang/String;

    return v1

    .line 508
    :catchall_0
    iput-boolean v2, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->eof:Z

    return v1

    :cond_4
    int-to-long v6, p3

    .line 517
    iget-wide v8, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->remaining:J

    invoke-static {v6, v7, v8, v9}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v6

    long-to-int p3, v6

    .line 518
    iget-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->in:Ljava/io/InputStream;

    invoke-virtual {v0, p1, p2, p3}, Ljava/io/InputStream;->read([BII)I

    move-result p1

    if-ne p1, v1, :cond_5

    .line 520
    iput-boolean v2, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->eof:Z

    return v1

    .line 523
    :cond_5
    iget-wide p2, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->remaining:J

    int-to-long v0, p1

    sub-long/2addr p2, v0

    iput-wide p2, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->remaining:J

    cmp-long p2, p2, v4

    if-nez p2, :cond_6

    .line 525
    iget-object p2, p0, Lcom/coretools/magnet/engine/SocketDownloader$ChunkedInputStream;->in:Ljava/io/InputStream;

    invoke-static {p2}, Lcom/coretools/magnet/engine/SocketDownloader;->access$300(Ljava/io/InputStream;)Ljava/lang/String;

    :cond_6
    return p1
.end method
