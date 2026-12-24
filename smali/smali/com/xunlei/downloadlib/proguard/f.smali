.class Lcom/xunlei/downloadlib/proguard/f;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field final a:Ljava/lang/Throwable;

.field final b:Lcom/xunlei/downloadlib/proguard/d;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xcd

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/downloadlib/proguard/d;Ljava/lang/Throwable;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/downloadlib/proguard/f;->b:Lcom/xunlei/downloadlib/proguard/d;

    iput-object p2, p0, Lcom/xunlei/downloadlib/proguard/f;->a:Ljava/lang/Throwable;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
