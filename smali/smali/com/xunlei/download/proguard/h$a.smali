.class Lcom/xunlei/download/proguard/h$a;
.super Landroid/database/ContentObserver;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/h;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = "a"
.end annotation


# instance fields
.field final a:Lcom/xunlei/download/proguard/h;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xd5

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Lcom/xunlei/download/proguard/h;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/proguard/h$a;->a:Lcom/xunlei/download/proguard/h;

    const/4 p1, 0x0

    invoke-direct {p0, p1}, Landroid/database/ContentObserver;-><init>(Landroid/os/Handler;)V

    return-void
.end method


# virtual methods
.method public native onChange(Z)V
.end method
