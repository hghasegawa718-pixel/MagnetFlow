.class Lcom/xunlei/download/proguard/r$1;
.super Ljava/lang/Thread;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/download/proguard/r;->c()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final a:Lcom/xunlei/download/proguard/r;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x109

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/download/proguard/r;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/proguard/r$1;->a:Lcom/xunlei/download/proguard/r;

    invoke-direct {p0}, Ljava/lang/Thread;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
