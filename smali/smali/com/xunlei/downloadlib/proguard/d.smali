.class public final Lcom/xunlei/downloadlib/proguard/d;
.super Ljava/lang/Object;


# static fields
.field private static final a:Ljava/text/SimpleDateFormat;

.field private static final b:Ljava/text/SimpleDateFormat;


# instance fields
.field private final c:Ljava/lang/String;

.field private final d:Lcom/xunlei/downloadlib/proguard/a;

.field private e:Ljava/io/File;

.field private f:I

.field private g:I

.field private final h:Landroid/os/Handler;


# direct methods
.method static constructor <clinit>()V
    .locals 2

    const/16 v0, 0xcf

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string/jumbo v1, "yyyy-MM-dd HH:mm:ss.SSS"

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    sput-object v0, Lcom/xunlei/downloadlib/proguard/d;->a:Ljava/text/SimpleDateFormat;

    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string/jumbo v1, "yyyyMMdd"

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    sput-object v0, Lcom/xunlei/downloadlib/proguard/d;->b:Ljava/text/SimpleDateFormat;

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Lcom/xunlei/downloadlib/proguard/a;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/proguard/d;->c:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/proguard/d;->d:Lcom/xunlei/downloadlib/proguard/a;

    new-instance p1, Landroid/os/HandlerThread;

    const-string p2, "DownloadLib-XLLog"

    invoke-direct {p1, p2}, Landroid/os/HandlerThread;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Landroid/os/HandlerThread;->start()V

    new-instance p2, Landroid/os/Handler;

    invoke-virtual {p1}, Landroid/os/HandlerThread;->getLooper()Landroid/os/Looper;

    move-result-object p1

    invoke-direct {p2, p1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object p2, p0, Lcom/xunlei/downloadlib/proguard/d;->h:Landroid/os/Handler;

    return-void
.end method

.method private native a()Ljava/io/File;
.end method

.method static synthetic a(Lcom/xunlei/downloadlib/proguard/d;)Ljava/io/File;
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/downloadlib/proguard/d;->a()Ljava/io/File;

    move-result-object p0

    return-object p0
.end method

.method static synthetic a(Lcom/xunlei/downloadlib/proguard/d;Lcom/xunlei/downloadlib/proguard/b;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1, p2, p3}, Lcom/xunlei/downloadlib/proguard/d;->c(Lcom/xunlei/downloadlib/proguard/b;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method private native b()J
.end method

.method private static native b(Lcom/xunlei/downloadlib/proguard/b;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private native c(Lcom/xunlei/downloadlib/proguard/b;Ljava/lang/String;Ljava/lang/String;)V
.end method


# virtual methods
.method public final native a(Lcom/xunlei/downloadlib/proguard/b;Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public final native printStackTrace(Ljava/lang/Throwable;)V
.end method
