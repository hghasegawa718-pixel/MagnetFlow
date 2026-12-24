.class public Lcom/xunlei/download/proguard/k;
.super Ljava/lang/Object;


# static fields
.field public static final a:Ljava/lang/String; = "com.xunlei.download.MAX_CONCURRENT_DOWNLOADS"

.field public static final b:Ljava/lang/String; = "com.xunlei.download.RECOMMENDED_MAX_TOTAL_CONCURRENT_DOWNLOADS"

.field public static final c:Ljava/lang/String; = "com.xunlei.download.RECOMMENDED_MAX_CONCURRENT_DOWNLOADS"

.field public static final d:Ljava/lang/String; = "com.xunlei.download.RECOMMENDED_MAX_VOD_CONCURRENT_DOWNLOADS"

.field public static final e:Ljava/lang/String; = "com.xunlei.download.RECOMMENDED_MAX_CONCURRENT_BT_SUB_DOWNLOADS"

.field public static final f:Ljava/lang/String; = "com.xunlei.download.RECOMMENDED_MAX_CONCURRENT_HLS_SUB_DOWNLOADS"

.field private static final g:I = 0x14

.field private static final h:I = 0x5

.field private static final i:I = 0x3

.field private static final j:I = 0x3

.field private static final k:I = 0x5

.field private static l:Ljava/lang/String;

.field private static m:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xa5

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native a()I
.end method

.method public static native a(Landroid/content/Context;)I
.end method

.method public static native a(Ljava/lang/String;)V
.end method

.method public static native b(Landroid/content/Context;)I
.end method

.method public static native b()Ljava/lang/String;
.end method

.method public static native b(Ljava/lang/String;)V
.end method

.method public static native c(Landroid/content/Context;)I
.end method

.method public static native c()Ljava/lang/String;
.end method

.method public static native d(Landroid/content/Context;)I
.end method

.method public static native e(Landroid/content/Context;)I
.end method

.method public static native f(Landroid/content/Context;)I
.end method
