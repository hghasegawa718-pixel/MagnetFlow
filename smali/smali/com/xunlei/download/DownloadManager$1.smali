.class Lcom/xunlei/download/DownloadManager$1;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/download/DownloadManager;->getPlayUrl(Ljava/lang/String;)Ljava/lang/String;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final a:Lcom/xunlei/download/DownloadManager$SyncObject;

.field final b:Ljava/lang/String;

.field final c:Lcom/xunlei/downloadlib/parameter/XLTaskLocalUrl;

.field final d:Lcom/xunlei/download/DownloadManager;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xf0

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/download/DownloadManager;Lcom/xunlei/download/DownloadManager$SyncObject;Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/XLTaskLocalUrl;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager$1;->d:Lcom/xunlei/download/DownloadManager;

    iput-object p2, p0, Lcom/xunlei/download/DownloadManager$1;->a:Lcom/xunlei/download/DownloadManager$SyncObject;

    iput-object p3, p0, Lcom/xunlei/download/DownloadManager$1;->b:Ljava/lang/String;

    iput-object p4, p0, Lcom/xunlei/download/DownloadManager$1;->c:Lcom/xunlei/downloadlib/parameter/XLTaskLocalUrl;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
