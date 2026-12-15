.class public final Lcom/coretools/magnet/cred/PikpakTaskApi$Task;
.super Ljava/lang/Object;
.source "PikpakTaskApi.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakTaskApi;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Task"
.end annotation


# instance fields
.field public createTime:Ljava/lang/String;

.field public fileId:Ljava/lang/String;

.field public fileName:Ljava/lang/String;

.field public fileSize:J

.field public id:Ljava/lang/String;

.field public kind:Ljava/lang/String;

.field public message:Ljava/lang/String;

.field public name:Ljava/lang/String;

.field public parentId:Ljava/lang/String;

.field public phase:Ljava/lang/String;

.field public progress:I

.field public statusCount:I

.field public thirdTaskId:Ljava/lang/String;

.field public type:Ljava/lang/String;

.field public updateTime:Ljava/lang/String;

.field public url:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 74
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public isComplete()Z
    .locals 2

    const-string v0, "PHASE_TYPE_COMPLETE"

    .line 93
    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->phase:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    return v0
.end method

.method public isFailed()Z
    .locals 1

    .line 97
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->message:Ljava/lang/String;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method

.method public toString()Ljava/lang/String;
    .locals 3

    const/4 v0, 0x5

    new-array v0, v0, [Ljava/lang/Object;

    const/4 v1, 0x0

    .line 102
    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->id:Ljava/lang/String;

    aput-object v2, v0, v1

    const/4 v1, 0x1

    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->kind:Ljava/lang/String;

    aput-object v2, v0, v1

    const/4 v1, 0x2

    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->phase:Ljava/lang/String;

    aput-object v2, v0, v1

    iget v1, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->progress:I

    .line 103
    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    const/4 v2, 0x3

    aput-object v1, v0, v2

    .line 104
    invoke-virtual {p0}, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->isComplete()Z

    move-result v1

    if-eqz v1, :cond_0

    const-string v1, "DONE"

    goto :goto_0

    :cond_0
    invoke-virtual {p0}, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->isFailed()Z

    move-result v1

    if-eqz v1, :cond_1

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "FAIL:"

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakTaskApi$Task;->message:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_0

    :cond_1
    const-string v1, "running"

    :goto_0
    const/4 v2, 0x4

    aput-object v1, v0, v2

    const-string v1, "Task{id=%s, kind=%s, phase=%s, %d%%, %s}"

    .line 102
    invoke-static {v1, v0}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
