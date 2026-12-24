.class Lcom/xunlei/download/DownloadManager$SyncObject;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = "SyncObject"
.end annotation


# instance fields
.field a:I

.field final b:Lcom/xunlei/download/DownloadManager;


# direct methods
.method private constructor <init>(Lcom/xunlei/download/DownloadManager;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager$SyncObject;->b:Lcom/xunlei/download/DownloadManager;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 p1, 0x0

    iput p1, p0, Lcom/xunlei/download/DownloadManager$SyncObject;->a:I

    return-void
.end method

.method synthetic constructor <init>(Lcom/xunlei/download/DownloadManager;Lcom/xunlei/download/DownloadManager$1;)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/xunlei/download/DownloadManager$SyncObject;-><init>(Lcom/xunlei/download/DownloadManager;)V

    return-void
.end method
