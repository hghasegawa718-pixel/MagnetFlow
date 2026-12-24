.class public Lcom/xunlei/download/proguard/e;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/proguard/e$a;
    }
.end annotation


# static fields
.field private static a:Lcom/xunlei/download/proguard/e;


# instance fields
.field private b:Lcom/xunlei/download/proguard/e$a;

.field private c:Landroid/content/Context;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x94

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/download/proguard/e;

    invoke-direct {v0}, Lcom/xunlei/download/proguard/e;-><init>()V

    sput-object v0, Lcom/xunlei/download/proguard/e;->a:Lcom/xunlei/download/proguard/e;

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native a()Lcom/xunlei/download/proguard/e;
.end method

.method private native a(Landroid/content/ContentValues;)V
.end method

.method private native e()V
.end method


# virtual methods
.method public native a(Landroid/content/Context;)V
.end method

.method public native a(Lcom/xunlei/downloadlib/parameter/UploadInfo;)V
.end method

.method public native b()V
.end method

.method public native c()V
.end method

.method public native d()Lcom/xunlei/downloadlib/parameter/UploadInfo;
.end method
