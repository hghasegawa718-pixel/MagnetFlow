.class public Lcom/xunlei/android/xlstat/param/XLStatParam;
.super Ljava/lang/Object;


# static fields
.field private static final TAG:Ljava/lang/String; = "XLStatParam"


# instance fields
.field public mAppKey:Ljava/lang/String;

.field public mAppName:Ljava/lang/String;

.field public mAppVersion:Ljava/lang/String;

.field public mConfigBuffer:Ljava/lang/String;

.field public mConfigFileName:Ljava/lang/String;

.field public mConfigPath:Ljava/lang/String;

.field public mLogPath:Ljava/lang/String;

.field public mProductKey:Ljava/lang/String;

.field public mProductName:Ljava/lang/String;

.field public mProductVersion:Ljava/lang/String;

.field public mStoragePath:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x3a

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native checkParam()Z
.end method
