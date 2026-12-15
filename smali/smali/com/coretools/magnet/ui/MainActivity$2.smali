.class Lcom/coretools/magnet/ui/MainActivity$2;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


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

    .line 90
    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$2;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .locals 1

    .line 91
    iget-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$2;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v0, "\u7528\u6237\u505c\u6b62"

    invoke-static {p1, v0}, Lcom/coretools/magnet/ui/MainActivity;->access$100(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    return-void
.end method
