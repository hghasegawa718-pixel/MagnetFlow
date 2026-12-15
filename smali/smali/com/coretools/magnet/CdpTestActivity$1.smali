.class Lcom/coretools/magnet/CdpTestActivity$1;
.super Landroid/webkit/WebViewClient;
.source "CdpTestActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/CdpTestActivity;->onCreate(Landroid/os/Bundle;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/CdpTestActivity;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/CdpTestActivity;)V
    .locals 0

    .line 39
    iput-object p1, p0, Lcom/coretools/magnet/CdpTestActivity$1;->this$0:Lcom/coretools/magnet/CdpTestActivity;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method


# virtual methods
.method public onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V
    .locals 1

    .line 41
    new-instance p1, Ljava/lang/StringBuilder;

    const-string v0, "pageFinished "

    invoke-direct {p1, v0}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string p2, "CdpTestAct"

    invoke-static {p2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    return-void
.end method
