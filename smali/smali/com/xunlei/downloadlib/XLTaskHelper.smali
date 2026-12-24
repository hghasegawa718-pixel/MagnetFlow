.class public Lcom/xunlei/downloadlib/XLTaskHelper;
.super Ljava/lang/Object;


# static fields
.field private static final INSTANCE:Lcom/xunlei/downloadlib/XLTaskHelper;

.field public static final PEER_INJECTION_MODE_AUTO:I = 0x0

.field public static final PEER_INJECTION_MODE_MANUAL:I = 0x1


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x5a

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    const-string v0, "python-native"

    .line 21
    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V

    .line 28
    new-instance v0, Lcom/xunlei/downloadlib/XLTaskHelper;

    invoke-direct {v0}, Lcom/xunlei/downloadlib/XLTaskHelper;-><init>()V

    sput-object v0, Lcom/xunlei/downloadlib/XLTaskHelper;->INSTANCE:Lcom/xunlei/downloadlib/XLTaskHelper;

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 13
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native addPeerApiHeader(Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static native addPeerApiHeaders(Ljava/util/Map;)V
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation
.end method

.method public static native addPeerApiParam(Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static native addPeerApiParams(Ljava/util/Map;)V
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation
.end method

.method public static native getInstance()Lcom/xunlei/downloadlib/XLTaskHelper;
.end method

.method public static native init(Landroid/content/Context;)I
.end method

.method public static native init2(Landroid/content/Context;)Z
.end method

.method private native postDeleteTask(Ljava/lang/String;)V
.end method

.method public static native resetPeerApiConfig()V
.end method

.method public static native setPeerInjectionMode(I)I
.end method


# virtual methods
.method public synchronized native addMagnetTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)J
.end method

.method public synchronized native addThunderCookieTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J
.end method

.method public synchronized native addThunderTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J
.end method

.method public synchronized native addTorrentTask(Ljava/lang/String;Ljava/lang/String;[I)J
.end method

.method public synchronized native addVodCookieTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J
.end method

.method public synchronized native addVodTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J
.end method

.method public synchronized native deleteTask(JLjava/lang/String;)V
.end method

.method public synchronized native getBtSubTaskInfo(JI)Lcom/xunlei/downloadlib/parameter/BtSubTaskDetail;
.end method

.method public native getContext()Landroid/content/Context;
.end method

.method public synchronized native getFileName(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public synchronized native getLocalUrl(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public synchronized native getTaskInfo(J)Lcom/xunlei/downloadlib/parameter/XLTaskInfo;
.end method

.method public synchronized native getTorrentInfo(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/TorrentInfo;
.end method

.method public synchronized native stopTask(J)V
.end method

.method public synchronized native triggerPeerInjection(JLjava/lang/String;[I)I
.end method
