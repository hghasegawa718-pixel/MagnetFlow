.class public Lcom/xunlei/downloadlib/parameter/GetTaskId;
.super Ljava/lang/Object;
.source ""


# instance fields
.field private mTaskId:J


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public getTaskId()J
    .registers 3

    iget-wide v0, p0, Lcom/xunlei/downloadlib/parameter/GetTaskId;->mTaskId:J

    return-wide v0
.end method
