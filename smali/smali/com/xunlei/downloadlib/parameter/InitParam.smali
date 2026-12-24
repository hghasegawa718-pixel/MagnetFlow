.class public Lcom/xunlei/downloadlib/parameter/InitParam;
.super Ljava/lang/Object;


# instance fields
.field public mAppVersion:Ljava/lang/String;

.field public mGuid:Ljava/lang/String;

.field public mLogSavePath:Ljava/lang/String;

.field public mPermissionLevel:I

.field public mStatCfgSavePath:Ljava/lang/String;

.field public mStatSavePath:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x134

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mAppVersion:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mStatSavePath:Ljava/lang/String;

    iput-object p3, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mStatCfgSavePath:Ljava/lang/String;

    iput p5, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mPermissionLevel:I

    iput-object p4, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mLogSavePath:Ljava/lang/String;

    iput-object p6, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mGuid:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method public native checkMemberVar()Z
.end method
