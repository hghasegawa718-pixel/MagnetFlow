.class public Lcom/xunlei/util/XLLog;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/util/XLLog$Logger;,
        Lcom/xunlei/util/XLLog$a;,
        Lcom/xunlei/util/XLLog$b;
    }
.end annotation


# static fields
.field private static final a:Ljava/text/SimpleDateFormat;

.field private static final b:Ljava/text/SimpleDateFormat;

.field private static c:Ljava/lang/String;

.field private static d:Lcom/xunlei/util/XLLog$a;

.field private static e:Lcom/xunlei/util/XLLog$Logger;


# direct methods
.method static constructor <clinit>()V
    .locals 2

    const/16 v0, 0x65

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string/jumbo v1, "yyyy-MM-dd HH:mm:ss.SSS"

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    sput-object v0, Lcom/xunlei/util/XLLog;->a:Ljava/text/SimpleDateFormat;

    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string/jumbo v1, "yyyyMMdd"

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    sput-object v0, Lcom/xunlei/util/XLLog;->b:Ljava/text/SimpleDateFormat;

    new-instance v0, Lcom/xunlei/util/XLLog$a;

    invoke-direct {v0}, Lcom/xunlei/util/XLLog$a;-><init>()V

    sput-object v0, Lcom/xunlei/util/XLLog;->d:Lcom/xunlei/util/XLLog$a;

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic a()Ljava/lang/String;
    .locals 1

    sget-object v0, Lcom/xunlei/util/XLLog;->c:Ljava/lang/String;

    return-object v0
.end method

.method private static native a(Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native a(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native a(Lcom/xunlei/util/XLLog$b;Ljava/lang/String;Ljava/lang/String;)V
.end method

.method static synthetic b()Lcom/xunlei/util/XLLog$a;
    .locals 1

    sget-object v0, Lcom/xunlei/util/XLLog;->d:Lcom/xunlei/util/XLLog$a;

    return-object v0
.end method

.method private static native b(Lcom/xunlei/util/XLLog$b;Ljava/lang/String;Ljava/lang/String;)V
.end method

.method static synthetic c()Ljava/text/SimpleDateFormat;
    .locals 1

    sget-object v0, Lcom/xunlei/util/XLLog;->b:Ljava/text/SimpleDateFormat;

    return-object v0
.end method

.method public static native d(Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static native e(Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static native getAnrDir()Ljava/lang/String;
.end method

.method public static native getAnrInterval()J
.end method

.method public static native getCrashDir()Ljava/lang/String;
.end method

.method public static native i(Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static native init(Ljava/lang/String;Ljava/lang/String;)Z
.end method

.method public static native needDumpCrash()Z
.end method

.method public static native printStackTrace(Ljava/lang/Throwable;)V
.end method

.method public static native setLogger(Lcom/xunlei/util/XLLog$Logger;)V
.end method

.method public static native v(Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static native w(Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static native w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V
.end method
