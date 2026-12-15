.class public interface abstract Lcom/coretools/magnet/bt/BtSession$BtListener;
.super Ljava/lang/Object;
.source "BtSession.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/bt/BtSession;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x609
    name = "BtListener"
.end annotation


# virtual methods
.method public abstract onDone(Ljava/io/File;)V
.end method

.method public abstract onError(Ljava/lang/String;)V
.end method

.method public abstract onMetadata(Ljava/lang/String;J)V
.end method

.method public abstract onProgress(JJID)V
.end method
