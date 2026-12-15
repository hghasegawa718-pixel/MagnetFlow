.class Lcom/coretools/magnet/PikpakRegActivity$2;
.super Ljava/lang/Object;
.source "PikpakRegActivity.java"

# interfaces
.implements Ljava/util/concurrent/Executor;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/PikpakRegActivity;->runFlow()V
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

    .line 218
    iput-object p1, p0, Lcom/coretools/magnet/PikpakRegActivity$2;->this$0:Lcom/coretools/magnet/PikpakRegActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public execute(Ljava/lang/Runnable;)V
    .locals 1

    .line 219
    iget-object v0, p0, Lcom/coretools/magnet/PikpakRegActivity$2;->this$0:Lcom/coretools/magnet/PikpakRegActivity;

    invoke-virtual {v0, p1}, Lcom/coretools/magnet/PikpakRegActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void
.end method
