.class Lcom/coretools/magnet/ui/MainActivity$4;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/ui/MainActivity;->append(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/ui/MainActivity;

.field final synthetic val$line:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 133
    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$4;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    iput-object p2, p0, Lcom/coretools/magnet/ui/MainActivity$4;->val$line:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 135
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$4;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$500(Lcom/coretools/magnet/ui/MainActivity;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$4;->val$line:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v1, 0xa

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    .line 136
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$4;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$500(Lcom/coretools/magnet/ui/MainActivity;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->length()I

    move-result v0

    const/16 v1, 0x2ee0

    if-le v0, v1, :cond_0

    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$4;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$500(Lcom/coretools/magnet/ui/MainActivity;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$4;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v1}, Lcom/coretools/magnet/ui/MainActivity;->access$500(Lcom/coretools/magnet/ui/MainActivity;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->length()I

    move-result v1

    add-int/lit16 v1, v1, -0x2328

    const/4 v2, 0x0

    invoke-virtual {v0, v2, v1}, Ljava/lang/StringBuilder;->delete(II)Ljava/lang/StringBuilder;

    .line 137
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$4;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$600(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/TextView;

    move-result-object v0

    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$4;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v1}, Lcom/coretools/magnet/ui/MainActivity;->access$500(Lcom/coretools/magnet/ui/MainActivity;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 138
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$4;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$700(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/ScrollView;

    move-result-object v0

    new-instance v1, Lcom/coretools/magnet/ui/MainActivity$4$1;

    invoke-direct {v1, p0}, Lcom/coretools/magnet/ui/MainActivity$4$1;-><init>(Lcom/coretools/magnet/ui/MainActivity$4;)V

    invoke-virtual {v0, v1}, Landroid/widget/ScrollView;->post(Ljava/lang/Runnable;)Z

    return-void
.end method
