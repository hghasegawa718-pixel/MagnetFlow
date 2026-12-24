.class public Lcom/xunlei/download/proguard/j;
.super Ljava/lang/Object;


# static fields
.field static a:Lcom/xunlei/download/proguard/i$a;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xa6

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    :try_start_0
    const-string v0, "com.android.providers.downloads.ExtendEntryTask"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->newInstance()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/xunlei/download/proguard/i$a;

    sput-object v0, Lcom/xunlei/download/proguard/j;->a:Lcom/xunlei/download/proguard/i$a;

    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-void

    :catch_0
    move-exception v0

    invoke-virtual {v0}, Ljava/lang/Exception;->printStackTrace()V

    return-void
.end method

.method constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native a(Landroid/content/Context;Lcom/xunlei/download/proguard/s;Lcom/xunlei/download/proguard/d;Lcom/xunlei/download/proguard/r;Lcom/xunlei/download/proguard/f;)Lcom/xunlei/download/proguard/v;
.end method

.method public static native a(Landroid/content/Context;)V
.end method

.method public static native b(Landroid/content/Context;)V
.end method
