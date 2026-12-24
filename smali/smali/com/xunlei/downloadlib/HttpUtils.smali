.class public Lcom/xunlei/downloadlib/HttpUtils;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/downloadlib/HttpUtils$Request;,
        Lcom/xunlei/downloadlib/HttpUtils$Response;
    }
.end annotation


# static fields
.field private static cookiesMap:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private static mTimeOut:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xdb

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    .line 21
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    sput-object v0, Lcom/xunlei/downloadlib/HttpUtils;->cookiesMap:Ljava/util/Map;

    const/16 v0, 0x2710

    .line 23
    sput v0, Lcom/xunlei/downloadlib/HttpUtils;->mTimeOut:I

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 19
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native declared-synchronized Get(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native declared-synchronized Get(Ljava/lang/String;Ljava/util/List;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;)",
            "Ljava/lang/String;"
        }
    .end annotation
.end method

.method public static native declared-synchronized GetToResponse(Ljava/lang/String;)Lcom/xunlei/downloadlib/HttpUtils$Response;
.end method

.method public static native declared-synchronized Post(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native declared-synchronized Post(Ljava/lang/String;Ljava/lang/String;Ljava/util/Map;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Ljava/lang/String;"
        }
    .end annotation
.end method

.method static synthetic access$400()I
    .locals 1

    .line 19
    sget v0, Lcom/xunlei/downloadlib/HttpUtils;->mTimeOut:I

    return v0
.end method

.method static synthetic access$402(I)I
    .locals 0

    .line 19
    sput p0, Lcom/xunlei/downloadlib/HttpUtils;->mTimeOut:I

    return p0
.end method

.method private static native declared-synchronized buildCookie(Ljava/net/HttpURLConnection;)V
.end method

.method private static native declared-synchronized getCookie(Ljava/net/HttpURLConnection;)V
.end method
