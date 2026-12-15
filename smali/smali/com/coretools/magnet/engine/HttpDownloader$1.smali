.class Lcom/coretools/magnet/engine/HttpDownloader$1;
.super Ljava/lang/Object;
.source "HttpDownloader.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/engine/HttpDownloader;->downloadRanges(Ljava/lang/String;Ljava/io/RandomAccessFile;JILcom/coretools/magnet/engine/DownloadListener;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/engine/HttpDownloader;

.field final synthetic val$blockIdx:I

.field final synthetic val$chunkLen:J

.field final synthetic val$chunkOff:J

.field final synthetic val$firstError:Ljava/util/concurrent/atomic/AtomicReference;

.field final synthetic val$raf:Ljava/io/RandomAccessFile;

.field final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/engine/HttpDownloader;Ljava/lang/String;Ljava/io/RandomAccessFile;JJILjava/util/concurrent/atomic/AtomicReference;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 446
    iput-object p1, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->this$0:Lcom/coretools/magnet/engine/HttpDownloader;

    iput-object p2, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$url:Ljava/lang/String;

    iput-object p3, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$raf:Ljava/io/RandomAccessFile;

    iput-wide p4, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$chunkOff:J

    iput-wide p6, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$chunkLen:J

    iput p8, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$blockIdx:I

    iput-object p9, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$firstError:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 8

    .line 449
    iget-object v0, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->this$0:Lcom/coretools/magnet/engine/HttpDownloader;

    invoke-static {v0}, Lcom/coretools/magnet/engine/HttpDownloader;->access$100(Lcom/coretools/magnet/engine/HttpDownloader;)Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 453
    :cond_0
    :try_start_0
    iget-object v1, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->this$0:Lcom/coretools/magnet/engine/HttpDownloader;

    iget-object v2, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$url:Ljava/lang/String;

    iget-object v3, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$raf:Ljava/io/RandomAccessFile;

    iget-wide v4, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$chunkOff:J

    iget-wide v6, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$chunkLen:J

    invoke-static/range {v1 .. v7}, Lcom/coretools/magnet/engine/HttpDownloader;->access$200(Lcom/coretools/magnet/engine/HttpDownloader;Ljava/lang/String;Ljava/io/RandomAccessFile;JJ)V

    .line 454
    iget-object v0, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->this$0:Lcom/coretools/magnet/engine/HttpDownloader;

    iget v1, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$blockIdx:I

    invoke-static {v0, v1}, Lcom/coretools/magnet/engine/HttpDownloader;->access$300(Lcom/coretools/magnet/engine/HttpDownloader;I)V
    :try_end_0
    .catch Lcom/coretools/magnet/engine/HttpDownloader$CancelledException; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_1

    :catchall_0
    move-exception v0

    .line 458
    iget-object v1, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->this$0:Lcom/coretools/magnet/engine/HttpDownloader;

    invoke-static {v1}, Lcom/coretools/magnet/engine/HttpDownloader;->access$100(Lcom/coretools/magnet/engine/HttpDownloader;)Z

    move-result v1

    if-nez v1, :cond_2

    .line 459
    iget-object v1, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$firstError:Ljava/util/concurrent/atomic/AtomicReference;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "\u5757 "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-wide v3, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$chunkOff:J

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v3, "+"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-wide v3, p0, Lcom/coretools/magnet/engine/HttpDownloader$1;->val$chunkLen:J

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v3, " \u5931\u8d25\uff1a"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 460
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 461
    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_1

    const-string v0, ""

    goto :goto_0

    :cond_1
    new-instance v3, Ljava/lang/StringBuilder;

    const-string v4, ": "

    invoke-direct {v3, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    :goto_0
    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const/4 v2, 0x0

    .line 459
    invoke-static {v1, v2, v0}, Landroidx/webkit/ProcessGlobalConfig$$ExternalSyntheticBackportWithForwarding0;->m(Ljava/util/concurrent/atomic/AtomicReference;Ljava/lang/Object;Ljava/lang/Object;)Z

    :catch_0
    :cond_2
    :goto_1
    return-void
.end method
