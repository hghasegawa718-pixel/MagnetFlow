.class public Lcom/xunlei/downloadlib/parameter/P2spTaskParam;
.super Ljava/lang/Object;


# instance fields
.field public mCookie:Ljava/lang/String;

.field public mCreateMode:I

.field public mFileName:Ljava/lang/String;

.field public mFilePath:Ljava/lang/String;

.field public mPass:Ljava/lang/String;

.field public mRefUrl:Ljava/lang/String;

.field public mSeqId:I

.field public mUrl:Ljava/lang/String;

.field public mUser:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x51

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;II)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/P2spTaskParam;->mFileName:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/P2spTaskParam;->mFilePath:Ljava/lang/String;

    iput-object p3, p0, Lcom/xunlei/downloadlib/parameter/P2spTaskParam;->mUrl:Ljava/lang/String;

    iput-object p4, p0, Lcom/xunlei/downloadlib/parameter/P2spTaskParam;->mCookie:Ljava/lang/String;

    iput-object p5, p0, Lcom/xunlei/downloadlib/parameter/P2spTaskParam;->mRefUrl:Ljava/lang/String;

    iput-object p6, p0, Lcom/xunlei/downloadlib/parameter/P2spTaskParam;->mUser:Ljava/lang/String;

    iput-object p7, p0, Lcom/xunlei/downloadlib/parameter/P2spTaskParam;->mPass:Ljava/lang/String;

    iput p8, p0, Lcom/xunlei/downloadlib/parameter/P2spTaskParam;->mCreateMode:I

    iput p9, p0, Lcom/xunlei/downloadlib/parameter/P2spTaskParam;->mSeqId:I

    return-void
.end method


# virtual methods
.method public native checkMemberVar()Z
.end method

.method public native setCookie(Ljava/lang/String;)V
.end method

.method public native setCreateMode(I)V
.end method

.method public native setFileName(Ljava/lang/String;)V
.end method

.method public native setFilePath(Ljava/lang/String;)V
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
