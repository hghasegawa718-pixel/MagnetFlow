.class public Lcom/xunlei/downloadlib/HttpUtils$Request;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/HttpUtils;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "Request"
.end annotation


# static fields
.field public static final WWW_ENCODE:Ljava/lang/String; = "application/x-www-form-urlencoded"

.field public static final WWW_ENCODE_utf_8:Ljava/lang/String; = "application/x-www-form-urlencoded; charset=UTF-8"


# instance fields
.field private contents:[B

.field private header:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private method:Ljava/lang/String;

.field private redirect:Z

.field private url:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x129

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 283
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string v0, "GET"

    .line 287
    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Request;->method:Ljava/lang/String;

    const/4 v0, 0x0

    new-array v0, v0, [B

    .line 288
    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Request;->contents:[B

    const/4 v0, 0x1

    .line 289
    iput-boolean v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Request;->redirect:Z

    .line 290
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/xunlei/downloadlib/HttpUtils$Request;->header:Ljava/util/Map;

    return-void
.end method


# virtual methods
.method public native contentByte([B)Lcom/xunlei/downloadlib/HttpUtils$Request;
.end method

.method public native contentString(Ljava/lang/String;)Lcom/xunlei/downloadlib/HttpUtils$Request;
.end method

.method public native exec()Lcom/xunlei/downloadlib/HttpUtils$Response;
.end method

.method public native get()Lcom/xunlei/downloadlib/HttpUtils$Request;
.end method

.method public native header(Ljava/lang/String;Ljava/lang/String;)Lcom/xunlei/downloadlib/HttpUtils$Request;
.end method

.method public native header(Ljava/util/Map;)Lcom/xunlei/downloadlib/HttpUtils$Request;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Lcom/xunlei/downloadlib/HttpUtils$Request;"
        }
    .end annotation
.end method

.method public native post()Lcom/xunlei/downloadlib/HttpUtils$Request;
.end method

.method public native redirect(Z)Lcom/xunlei/downloadlib/HttpUtils$Request;
.end method

.method public native timeOut(I)Lcom/xunlei/downloadlib/HttpUtils$Request;
.end method

.method public native url(Ljava/lang/String;)Lcom/xunlei/downloadlib/HttpUtils$Request;
.end method
