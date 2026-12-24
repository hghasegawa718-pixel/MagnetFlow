.class public Lcom/xunlei/downloadlib/parameter/ServerResourceParam;
.super Ljava/lang/Object;


# instance fields
.field public mComeFrom:I

.field public mCookie:Ljava/lang/String;

.field public mRefUrl:Ljava/lang/String;

.field public mResType:I

.field public mStrategy:I

.field public mUrl:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xf8

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;III)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/ServerResourceParam;->mUrl:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/ServerResourceParam;->mRefUrl:Ljava/lang/String;

    iput-object p3, p0, Lcom/xunlei/downloadlib/parameter/ServerResourceParam;->mCookie:Ljava/lang/String;

    iput p4, p0, Lcom/xunlei/downloadlib/parameter/ServerResourceParam;->mResType:I

    iput p5, p0, Lcom/xunlei/downloadlib/parameter/ServerResourceParam;->mStrategy:I

    iput p6, p0, Lcom/xunlei/downloadlib/parameter/ServerResourceParam;->mComeFrom:I

    return-void
.end method


# virtual methods
.method public native checkMemberVar()Z
.end method

.method public native setComeFrom(I)V
.end method

.method public native setCookie(Ljava/lang/String;)V
.end method

.method public native setRefUrl(Ljava/lang/String;)V
.end method

.method public native setRestype(I)V
.end method

.method public native setStrategy(I)V
.end method

.method public native setUrl(Ljava/lang/String;)V
.end method
