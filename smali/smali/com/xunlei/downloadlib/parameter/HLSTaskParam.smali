.class public Lcom/xunlei/downloadlib/parameter/HLSTaskParam;
.super Ljava/lang/Object;
.source ""


# instance fields
.field public mBandwidth:J

.field public mCookie:Ljava/lang/String;

.field public mCreateMode:I

.field public mFileName:Ljava/lang/String;

.field public mFilePath:Ljava/lang/String;

.field public mMaxConcurrent:I

.field public mPass:Ljava/lang/String;

.field public mRefUrl:Ljava/lang/String;

.field public mSeqId:I

.field public mUrl:Ljava/lang/String;

.field public mUser:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JIII)V
    .registers 13

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mUrl:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mRefUrl:Ljava/lang/String;

    iput-object p3, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mCookie:Ljava/lang/String;

    iput-object p4, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mUser:Ljava/lang/String;

    iput-object p5, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mPass:Ljava/lang/String;

    iput-object p6, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mFilePath:Ljava/lang/String;

    iput-object p7, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mFileName:Ljava/lang/String;

    iput-wide p8, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mBandwidth:J

    iput p10, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mMaxConcurrent:I

    iput p11, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mCreateMode:I

    iput p12, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mSeqId:I

    return-void
.end method


# virtual methods
.method public checkMemberVar()Z
    .registers 3

    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mUrl:Ljava/lang/String;

    const/4 v1, 0x0

    if-nez v0, :cond_6

    return v1

    :cond_6
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mFilePath:Ljava/lang/String;

    if-nez v0, :cond_b

    return v1

    :cond_b
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mFileName:Ljava/lang/String;

    if-nez v0, :cond_10

    return v1

    :cond_10
    const/4 v0, 0x1

    return v0
.end method

.method public setBandwidth(I)V
    .registers 4

    int-to-long v0, p1

    iput-wide v0, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mBandwidth:J

    return-void
.end method

.method public setCookie(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mCookie:Ljava/lang/String;

    return-void
.end method

.method public setCreateMode(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mCreateMode:I

    return-void
.end method

.method public setFileName(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mFileName:Ljava/lang/String;

    return-void
.end method

.method public setFilePath(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mFilePath:Ljava/lang/String;

    return-void
.end method

.method public setMaxConcurrent(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mMaxConcurrent:I

    return-void
.end method

.method public setPass(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mPass:Ljava/lang/String;

    return-void
.end method

.method public setRefUrl(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mRefUrl:Ljava/lang/String;

    return-void
.end method

.method public setSeqId(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mSeqId:I

    return-void
.end method

.method public setUrl(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mUrl:Ljava/lang/String;

    return-void
.end method

.method public setUser(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/HLSTaskParam;->mUser:Ljava/lang/String;

    return-void
.end method
