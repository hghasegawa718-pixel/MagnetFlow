.class Lcom/coretools/magnet/PikpakRegActivity$1;
.super Landroid/webkit/WebViewClient;
.source "PikpakRegActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/PikpakRegActivity;->onCreate(Landroid/os/Bundle;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/PikpakRegActivity;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/PikpakRegActivity;)V
    .locals 0

    .line 185
    iput-object p1, p0, Lcom/coretools/magnet/PikpakRegActivity$1;->this$0:Lcom/coretools/magnet/PikpakRegActivity;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method


# virtual methods
.method public onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V
    .locals 2

    .line 187
    iget-object p1, p0, Lcom/coretools/magnet/PikpakRegActivity$1;->this$0:Lcom/coretools/magnet/PikpakRegActivity;

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "pageFinished "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2}, Lcom/coretools/magnet/PikpakRegActivity;->access$000(Lcom/coretools/magnet/PikpakRegActivity;Ljava/lang/String;)V

    return-void
.end method
