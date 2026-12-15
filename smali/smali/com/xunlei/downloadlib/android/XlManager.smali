.class public Lcom/xunlei/downloadlib/android/XlManager;
.super Ljava/lang/Object;


# static fields
.field public static alpha:Ljava/lang/String;

.field public static channel:Ljava/lang/String;

.field public static clientName:Ljava/lang/String;

.field public static clientVersion:Ljava/lang/String;

.field private static final lll:[Ljava/lang/String;

.field private static final lllll:[I

.field public static osVersion:Ljava/lang/String;

.field public static releaseVersion:Ljava/lang/String;

.field public static tempSessionInfo:Ljava/lang/String;

.field public static userId:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .registers 3

    const/16 v0, 0xc9

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    invoke-static {}, Lcom/xunlei/downloadlib/android/XlManager;->llIIlIl()V

    invoke-static {}, Lcom/xunlei/downloadlib/android/XlManager;->lIIIlll()V

    sget-object v0, Lcom/xunlei/downloadlib/android/XlManager;->lll:[Ljava/lang/String;

    sget-object v1, Lcom/xunlei/downloadlib/android/XlManager;->lllll:[I

    const/16 v2, 0x26a

    aget v2, v1, v2

    aget-object v2, v0, v2

    sput-object v2, Lcom/xunlei/downloadlib/android/XlManager;->channel:Ljava/lang/String;

    const/16 v2, 0x26b

    aget v2, v1, v2

    aget-object v2, v0, v2

    sput-object v2, Lcom/xunlei/downloadlib/android/XlManager;->clientName:Ljava/lang/String;

    const/16 v2, 0x26c

    aget v2, v1, v2

    aget-object v2, v0, v2

    sput-object v2, Lcom/xunlei/downloadlib/android/XlManager;->clientVersion:Ljava/lang/String;

    const/16 v2, 0x26d

    aget v2, v1, v2

    aget-object v2, v0, v2

    sput-object v2, Lcom/xunlei/downloadlib/android/XlManager;->osVersion:Ljava/lang/String;

    const/16 v2, 0x26e

    aget v2, v1, v2

    aget-object v2, v0, v2

    sput-object v2, Lcom/xunlei/downloadlib/android/XlManager;->releaseVersion:Ljava/lang/String;

    const/16 v2, 0x26f

    aget v2, v1, v2

    aget-object v2, v0, v2

    sput-object v2, Lcom/xunlei/downloadlib/android/XlManager;->alpha:Ljava/lang/String;

    const/4 v2, 0x0

    sput-object v2, Lcom/xunlei/downloadlib/android/XlManager;->tempSessionInfo:Ljava/lang/String;

    const/16 v2, 0x270

    aget v1, v1, v2

    aget-object v0, v0, v1

    sput-object v0, Lcom/xunlei/downloadlib/android/XlManager;->userId:Ljava/lang/String;

    return-void
.end method

.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native commitTrialKey(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native commitTrialKey_3(Lorg/json/JSONObject;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native decryptLocal([BLjava/lang/String;)Ljava/lang/String;
.end method

.method public static native encryptLocal(Ljava/lang/String;Ljava/lang/String;)[B
.end method

.method public static native encryptLocal([BLjava/lang/String;)[B
.end method

.method public static native getDecryptKey(J)Ljava/lang/String;
.end method

.method public static native getMD5E4A([B)Ljava/lang/String;
.end method

.method private static native getSampleJson(Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation
.end method

.method private static native getSampleJson_3(Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation
.end method

.method public static native getTrialKey(Lorg/json/JSONObject;)[Ljava/lang/String;
.end method

.method public static native getTrialKey2_3(Lorg/json/JSONObject;)[Ljava/lang/String;
.end method

.method public static native getTrialKey_3(Lorg/json/JSONObject;)[Ljava/lang/String;
.end method

.method public static native isValid(Ljava/lang/String;)Z
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation
.end method

.method private static native lIIII(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native lIIIl(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native lIIIlll()V
.end method

.method private static native llIIlIl()V
.end method

.method private static native llIIllI(II)Z
.end method

.method private static native llIIlll(I)Z
.end method

.method private static native llIlIII(I)Z
.end method

.method private static native llIlIIl(DD)I
.end method

.method private static native llIlIlI(I)Z
.end method

.method private static native llIlIll(Ljava/lang/Object;)Z
.end method

.method private static native llIllII(Ljava/lang/Object;)Z
.end method

.method private static native llll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native md5(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native setTokenInfo(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static native speedup(Lorg/json/JSONObject;)Ljava/lang/String;
.end method

.method public static native speedup3(Lorg/json/JSONObject;)Ljava/lang/String;
.end method

.method public static native speedup_status(Lorg/json/JSONObject;)Ljava/lang/String;
.end method

.method public static native speedup_status_3(Lorg/json/JSONObject;)Ljava/lang/String;
.end method

.method public static native speedup_v10(Lorg/json/JSONObject;)Ljava/lang/String;
.end method

.method public static native speedup_v10_3(Lorg/json/JSONObject;)Ljava/lang/String;
.end method
