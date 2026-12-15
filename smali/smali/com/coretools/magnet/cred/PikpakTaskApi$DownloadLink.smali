.class public final Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;
.super Ljava/lang/Object;
.source "PikpakTaskApi.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakTaskApi;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "DownloadLink"
.end annotation


# instance fields
.field public fileId:Ljava/lang/String;

.field public fileName:Ljava/lang/String;

.field public fileSize:J

.field public hash:Ljava/lang/String;

.field public md5CheckSum:Ljava/lang/String;

.field public medias:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/coretools/magnet/cred/PikpakTaskApi$Media;",
            ">;"
        }
    .end annotation
.end field

.field public mimeType:Ljava/lang/String;

.field public webContentLink:Ljava/lang/String;

.field public webContentLinkToken:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .locals 1

    .line 344
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 358
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->medias:Ljava/util/List;

    return-void
.end method


# virtual methods
.method public bestUrl()Ljava/lang/String;
    .locals 4

    .line 362
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->medias:Ljava/util/List;

    if-eqz v0, :cond_4

    .line 363
    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    const/16 v2, 0xa

    if-eqz v1, :cond_1

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;

    .line 364
    iget-boolean v3, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->isDefault:Z

    if-eqz v3, :cond_0

    iget-object v3, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    if-eqz v3, :cond_0

    iget-object v3, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v3

    if-le v3, v2, :cond_0

    .line 365
    iget-object v0, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    return-object v0

    .line 368
    :cond_1
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->medias:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_2
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_3

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;

    .line 369
    iget-boolean v3, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->isOrigin:Z

    if-eqz v3, :cond_2

    iget-object v3, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    if-eqz v3, :cond_2

    iget-object v3, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v3

    if-le v3, v2, :cond_2

    .line 370
    iget-object v0, v1, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    return-object v0

    .line 373
    :cond_3
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->medias:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_4

    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->medias:Ljava/util/List;

    const/4 v1, 0x0

    invoke-interface {v0, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;

    iget-object v0, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    if-eqz v0, :cond_4

    .line 374
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->medias:Ljava/util/List;

    invoke-interface {v0, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;

    iget-object v0, v0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->contentLink:Ljava/lang/String;

    return-object v0

    .line 377
    :cond_4
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->webContentLink:Ljava/lang/String;

    return-object v0
.end method

.method public toString()Ljava/lang/String;
    .locals 5

    const/4 v0, 0x4

    new-array v0, v0, [Ljava/lang/Object;

    .line 382
    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->fileName:Ljava/lang/String;

    const/4 v2, 0x0

    aput-object v1, v0, v2

    iget-wide v3, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->fileSize:J

    .line 383
    invoke-static {v3, v4}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v1

    const/4 v3, 0x1

    aput-object v1, v0, v3

    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->medias:Ljava/util/List;

    if-nez v1, :cond_0

    move v1, v2

    goto :goto_0

    :cond_0
    invoke-interface {v1}, Ljava/util/List;->size()I

    move-result v1

    :goto_0
    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    const/4 v3, 0x2

    aput-object v1, v0, v3

    .line 384
    invoke-virtual {p0}, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->bestUrl()Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_1

    const-string v1, "null"

    goto :goto_1

    .line 385
    :cond_1
    invoke-virtual {p0}, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->bestUrl()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0}, Lcom/coretools/magnet/cred/PikpakTaskApi$DownloadLink;->bestUrl()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v3

    const/16 v4, 0x32

    invoke-static {v4, v3}, Ljava/lang/Math;->min(II)I

    move-result v3

    invoke-virtual {v1, v2, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    :goto_1
    const/4 v2, 0x3

    aput-object v1, v0, v2

    const-string v1, "Link{%s %d bytes, medias=%d, best=%s}"

    .line 382
    invoke-static {v1, v0}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
