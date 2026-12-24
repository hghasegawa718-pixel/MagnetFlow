.class public final enum Lcom/xunlei/download/proguard/ag;
.super Ljava/lang/Enum;


# annotations
.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/download/proguard/ag;",
        ">;"
    }
.end annotation


# static fields
.field public static final enum a:Lcom/xunlei/download/proguard/ag;

.field public static final enum b:Lcom/xunlei/download/proguard/ag;

.field public static final enum c:Lcom/xunlei/download/proguard/ag;

.field public static final enum d:Lcom/xunlei/download/proguard/ag;

.field private static final f:[Lcom/xunlei/download/proguard/ag;


# instance fields
.field private final e:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 10

    const/16 v0, 0x128

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/download/proguard/ag;

    const-string v1, "http/1.0"

    const-string v2, "HTTP_1_0"

    const/4 v3, 0x0

    invoke-direct {v0, v2, v3, v1}, Lcom/xunlei/download/proguard/ag;-><init>(Ljava/lang/String;ILjava/lang/String;)V

    sput-object v0, Lcom/xunlei/download/proguard/ag;->a:Lcom/xunlei/download/proguard/ag;

    new-instance v1, Lcom/xunlei/download/proguard/ag;

    const-string v2, "http/1.1"

    const-string v4, "HTTP_1_1"

    const/4 v5, 0x1

    invoke-direct {v1, v4, v5, v2}, Lcom/xunlei/download/proguard/ag;-><init>(Ljava/lang/String;ILjava/lang/String;)V

    sput-object v1, Lcom/xunlei/download/proguard/ag;->b:Lcom/xunlei/download/proguard/ag;

    new-instance v2, Lcom/xunlei/download/proguard/ag;

    const-string/jumbo v4, "spdy/3.1"

    const-string v6, "SPDY_3"

    const/4 v7, 0x2

    invoke-direct {v2, v6, v7, v4}, Lcom/xunlei/download/proguard/ag;-><init>(Ljava/lang/String;ILjava/lang/String;)V

    sput-object v2, Lcom/xunlei/download/proguard/ag;->c:Lcom/xunlei/download/proguard/ag;

    new-instance v4, Lcom/xunlei/download/proguard/ag;

    const-string v6, "h2"

    const-string v8, "HTTP_2"

    const/4 v9, 0x3

    invoke-direct {v4, v8, v9, v6}, Lcom/xunlei/download/proguard/ag;-><init>(Ljava/lang/String;ILjava/lang/String;)V

    sput-object v4, Lcom/xunlei/download/proguard/ag;->d:Lcom/xunlei/download/proguard/ag;

    const/4 v6, 0x4

    new-array v6, v6, [Lcom/xunlei/download/proguard/ag;

    aput-object v0, v6, v3

    aput-object v1, v6, v5

    aput-object v2, v6, v7

    aput-object v4, v6, v9

    sput-object v6, Lcom/xunlei/download/proguard/ag;->f:[Lcom/xunlei/download/proguard/ag;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;ILjava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            ")V"
        }
    .end annotation

    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    iput-object p3, p0, Lcom/xunlei/download/proguard/ag;->e:Ljava/lang/String;

    return-void
.end method

.method public static native a(Ljava/lang/String;)Lcom/xunlei/download/proguard/ag;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation
.end method

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/download/proguard/ag;
.end method

.method public static native values()[Lcom/xunlei/download/proguard/ag;
.end method


# virtual methods
.method public final native toString()Ljava/lang/String;
.end method
