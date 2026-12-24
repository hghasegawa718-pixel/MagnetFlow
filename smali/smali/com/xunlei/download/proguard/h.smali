.class public Lcom/xunlei/download/proguard/h;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/proguard/h$a;,
        Lcom/xunlei/download/proguard/h$b;
    }
.end annotation


# static fields
.field private static final E:I = 0x0

.field private static final F:I = 0x1

.field private static final G:I = 0x2

.field private static final H:I = 0x3

.field private static final I:I = 0x4

.field private static final J:I = 0x5

.field public static final a:Ljava/lang/String; = "com.xunlei.downloadlibsdk.action.LOCAL_BROADCAST"

.field public static final b:Ljava/lang/String; = "cmdtype"

.field public static final c:Ljava/lang/String; = "statExternalInfoU64"

.field public static final d:Ljava/lang/String; = "setUserId"

.field public static final e:Ljava/lang/String; = "setSpeedLimit"

.field public static final f:Ljava/lang/String; = "setVipType"

.field public static final g:Ljava/lang/String; = "updateMsg"

.field public static final h:Ljava/lang/String; = "userid"

.field public static final i:Ljava/lang/String; = "maxDownloadSpeedInKB"

.field public static final j:Ljava/lang/String; = "maxUploadSpeedInKB"

.field public static final k:Ljava/lang/String; = "vipType"

.field public static final l:Ljava/lang/String; = "id"

.field public static final m:Ljava/lang/String; = "subIndex"

.field public static final n:Ljava/lang/String; = "key"

.field public static final o:Ljava/lang/String; = "value"

.field public static final p:Ljava/lang/String; = "statType"

.field private static final q:Ljava/lang/String; = "DownloadManager"

.field private static volatile r:Lcom/xunlei/download/proguard/h;


# instance fields
.field private A:Lcom/xunlei/download/proguard/g;

.field private B:Landroid/os/HandlerThread;

.field private C:Landroid/os/Handler;

.field private volatile D:Z

.field private K:Landroid/os/Handler$Callback;

.field private L:Lcom/xunlei/download/proguard/h$b;

.field private s:Landroid/content/Context;

.field private t:Z

.field private u:Lcom/xunlei/download/proguard/s;

.field private v:Lcom/xunlei/download/proguard/r;

.field private w:Lcom/xunlei/download/proguard/h$a;

.field private x:Lcom/xunlei/download/proguard/f;

.field private y:Ljava/util/concurrent/ExecutorService;

.field private final z:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/Long;",
            "Lcom/xunlei/download/proguard/d;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x9a

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>()V
    .locals 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/xunlei/download/proguard/h;->t:Z

    new-instance v1, Ljava/util/HashMap;

    invoke-direct {v1}, Ljava/util/HashMap;-><init>()V

    iput-object v1, p0, Lcom/xunlei/download/proguard/h;->z:Ljava/util/Map;

    iput-boolean v0, p0, Lcom/xunlei/download/proguard/h;->D:Z

    new-instance v0, Lcom/xunlei/download/proguard/h$1;

    invoke-direct {v0, p0}, Lcom/xunlei/download/proguard/h$1;-><init>(Lcom/xunlei/download/proguard/h;)V

    iput-object v0, p0, Lcom/xunlei/download/proguard/h;->K:Landroid/os/Handler$Callback;

    new-instance v0, Lcom/xunlei/download/proguard/h$b;

    const/4 v1, 0x0

    invoke-direct {v0, p0, v1}, Lcom/xunlei/download/proguard/h$b;-><init>(Lcom/xunlei/download/proguard/h;Lcom/xunlei/download/proguard/h$1;)V

    iput-object v0, p0, Lcom/xunlei/download/proguard/h;->L:Lcom/xunlei/download/proguard/h$b;

    return-void
.end method

.method private native a(Lcom/xunlei/download/proguard/d$c;J)Lcom/xunlei/download/proguard/d;
.end method

.method public static native a()Lcom/xunlei/download/proguard/h;
.end method

.method private native a(Landroid/os/Bundle;)V
.end method

.method private native a(Landroid/os/Message;)V
.end method

.method private native a(Lcom/xunlei/download/proguard/d$c;Lcom/xunlei/download/proguard/d;J)V
.end method

.method static synthetic a(Lcom/xunlei/download/proguard/h;)V
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/download/proguard/h;->f()V

    return-void
.end method

.method static synthetic a(Lcom/xunlei/download/proguard/h;Landroid/os/Message;)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/xunlei/download/proguard/h;->a(Landroid/os/Message;)V

    return-void
.end method

.method private native a(Ljava/io/File;)V
.end method

.method private native a(Ljava/lang/String;)V
.end method

.method private static native b(Landroid/content/Context;)Ljava/util/concurrent/ExecutorService;
.end method

.method private native b(J)V
.end method

.method private native b(Landroid/os/Bundle;)V
.end method

.method static synthetic b(Lcom/xunlei/download/proguard/h;)V
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/download/proguard/h;->h()V

    return-void
.end method

.method private native b(Z)V
.end method

.method private native b(Landroid/os/Message;)Z
.end method

.method private native c(J)V
.end method

.method private native c(Landroid/os/Bundle;)V
.end method

.method static synthetic c(Lcom/xunlei/download/proguard/h;)Z
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/download/proguard/h;->i()Z

    move-result p0

    return p0
.end method

.method private native d(J)V
.end method

.method private native d(Landroid/os/Bundle;)V
.end method

.method static synthetic d(Lcom/xunlei/download/proguard/h;)V
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/download/proguard/h;->j()V

    return-void
.end method

.method static synthetic e(Lcom/xunlei/download/proguard/h;)V
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/download/proguard/h;->o()V

    return-void
.end method

.method static synthetic f(Lcom/xunlei/download/proguard/h;)Landroid/os/Handler;
    .locals 0

    iget-object p0, p0, Lcom/xunlei/download/proguard/h;->C:Landroid/os/Handler;

    return-object p0
.end method

.method private native f()V
.end method

.method private native g()V
.end method

.method static synthetic g(Lcom/xunlei/download/proguard/h;)V
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/download/proguard/h;->g()V

    return-void
.end method

.method static synthetic h(Lcom/xunlei/download/proguard/h;)Ljava/util/Map;
    .locals 0

    iget-object p0, p0, Lcom/xunlei/download/proguard/h;->z:Ljava/util/Map;

    return-object p0
.end method

.method private native h()V
.end method

.method private native i()Z
.end method

.method private native j()V
.end method

.method private native k()Z
.end method

.method private native l()V
.end method

.method private native m()V
.end method

.method private native n()V
.end method

.method private native o()V
.end method


# virtual methods
.method public native a(I)I
.end method

.method public native a(JJJZI)I
.end method

.method public native a(Z)I
.end method

.method native a(J)V
.end method

.method public native a(JILjava/lang/String;Ljava/lang/String;Ljava/lang/String;II)V
.end method

.method public native a(Landroid/content/Context;)V
.end method

.method public native a(JJ)Z
.end method

.method public native b(I)I
.end method

.method public native b()V
.end method

.method public native c()Z
.end method

.method public native d()I
.end method

.method public native e()Lcom/xunlei/downloadlib/parameter/UploadInfo;
.end method
