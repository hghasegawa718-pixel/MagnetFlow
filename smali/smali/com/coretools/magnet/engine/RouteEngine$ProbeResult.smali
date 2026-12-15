.class final Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;
.super Ljava/lang/Object;
.source "RouteEngine.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/RouteEngine;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "ProbeResult"
.end annotation


# instance fields
.field final total:J

.field final url:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;J)V
    .locals 0

    .line 672
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 673
    iput-object p1, p0, Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;->url:Ljava/lang/String;

    .line 674
    iput-wide p2, p0, Lcom/coretools/magnet/engine/RouteEngine$ProbeResult;->total:J

    return-void
.end method
