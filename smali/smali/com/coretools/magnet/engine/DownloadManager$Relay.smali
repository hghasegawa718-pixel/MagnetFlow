.class final Lcom/coretools/magnet/engine/DownloadManager$Relay;
.super Ljava/lang/Object;
.source "DownloadManager.java"

# interfaces
.implements Lcom/coretools/magnet/engine/DownloadListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Relay"
.end annotation


# instance fields
.field private final done:[Z

.field private final err:[Ljava/lang/String;

.field private final out:Lcom/coretools/magnet/engine/DownloadListener;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/engine/DownloadListener;[Ljava/lang/String;[Z)V
    .locals 0

    .line 195
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 196
    iput-object p1, p0, Lcom/coretools/magnet/engine/DownloadManager$Relay;->out:Lcom/coretools/magnet/engine/DownloadListener;

    .line 197
    iput-object p2, p0, Lcom/coretools/magnet/engine/DownloadManager$Relay;->err:[Ljava/lang/String;

    .line 198
    iput-object p3, p0, Lcom/coretools/magnet/engine/DownloadManager$Relay;->done:[Z

    return-void
.end method


# virtual methods
.method public onDone(Ljava/io/File;J)V
    .locals 0

    .line 217
    iget-object p1, p0, Lcom/coretools/magnet/engine/DownloadManager$Relay;->done:[Z

    const/4 p2, 0x0

    const/4 p3, 0x1

    aput-boolean p3, p1, p2

    return-void
.end method

.method public onError(Ljava/lang/String;)V
    .locals 2

    .line 222
    iget-object v0, p0, Lcom/coretools/magnet/engine/DownloadManager$Relay;->err:[Ljava/lang/String;

    const/4 v1, 0x0

    aput-object p1, v0, v1

    return-void
.end method

.method public onProgress(JJD)V
    .locals 7

    .line 210
    iget-object v0, p0, Lcom/coretools/magnet/engine/DownloadManager$Relay;->out:Lcom/coretools/magnet/engine/DownloadListener;

    if-eqz v0, :cond_0

    move-wide v1, p1

    move-wide v3, p3

    move-wide v5, p5

    .line 211
    invoke-interface/range {v0 .. v6}, Lcom/coretools/magnet/engine/DownloadListener;->onProgress(JJD)V

    :cond_0
    return-void
.end method

.method public onStart(Ljava/lang/String;Ljava/io/File;J)V
    .locals 1

    .line 203
    iget-object v0, p0, Lcom/coretools/magnet/engine/DownloadManager$Relay;->out:Lcom/coretools/magnet/engine/DownloadListener;

    if-eqz v0, :cond_0

    .line 204
    invoke-interface {v0, p1, p2, p3, p4}, Lcom/coretools/magnet/engine/DownloadListener;->onStart(Ljava/lang/String;Ljava/io/File;J)V

    :cond_0
    return-void
.end method
