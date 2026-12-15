.class public final Lcom/coretools/magnet/cred/PikpakTaskApi$Media;
.super Ljava/lang/Object;
.source "PikpakTaskApi.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakTaskApi;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Media"
.end annotation


# instance fields
.field public bitRate:I

.field public category:Ljava/lang/String;

.field public contentLink:Ljava/lang/String;

.field public contentLinkToken:Ljava/lang/String;

.field public duration:I

.field public frameRate:I

.field public height:I

.field public id:Ljava/lang/String;

.field public isDefault:Z

.field public isOrigin:Z

.field public isVisible:Z

.field public limit:Ljava/lang/String;

.field public mediaName:Ljava/lang/String;

.field public resolutionName:Ljava/lang/String;

.field public width:I


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 390
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public toString()Ljava/lang/String;
    .locals 3

    const/4 v0, 0x6

    new-array v0, v0, [Ljava/lang/Object;

    const/4 v1, 0x0

    .line 403
    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->resolutionName:Ljava/lang/String;

    aput-object v2, v0, v1

    iget v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->width:I

    .line 404
    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    const/4 v2, 0x1

    aput-object v1, v0, v2

    iget v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->height:I

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    const/4 v2, 0x2

    aput-object v1, v0, v2

    iget v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->bitRate:I

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    const/4 v2, 0x3

    aput-object v1, v0, v2

    .line 405
    iget-boolean v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->isOrigin:Z

    if-eqz v1, :cond_0

    const-string v1, "ORIGIN"

    goto :goto_0

    :cond_0
    iget-boolean v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->isDefault:Z

    if-eqz v1, :cond_1

    const-string v1, "DEFAULT"

    goto :goto_0

    :cond_1
    const-string v1, ""

    :goto_0
    const/4 v2, 0x4

    aput-object v1, v0, v2

    const/4 v1, 0x5

    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Media;->limit:Ljava/lang/String;

    aput-object v2, v0, v1

    const-string v1, "Media{%s %dx%d %dbps %s %s}"

    .line 403
    invoke-static {v1, v0}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
