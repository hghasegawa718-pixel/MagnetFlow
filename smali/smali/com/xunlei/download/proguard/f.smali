.class public Lcom/xunlei/download/proguard/f;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/proguard/f$a;,
        Lcom/xunlei/download/proguard/f$b;,
        Lcom/xunlei/download/proguard/f$b$a;,
        Lcom/xunlei/download/proguard/f$b$b;,
        Lcom/xunlei/download/proguard/f$b$c;,
        Lcom/xunlei/download/proguard/f$b$d;
    }
.end annotation


# static fields
.field private static final a:I = 0x1

.field private static final b:I = 0x2

.field private static final c:I = 0x3

.field private static final d:I = 0x4


# instance fields
.field private final e:Landroid/content/Context;

.field private final f:Landroid/app/NotificationManager;

.field private final g:Z

.field private final h:Ljava/util/HashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/Long;",
            ">;"
        }
    .end annotation
.end field

.field private final i:Lcom/xunlei/download/proguard/b;

.field private final j:Lcom/xunlei/download/proguard/b;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x9e

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/f;->h:Ljava/util/HashMap;

    new-instance v0, Lcom/xunlei/download/proguard/b;

    invoke-direct {v0}, Lcom/xunlei/download/proguard/b;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/f;->i:Lcom/xunlei/download/proguard/b;

    new-instance v0, Lcom/xunlei/download/proguard/b;

    invoke-direct {v0}, Lcom/xunlei/download/proguard/b;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/f;->j:Lcom/xunlei/download/proguard/b;

    iput-object p1, p0, Lcom/xunlei/download/proguard/f;->e:Landroid/content/Context;

    const-string v0, "com.xunlei.download.SHOW_NOTIFY"

    const/4 v1, 0x1

    invoke-static {p1, v0, v1}, Lcom/xunlei/download/proguard/ac;->a(Landroid/content/Context;Ljava/lang/String;Z)Z

    move-result v0

    iput-boolean v0, p0, Lcom/xunlei/download/proguard/f;->g:Z

    const-string v0, "notification"

    invoke-virtual {p1, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    iput-object v0, p0, Lcom/xunlei/download/proguard/f;->f:Landroid/app/NotificationManager;

    invoke-direct {p0}, Lcom/xunlei/download/proguard/f;->c()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-static {p1}, Lcom/xunlei/download/proguard/f$b;->a(Landroid/content/Context;)V

    :cond_0
    return-void
.end method

.method private static native a(Ljava/lang/String;)I
.end method

.method private native a(J)Ljava/lang/CharSequence;
.end method

.method private static native a(Landroid/content/res/Resources;Lcom/xunlei/download/proguard/d;II)Ljava/lang/CharSequence;
.end method

.method private native a(Lcom/xunlei/download/proguard/d;)Ljava/lang/String;
.end method

.method private native b(Ljava/util/Collection;)V
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Collection<",
            "Lcom/xunlei/download/proguard/d;",
            ">;)V"
        }
    .end annotation
.end method

.method private native b(Lcom/xunlei/download/proguard/d;)Z
.end method

.method private native c()Z
.end method

.method private native c(Lcom/xunlei/download/proguard/d;)Z
.end method

.method private native c(Ljava/util/Collection;)[J
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Collection<",
            "Lcom/xunlei/download/proguard/d;",
            ">;)[J"
        }
    .end annotation
.end method

.method private static native d(Lcom/xunlei/download/proguard/d;)Z
.end method


# virtual methods
.method public native a()V
.end method

.method public native a(JJ)V
.end method

.method public native a(Ljava/util/Collection;)V
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Collection<",
            "Lcom/xunlei/download/proguard/d;",
            ">;)V"
        }
    .end annotation
.end method

.method public native b()V
.end method
