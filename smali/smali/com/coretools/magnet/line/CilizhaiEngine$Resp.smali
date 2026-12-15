.class final Lcom/coretools/magnet/line/CilizhaiEngine$Resp;
.super Ljava/lang/Object;
.source "CilizhaiEngine.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/line/CilizhaiEngine;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Resp"
.end annotation


# instance fields
.field final body:Ljava/lang/String;

.field final code:I


# direct methods
.method constructor <init>(ILjava/lang/String;)V
    .locals 0

    .line 478
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 479
    iput p1, p0, Lcom/coretools/magnet/line/CilizhaiEngine$Resp;->code:I

    .line 480
    iput-object p2, p0, Lcom/coretools/magnet/line/CilizhaiEngine$Resp;->body:Ljava/lang/String;

    return-void
.end method
