.class public Lcom/xunlei/download/DownloadManager$ImportRequest;
.super Lcom/xunlei/download/DownloadManager$Request;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "ImportRequest"
.end annotation


# instance fields
.field private g:Lcom/xunlei/download/DownloadManager$ImportRecords;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x37

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/net/Uri;JJ)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/xunlei/download/DownloadManager$Request;-><init>(Landroid/net/Uri;)V

    new-instance p1, Lcom/xunlei/download/DownloadManager$ImportRecords;

    invoke-direct {p1}, Lcom/xunlei/download/DownloadManager$ImportRecords;-><init>()V

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager$ImportRequest;->g:Lcom/xunlei/download/DownloadManager$ImportRecords;

    iput-wide p2, p1, Lcom/xunlei/download/DownloadManager$ImportRecords;->downloadSize:J

    iget-object p1, p0, Lcom/xunlei/download/DownloadManager$ImportRequest;->g:Lcom/xunlei/download/DownloadManager$ImportRecords;

    iput-wide p4, p1, Lcom/xunlei/download/DownloadManager$ImportRecords;->fileSize:J

    return-void
.end method


# virtual methods
.method native a(Landroid/content/Context;Ljava/lang/String;)Landroid/content/ContentValues;
.end method

.method public native setCid(Ljava/lang/String;)V
.end method

.method public native setDownloadFileCount(J)V
.end method

.method public native setGcid(Ljava/lang/String;)V
.end method

.method public native setInfohash(Ljava/lang/String;)V
.end method

.method public native setStatus(I)V
.end method

.method public native setTotalFileCount(J)V
.end method
