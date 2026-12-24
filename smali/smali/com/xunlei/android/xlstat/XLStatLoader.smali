.class Lcom/xunlei/android/xlstat/XLStatLoader;
.super Ljava/lang/Object;


# static fields
.field private static final LIBRARY_FILE_SUFFIX:Ljava/lang/String; = "libvue-native.so"

.field private static final LIBRARY_NAME:Ljava/lang/String; = "vue-native"

.field private static final TAG:Ljava/lang/String; = "XLStatLoader"


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    .line 24
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string/jumbo v0, "vue-native"

    .line 26
    invoke-static {p1, v0}, Lcom/xunlei/downloadlib/android/ReLinker;->loadLibrary(Landroid/content/Context;Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;)V
    .locals 1

    .line 34
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    if-eqz p1, :cond_0

    .line 37
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, "libvue-native.so"

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 38
    invoke-static {p1}, Ljava/lang/System;->load(Ljava/lang/String;)V

    :cond_0
    return-void
.end method


# virtual methods
.method public native init(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ILcom/xunlei/android/xlstat/param/XLStatKey;)I
.end method

.method public native setCurrentNetType(JI)I
.end method

.method public native trackEvent(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;IIIILjava/lang/String;)I
.end method

.method public native unInit(J)I
.end method
