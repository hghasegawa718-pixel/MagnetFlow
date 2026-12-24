.class public Lcom/xunlei/downloadlib/parameter/PeerResourceParam;
.super Ljava/lang/Object;


# static fields
.field public static final PEER_RES_TYPE_DCDN:I = 0x5

.field public static final PEER_RES_TYPE_LAN:I = 0x8

.field public static final PEER_RES_TYPE_NORMAL:I = 0x3


# instance fields
.field public mCapabilityFlag:I

.field public mInternalIp:I

.field public mJmpKey:Ljava/lang/String;

.field public mPeerId:Ljava/lang/String;

.field public mResLevel:I

.field public mResPriority:I

.field public mResType:I

.field public mTcpPort:I

.field public mUdpPort:I

.field public mUserId:J

.field public mVipCdnAuth:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x8d

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;IIIIIII)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mPeerId:Ljava/lang/String;

    iput-wide p2, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mUserId:J

    iput-object p4, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mJmpKey:Ljava/lang/String;

    iput-object p5, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mVipCdnAuth:Ljava/lang/String;

    iput p6, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mInternalIp:I

    iput p7, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mTcpPort:I

    iput p8, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mUdpPort:I

    iput p9, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mResLevel:I

    iput p10, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mResPriority:I

    iput p11, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mCapabilityFlag:I

    iput p12, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mResType:I

    return-void
.end method


# virtual methods
.method public native checkMemberVar()Z
.end method

.method public native setCapabilityFlag(I)V
.end method

.method public native setInternalIp(I)V
.end method

.method public native setJmpKey(Ljava/lang/String;)V
.end method

.method public native setPeerId(Ljava/lang/String;)V
.end method

.method public native setResLevel(I)V
.end method

.method public native setResPriority(I)V
.end method

.method public native setResType(I)V
.end method

.method public native setTcpPort(I)V
.end method

.method public native setUdpPort(I)V
.end method

.method public native setUserId(J)V
.end method

.method public native setVipCdnAuth(Ljava/lang/String;)V
.end method
