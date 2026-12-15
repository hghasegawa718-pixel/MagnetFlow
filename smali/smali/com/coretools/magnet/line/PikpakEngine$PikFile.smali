.class final Lcom/coretools/magnet/line/PikpakEngine$PikFile;
.super Ljava/lang/Object;
.source "PikpakEngine.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/line/PikpakEngine;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "PikFile"
.end annotation


# instance fields
.field final id:Ljava/lang/String;

.field final name:Ljava/lang/String;

.field final size:J

.field final url:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;JLjava/lang/String;)V
    .locals 0

    .line 661
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 662
    iput-object p1, p0, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->id:Ljava/lang/String;

    .line 663
    iput-object p2, p0, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->name:Ljava/lang/String;

    .line 664
    iput-wide p3, p0, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->size:J

    .line 665
    iput-object p5, p0, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->url:Ljava/lang/String;

    return-void
.end method
