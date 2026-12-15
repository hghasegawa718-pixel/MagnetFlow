.class Lcom/coretools/magnet/engine/SocketDownloader$2;
.super Ljava/lang/Object;
.source "SocketDownloader.java"

# interfaces
.implements Lcom/coretools/magnet/engine/DownloadListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/SocketDownloader;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .locals 0

    .line 631
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onDone(Ljava/io/File;J)V
    .locals 0

    return-void
.end method

.method public onError(Ljava/lang/String;)V
    .locals 0

    return-void
.end method

.method public onProgress(JJD)V
    .locals 0

    return-void
.end method

.method public onStart(Ljava/lang/String;Ljava/io/File;J)V
    .locals 0

    return-void
.end method
