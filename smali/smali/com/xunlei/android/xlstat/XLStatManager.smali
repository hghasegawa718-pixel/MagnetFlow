.class public Lcom/xunlei/android/xlstat/XLStatManager;
.super Ljava/lang/Object;


# static fields
.field public static final NOT_INIT:I = 0x1b5c

.field public static final PARAM_ERROR:I = 0x1b59

.field public static final SUCCESS:I

.field private static mInstance:Lcom/xunlei/android/xlstat/XLStatManager;


# instance fields
.field private final TAG:Ljava/lang/String;

.field private mContext:Landroid/content/Context;

.field private mLoader:Lcom/xunlei/android/xlstat/XLStatLoader;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xdd

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>(Landroid/content/Context;Ljava/lang/String;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string v0, "XLStatManager"

    iput-object v0, p0, Lcom/xunlei/android/xlstat/XLStatManager;->TAG:Ljava/lang/String;

    if-nez p1, :cond_0

    return-void

    :cond_0
    if-nez p2, :cond_1

    new-instance p2, Lcom/xunlei/android/xlstat/XLStatLoader;

    invoke-direct {p2, p1}, Lcom/xunlei/android/xlstat/XLStatLoader;-><init>(Landroid/content/Context;)V

    iput-object p2, p0, Lcom/xunlei/android/xlstat/XLStatManager;->mLoader:Lcom/xunlei/android/xlstat/XLStatLoader;

    goto :goto_0

    :cond_1
    new-instance v0, Lcom/xunlei/android/xlstat/XLStatLoader;

    invoke-direct {v0, p2}, Lcom/xunlei/android/xlstat/XLStatLoader;-><init>(Ljava/lang/String;)V

    iput-object v0, p0, Lcom/xunlei/android/xlstat/XLStatManager;->mLoader:Lcom/xunlei/android/xlstat/XLStatLoader;

    :goto_0
    invoke-virtual {p1}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object p2

    iput-object p2, p0, Lcom/xunlei/android/xlstat/XLStatManager;->mContext:Landroid/content/Context;

    const/4 p2, 0x0

    invoke-virtual {p1, p2}, Landroid/content/Context;->getExternalFilesDir(Ljava/lang/String;)Ljava/io/File;

    move-result-object p1

    if-nez p1, :cond_2

    move-object p1, p2

    goto :goto_1

    :cond_2
    invoke-virtual {p1}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p1

    :goto_1
    invoke-static {p1, p2}, Lcom/xunlei/downloadlib/android/XLLog;->init(Ljava/lang/String;Ljava/lang/String;)Z

    return-void
.end method

.method public static native getInstance(Landroid/content/Context;)Lcom/xunlei/android/xlstat/XLStatManager;
.end method

.method public static native getInstance(Landroid/content/Context;Ljava/lang/String;)Lcom/xunlei/android/xlstat/XLStatManager;
.end method

.method private native getPeerid()Ljava/lang/String;
.end method


# virtual methods
.method public native init(Lcom/xunlei/android/xlstat/param/XLStatParam;Lcom/xunlei/android/xlstat/param/XLStatKey;)I
.end method

.method public native trackEvent(Lcom/xunlei/android/xlstat/param/XLStatKey;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IIIILjava/lang/String;)I
.end method

.method public native unInit(Lcom/xunlei/android/xlstat/param/XLStatKey;)I
.end method
