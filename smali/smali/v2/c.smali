.class public final Lv2/c;
.super Ljava/lang/Object;
.source ""


# direct methods
.method public static a(Lcom/xunlei/downloadlib/parameter/BtSubTaskDetail;)Lcom/yicu/yichujifa/pro/downplugin/param/BtSubTaskDetail;
    .registers 3

    new-instance v0, Lcom/yicu/yichujifa/pro/downplugin/param/BtSubTaskDetail;

    invoke-direct {v0}, Lcom/yicu/yichujifa/pro/downplugin/param/BtSubTaskDetail;-><init>()V

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/BtSubTaskDetail;->mFileIndex:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/BtSubTaskDetail;->mFileIndex:I

    iget-boolean v1, p0, Lcom/xunlei/downloadlib/parameter/BtSubTaskDetail;->mIsSelect:Z

    iput-boolean v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/BtSubTaskDetail;->mIsSelect:Z

    iget-object p0, p0, Lcom/xunlei/downloadlib/parameter/BtSubTaskDetail;->mTaskInfo:Lcom/xunlei/downloadlib/parameter/XLTaskInfo;

    if-eqz p0, :cond_16

    invoke-static {p0}, Lv2/c;->d(Lcom/xunlei/downloadlib/parameter/XLTaskInfo;)Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;

    move-result-object p0

    goto :goto_17

    :cond_16
    const/4 p0, 0x0

    :goto_17
    iput-object p0, v0, Lcom/yicu/yichujifa/pro/downplugin/param/BtSubTaskDetail;->mTaskInfo:Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;

    return-object v0
.end method

.method public static b(Lcom/xunlei/downloadlib/parameter/TorrentFileInfo;)Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;
    .registers 4

    new-instance v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;

    invoke-direct {v0}, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;-><init>()V

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/TorrentFileInfo;->mFileIndex:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;->mFileIndex:I

    iget-object v1, p0, Lcom/xunlei/downloadlib/parameter/TorrentFileInfo;->mFileName:Ljava/lang/String;

    iput-object v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;->mFileName:Ljava/lang/String;

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/TorrentFileInfo;->mFileSize:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;->mFileSize:J

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/TorrentFileInfo;->mRealIndex:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;->mRealIndex:I

    iget-object p0, p0, Lcom/xunlei/downloadlib/parameter/TorrentFileInfo;->mSubPath:Ljava/lang/String;

    iput-object p0, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;->mSubPath:Ljava/lang/String;

    return-object v0
.end method

.method public static c(Lcom/xunlei/downloadlib/parameter/TorrentInfo;)Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;
    .registers 8

    new-instance v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;

    invoke-direct {v0}, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;-><init>()V

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/TorrentInfo;->mFileCount:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;->mFileCount:I

    iget-object v1, p0, Lcom/xunlei/downloadlib/parameter/TorrentInfo;->mInfoHash:Ljava/lang/String;

    iput-object v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;->mInfoHash:Ljava/lang/String;

    iget-boolean v1, p0, Lcom/xunlei/downloadlib/parameter/TorrentInfo;->mIsMultiFiles:Z

    iput-boolean v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;->mIsMultiFiles:Z

    iget-object v1, p0, Lcom/xunlei/downloadlib/parameter/TorrentInfo;->mMultiFileBaseFolder:Ljava/lang/String;

    iput-object v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;->mMultiFileBaseFolder:Ljava/lang/String;

    iget-object p0, p0, Lcom/xunlei/downloadlib/parameter/TorrentInfo;->mSubFileInfo:[Lcom/xunlei/downloadlib/parameter/TorrentFileInfo;

    const/4 v1, 0x0

    if-eqz p0, :cond_59

    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    array-length v3, p0

    const/4 v4, 0x0

    const/4 v5, 0x0

    :goto_22
    if-ge v5, v3, :cond_36

    aget-object v6, p0, v5

    if-eqz v6, :cond_2d

    invoke-static {v6}, Lv2/c;->b(Lcom/xunlei/downloadlib/parameter/TorrentFileInfo;)Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;

    move-result-object v6

    goto :goto_2e

    :cond_2d
    move-object v6, v1

    :goto_2e
    if-eqz v6, :cond_33

    invoke-virtual {v2, v6}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_33
    add-int/lit8 v5, v5, 0x1

    goto :goto_22

    :cond_36
    new-array p0, v4, [Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;

    invoke-virtual {v2, p0}, Ljava/util/ArrayList;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;

    move-result-object p0

    if-eqz p0, :cond_42

    move-object v1, p0

    check-cast v1, [Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;

    goto :goto_59

    :cond_42
    new-instance p0, Ljava/lang/NullPointerException;

    const/16 v0, 0x34

    new-array v0, v0, [B

    fill-array-data v0, :array_5c

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_7a

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Ljava/lang/NullPointerException;-><init>(Ljava/lang/String;)V

    throw p0

    :cond_59
    :goto_59
    iput-object v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;->mSubFileInfo:[Lcom/yicu/yichujifa/pro/downplugin/param/TorrentFileInfo;

    return-object v0

    :array_5c
    .array-data 1
        -0x55t
        0x2et
        -0x57t
        0x37t
        -0x1bt
        0x38t
        -0x5ct
        0x35t
        -0x55t
        0x34t
        -0x4ft
        0x7bt
        -0x59t
        0x3et
        -0x1bt
        0x38t
        -0x5ct
        0x28t
        -0x4ft
        0x7bt
        -0x4ft
        0x34t
        -0x1bt
        0x35t
        -0x56t
        0x35t
        -0x18t
        0x35t
        -0x50t
        0x37t
        -0x57t
        0x7bt
        -0x4ft
        0x22t
        -0x4bt
        0x3et
        -0x1bt
        0x30t
        -0x56t
        0x2ft
        -0x57t
        0x32t
        -0x55t
        0x75t
        -0x7ct
        0x29t
        -0x49t
        0x3at
        -0x44t
        0x67t
        -0x6ft
        0x65t
    .end array-data

    :array_7a
    .array-data 1
        -0x3bt
        0x5bt
    .end array-data
.end method

.method public static d(Lcom/xunlei/downloadlib/parameter/XLTaskInfo;)Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;
    .registers 4

    new-instance v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;

    invoke-direct {v0}, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;-><init>()V

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mAddedHighSourceState:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mAddedHighSourceState:I

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mAdditionalResCount:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mAdditionalResCount:I

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mAdditionalResDCDNBytes:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mAdditionalResDCDNBytes:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mAdditionalResDCDNSpeed:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mAdditionalResDCDNSpeed:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mAdditionalResPeerBytes:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mAdditionalResPeerBytes:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mAdditionalResPeerSpeed:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mAdditionalResPeerSpeed:J

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mAdditionalResType:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mAdditionalResType:I

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mAdditionalResVipRecvBytes:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mAdditionalResVipRecvBytes:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mAdditionalResVipSpeed:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mAdditionalResVipSpeed:J

    iget-object v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mCid:Ljava/lang/String;

    iput-object v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mCid:Ljava/lang/String;

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mDownloadSize:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mDownloadSize:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mDownloadSpeed:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mDownloadSpeed:J

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mErrorCode:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mErrorCode:I

    iget-object v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mFileName:Ljava/lang/String;

    iput-object v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mFileName:Ljava/lang/String;

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mFileSize:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mFileSize:J

    iget-object v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mGcid:Ljava/lang/String;

    iput-object v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mGcid:Ljava/lang/String;

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mInfoLen:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mInfoLen:I

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mOriginRecvBytes:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mOriginRecvBytes:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mOriginSpeed:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mOriginSpeed:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mP2PRecvBytes:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mP2PRecvBytes:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mP2PSpeed:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mP2PSpeed:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mP2SRecvBytes:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mP2SRecvBytes:J

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mP2SSpeed:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mP2SSpeed:J

    iget v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mQueryIndexStatus:I

    iput v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mQueryIndexStatus:I

    iget-wide v1, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mTaskId:J

    iput-wide v1, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mTaskId:J

    iget p0, p0, Lcom/xunlei/downloadlib/parameter/XLTaskInfo;->mTaskStatus:I

    iput p0, v0, Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;->mTaskStatus:I

    return-object v0
.end method
