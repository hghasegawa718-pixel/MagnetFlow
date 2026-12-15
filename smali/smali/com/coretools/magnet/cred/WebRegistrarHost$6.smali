.class Lcom/coretools/magnet/cred/WebRegistrarHost$6;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;->jsFetch(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

.field final synthetic val$js:Ljava/lang/String;

.field final synthetic val$v:Landroid/webkit/WebView;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 198
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$6;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    iput-object p2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$6;->val$v:Landroid/webkit/WebView;

    iput-object p3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$6;->val$js:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 200
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$6;->val$v:Landroid/webkit/WebView;

    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$6;->val$js:Ljava/lang/String;

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method
