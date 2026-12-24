.class public Lcom/xunlei/download/proguard/al;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Thread$UncaughtExceptionHandler;


# static fields
.field private static final a:Ljava/lang/String; = "CrashHandler"

.field private static c:Lcom/xunlei/download/proguard/al;


# instance fields
.field private b:Ljava/lang/Thread$UncaughtExceptionHandler;

.field private d:Landroid/content/Context;

.field private e:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private f:Ljava/text/DateFormat;

.field private g:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x122

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>()V
    .locals 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/al;->e:Ljava/util/Map;

    new-instance v0, Ljava/text/SimpleDateFormat;

    const-string/jumbo v1, "yyMMdd"

    invoke-direct {v0, v1}, Ljava/text/SimpleDateFormat;-><init>(Ljava/lang/String;)V

    iput-object v0, p0, Lcom/xunlei/download/proguard/al;->f:Ljava/text/DateFormat;

    return-void
.end method

.method public static native a()Lcom/xunlei/download/proguard/al;
.end method


# virtual methods
.method public native a(Landroid/content/Context;)V
.end method

.method public native a(Landroid/content/Context;Ljava/lang/String;)V
.end method

.method public native a(Ljava/lang/Throwable;)Z
.end method

.method public native b(Ljava/lang/Throwable;)Ljava/lang/String;
.end method

.method public native uncaughtException(Ljava/lang/Thread;Ljava/lang/Throwable;)V
.end method
