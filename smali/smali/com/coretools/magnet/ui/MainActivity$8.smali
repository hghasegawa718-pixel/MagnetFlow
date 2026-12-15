.class Lcom/coretools/magnet/ui/MainActivity$8;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/ui/MainActivity;->onOptionsItemSelected(Landroid/view/MenuItem;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/ui/MainActivity;

.field final synthetic val$e:Landroid/widget/EditText;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/ui/MainActivity;Landroid/widget/EditText;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 378
    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$8;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    iput-object p2, p0, Lcom/coretools/magnet/ui/MainActivity$8;->val$e:Landroid/widget/EditText;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/content/DialogInterface;I)V
    .locals 2

    .line 380
    iget-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$8;->val$e:Landroid/widget/EditText;

    invoke-virtual {p1}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    .line 381
    iget-object p2, p0, Lcom/coretools/magnet/ui/MainActivity$8;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {p2}, Lcom/coretools/magnet/ui/MainActivity;->access$1800(Lcom/coretools/magnet/ui/MainActivity;)Landroid/content/SharedPreferences;

    move-result-object p2

    invoke-interface {p2}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object p2

    const-string v0, "proxy"

    invoke-interface {p2, v0, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p2

    invoke-interface {p2}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 382
    iget-object p2, p0, Lcom/coretools/magnet/ui/MainActivity$8;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {p2}, Lcom/coretools/magnet/ui/MainActivity;->access$1400(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/TextView;

    move-result-object p2

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "\u5c31\u7eea \u00b7 \u4ee3\u7406 "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v1

    if-nez v1, :cond_0

    const-string p1, "\u76f4\u8fde"

    :cond_0
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 383
    iget-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$8;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string p2, "\u5df2\u4fdd\u5b58"

    invoke-static {p1, p2}, Lcom/coretools/magnet/ui/MainActivity;->access$300(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    return-void
.end method
