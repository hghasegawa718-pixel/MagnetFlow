.class Lcom/coretools/magnet/ui/MainActivity$4$1;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/ui/MainActivity$4;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Lcom/coretools/magnet/ui/MainActivity$4;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/ui/MainActivity$4;)V
    .locals 0

    .line 138
    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$4$1;->this$1:Lcom/coretools/magnet/ui/MainActivity$4;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 138
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$4$1;->this$1:Lcom/coretools/magnet/ui/MainActivity$4;

    iget-object v0, v0, Lcom/coretools/magnet/ui/MainActivity$4;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$700(Lcom/coretools/magnet/ui/MainActivity;)Landroid/widget/ScrollView;

    move-result-object v0

    const/16 v1, 0x82

    invoke-virtual {v0, v1}, Landroid/widget/ScrollView;->fullScroll(I)Z

    return-void
.end method
