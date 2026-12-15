.class Lcom/coretools/magnet/cred/WebRegistrarHost$7;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;->jsEval(Ljava/lang/String;)Ljava/lang/String;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

.field final synthetic val$jsExpr:Ljava/lang/String;

.field final synthetic val$l:Ljava/util/concurrent/CountDownLatch;

.field final synthetic val$out:Ljava/util/concurrent/atomic/AtomicReference;

.field final synthetic val$v:Landroid/webkit/WebView;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/lang/String;Ljava/util/concurrent/atomic/AtomicReference;Ljava/util/concurrent/CountDownLatch;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 215
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    iput-object p2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->val$v:Landroid/webkit/WebView;

    iput-object p3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->val$jsExpr:Ljava/lang/String;

    iput-object p4, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->val$out:Ljava/util/concurrent/atomic/AtomicReference;

    iput-object p5, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->val$l:Ljava/util/concurrent/CountDownLatch;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 217
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->val$v:Landroid/webkit/WebView;

    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$7;->val$jsExpr:Ljava/lang/String;

    new-instance v2, Lcom/coretools/magnet/cred/WebRegistrarHost$7$1;

    invoke-direct {v2, p0}, Lcom/coretools/magnet/cred/WebRegistrarHost$7$1;-><init>(Lcom/coretools/magnet/cred/WebRegistrarHost$7;)V

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method
