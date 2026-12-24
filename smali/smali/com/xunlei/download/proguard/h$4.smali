.class Lcom/xunlei/download/proguard/h$4;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/download/proguard/h;->a(JILjava/lang/String;Ljava/lang/String;Ljava/lang/String;II)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final a:J

.field final b:I

.field final c:Lcom/xunlei/downloadlib/parameter/ServerResourceParam;

.field final d:Lcom/xunlei/download/proguard/h;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xc1

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/download/proguard/h;JILcom/xunlei/downloadlib/parameter/ServerResourceParam;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/proguard/h$4;->d:Lcom/xunlei/download/proguard/h;

    iput-wide p2, p0, Lcom/xunlei/download/proguard/h$4;->a:J

    iput p4, p0, Lcom/xunlei/download/proguard/h$4;->b:I

    iput-object p5, p0, Lcom/xunlei/download/proguard/h$4;->c:Lcom/xunlei/downloadlib/parameter/ServerResourceParam;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
