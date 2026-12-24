.class public Lcom/xunlei/downloadlib/Daemon;
.super Ljava/lang/Object;


# static fields
.field private static looper:Landroid/os/Looper;

.field private static volatile shouldStop:Z

.field private static thread:Ljava/lang/Thread;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xe1

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 15
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method static synthetic access$000()Z
    .locals 1

    .line 10
    sget-boolean v0, Lcom/xunlei/downloadlib/Daemon;->shouldStop:Z

    return v0
.end method

.method public static native looper()Landroid/os/Looper;
.end method

.method public static native start()V
.end method

.method public static native stop()V
.end method
