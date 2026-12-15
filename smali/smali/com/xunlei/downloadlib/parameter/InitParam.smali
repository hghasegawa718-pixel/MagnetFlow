.class public Lcom/xunlei/downloadlib/parameter/InitParam;
.super Ljava/lang/Object;
.source ""


# instance fields
.field public mAppVersion:Ljava/lang/String;

.field public mGuid:Ljava/lang/String;

.field public mLogSavePath:Ljava/lang/String;

.field public mPermissionLevel:I

.field public mStatCfgSavePath:Ljava/lang/String;

.field public mStatSavePath:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;)V
    .registers 7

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
.method public checkMemberVar()Z
    .registers 3

    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mAppVersion:Ljava/lang/String;

    const/4 v1, 0x0

    if-nez v0, :cond_6

    return v1

    :cond_6
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mStatSavePath:Ljava/lang/String;

    if-nez v0, :cond_b

    return v1

    :cond_b
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mStatCfgSavePath:Ljava/lang/String;

    if-nez v0, :cond_10

    return v1

    :cond_10
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/InitParam;->mLogSavePath:Ljava/lang/String;

    if-nez v0, :cond_15

    return v1

    :cond_15
    const/4 v0, 0x1

    return v0
.end method
