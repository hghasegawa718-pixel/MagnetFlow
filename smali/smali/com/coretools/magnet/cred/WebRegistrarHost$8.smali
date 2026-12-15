.class Lcom/coretools/magnet/cred/WebRegistrarHost$8;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;->loadData(Ljava/lang/String;Ljava/lang/String;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

.field final synthetic val$baseUrl:Ljava/lang/String;

.field final synthetic val$html:Ljava/lang/String;

.field final synthetic val$v:Landroid/webkit/WebView;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost;Landroid/webkit/WebView;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 243
    iput-object p1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$8;->this$0:Lcom/coretools/magnet/cred/WebRegistrarHost;

    iput-object p2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$8;->val$v:Landroid/webkit/WebView;

    iput-object p3, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$8;->val$baseUrl:Ljava/lang/String;

    iput-object p4, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$8;->val$html:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 6

    .line 244
    iget-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$8;->val$v:Landroid/webkit/WebView;

    iget-object v1, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$8;->val$baseUrl:Ljava/lang/String;

    iget-object v2, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$8;->val$html:Ljava/lang/String;

    const-string v3, "text/html"

    const-string v4, "utf-8"

    const/4 v5, 0x0

    invoke-virtual/range {v0 .. v5}, Landroid/webkit/WebView;->loadDataWithBaseURL(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method
