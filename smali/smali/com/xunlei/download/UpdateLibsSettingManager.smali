.class public Lcom/xunlei/download/UpdateLibsSettingManager;
.super Ljava/lang/Object;


# static fields
.field public static final LOAD_LIB_STAT_INIT:I = 0x0

.field public static final LOAD_LIB_STAT_LOADED:I = 0x2

.field public static final LOAD_LIB_STAT_NEED_RELOAD:I = 0x1

.field public static final LOAD_LIB_XL_THUNDER_SDK:Ljava/lang/String; = "libvue-native.so"

.field private static final a:Ljava/lang/String; = "downloadlib_update_setting"

.field private static final b:Ljava/lang/String; = "update_stat"


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x71

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 14
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native getLoadLibMd5(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native getLoadLibStat(Landroid/content/Context;)I
.end method

.method public static native setLoadLibMd5(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static native setLoadLibStat(Landroid/content/Context;I)V
.end method
