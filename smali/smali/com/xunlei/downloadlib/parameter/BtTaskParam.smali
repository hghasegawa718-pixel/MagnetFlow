.class public Lcom/xunlei/downloadlib/parameter/BtTaskParam;
.super Ljava/lang/Object;


# instance fields
.field public mCreateMode:I

.field public mFilePath:Ljava/lang/String;

.field public mMaxConcurrent:I

.field public mSeqId:I

.field public mTorrentPath:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x3b

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;III)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/BtTaskParam;->mTorrentPath:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/BtTaskParam;->mFilePath:Ljava/lang/String;

    iput p3, p0, Lcom/xunlei/downloadlib/parameter/BtTaskParam;->mMaxConcurrent:I

    iput p4, p0, Lcom/xunlei/downloadlib/parameter/BtTaskParam;->mCreateMode:I

    iput p5, p0, Lcom/xunlei/downloadlib/parameter/BtTaskParam;->mSeqId:I

    return-void
.end method


# virtual methods
.method public native checkMemberVar()Z
.end method

.method public native setCreateMode(I)V
.end method

.method public native setFilePath(Ljava/lang/String;)V
.end method

.method public native setMaxConcurrent(I)V
.end method

.method public native setSeqId(I)V
.end method

.method public native setTorrentPath(Ljava/lang/String;)V
.end method
