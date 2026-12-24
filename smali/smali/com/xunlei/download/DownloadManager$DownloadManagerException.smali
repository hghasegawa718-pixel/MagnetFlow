.class public Lcom/xunlei/download/DownloadManager$DownloadManagerException;
.super Lcom/xunlei/download/proguard/q;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1
    name = "DownloadManagerException"
.end annotation


# static fields
.field public static final DownloadSDKExecuteTimeOut:Ljava/lang/String; = "download sdk execute timeout"

.field public static final DownloadSDKNotInit:Ljava/lang/String; = "download sdk not init yet"

.field public static final DownloadlibInitFailed:Ljava/lang/String; = "downloadlib engine init failed"


# instance fields
.field final a:Lcom/xunlei/download/DownloadManager;


# direct methods
.method public constructor <init>(Lcom/xunlei/download/DownloadManager;ILjava/lang/String;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager$DownloadManagerException;->a:Lcom/xunlei/download/DownloadManager;

    invoke-direct {p0, p2, p3}, Lcom/xunlei/download/proguard/q;-><init>(ILjava/lang/String;)V

    return-void
.end method
