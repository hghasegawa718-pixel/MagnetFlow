.class Lcom/coretools/magnet/ui/MainActivity$6;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/ui/MainActivity;->stopUi(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/ui/MainActivity;

.field final synthetic val$reason:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 241
    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$6;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    iput-object p2, p0, Lcom/coretools/magnet/ui/MainActivity$6;->val$reason:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 243
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$6;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$1200(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/Button;

    move-result-object v0

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setEnabled(Z)V

    .line 244
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$6;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$1300(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/Button;

    move-result-object v0

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/widget/Button;->setEnabled(Z)V

    .line 245
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$6;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$1400(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/TextView;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "\u5df2\u505c\u6b62 \u00b7 "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/coretools/magnet/ui/MainActivity$6;->val$reason:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    return-void
.end method
