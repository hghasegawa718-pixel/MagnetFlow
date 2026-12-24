.class public Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;
.super Ljava/lang/Object;


# instance fields
.field public mBcid:Ljava/lang/String;

.field public mCid:Ljava/lang/String;

.field public mFileSize:J

.field public mGcid:Ljava/lang/String;

.field public mGcidLevel:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xed

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JI)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mCid:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mGcid:Ljava/lang/String;

    iput-object p3, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mBcid:Ljava/lang/String;

    iput-wide p4, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mFileSize:J

    iput p6, p0, Lcom/xunlei/downloadlib/parameter/SetIndexInfoParam;->mGcidLevel:I

    return-void
.end method


# virtual methods
.method public native checkMemberVar()Z
.end method

.method public native setBcid(Ljava/lang/String;)V
.end method

.method public native setCid(Ljava/lang/String;)V
.end method

.method public native setFileSize(J)V
.end method

.method public native setGcid(Ljava/lang/String;)V
.end method

.method public native setGcidLevel(I)V
.end method
