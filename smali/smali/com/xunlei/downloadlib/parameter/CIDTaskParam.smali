.class public Lcom/xunlei/downloadlib/parameter/CIDTaskParam;
.super Ljava/lang/Object;


# instance fields
.field public mBcid:Ljava/lang/String;

.field public mCid:Ljava/lang/String;

.field public mCreateMode:I

.field public mFileName:Ljava/lang/String;

.field public mFilePath:Ljava/lang/String;

.field public mFileSize:J

.field public mGcid:Ljava/lang/String;

.field public mSeqId:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xad

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JII)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/CIDTaskParam;->mCid:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/CIDTaskParam;->mGcid:Ljava/lang/String;

    iput-object p3, p0, Lcom/xunlei/downloadlib/parameter/CIDTaskParam;->mBcid:Ljava/lang/String;

    iput-object p4, p0, Lcom/xunlei/downloadlib/parameter/CIDTaskParam;->mFilePath:Ljava/lang/String;

    iput-object p5, p0, Lcom/xunlei/downloadlib/parameter/CIDTaskParam;->mFileName:Ljava/lang/String;

    iput-wide p6, p0, Lcom/xunlei/downloadlib/parameter/CIDTaskParam;->mFileSize:J

    iput p8, p0, Lcom/xunlei/downloadlib/parameter/CIDTaskParam;->mCreateMode:I

    iput p9, p0, Lcom/xunlei/downloadlib/parameter/CIDTaskParam;->mSeqId:I

    return-void
.end method


# virtual methods
.method public native checkMemberVar()Z
.end method

.method public native setBcid(Ljava/lang/String;)V
.end method

.method public native setCid(Ljava/lang/String;)V
.end method

.method public native setCreateMode(I)V
.end method

.method public native setFileName(Ljava/lang/String;)V
.end method

.method public native setFilePath(Ljava/lang/String;)V
.end method

.method public native setFileSize(J)V
.end method

.method public native setGcid(Ljava/lang/String;)V
.end method

.method public native setSeqId(I)V
.end method
