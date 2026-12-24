.class public Lcom/xunlei/downloadlib/HttpUtils$Response$Body;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/HttpUtils$Response;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "Body"
.end annotation


# instance fields
.field private bytes:[B

.field private string:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x101

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>(Ljava/lang/Exception;)V
    .locals 1

    .line 245
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 246
    iget-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;->bytes:[B

    if-nez v0, :cond_0

    const/4 v0, 0x1

    new-array v0, v0, [B

    .line 247
    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;->bytes:[B

    goto :goto_0

    .line 249
    :cond_0
    invoke-virtual {p1}, Ljava/lang/Exception;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->getBytes()[B

    move-result-object v0

    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;->bytes:[B

    :goto_0
    if-nez p1, :cond_1

    const-string p1, ""

    .line 252
    iput-object p1, p0, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;->string:Ljava/lang/String;

    goto :goto_1

    .line 254
    :cond_1
    invoke-virtual {p1}, Ljava/lang/Exception;->toString()Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;->string:Ljava/lang/String;

    :goto_1
    return-void
.end method

.method synthetic constructor <init>(Ljava/lang/Exception;Lcom/xunlei/downloadlib/HttpUtils$1;)V
    .locals 0

    .line 237
    invoke-direct {p0, p1}, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;-><init>(Ljava/lang/Exception;)V

    return-void
.end method

.method private constructor <init>(Ljava/net/HttpURLConnection;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 240
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 241
    invoke-virtual {p1}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;->readIO(Ljava/io/InputStream;)[B

    move-result-object p1

    iput-object p1, p0, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;->bytes:[B

    .line 242
    new-instance v0, Ljava/lang/String;

    invoke-direct {v0, p1}, Ljava/lang/String;-><init>([B)V

    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;->string:Ljava/lang/String;

    return-void
.end method

.method synthetic constructor <init>(Ljava/net/HttpURLConnection;Lcom/xunlei/downloadlib/HttpUtils$1;)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 237
    invoke-direct {p0, p1}, Lcom/xunlei/downloadlib/HttpUtils$Response$Body;-><init>(Ljava/net/HttpURLConnection;)V

    return-void
.end method

.method private native readIO(Ljava/io/InputStream;)[B
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation
.end method


# virtual methods
.method public native bytes()[B
.end method

.method public native string()Ljava/lang/String;
.end method

.method public native string(Ljava/lang/String;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/UnsupportedEncodingException;
        }
    .end annotation
.end method
