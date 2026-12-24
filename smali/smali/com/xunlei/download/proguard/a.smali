.class Lcom/xunlei/download/proguard/a;
.super Ljava/lang/Object;


# static fields
.field static final a:[Z

.field static final b:[I

.field static final c:[J

.field static final d:[Ljava/lang/Object;


# direct methods
.method static constructor <clinit>()V
    .locals 2

    const/16 v0, 0xb2

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    const/4 v0, 0x0

    new-array v1, v0, [Z

    sput-object v1, Lcom/xunlei/download/proguard/a;->a:[Z

    new-array v1, v0, [I

    sput-object v1, Lcom/xunlei/download/proguard/a;->b:[I

    new-array v1, v0, [J

    sput-object v1, Lcom/xunlei/download/proguard/a;->c:[J

    new-array v0, v0, [Ljava/lang/Object;

    sput-object v0, Lcom/xunlei/download/proguard/a;->d:[Ljava/lang/Object;

    return-void
.end method

.method constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static native a([III)I
.end method

.method static native a([JIJ)I
.end method
