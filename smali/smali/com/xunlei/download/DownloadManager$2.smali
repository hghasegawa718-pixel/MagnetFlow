.class Lcom/xunlei/download/DownloadManager$2;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/download/DownloadManager;->getMaxDownloadSpeed()J
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final a:Lcom/xunlei/download/DownloadManager$SyncObject;

.field final b:Lcom/xunlei/downloadlib/parameter/MaxDownloadSpeedParam;

.field final c:Lcom/xunlei/download/DownloadManager;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xef

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/download/DownloadManager;Lcom/xunlei/download/DownloadManager$SyncObject;Lcom/xunlei/downloadlib/parameter/MaxDownloadSpeedParam;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager$2;->c:Lcom/xunlei/download/DownloadManager;

    iput-object p2, p0, Lcom/xunlei/download/DownloadManager$2;->a:Lcom/xunlei/download/DownloadManager$SyncObject;

    iput-object p3, p0, Lcom/xunlei/download/DownloadManager$2;->b:Lcom/xunlei/downloadlib/parameter/MaxDownloadSpeedParam;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
