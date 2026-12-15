.class Lcom/coretools/magnet/engine/SocketDownloader$1;
.super Ljava/lang/Object;
.source "SocketDownloader.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/engine/SocketDownloader;->download(Ljava/lang/String;Ljava/io/File;JILcom/coretools/magnet/engine/DownloadListener;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/engine/SocketDownloader;

.field final synthetic val$chunkLen:J

.field final synthetic val$chunkOff:J

.field final synthetic val$finalUrl:Ljava/lang/String;

.field final synthetic val$firstError:Ljava/util/concurrent/atomic/AtomicReference;

.field final synthetic val$rafRef:Ljava/io/RandomAccessFile;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/engine/SocketDownloader;Ljava/lang/String;Ljava/io/RandomAccessFile;JJLjava/util/concurrent/atomic/AtomicReference;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 325
    iput-object p1, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->this$0:Lcom/coretools/magnet/engine/SocketDownloader;

    iput-object p2, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$finalUrl:Ljava/lang/String;

    iput-object p3, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$rafRef:Ljava/io/RandomAccessFile;

    iput-wide p4, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$chunkOff:J

    iput-wide p6, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$chunkLen:J

    iput-object p8, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$firstError:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 8

    .line 327
    iget-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->this$0:Lcom/coretools/magnet/engine/SocketDownloader;

    invoke-static {v0}, Lcom/coretools/magnet/engine/SocketDownloader;->access$100(Lcom/coretools/magnet/engine/SocketDownloader;)Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 329
    :cond_0
    :try_start_0
    iget-object v1, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->this$0:Lcom/coretools/magnet/engine/SocketDownloader;

    iget-object v2, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$finalUrl:Ljava/lang/String;

    iget-object v3, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$rafRef:Ljava/io/RandomAccessFile;

    iget-wide v4, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$chunkOff:J

    iget-wide v6, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$chunkLen:J

    invoke-static/range {v1 .. v7}, Lcom/coretools/magnet/engine/SocketDownloader;->access$200(Lcom/coretools/magnet/engine/SocketDownloader;Ljava/lang/String;Ljava/io/RandomAccessFile;JJ)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    move-exception v0

    .line 331
    iget-object v1, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->this$0:Lcom/coretools/magnet/engine/SocketDownloader;

    invoke-static {v1}, Lcom/coretools/magnet/engine/SocketDownloader;->access$100(Lcom/coretools/magnet/engine/SocketDownloader;)Z

    move-result v1

    if-nez v1, :cond_1

    .line 332
    iget-object v1, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$firstError:Ljava/util/concurrent/atomic/AtomicReference;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "\u5757 "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-wide v3, p0, Lcom/coretools/magnet/engine/SocketDownloader$1;->val$chunkOff:J

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v3, " \u5931\u8d25: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const/4 v2, 0x0

    invoke-static {v1, v2, v0}, Landroidx/webkit/ProcessGlobalConfig$$ExternalSyntheticBackportWithForwarding0;->m(Ljava/util/concurrent/atomic/AtomicReference;Ljava/lang/Object;Ljava/lang/Object;)Z

    :cond_1
    :goto_0
    return-void
.end method
