.class public Lcom/xunlei/download/proguard/b;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Cloneable;


# instance fields
.field private a:[J

.field private b:[J

.field private c:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x97

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    const/16 v0, 0xa

    invoke-direct {p0, v0}, Lcom/xunlei/download/proguard/b;-><init>(I)V

    return-void
.end method

.method public constructor <init>(I)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    if-nez p1, :cond_0

    sget-object p1, Lcom/xunlei/download/proguard/a;->c:[J

    iput-object p1, p0, Lcom/xunlei/download/proguard/b;->a:[J

    sget-object p1, Lcom/xunlei/download/proguard/a;->c:[J

    iput-object p1, p0, Lcom/xunlei/download/proguard/b;->b:[J

    goto :goto_0

    :cond_0
    invoke-direct {p0, p1}, Lcom/xunlei/download/proguard/b;->e(I)I

    move-result p1

    new-array v0, p1, [J

    iput-object v0, p0, Lcom/xunlei/download/proguard/b;->a:[J

    new-array p1, p1, [J

    iput-object p1, p0, Lcom/xunlei/download/proguard/b;->b:[J

    :goto_0
    const/4 p1, 0x0

    iput p1, p0, Lcom/xunlei/download/proguard/b;->c:I

    return-void
.end method

.method private native d(I)V
.end method

.method private native e(I)I
.end method


# virtual methods
.method public native a(J)J
.end method

.method public native a(JJ)J
.end method

.method public native a()Lcom/xunlei/download/proguard/b;
.end method

.method public native a(I)V
.end method

.method public native b()I
.end method

.method public native b(I)J
.end method

.method public native b(J)V
.end method

.method public native b(JJ)V
.end method

.method public native c(J)I
.end method

.method public native c(I)J
.end method

.method public native c()V
.end method

.method public native c(JJ)V
.end method

.method public synthetic clone()Ljava/lang/Object;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/CloneNotSupportedException;
        }
    .end annotation

    invoke-virtual {p0}, Lcom/xunlei/download/proguard/b;->a()Lcom/xunlei/download/proguard/b;

    move-result-object v0

    return-object v0
.end method

.method public native d(J)I
.end method

.method public native toString()Ljava/lang/String;
.end method
