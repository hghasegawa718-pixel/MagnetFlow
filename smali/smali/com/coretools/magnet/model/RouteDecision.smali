.class public Lcom/coretools/magnet/model/RouteDecision;
.super Ljava/lang/Object;
.source "RouteDecision.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/model/RouteDecision$Route;
    }
.end annotation


# instance fields
.field public log:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field public name:Ljava/lang/String;

.field public route:Lcom/coretools/magnet/model/RouteDecision$Route;

.field public size:J

.field public urls:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method public constructor <init>()V
    .locals 1

    .line 7
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 17
    sget-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->NONE:Lcom/coretools/magnet/model/RouteDecision$Route;

    iput-object v0, p0, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    .line 19
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/model/RouteDecision;->urls:Ljava/util/List;

    .line 25
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/model/RouteDecision;->log:Ljava/util/List;

    return-void
.end method


# virtual methods
.method public addLog(Ljava/lang/String;)V
    .locals 1

    .line 28
    iget-object v0, p0, Lcom/coretools/magnet/model/RouteDecision;->log:Ljava/util/List;

    invoke-interface {v0, p1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    return-void
.end method

.method public downloadable()Z
    .locals 2

    .line 32
    iget-object v0, p0, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    sget-object v1, Lcom/coretools/magnet/model/RouteDecision$Route;->NONE:Lcom/coretools/magnet/model/RouteDecision$Route;

    if-eq v0, v1, :cond_0

    iget-object v0, p0, Lcom/coretools/magnet/model/RouteDecision;->route:Lcom/coretools/magnet/model/RouteDecision$Route;

    sget-object v1, Lcom/coretools/magnet/model/RouteDecision$Route;->METADATA_ONLY:Lcom/coretools/magnet/model/RouteDecision$Route;

    if-eq v0, v1, :cond_0

    iget-object v0, p0, Lcom/coretools/magnet/model/RouteDecision;->urls:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method
