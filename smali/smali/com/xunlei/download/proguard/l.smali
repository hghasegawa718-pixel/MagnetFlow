.class public Lcom/xunlei/download/proguard/l;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/proguard/l$a;
    }
.end annotation


# static fields
.field public static a:Ljava/util/Random;

.field private static final b:I = 0x50

.field private static final c:Ljava/util/regex/Pattern;

.field private static final d:Ljava/lang/Object;


# direct methods
.method static constructor <clinit>()V
    .locals 3

    const/16 v0, 0xa4

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Ljava/util/Random;

    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v1

    invoke-direct {v0, v1, v2}, Ljava/util/Random;-><init>(J)V

    sput-object v0, Lcom/xunlei/download/proguard/l;->a:Ljava/util/Random;

    const-string v0, "attachment;\\s*filename\\s*=\\s*\"([^\"]*)\""

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Lcom/xunlei/download/proguard/l;->c:Ljava/util/regex/Pattern;

    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/xunlei/download/proguard/l;->d:Ljava/lang/Object;

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static native a(ILjava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method public static native a(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IJLcom/xunlei/download/proguard/r;Ljava/lang/String;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method private static native a(Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native a(Ljava/lang/String;ILjava/lang/String;I)Ljava/lang/String;
.end method

.method static native a(Ljava/lang/String;Ljava/lang/String;ILjava/io/File;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method private static native a(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)Ljava/lang/String;
.end method

.method private static native a(Ljava/lang/String;Z)Ljava/lang/String;
.end method

.method private static native a(Lcom/xunlei/download/proguard/l$a;)V
.end method

.method public static native a(Ljava/lang/String;Ljava/util/Set;)V
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation
.end method

.method public static native a(ILjava/lang/String;)Z
.end method

.method public static native a(Ljava/lang/String;Ljava/io/File;)Z
.end method

.method private static native b(Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native b(Lcom/xunlei/download/proguard/l$a;)V
.end method

.method public static native b(ILjava/lang/String;)Z
.end method

.method private static native c(Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native d(Ljava/lang/String;)Ljava/lang/String;
.end method
