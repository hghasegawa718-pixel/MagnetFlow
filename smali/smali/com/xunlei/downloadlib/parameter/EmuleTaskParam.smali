.class public Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;
.super Ljava/lang/Object;
.source ""


# instance fields
.field public mCreateMode:I

.field public mFileName:Ljava/lang/String;

.field public mFilePath:Ljava/lang/String;

.field public mSeqId:I

.field public mUrl:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;II)V
    .registers 6

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mFileName:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mFilePath:Ljava/lang/String;

    iput-object p3, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mUrl:Ljava/lang/String;

    iput p4, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mCreateMode:I

    iput p5, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mSeqId:I

    return-void
.end method


# virtual methods
.method public checkMemberVar()Z
    .registers 3

    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mFileName:Ljava/lang/String;

    const/4 v1, 0x0

    if-nez v0, :cond_6

    return v1

    :cond_6
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mFilePath:Ljava/lang/String;

    if-nez v0, :cond_b

    return v1

    :cond_b
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mUrl:Ljava/lang/String;

    if-nez v0, :cond_10

    return v1

    :cond_10
    const/4 v0, 0x1

    return v0
.end method

.method public setCreateMode(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mCreateMode:I

    return-void
.end method

.method public setFileName(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mFileName:Ljava/lang/String;

    return-void
.end method

.method public setFilePath(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mFilePath:Ljava/lang/String;

    return-void
.end method

.method public setSeqId(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mSeqId:I

    return-void
.end method

.method public setUrl(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;->mUrl:Ljava/lang/String;

    return-void
.end method
