.class Lcom/coretools/magnet/ui/MainActivity$3;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Landroid/view/View$OnLongClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/ui/MainActivity;->onCreate(Landroid/os/Bundle;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/ui/MainActivity;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/ui/MainActivity;)V
    .locals 0

    .line 93
    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$3;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onLongClick(Landroid/view/View;)Z
    .locals 3

    const/4 p1, 0x1

    .line 96
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$3;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v1, "clipboard"

    invoke-virtual {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/content/ClipboardManager;

    .line 97
    invoke-virtual {v0}, Landroid/content/ClipboardManager;->getPrimaryClip()Landroid/content/ClipData;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 98
    invoke-virtual {v0}, Landroid/content/ClipData;->getItemCount()I

    move-result v1

    if-lez v1, :cond_0

    const/4 v1, 0x0

    .line 99
    invoke-virtual {v0, v1}, Landroid/content/ClipData;->getItemAt(I)Landroid/content/ClipData$Item;

    move-result-object v0

    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$3;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-virtual {v0, v1}, Landroid/content/ClipData$Item;->coerceToText(Landroid/content/Context;)Ljava/lang/CharSequence;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 100
    invoke-interface {v0}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v2, "magnet:"

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_0

    .line 101
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$3;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v1}, Lcom/coretools/magnet/ui/MainActivity;->access$200(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/EditText;

    move-result-object v1

    invoke-interface {v0}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V

    .line 102
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$3;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v1, "\u5df2\u7c98\u8d34\u78c1\u529b"

    invoke-static {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->access$300(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return p1

    .line 107
    :catchall_0
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$3;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v1, "\u957f\u6309\u7c98\u8d34\u5931\u8d25"

    invoke-static {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    return p1
.end method
