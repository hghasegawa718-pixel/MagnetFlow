.class Lcom/xunlei/download/proguard/h$b;
.super Landroid/content/BroadcastReceiver;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/h;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = "b"
.end annotation


# instance fields
.field final a:Lcom/xunlei/download/proguard/h;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xd1

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>(Lcom/xunlei/download/proguard/h;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/proguard/h$b;->a:Lcom/xunlei/download/proguard/h;

    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/xunlei/download/proguard/h;Lcom/xunlei/download/proguard/h$1;)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/xunlei/download/proguard/h$b;-><init>(Lcom/xunlei/download/proguard/h;)V

    return-void
.end method


# virtual methods
.method public native onReceive(Landroid/content/Context;Landroid/content/Intent;)V
.end method
