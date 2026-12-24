.class public Lcom/xunlei/downloadlib/HttpUtils$Response;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/HttpUtils;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "Response"
.end annotation

.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/downloadlib/HttpUtils$Response$Body;,
        Lcom/xunlei/downloadlib/HttpUtils$Response$Header;
    }
.end annotation


# instance fields
.field private body:Lcom/xunlei/downloadlib/HttpUtils$Response$Body;

.field public code:I

.field private header:Lcom/xunlei/downloadlib/HttpUtils$Response$Header;

.field public message:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xdf

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>(Ljava/lang/Exception;)V
    .locals 2

    .line 189
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string v0, ""

    .line 177
    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->message:Ljava/lang/String;

    const/4 v0, -0x1

    .line 190
    iput v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->code:I

    .line 191
    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->message:Ljava/lang/String;

    .line 192
    new-instance v0, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;

    const/4 v1, 0x0

    invoke-direct {v0, p1, v1}, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;-><init>(Ljava/lang/Exception;Lcom/xunlei/downloadlib/HttpUtils$1;)V

    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->body:Lcom/xunlei/downloadlib/HttpUtils$Response$Body;

    .line 193
    new-instance v0, Lcom/xunlei/downloadlib/HttpUtils$Response$Header;

    invoke-direct {v0, p1, v1}, Lcom/xunlei/downloadlib/HttpUtils$Response$Header;-><init>(Ljava/lang/Exception;Lcom/xunlei/downloadlib/HttpUtils$1;)V

    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->header:Lcom/xunlei/downloadlib/HttpUtils$Response$Header;

    return-void
.end method

.method synthetic constructor <init>(Ljava/lang/Exception;Lcom/xunlei/downloadlib/HttpUtils$1;)V
    .locals 0

    .line 175
    invoke-direct {p0, p1}, Lcom/xunlei/downloadlib/HttpUtils$Response;-><init>(Ljava/lang/Exception;)V

    return-void
.end method

.method private constructor <init>(Ljava/net/HttpURLConnection;)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 182
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/16 v0, 0xc8

    .line 176
    iput v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->code:I

    const-string v0, ""

    .line 177
    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->message:Ljava/lang/String;

    .line 183
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v0

    iput v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->code:I

    .line 184
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getResponseMessage()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->message:Ljava/lang/String;

    .line 185
    new-instance v0, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;

    const/4 v1, 0x0

    invoke-direct {v0, p1, v1}, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;-><init>(Ljava/net/HttpURLConnection;Lcom/xunlei/downloadlib/HttpUtils$1;)V

    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->body:Lcom/xunlei/downloadlib/HttpUtils$Response$Body;

    .line 186
    new-instance v0, Lcom/xunlei/downloadlib/HttpUtils$Response$Header;

    invoke-direct {v0, p1, v1}, Lcom/xunlei/downloadlib/HttpUtils$Response$Header;-><init>(Ljava/net/HttpURLConnection;Lcom/xunlei/downloadlib/HttpUtils$1;)V

    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response;->header:Lcom/xunlei/downloadlib/HttpUtils$Response$Header;

    return-void
.end method

.method synthetic constructor <init>(Ljava/net/HttpURLConnection;Lcom/xunlei/downloadlib/HttpUtils$1;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 175
    invoke-direct {p0, p1}, Lcom/xunlei/downloadlib/HttpUtils$Response;-><init>(Ljava/net/HttpURLConnection;)V

    return-void
.end method


# virtual methods
.method public native body()Lcom/xunlei/downloadlib/HttpUtils$Response$Body;
.end method

.method public native code()I
.end method

.method public native header()Lcom/xunlei/downloadlib/HttpUtils$Response$Header;
.end method

.method public native message()Ljava/lang/String;
.end method
