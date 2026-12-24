.class public final Lcom/xunlei/download/proguard/ad$a;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/ad;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "a"
.end annotation


# instance fields
.field private final a:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xc7

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/ArrayList;

    const/16 v1, 0x14

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(I)V

    iput-object v0, p0, Lcom/xunlei/download/proguard/ad$a;->a:Ljava/util/List;

    return-void
.end method

.method static synthetic a(Lcom/xunlei/download/proguard/ad$a;)Ljava/util/List;
    .locals 0

    iget-object p0, p0, Lcom/xunlei/download/proguard/ad$a;->a:Ljava/util/List;

    return-object p0
.end method

.method private native c(Ljava/lang/String;Ljava/lang/String;)Lcom/xunlei/download/proguard/ad$a;
.end method


# virtual methods
.method final native a(Ljava/lang/String;)Lcom/xunlei/download/proguard/ad$a;
.end method

.method public final native a(Ljava/lang/String;Ljava/lang/String;)Lcom/xunlei/download/proguard/ad$a;
.end method

.method public final native a()Lcom/xunlei/download/proguard/ad;
.end method

.method public final native b(Ljava/lang/String;)Lcom/xunlei/download/proguard/ad$a;
.end method

.method public final native b(Ljava/lang/String;Ljava/lang/String;)Lcom/xunlei/download/proguard/ad$a;
.end method

.method public final native c(Ljava/lang/String;)Lcom/xunlei/download/proguard/ad$a;
.end method

.method public final native d(Ljava/lang/String;)Ljava/lang/String;
.end method
