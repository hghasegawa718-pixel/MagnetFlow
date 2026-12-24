.class public Lcom/xunlei/download/proguard/p;
.super Ljava/lang/Object;

# interfaces
.implements Lcom/xunlei/download/proguard/s;


# instance fields
.field private a:Landroid/content/Context;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xa9

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/download/proguard/p;->a:Landroid/content/Context;

    return-void
.end method


# virtual methods
.method public native a()J
.end method

.method public native a(I)Landroid/net/NetworkInfo;
.end method

.method public native a(Landroid/content/Intent;)V
.end method

.method public native a(ILjava/lang/String;)Z
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/content/pm/PackageManager$NameNotFoundException;
        }
    .end annotation
.end method

.method public native b()Z
.end method

.method public native c()Z
.end method

.method public native d()Ljava/lang/Long;
.end method

.method public native e()Ljava/lang/Long;
.end method
