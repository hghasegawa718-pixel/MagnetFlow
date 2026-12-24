.class public Lcom/xunlei/download/DownloadManager$ImportRecords;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "ImportRecords"
.end annotation


# instance fields
.field public cid:Ljava/lang/String;

.field public downloadFileCount:J

.field public downloadSize:J

.field public fileSize:J

.field public gcid:Ljava/lang/String;

.field public index:I

.field public infohash:Ljava/lang/String;

.field public name:Ljava/lang/String;

.field public status:I

.field public totalFileCount:J

.field public url:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string v0, ""

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager$ImportRecords;->url:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager$ImportRecords;->name:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager$ImportRecords;->gcid:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager$ImportRecords;->cid:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager$ImportRecords;->infohash:Ljava/lang/String;

    return-void
.end method
