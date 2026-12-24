.class Lcom/xunlei/downloadlib/proguard/e;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field final a:Lcom/xunlei/downloadlib/proguard/b;

.field final b:Ljava/lang/String;

.field final c:Ljava/lang/String;

.field final d:Lcom/xunlei/downloadlib/proguard/d;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xce

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/downloadlib/proguard/d;Lcom/xunlei/downloadlib/proguard/b;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/downloadlib/proguard/e;->d:Lcom/xunlei/downloadlib/proguard/d;

    iput-object p2, p0, Lcom/xunlei/downloadlib/proguard/e;->a:Lcom/xunlei/downloadlib/proguard/b;

    iput-object p3, p0, Lcom/xunlei/downloadlib/proguard/e;->b:Ljava/lang/String;

    iput-object p4, p0, Lcom/xunlei/downloadlib/proguard/e;->c:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
