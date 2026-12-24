.class Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver$1;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver;->onReceive(Landroid/content/Context;Landroid/content/Intent;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver;

.field final synthetic val$context:Landroid/content/Context;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x12f

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver;Landroid/content/Context;)V
    .locals 0

    .line 87
    iput-object p1, p0, Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver$1;->this$1:Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver;

    iput-object p2, p0, Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver$1;->val$context:Landroid/content/Context;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
