.class Lcom/xunlei/util/XLLog$a;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/util/XLLog;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x8
    name = "a"
.end annotation


# instance fields
.field private a:Ljava/lang/String;

.field private b:Z

.field private c:Ljava/lang/String;

.field private d:J

.field private e:Ljava/lang/String;

.field private f:Ljava/lang/String;

.field private g:Ljava/lang/String;

.field private h:Lcom/xunlei/util/XLLog$b;

.field private i:J

.field private j:Ljava/io/File;

.field private k:I

.field private l:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x5d

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 3

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-wide/32 v0, 0x1400000

    iput-wide v0, p0, Lcom/xunlei/util/XLLog$a;->i:J

    sget-object v0, Lcom/xunlei/util/XLLog$b;->e:Lcom/xunlei/util/XLLog$b;

    iput-object v0, p0, Lcom/xunlei/util/XLLog$a;->h:Lcom/xunlei/util/XLLog$b;

    const-string v0, ""

    iput-object v0, p0, Lcom/xunlei/util/XLLog$a;->e:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/util/XLLog$a;->g:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/util/XLLog$a;->f:Ljava/lang/String;

    const/4 v1, 0x0

    iput-object v1, p0, Lcom/xunlei/util/XLLog$a;->j:Ljava/io/File;

    const/4 v1, 0x0

    iput v1, p0, Lcom/xunlei/util/XLLog$a;->k:I

    iput v1, p0, Lcom/xunlei/util/XLLog$a;->l:I

    iput-object v0, p0, Lcom/xunlei/util/XLLog$a;->a:Ljava/lang/String;

    iput-boolean v1, p0, Lcom/xunlei/util/XLLog$a;->b:Z

    const-wide/16 v1, 0x0

    iput-wide v1, p0, Lcom/xunlei/util/XLLog$a;->d:J

    iput-object v0, p0, Lcom/xunlei/util/XLLog$a;->c:Ljava/lang/String;

    return-void
.end method

.method static synthetic a(Lcom/xunlei/util/XLLog$a;)Ljava/io/File;
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/util/XLLog$a;->h()Ljava/io/File;

    move-result-object p0

    return-object p0
.end method

.method private native h()Ljava/io/File;
.end method


# virtual methods
.method public native a()J
.end method

.method public native a(Ljava/lang/String;)Z
.end method

.method public native b()Ljava/lang/String;
.end method

.method public native c()Z
.end method

.method public native d()Ljava/lang/String;
.end method

.method public native e()Ljava/lang/String;
.end method

.method public native f()Lcom/xunlei/util/XLLog$b;
.end method

.method public native g()J
.end method
