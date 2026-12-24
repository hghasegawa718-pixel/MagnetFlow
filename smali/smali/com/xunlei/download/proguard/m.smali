.class public Lcom/xunlei/download/proguard/m;
.super Ljava/io/PrintWriter;


# instance fields
.field private final a:Ljava/lang/String;

.field private final b:I

.field private c:Ljava/lang/StringBuilder;

.field private d:[C

.field private e:I

.field private f:Z


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xa0

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Ljava/io/Writer;Ljava/lang/String;)V
    .locals 1

    const/4 v0, -0x1

    invoke-direct {p0, p1, p2, v0}, Lcom/xunlei/download/proguard/m;-><init>(Ljava/io/Writer;Ljava/lang/String;I)V

    return-void
.end method

.method public constructor <init>(Ljava/io/Writer;Ljava/lang/String;I)V
    .locals 0

    invoke-direct {p0, p1}, Ljava/io/PrintWriter;-><init>(Ljava/io/Writer;)V

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    iput-object p1, p0, Lcom/xunlei/download/proguard/m;->c:Ljava/lang/StringBuilder;

    const/4 p1, 0x1

    iput-boolean p1, p0, Lcom/xunlei/download/proguard/m;->f:Z

    iput-object p2, p0, Lcom/xunlei/download/proguard/m;->a:Ljava/lang/String;

    iput p3, p0, Lcom/xunlei/download/proguard/m;->b:I

    return-void
.end method

.method private native c()V
.end method


# virtual methods
.method public native a()V
.end method

.method public native a(Ljava/lang/String;I)V
.end method

.method public native a(Ljava/lang/String;Ljava/lang/Object;)V
.end method

.method public native b()V
.end method

.method public native write([CII)V
.end method
