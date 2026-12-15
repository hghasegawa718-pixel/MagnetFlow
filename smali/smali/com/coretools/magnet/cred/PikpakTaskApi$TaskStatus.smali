.class public final Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;
.super Ljava/lang/Object;
.source "PikpakTaskApi.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakTaskApi;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "TaskStatus"
.end annotation


# instance fields
.field public createTime:Ljava/lang/String;

.field public fileId:Ljava/lang/String;

.field public fileName:Ljava/lang/String;

.field public fileSize:J

.field public iconLink:Ljava/lang/String;

.field public id:Ljava/lang/String;

.field public kind:Ljava/lang/String;

.field public message:Ljava/lang/String;

.field public name:Ljava/lang/String;

.field public phase:Ljava/lang/String;

.field public progress:I

.field public updateTime:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 109
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public toString()Ljava/lang/String;
    .locals 4

    .line 118
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->kind:Ljava/lang/String;

    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->phase:Ljava/lang/String;

    iget v2, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->progress:I

    .line 119
    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    iget-object v3, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$TaskStatus;->fileName:Ljava/lang/String;

    filled-new-array {v0, v1, v2, v3}, [Ljava/lang/Object;

    move-result-object v0

    const-string v1, "Status{%s %s %d%% file=%s}"

    .line 118
    invoke-static {v1, v0}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
