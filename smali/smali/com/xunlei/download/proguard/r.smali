.class public Lcom/xunlei/download/proguard/r;
.super Ljava/lang/Object;


# static fields
.field private static final a:J = 0x6400000L

.field private static final b:J = 0xa00000L

.field private static final f:I = 0x100000

.field private static final i:I = 0xfa


# instance fields
.field private final c:Ljava/io/File;

.field private final d:Ljava/io/File;

.field private final e:Ljava/io/File;

.field private g:I

.field private final h:Landroid/content/Context;

.field private j:I

.field private k:Ljava/lang/Thread;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x67

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    iput v0, p0, Lcom/xunlei/download/proguard/r;->g:I

    iput v0, p0, Lcom/xunlei/download/proguard/r;->j:I

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/xunlei/download/proguard/r;->k:Ljava/lang/Thread;

    iput-object p1, p0, Lcom/xunlei/download/proguard/r;->h:Landroid/content/Context;

    invoke-static {p1}, Lcom/xunlei/download/proguard/r;->a(Landroid/content/Context;)Ljava/io/File;

    move-result-object p1

    iput-object p1, p0, Lcom/xunlei/download/proguard/r;->e:Ljava/io/File;

    invoke-static {}, Landroid/os/Environment;->getExternalStorageDirectory()Ljava/io/File;

    move-result-object p1

    iput-object p1, p0, Lcom/xunlei/download/proguard/r;->c:Ljava/io/File;

    invoke-static {}, Landroid/os/Environment;->getDownloadCacheDirectory()Ljava/io/File;

    move-result-object p1

    iput-object p1, p0, Lcom/xunlei/download/proguard/r;->d:Ljava/io/File;

    invoke-direct {p0}, Lcom/xunlei/download/proguard/r;->c()V

    return-void
.end method

.method private native a(J)I
.end method

.method private native a(IJ)J
.end method

.method private native a(Ljava/io/File;)J
.end method

.method public static native a(Landroid/content/Context;)Ljava/io/File;
.end method

.method static synthetic a(Lcom/xunlei/download/proguard/r;)V
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/download/proguard/r;->d()V

    return-void
.end method

.method private native a(Ljava/io/File;JI)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method private native b(Ljava/io/File;)J
.end method

.method static synthetic b(Lcom/xunlei/download/proguard/r;)V
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/download/proguard/r;->e()V

    return-void
.end method

.method private native c()V
.end method

.method private native d()V
.end method

.method private native e()V
.end method

.method private native f()V
.end method


# virtual methods
.method public native a(Ljava/lang/String;IJ)Ljava/io/File;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method native a()V
.end method

.method native a(ILjava/lang/String;J)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method public native b()Ljava/io/File;
.end method

.method public native b(ILjava/lang/String;J)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method
