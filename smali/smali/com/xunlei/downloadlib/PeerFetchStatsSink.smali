.class public final Lcom/xunlei/downloadlib/PeerFetchStatsSink;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/downloadlib/PeerFetchStatsSink$Listener;
    }
.end annotation


# static fields
.field private static volatile sListener:Lcom/xunlei/downloadlib/PeerFetchStatsSink$Listener;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x48

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 47
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native getListener()Lcom/xunlei/downloadlib/PeerFetchStatsSink$Listener;
.end method

.method public static native onPeerFetchStats(Lcom/xunlei/downloadlib/PeerFetchStats;)V
.end method

.method public static native setListener(Lcom/xunlei/downloadlib/PeerFetchStatsSink$Listener;)V
.end method
