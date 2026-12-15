.class public Lcom/xunlei/downloadlib/parameter/PeerResourceParam;
.super Ljava/lang/Object;
.source ""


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
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;JLjava/lang/String;Ljava/lang/String;IIIIIII)V
    .registers 13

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
.method public checkMemberVar()Z
    .registers 3

    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mPeerId:Ljava/lang/String;

    const/4 v1, 0x0

    if-nez v0, :cond_6

    return v1

    :cond_6
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mJmpKey:Ljava/lang/String;

    if-nez v0, :cond_b

    return v1

    :cond_b
    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mVipCdnAuth:Ljava/lang/String;

    if-nez v0, :cond_10

    return v1

    :cond_10
    const/4 v0, 0x1

    return v0
.end method

.method public setCapabilityFlag(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mCapabilityFlag:I

    return-void
.end method

.method public setInternalIp(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mInternalIp:I

    return-void
.end method

.method public setJmpKey(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mJmpKey:Ljava/lang/String;

    return-void
.end method

.method public setPeerId(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mPeerId:Ljava/lang/String;

    return-void
.end method

.method public setResLevel(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mResLevel:I

    return-void
.end method

.method public setResPriority(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mResPriority:I

    return-void
.end method

.method public setResType(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mResType:I

    return-void
.end method

.method public setTcpPort(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mTcpPort:I

    return-void
.end method

.method public setUdpPort(I)V
    .registers 2

    iput p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mUdpPort:I

    return-void
.end method

.method public setUserId(J)V
    .registers 3

    iput-wide p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mUserId:J

    return-void
.end method

.method public setVipCdnAuth(Ljava/lang/String;)V
    .registers 2

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/PeerResourceParam;->mVipCdnAuth:Ljava/lang/String;

    return-void
.end method
