.class Lcom/xunlei/download/proguard/h$3;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/download/proguard/h;->a(Landroid/os/Bundle;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final a:J

.field final b:I

.field final c:Ljava/lang/String;

.field final d:J

.field final e:I

.field final f:Lcom/xunlei/download/proguard/h;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xc2

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/download/proguard/h;JILjava/lang/String;JI)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/proguard/h$3;->f:Lcom/xunlei/download/proguard/h;

    iput-wide p2, p0, Lcom/xunlei/download/proguard/h$3;->a:J

    iput p4, p0, Lcom/xunlei/download/proguard/h$3;->b:I

    iput-object p5, p0, Lcom/xunlei/download/proguard/h$3;->c:Ljava/lang/String;

    iput-wide p6, p0, Lcom/xunlei/download/proguard/h$3;->d:J

    iput p8, p0, Lcom/xunlei/download/proguard/h$3;->e:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
