.class public final Lcom/xunlei/downloadlib/PeerSpeedLimitSink;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/downloadlib/PeerSpeedLimitSink$FileListener;,
        Lcom/xunlei/downloadlib/PeerSpeedLimitSink$Listener;
    }
.end annotation


# static fields
.field private static volatile fileListener:Lcom/xunlei/downloadlib/PeerSpeedLimitSink$FileListener;

.field private static volatile listener:Lcom/xunlei/downloadlib/PeerSpeedLimitSink$Listener;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x77

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 49
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static native dispatch(JLjava/lang/String;IJ)V
.end method

.method public static native onPeerSpeedLimit(J)V
.end method

.method public static native onPeerSpeedLimit(JJ)V
.end method

.method public static native onPeerSpeedLimit(JLjava/lang/String;IJ)V
.end method

.method public static native setFileListener(Lcom/xunlei/downloadlib/PeerSpeedLimitSink$FileListener;)V
.end method

.method public static native setListener(Lcom/xunlei/downloadlib/PeerSpeedLimitSink$Listener;)V
.end method
