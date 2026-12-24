.class public final Lcom/xunlei/download/proguard/ad;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/proguard/ad$a;
    }
.end annotation


# instance fields
.field private final a:[Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x11a

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>(Lcom/xunlei/download/proguard/ad$a;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    invoke-static {p1}, Lcom/xunlei/download/proguard/ad$a;->a(Lcom/xunlei/download/proguard/ad$a;)Ljava/util/List;

    move-result-object v0

    invoke-static {p1}, Lcom/xunlei/download/proguard/ad$a;->a(Lcom/xunlei/download/proguard/ad$a;)Ljava/util/List;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/List;->size()I

    move-result p1

    new-array p1, p1, [Ljava/lang/String;

    invoke-interface {v0, p1}, Ljava/util/List;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;

    move-result-object p1

    check-cast p1, [Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/proguard/ad;->a:[Ljava/lang/String;

    return-void
.end method

.method synthetic constructor <init>(Lcom/xunlei/download/proguard/ad$a;Lcom/xunlei/download/proguard/ad$1;)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/xunlei/download/proguard/ad;-><init>(Lcom/xunlei/download/proguard/ad$a;)V

    return-void
.end method

.method private constructor <init>([Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/download/proguard/ad;->a:[Ljava/lang/String;

    return-void
.end method

.method public static native a(Ljava/util/Map;)Lcom/xunlei/download/proguard/ad;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Lcom/xunlei/download/proguard/ad;"
        }
    .end annotation
.end method

.method public static varargs native a([Ljava/lang/String;)Lcom/xunlei/download/proguard/ad;
.end method

.method private static native a([Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method


# virtual methods
.method public final native a()I
.end method

.method public final native a(Ljava/lang/String;J)Ljava/lang/Long;
.end method

.method public final native a(I)Ljava/lang/String;
.end method

.method public final native a(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public final native b(I)Ljava/lang/String;
.end method

.method public final native b(Ljava/lang/String;)Ljava/util/Date;
.end method

.method public final native b()Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end method

.method public final native c()Lcom/xunlei/download/proguard/ad$a;
.end method

.method public final native c(Ljava/lang/String;)Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end method

.method public final native toString()Ljava/lang/String;
.end method
