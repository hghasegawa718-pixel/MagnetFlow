.class public Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;
.super Ljava/lang/Object;
.source ""


# instance fields
.field public mBcid:Ljava/lang/String;

.field public mCid:Ljava/lang/String;

.field public mFileSize:J

.field public mGcid:Ljava/lang/String;

.field public mGcidLevel:I


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JI)V
    .registers 7

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mCid:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mGcid:Ljava/lang/String;

    iput-object p3, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mBcid:Ljava/lang/String;

    iput-wide p4, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mFileSize:J

    iput p6, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mGcidLevel:I

    return-void
.end method


# virtual methods
.method public checkMemberVar()Z
    .registers 3

    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mCid:Ljava/lang/String;

    const/4 v1, 0x0

    if-nez v0, :cond_6

    return v1

    :cond_6
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mGcid:Ljava/lang/String;

    if-nez v0, :cond_b

    return v1

    :cond_b
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mBcid:Ljava/lang/String;

    if-nez v0, :cond_10

    return v1

    :cond_10
    const/4 v0, 0x1

    return v0
.end method

.method public setBcid(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mBcid:Ljava/lang/String;

    return-void
.end method

.method public setCid(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mCid:Ljava/lang/String;

    return-void
.end method

.method public setFileSize(J)V
    .registers 3

    iput-wide p1, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mFileSize:J

    return-void
.end method

.method public setGcid(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mGcid:Ljava/lang/String;

    return-void
.end method

.method public setGcidLevel(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mGcidLevel:I

    return-void
.end method
