.class Lcom/coretools/magnet/line/PikpakEngine$1;
.super Ljava/lang/Object;
.source "PikpakEngine.java"

# interfaces
.implements Ljava/util/Comparator;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/line/PikpakEngine;->download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Ljava/util/Comparator<",
        "Lcom/coretools/magnet/line/PikpakEngine$PikFile;",
        ">;"
    }
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/line/PikpakEngine;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/line/PikpakEngine;)V
    .locals 0

    .line 357
    iput-object p1, p0, Lcom/coretools/magnet/line/PikpakEngine$1;->this$0:Lcom/coretools/magnet/line/PikpakEngine;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public compare(Lcom/coretools/magnet/line/PikpakEngine$PikFile;Lcom/coretools/magnet/line/PikpakEngine$PikFile;)I
    .locals 4

    .line 360
    iget-wide v0, p1, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->size:J

    iget-wide v2, p2, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->size:J

    cmp-long v0, v0, v2

    if-eqz v0, :cond_1

    .line 361
    iget-wide v0, p1, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->size:J

    iget-wide p1, p2, Lcom/coretools/magnet/line/PikpakEngine$PikFile;->size:J

    cmp-long p1, v0, p1

    if-lez p1, :cond_0

    const/4 p1, -0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x1

    :goto_0
    return p1

    :cond_1
    const/4 p1, 0x0

    return p1
.end method

.method public bridge synthetic compare(Ljava/lang/Object;Ljava/lang/Object;)I
    .locals 0

    .line 357
    check-cast p1, Lcom/coretools/magnet/line/PikpakEngine$PikFile;

    check-cast p2, Lcom/coretools/magnet/line/PikpakEngine$PikFile;

    invoke-virtual {p0, p1, p2}, Lcom/coretools/magnet/line/PikpakEngine$1;->compare(Lcom/coretools/magnet/line/PikpakEngine$PikFile;Lcom/coretools/magnet/line/PikpakEngine$PikFile;)I

    move-result p1

    return p1
.end method
