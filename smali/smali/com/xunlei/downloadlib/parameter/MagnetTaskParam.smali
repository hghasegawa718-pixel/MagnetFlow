.class public Lcom/xunlei/downloadlib/parameter/MagnetTaskParam;
.super Ljava/lang/Object;


# instance fields
.field public mFileName:Ljava/lang/String;

.field public mFilePath:Ljava/lang/String;

.field public mUrl:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xc0

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/MagnetTaskParam;->mFileName:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/MagnetTaskParam;->mFilePath:Ljava/lang/String;

    iput-object p3, p0, Lcom/xunlei/downloadlib/parameter/MagnetTaskParam;->mUrl:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method public native checkMemberVar()Z
.end method

.method public native setFileName(Ljava/lang/String;)V
.end method

.method public native setFilePath(Ljava/lang/String;)V
.end method

.method public native setUrl(Ljava/lang/String;)V
.end method
