.class public Lcom/xunlei/downloadlib/android/XLEngine;
.super Landroid/app/Service;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/downloadlib/android/XLEngine$DownloadBinder;,
        Lcom/xunlei/downloadlib/android/XLEngine$InitListener;
    }
.end annotation


# static fields
.field private static final TAG:Ljava/lang/String;

.field private static final lIIIIl:[Ljava/lang/String;

.field private static final lIIIlI:[I


# instance fields
.field private final OOOO0000O0:Lcom/xunlei/downloadlib/android/XLEngine$DownloadBinder;


# direct methods
.method static constructor <clinit>()V
    .registers 3

    const/16 v0, 0x10c

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    invoke-static {}, Lcom/xunlei/downloadlib/android/XLEngine;->lIIllII()V

    invoke-static {}, Lcom/xunlei/downloadlib/android/XLEngine;->lIIlIll()V

    sget-object v0, Lcom/xunlei/downloadlib/android/XLEngine;->lIIIIl:[Ljava/lang/String;

    sget-object v1, Lcom/xunlei/downloadlib/android/XLEngine;->lIIIlI:[I

    const/16 v2, 0x14

    aget v1, v1, v2

    aget-object v0, v0, v1

    sput-object v0, Lcom/xunlei/downloadlib/android/XLEngine;->TAG:Ljava/lang/String;

    return-void
.end method

.method public constructor <init>()V
    .registers 2

    invoke-direct {p0}, Landroid/app/Service;-><init>()V

    new-instance v0, Lcom/xunlei/downloadlib/android/XLEngine$DownloadBinder;

    invoke-direct {v0, p0}, Lcom/xunlei/downloadlib/android/XLEngine$DownloadBinder;-><init>(Lcom/xunlei/downloadlib/android/XLEngine;)V

    iput-object v0, p0, Lcom/xunlei/downloadlib/android/XLEngine;->OOOO0000O0:Lcom/xunlei/downloadlib/android/XLEngine$DownloadBinder;

    return-void
.end method

.method private static native O0O000OO(Ljava/lang/String;IC)Ljava/lang/String;
.end method

.method public static native O0O0OO00(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native OOO0000O000(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native OOOO0O0O00OO(Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native lIIlIII(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native lIIlIIl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native lIIlIlI(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native lIIlIll()V
.end method

.method private static native lIIllII()V
.end method

.method private static native lIIllIl(I)Z
.end method

.method private static native lIIlllI(II)Z
.end method

.method private static native lIIllll(II)Z
.end method

.method private static native lIlIIII(II)Z
.end method

.method private static native lIlIIIl(II)Z
.end method


# virtual methods
.method public native onBind(Landroid/content/Intent;)Landroid/os/IBinder;
.end method

.method public native onCreate()V
.end method

.method public native onDestroy()V
.end method

.method public native onStartCommand(Landroid/content/Intent;II)I
.end method
