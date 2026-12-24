.class public Lcom/xunlei/downloadlib/parameter/HLSTaskParam;
.super Ljava/lang/Object;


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
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xe7

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JIII)V
    .locals 0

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
.method public native checkMemberVar()Z
.end method

.method public native setBandwidth(I)V
.end method

.method public native setCookie(Ljava/lang/String;)V
.end method

.method public native setCreateMode(I)V
.end method

.method public native setFileName(Ljava/lang/String;)V
.end method

.method public native setFilePath(Ljava/lang/String;)V
.end method

.method public native setMaxConcurrent(I)V
.end method

.method public native setPass(Ljava/lang/String;)V
.end method

.method public native setRefUrl(Ljava/lang/String;)V
.end method

.method public native setSeqId(I)V
.end method

.method public native setUrl(Ljava/lang/String;)V
.end method

.method public native setUser(Ljava/lang/String;)V
.end method
