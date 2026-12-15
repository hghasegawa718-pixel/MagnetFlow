.class Lcom/coretools/magnet/cred/WebRegistrarHost$5;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;->loadUrl(Ljava/lang/String;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

.field final synthetic val$url:Ljava/lang/String;

.field final synthetic val$v:Landroid/webkit/WebView;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 157
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$5;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    iput-object p2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$5;->val$v:Landroid/webkit/WebView;

    iput-object p3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$5;->val$url:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 158
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$5;->val$v:Landroid/webkit/WebView;

    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$5;->val$url:Ljava/lang/String;

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    return-void
.end method
