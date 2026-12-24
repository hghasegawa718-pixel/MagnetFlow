.class public Lcom/xunlei/download/proguard/u;
.super Ljava/lang/Object;


# static fields
.field private static a:Lcom/xunlei/download/proguard/u;


# instance fields
.field private final b:Ljava/util/HashSet;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashSet<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x62

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/download/proguard/u;

    invoke-direct {v0}, Lcom/xunlei/download/proguard/u;-><init>()V

    sput-object v0, Lcom/xunlei/download/proguard/u;->a:Lcom/xunlei/download/proguard/u;

    return-void
.end method

.method private constructor <init>()V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/HashSet;

    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/u;->b:Ljava/util/HashSet;

    return-void
.end method

.method public static native a()Lcom/xunlei/download/proguard/u;
.end method


# virtual methods
.method public native a(JI)V
.end method

.method public native b(JI)Z
.end method

.method public native c(JI)Ljava/lang/String;
.end method
