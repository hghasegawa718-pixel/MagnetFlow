.class Lcom/coretools/magnet/engine/RouteEngine$2;
.super Ljava/lang/Object;
.source "RouteEngine.java"

# interfaces
.implements Ljava/util/concurrent/Callable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/engine/RouteEngine;->probeCandidates(Ljava/util/List;Lcom/coretools/magnet/model/RouteDecision;[J)Ljava/util/List;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Ljava/util/concurrent/Callable<",
        "Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;",
        ">;"
    }
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/engine/RouteEngine;

.field final synthetic val$d:Lcom/coretools/magnet/model/RouteDecision;

.field final synthetic val$u:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/engine/RouteEngine;Ljava/lang/String;Lcom/coretools/magnet/model/RouteDecision;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 701
    iput-object p1, p0, Lcom/coretools/magnet/engine/RouteEngine$2;->this$0:Lcom/coretools/magnet/engine/RouteEngine;

    iput-object p2, p0, Lcom/coretools/magnet/engine/RouteEngine$2;->val$u:Ljava/lang/String;

    iput-object p3, p0, Lcom/coretools/magnet/engine/RouteEngine$2;->val$d:Lcom/coretools/magnet/model/RouteDecision;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public call()Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;
    .locals 4

    .line 704
    new-instance v0, Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;

    iget-object v1, p0, Lcom/coretools/magnet/engine/RouteEngine$2;->val$u:Ljava/lang/String;

    iget-object v2, p0, Lcom/coretools/magnet/engine/RouteEngine$2;->this$0:Lcom/coretools/magnet/engine/RouteEngine;

    iget-object v3, p0, Lcom/coretools/magnet/engine/RouteEngine$2;->val$d:Lcom/coretools/magnet/model/RouteDecision;

    invoke-static {v2, v1, v3}, Lcom/coretools/magnet/engine/RouteEngine;->access$000(Lcom/coretools/magnet/engine/RouteEngine;Ljava/lang/String;Lcom/coretools/magnet/model/RouteDecision;)J

    move-result-wide v2

    invoke-direct {v0, v1, v2, v3}, Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;-><init>(Ljava/lang/String;J)V

    return-object v0
.end method

.method public bridge synthetic call()Ljava/lang/Object;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 701
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/RouteEngine$2;->call()Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;

    move-result-object v0

    return-object v0
.end method
