.class public Lcom/coretools/magnet/model/MagnetItem;
.super Ljava/lang/Object;
.source "MagnetItem.java"


# instance fields
.field public infoHash:Ljava/lang/String;

.field public leechers:I

.field public magnet:Ljava/lang/String;

.field public name:Ljava/lang/String;

.field public seeders:I

.field public size:J

.field public source:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 13
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;JIILjava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 15
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 16
    iput-object p1, p0, Lcom/coretools/magnet/model/MagnetItem;->name:Ljava/lang/String;

    .line 17
    iput-object p2, p0, Lcom/coretools/magnet/model/MagnetItem;->infoHash:Ljava/lang/String;

    .line 18
    iput-wide p3, p0, Lcom/coretools/magnet/model/MagnetItem;->size:J

    .line 19
    iput p5, p0, Lcom/coretools/magnet/model/MagnetItem;->seeders:I

    .line 20
    iput p6, p0, Lcom/coretools/magnet/model/MagnetItem;->leechers:I

    .line 21
    iput-object p7, p0, Lcom/coretools/magnet/model/MagnetItem;->magnet:Ljava/lang/String;

    .line 22
    iput-object p8, p0, Lcom/coretools/magnet/model/MagnetItem;->source:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method public sizeText()Ljava/lang/String;
    .locals 7

    .line 27
    iget-wide v0, p0, Lcom/coretools/magnet/model/MagnetItem;->size:J

    const-wide/16 v2, 0x0

    cmp-long v2, v0, v2

    if-gtz v2, :cond_0

    const-string v0, "?"

    return-object v0

    :cond_0
    long-to-double v0, v0

    const-string v2, "GB"

    const-string v3, "TB"

    const-string v4, "B"

    const-string v5, "KB"

    const-string v6, "MB"

    .line 29
    filled-new-array {v4, v5, v6, v2, v3}, [Ljava/lang/String;

    move-result-object v2

    const/4 v3, 0x0

    :goto_0
    const-wide/high16 v4, 0x4090000000000000L    # 1024.0

    cmpl-double v6, v0, v4

    if-ltz v6, :cond_1

    const/4 v6, 0x4

    if-ge v3, v6, :cond_1

    div-double/2addr v0, v4

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 32
    :cond_1
    sget-object v4, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-static {v0, v1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v0

    aget-object v1, v2, v3

    filled-new-array {v0, v1}, [Ljava/lang/Object;

    move-result-object v0

    const-string v1, "%.1f%s"

    invoke-static {v4, v1, v0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public toString()Ljava/lang/String;
    .locals 2

    .line 37
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v1, p0, Lcom/coretools/magnet/model/MagnetItem;->name:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "  ["

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Lcom/coretools/magnet/model/MagnetItem;->sizeText()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "]  seed="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget v1, p0, Lcom/coretools/magnet/model/MagnetItem;->seeders:I

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v1, "  @ "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v1, p0, Lcom/coretools/magnet/model/MagnetItem;->source:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
