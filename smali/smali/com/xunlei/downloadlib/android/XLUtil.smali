.class public Lcom/xunlei/downloadlib/android/XLUtil;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/downloadlib/android/XLUtil$NetWorkCarrier;,
        Lcom/xunlei/downloadlib/android/XLUtil$GuidInfo;,
        Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;
    }
.end annotation


# static fields
.field private static final DEFAULT_GUID:Ljava/lang/String; = "000000000000000_000000000000"

.field private static final FILE_LOCK:Ljava/lang/Object;

.field private static final IDENTIFY_FILE:Ljava/lang/String; = "Identify.txt"

.field private static final PROFILE_FILE:Ljava/lang/String; = "device_profile.txt"

.field private static final TAG:Ljava/lang/String; = "XLUtil"


# direct methods
.method static constructor <clinit>()V
    .registers 1

    const/4 v0, 0x3

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    .line 75
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/xunlei/downloadlib/android/XLUtil;->FILE_LOCK:Ljava/lang/Object;

    return-void
.end method

.method private constructor <init>()V
    .registers 1

    .line 77
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static native activeNetworkInfo(Landroid/content/Context;)Landroid/net/NetworkInfo;
.end method

.method public static native generateAppKey(Ljava/lang/String;SB)Ljava/lang/String;
.end method

.method public static native generateGuid(Landroid/content/Context;)Lcom/xunlei/downloadlib/android/XLUtil$GuidInfo;
.end method

.method public static native getAPNName(Landroid/content/Context;)Ljava/lang/String;
.end method

.method public static native getBSSID(Landroid/content/Context;)Ljava/lang/String;
.end method

.method public static native getCurrentUnixTime()J
.end method

.method public static native getIMEI(Landroid/content/Context;)Ljava/lang/String;
.end method

.method public static native getMAC(Landroid/content/Context;)Ljava/lang/String;
.end method

.method public static native getMd5(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native getNetWorkCarrier(Landroid/content/Context;)Lcom/xunlei/downloadlib/android/XLUtil$NetWorkCarrier;
.end method

.method public static native getNetworkTypeComplete(Landroid/content/Context;)I
.end method

.method public static native getNetworkTypeSimple(Landroid/content/Context;)I
.end method

.method public static native getOSVersion(Landroid/content/Context;)Ljava/lang/String;
.end method

.method public static native getPeerid(Landroid/content/Context;)Ljava/lang/String;
.end method

.method public static native getSSID(Landroid/content/Context;)Ljava/lang/String;
.end method

.method private static native getUUID(Landroid/content/Context;)Ljava/lang/String;
.end method

.method private static native identifyFile(Landroid/content/Context;)Ljava/io/File;
.end method

.method private static native isValidMac(Ljava/lang/String;)Z
.end method

.method public static native parseJSONString(Ljava/lang/String;)Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation
.end method

.method private static native readIdentify(Landroid/content/Context;)Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            ")",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end method

.method private static native readProfileGuid(Landroid/content/Context;)Ljava/lang/String;
.end method

.method private static native readSystemMac(Landroid/content/Context;)Ljava/lang/String;
.end method

.method private static native readValue(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native shortHash(Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native writeIdentify(Landroid/content/Context;Ljava/util/Map;)V
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation
.end method

.method private static native writeValue(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V
.end method
