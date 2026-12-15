.class Lcom/coretools/magnet/engine/RouteEngine$1;
.super Ljava/lang/Object;
.source "RouteEngine.java"

# interfaces
.implements Ljava/util/Comparator;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/engine/RouteEngine;->dedupeSorted(Ljava/util/List;)Ljava/util/List;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Ljava/util/Comparator<",
        "Lcom/coretools/magnet/engine/RouteEngine$Seed;",
        ">;"
    }
.end annotation


# direct methods
.method constructor <init>()V
    .locals 0

    .line 466
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public compare(Lcom/coretools/magnet/engine/RouteEngine$Seed;Lcom/coretools/magnet/engine/RouteEngine$Seed;)I
    .locals 4

    .line 469
    iget-wide v0, p1, Lcom/coretools/magnet/engine/RouteEngine$Seed;->size:J

    iget-wide v2, p2, Lcom/coretools/magnet/engine/RouteEngine$Seed;->size:J

    cmp-long v0, v0, v2

    if-eqz v0, :cond_1

    .line 470
    iget-wide v0, p1, Lcom/coretools/magnet/engine/RouteEngine$Seed;->size:J

    iget-wide p1, p2, Lcom/coretools/magnet/engine/RouteEngine$Seed;->size:J

    cmp-long p1, v0, p1

    if-lez p1, :cond_0

    const/4 p1, -0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x1

    :goto_0
    return p1

    .line 472
    :cond_1
    iget-object p1, p1, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    iget-object p2, p2, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    invoke-virtual {p1, p2}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    move-result p1

    return p1
.end method

.method public bridge synthetic compare(Ljava/lang/Object;Ljava/lang/Object;)I
    .locals 0

    .line 466
    check-cast p1, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    check-cast p2, Lcom/coretools/magnet/engine/RouteEngine$Seed;

    invoke-virtual {p0, p1, p2}, Lcom/coretools/magnet/engine/RouteEngine$1;->compare(Lcom/coretools/magnet/engine/RouteEngine$Seed;Lcom/coretools/magnet/engine/RouteEngine$Seed;)I

    move-result p1

    return p1
.end method
