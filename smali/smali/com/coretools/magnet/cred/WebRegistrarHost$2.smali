.class Lcom/coretools/magnet/cred/WebRegistrarHost$2;
.super Landroid/webkit/WebViewClient;
.source "WebRegistrarHost.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;->createWebView()Landroid/webkit/WebView;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;)V
    .locals 0

    .line 106
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$2;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method


# virtual methods
.method public onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V
    .locals 0

    .line 108
    iget-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$2;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    const/4 p2, 0x1

    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$102(Lcom/coretools/magnet/cred/WebRegistrarHost;Z)Z

    return-void
.end method

.method public onReceivedError(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;Landroid/webkit/WebResourceError;)V
    .locals 1

    .line 112
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->isForMainFrame()Z

    move-result p1

    if-eqz p1, :cond_0

    .line 113
    iget-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$2;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p3}, Landroid/webkit/WebResourceError;->getErrorCode()I

    move-result v0

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, " "

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Landroid/webkit/WebResourceError;->getDescription()Ljava/lang/CharSequence;

    move-result-object p3

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$202(Lcom/coretools/magnet/cred/WebRegistrarHost;Ljava/lang/String;)Ljava/lang/String;

    .line 114
    iget-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$2;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    const/4 p2, 0x1

    invoke-static {p1, p2}, Lcom/coretools/magnet/cred/WebRegistrarHost;->access$102(Lcom/coretools/magnet/cred/WebRegistrarHost;Z)Z

    :cond_0
    return-void
.end method
