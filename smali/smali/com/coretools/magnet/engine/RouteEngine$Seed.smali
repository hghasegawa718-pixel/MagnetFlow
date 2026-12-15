.class final Lcom/coretools/magnet/engine/RouteEngine$Seed;
.super Ljava/lang/Object;
.source "RouteEngine.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/RouteEngine;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Seed"
.end annotation


# instance fields
.field final fileName:Ljava/lang/String;

.field final size:J

.field final url:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;JLjava/lang/String;)V
    .locals 0

    .line 389
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 390
    iput-object p1, p0, Lcom/coretools/magnet/engine/RouteEngine$Seed;->url:Ljava/lang/String;

    .line 391
    iput-wide p2, p0, Lcom/coretools/magnet/engine/RouteEngine$Seed;->size:J

    .line 392
    iput-object p4, p0, Lcom/coretools/magnet/engine/RouteEngine$Seed;->fileName:Ljava/lang/String;

    return-void
.end method
