.class Lcom/xunlei/download/proguard/h$4$1;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/download/proguard/h$4;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final a:J

.field final b:Lcom/xunlei/download/proguard/h$4;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x108

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/download/proguard/h$4;J)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/proguard/h$4$1;->b:Lcom/xunlei/download/proguard/h$4;

    iput-wide p2, p0, Lcom/xunlei/download/proguard/h$4$1;->a:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
