.class final Lcom/coretools/magnet/engine/RouteEngine$Resp;
.super Ljava/lang/Object;
.source "RouteEngine.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/RouteEngine;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Resp"
.end annotation


# instance fields
.field final body:[B

.field final code:I

.field final contentLength:J

.field final contentRange:Ljava/lang/String;


# direct methods
.method constructor <init>(I[BJLjava/lang/String;)V
    .locals 0

    .line 516
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 517
    iput p1, p0, Lcom/coretools/magnet/engine/RouteEngine$Resp;->code:I

    .line 518
    iput-object p2, p0, Lcom/coretools/magnet/engine/RouteEngine$Resp;->body:[B

    .line 519
    iput-wide p3, p0, Lcom/coretools/magnet/engine/RouteEngine$Resp;->contentLength:J

    .line 520
    iput-object p5, p0, Lcom/coretools/magnet/engine/RouteEngine$Resp;->contentRange:Ljava/lang/String;

    return-void
.end method
