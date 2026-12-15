.class public Lcom/xunlei/downloadlib/android/ReLinker;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/downloadlib/android/ReLinker$a;
    }
.end annotation


# static fields
.field private static final a:Ljava/lang/String; = "Relinker"

.field private static final b:Ljava/lang/String; = "lib"

.field private static final c:I = 0x5

.field private static final d:I = 0x1000


# direct methods
.method static constructor <clinit>()V
    .registers 1

    const/16 v0, 0x7d

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static native a(Landroid/content/Context;)Ljava/io/File;
.end method

.method private static native a(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
.end method

.method private static native a(Ljava/io/Closeable;)V
.end method

.method private static native a(Ljava/io/InputStream;Ljava/io/OutputStream;)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation
.end method

.method private static native a()[Ljava/lang/String;
.end method

.method private static native b(Landroid/content/Context;Ljava/lang/String;)V
.end method

.method public static native loadLibrary(Landroid/content/Context;Ljava/lang/String;)V
.end method
