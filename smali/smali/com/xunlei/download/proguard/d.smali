.class public Lcom/xunlei/download/proguard/d;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/proguard/d$a;,
        Lcom/xunlei/download/proguard/d$b;,
        Lcom/xunlei/download/proguard/d$c;
    }
.end annotation


# static fields
.field public static final a:Ljava/lang/String; = "isWifiRequired"

.field private static aN:Lcom/xunlei/download/proguard/d$a; = null

.field public static final b:Ljava/lang/String; = "total_bytes"


# instance fields
.field public A:I

.field public B:I

.field public C:Z

.field public D:Ljava/lang/String;

.field public E:Z

.field public F:I

.field public G:I

.field public H:Z

.field public I:Z

.field public J:Ljava/lang/String;

.field public K:Ljava/lang/String;

.field public L:I

.field public M:Ljava/lang/String;

.field public N:Ljava/lang/String;

.field public O:Ljava/lang/String;

.field public P:Ljava/util/HashSet;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashSet<",
            "Ljava/lang/Long;",
            ">;"
        }
    .end annotation
.end field

.field public Q:Z

.field public R:Z

.field public S:Z

.field public T:Z

.field public U:I

.field public V:I

.field public W:I

.field public X:J

.field public Y:J

.field public Z:J

.field public aA:I

.field public aB:I

.field public aC:Lcom/xunlei/download/DownloadManager$TaskTypeExt;

.field public aD:Ljava/lang/String;

.field public aE:I

.field private aF:J

.field private aG:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Landroid/util/Pair<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;>;"
        }
    .end annotation
.end field

.field private aH:Ljava/util/concurrent/Future;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/Future<",
            "*>;"
        }
    .end annotation
.end field

.field private aI:Ljava/lang/Runnable;

.field private final aJ:Landroid/content/Context;

.field private final aK:Lcom/xunlei/download/proguard/s;

.field private final aL:Lcom/xunlei/download/proguard/r;

.field private final aM:Lcom/xunlei/download/proguard/f;

.field public aa:Lcom/xunlei/download/DownloadManager$TaskType;

.field public ab:J

.field public ac:J

.field public ad:J

.field public ae:J

.field public af:J

.field public ag:J

.field public ah:J

.field public ai:J

.field public aj:Ljava/lang/String;

.field public ak:I

.field public al:Ljava/lang/String;

.field public am:Ljava/lang/String;

.field public an:Ljava/lang/String;

.field public ao:I

.field public ap:J

.field public aq:I

.field public ar:I

.field public as:I

.field public at:I

.field public au:Z

.field public av:J

.field public aw:I

.field public ax:I

.field public ay:I

.field public az:Ljava/lang/String;

.field public c:J

.field public d:Ljava/lang/String;

.field public e:Z

.field public f:Ljava/lang/String;

.field public g:Ljava/lang/String;

.field public h:Ljava/lang/String;

.field public i:I

.field public j:I

.field public k:I

.field public l:I

.field public m:I

.field public n:I

.field public o:J

.field public p:Ljava/lang/String;

.field public q:Ljava/lang/String;

.field public r:Ljava/lang/String;

.field public s:Ljava/lang/String;

.field public t:Ljava/lang/String;

.field public u:Ljava/lang/String;

.field public v:J

.field public w:J

.field public x:J

.field public y:J

.field public z:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x95

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>(Landroid/content/Context;Lcom/xunlei/download/proguard/s;Lcom/xunlei/download/proguard/r;Lcom/xunlei/download/proguard/f;)V
    .locals 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-wide/16 v0, 0x0

    iput-wide v0, p0, Lcom/xunlei/download/proguard/d;->aF:J

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/d;->aG:Ljava/util/List;

    iput-object p1, p0, Lcom/xunlei/download/proguard/d;->aJ:Landroid/content/Context;

    iput-object p2, p0, Lcom/xunlei/download/proguard/d;->aK:Lcom/xunlei/download/proguard/s;

    iput-object p3, p0, Lcom/xunlei/download/proguard/d;->aL:Lcom/xunlei/download/proguard/r;

    iput-object p4, p0, Lcom/xunlei/download/proguard/d;->aM:Lcom/xunlei/download/proguard/f;

    sget-object p1, Lcom/xunlei/download/proguard/l;->a:Ljava/util/Random;

    const/16 p2, 0x3e9

    invoke-virtual {p1, p2}, Ljava/util/Random;->nextInt(I)I

    move-result p1

    iput p1, p0, Lcom/xunlei/download/proguard/d;->aE:I

    sget-object p1, Lcom/xunlei/download/proguard/d;->aN:Lcom/xunlei/download/proguard/d$a;

    if-nez p1, :cond_0

    new-instance p1, Lcom/xunlei/download/proguard/d$a;

    invoke-direct {p1}, Lcom/xunlei/download/proguard/d$a;-><init>()V

    sput-object p1, Lcom/xunlei/download/proguard/d;->aN:Lcom/xunlei/download/proguard/d$a;

    :cond_0
    return-void
.end method

.method synthetic constructor <init>(Landroid/content/Context;Lcom/xunlei/download/proguard/s;Lcom/xunlei/download/proguard/r;Lcom/xunlei/download/proguard/f;Lcom/xunlei/download/proguard/d$1;)V
    .locals 0

    invoke-direct {p0, p1, p2, p3, p4}, Lcom/xunlei/download/proguard/d;-><init>(Landroid/content/Context;Lcom/xunlei/download/proguard/s;Lcom/xunlei/download/proguard/r;Lcom/xunlei/download/proguard/f;)V

    return-void
.end method

.method public static native a(Landroid/content/Context;J)I
.end method

.method private native a(IJ)Lcom/xunlei/download/proguard/d$b;
.end method

.method static synthetic a(Lcom/xunlei/download/proguard/d;)Ljava/util/List;
    .locals 0

    iget-object p0, p0, Lcom/xunlei/download/proguard/d;->aG:Ljava/util/List;

    return-object p0
.end method

.method public static native a()V
.end method

.method private native a(Ljava/lang/String;)V
.end method

.method private native b(I)I
.end method

.method static synthetic b(Lcom/xunlei/download/proguard/d;)Landroid/content/Context;
    .locals 0

    iget-object p0, p0, Lcom/xunlei/download/proguard/d;->aJ:Landroid/content/Context;

    return-object p0
.end method

.method private native b(IJ)Lcom/xunlei/download/proguard/d$b;
.end method

.method private native n()Z
.end method

.method private native o()Z
.end method

.method private native p()V
.end method


# virtual methods
.method public native a(J)J
.end method

.method public native a(I)V
.end method

.method public native a(Lcom/xunlei/download/proguard/m;)V
.end method

.method public native a(Ljava/lang/Runnable;)V
.end method

.method native a(ZJ)V
.end method

.method public native a(Lcom/xunlei/download/proguard/g;)Z
.end method

.method public native a(Ljava/util/concurrent/ExecutorService;)Z
.end method

.method public native b()Ljava/util/Collection;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Collection<",
            "Landroid/util/Pair<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;>;"
        }
    .end annotation
.end method

.method public native b(J)Z
.end method

.method public native c(J)Lcom/xunlei/download/proguard/d$b;
.end method

.method public native c()V
.end method

.method public native d(J)J
.end method

.method native d()Z
.end method

.method public native e()Z
.end method

.method native f()Z
.end method

.method public native g()Z
.end method

.method public native h()Landroid/net/Uri;
.end method

.method public native i()Landroid/net/Uri;
.end method

.method public native j()Z
.end method

.method public native k()Ljava/lang/String;
.end method

.method public native l()J
.end method

.method public native m()V
.end method
