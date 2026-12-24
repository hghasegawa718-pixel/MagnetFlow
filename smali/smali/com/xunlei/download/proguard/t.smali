.class public Lcom/xunlei/download/proguard/t;
.super Ljava/lang/Object;


# static fields
.field private static a:Lcom/xunlei/download/proguard/t;


# instance fields
.field private final b:Ljava/util/HashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashMap<",
            "Ljava/lang/Long;",
            "Ljava/lang/Long;",
            ">;"
        }
    .end annotation
.end field

.field private final c:Ljava/lang/Object;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x64

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/download/proguard/t;

    invoke-direct {v0}, Lcom/xunlei/download/proguard/t;-><init>()V

    sput-object v0, Lcom/xunlei/download/proguard/t;->a:Lcom/xunlei/download/proguard/t;

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/t;->b:Ljava/util/HashMap;

    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/t;->c:Ljava/lang/Object;

    return-void
.end method

.method public static native a()Lcom/xunlei/download/proguard/t;
.end method


# virtual methods
.method public native a(J)V
.end method

.method public native a(JJ)V
.end method

.method public native b()V
.end method

.method public native b(J)Z
.end method

.method public native c(J)J
.end method

.method public native c()Z
.end method

.method public native d()Z
.end method
