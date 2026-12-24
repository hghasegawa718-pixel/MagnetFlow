.class Lcom/xunlei/downloadlib/XLDownloadManager$1;
.super Ljava/util/TimerTask;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/downloadlib/XLDownloadManager;->startGetGuidTimer()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/xunlei/downloadlib/XLDownloadManager;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x121

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/downloadlib/XLDownloadManager;)V
    .locals 0

    .line 250
    iput-object p1, p0, Lcom/xunlei/downloadlib/XLDownloadManager$1;->this$0:Lcom/xunlei/downloadlib/XLDownloadManager;

    invoke-direct {p0}, Ljava/util/TimerTask;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
