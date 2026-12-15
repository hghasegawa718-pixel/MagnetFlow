.class final Lcom/coretools/magnet/engine/HttpDownloader$Probe;
.super Ljava/lang/Object;
.source "HttpDownloader.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/HttpDownloader;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Probe"
.end annotation


# instance fields
.field rangeOk:Z

.field serverTotal:J

.field total:J


# direct methods
.method private constructor <init>()V
    .locals 2

    .line 340
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-wide/16 v0, -0x1

    .line 341
    iput-wide v0, p0, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->total:J

    .line 343
    iput-wide v0, p0, Lcom/coretools/magnet/engine/HttpDownloader$Probe;->serverTotal:J

    return-void
.end method

.method synthetic constructor <init>(Lcom/coretools/magnet/engine/HttpDownloader$1;)V
    .locals 0

    .line 340
    invoke-direct {p0}, Lcom/coretools/magnet/engine/HttpDownloader$Probe;-><init>()V

    return-void
.end method
