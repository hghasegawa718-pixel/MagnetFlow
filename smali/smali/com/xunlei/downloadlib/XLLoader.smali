.class public Lcom/xunlei/downloadlib/XLLoader;
.super Ljava/lang/Object;


# static fields
.field private static final LIBRARY_FILE_SUFFIX:Ljava/lang/String; = "/libxl_thunder_sdk.so"

.field private static final LIBRARY_NAME:Ljava/lang/String; = "xl_thunder_sdk"

.field private static final TAG:Ljava/lang/String; = "XLLoader"


# direct methods
.method public constructor <init>()V
    .registers 2

    .line 40
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string/jumbo v0, "xl_thunder_sdk"

    .line 41
    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .registers 3

    .line 48
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string/jumbo v0, "xl_thunder_sdk"

    .line 49
    invoke-static {p1, v0}, Lcom/xunlei/downloadlib/android/ReLinker;->loadLibrary(Landroid/content/Context;Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;)V
    .registers 3

    .line 56
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    if-eqz p1, :cond_19

    .line 58
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, "/libxl_thunder_sdk.so"

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Ljava/lang/System;->load(Ljava/lang/String;)V

    :cond_19
    return-void
.end method


# virtual methods
.method public native addBatchDcdnPeerRes(JIJ[Lcom/xunlei/downloadlib/parameter/DcdnPeerResParam;)I
.end method

.method public native addBtTrackerNodes(JLjava/lang/String;)I
.end method

.method public native addPeerResource(JLjava/lang/String;JLjava/lang/String;Ljava/lang/String;IIIIIII)I
.end method

.method public native addServerResource(JILjava/lang/String;Ljava/lang/String;Ljava/lang/String;III)I
.end method

.method public native btAddPeerResource(JILjava/lang/String;JLjava/lang/String;Ljava/lang/String;IIIIIII)I
.end method

.method public native btRemoveAddedResource(JII)I
.end method

.method public native changeOriginRes(JLjava/lang/String;)I
.end method

.method public native clearTaskFile(Ljava/lang/String;)I
.end method

.method public native createBtMagnetTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createBtTask(Ljava/lang/String;Ljava/lang/String;IIILcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createCDNTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IILcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createCIDTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JIILcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createEmuleTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IILcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createHLSTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;JIIILcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createP2spTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IILcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createShortVideoTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IIILcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createVodTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IIILcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native deselectBtSubTask(JLcom/xunlei/downloadlib/parameter/BtIndexSet;)I
.end method

.method public native enterPrefetchMode(J)I
.end method

.method public native getBtSubTaskInfo(JILcom/xunlei/downloadlib/parameter/BtSubTaskDetail;)I
.end method

.method public native getBtSubTaskStatus(JLcom/xunlei/downloadlib/parameter/BtTaskStatus;II)I
.end method

.method public native getDownloadHeader(JLcom/xunlei/downloadlib/parameter/GetDownloadHead;)I
.end method

.method public native getDownloadLibVersion(Lcom/xunlei/downloadlib/parameter/GetDownloadLibVersion;)I
.end method

.method public native getDownloadRangeInfo(JILcom/xunlei/downloadlib/parameter/XLRangeInfo;)I
.end method

.method public native getFileNameFromUrl(Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/GetFileName;)I
.end method

.method public native getFirstMediaState(JILcom/xunlei/downloadlib/parameter/XLFirstMediaState;)I
.end method

.method public native getLocalUrl(Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/XLTaskLocalUrl;)I
.end method

.method public native getMaxDownloadSpeed(Lcom/xunlei/downloadlib/parameter/MaxDownloadSpeedParam;)I
.end method

.method public native getNameFromUrl(Ljava/lang/String;Ljava/lang/String;)I
.end method

.method public native getPremiumResInfo(JILcom/xunlei/downloadlib/parameter/XLPremiumResInfo;)I
.end method

.method public native getSessionInfoByUrl(Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/XLSessionInfo;)I
.end method

.method public native getSettingBoolean(Ljava/lang/String;Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/GetBooleanParam;Z)I
.end method

.method public native getTaskInfo(JILcom/xunlei/downloadlib/parameter/XLTaskInfo;)I
.end method

.method public native getTaskInfoEx(JLcom/xunlei/downloadlib/parameter/XLTaskInfoEx;)I
.end method

.method public native getTorrentInfo(Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/TorrentInfo;)I
.end method

.method public native getUploadInfo(Lcom/xunlei/downloadlib/parameter/UploadInfo;)I
.end method

.method public native getUrlQuickInfo(JLcom/xunlei/downloadlib/parameter/UrlQuickInfo;)I
.end method

.method public native init(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;II)I
.end method

.method public native isLogTurnOn()Z
.end method

.method public native notifyNetWorkType(I)I
.end method

.method public native notifyUploadFileChanged(Ljava/lang/String;Ljava/lang/String;J)I
.end method

.method public native parserThunderUrl(Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/ThunderUrlInfo;)I
.end method

.method public native playShortVideoBegin(J)I
.end method

.method public native releaseTask(J)I
.end method

.method public native removeAccelerateToken(JI)I
.end method

.method public native removeAddedResource(JI)I
.end method

.method public native removeAddedServerResource(JI)I
.end method

.method public native requeryIndex(J)I
.end method

.method public native resetUploadInfo()I
.end method

.method public native selectBtSubTask(JLcom/xunlei/downloadlib/parameter/BtIndexSet;)I
.end method

.method public native setAccelerateToken(JIJILjava/lang/String;)I
.end method

.method public native setBtPriorSubTask(JI)I
.end method

.method public native setBtSwitch(I)I
.end method

.method public native setCandidateResSpeed(JI)I
.end method

.method public native setDownloadTaskOrigin(JLjava/lang/String;)I
.end method

.method public native setEmuleSwitch(I)I
.end method

.method public native setFileName(JLjava/lang/String;)I
.end method

.method public native setHttpHeaderProperty(JLjava/lang/String;Ljava/lang/String;)I
.end method

.method public native setImei(Ljava/lang/String;)I
.end method

.method public native setIndexInfo(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;JI)I
.end method

.method public native setLocalProperty(Ljava/lang/String;Ljava/lang/String;)I
.end method

.method public native setMac(Ljava/lang/String;)I
.end method

.method public native setMiUiVersion(Ljava/lang/String;)I
.end method

.method public native setNotifyNetWorkCarrier(I)I
.end method

.method public native setNotifyWifiBSSID(Ljava/lang/String;)I
.end method

.method public native setOriginUserAgent(JLjava/lang/String;)I
.end method

.method public native setPlayerMode(JI)I
.end method

.method public native setReleaseLog(ILjava/lang/String;II)I
.end method

.method public native setSlowAccelerateSpeed(JJ)I
.end method

.method public native setSpeedLimit(JJ)I
.end method

.method public native setStatReportSwitch(Z)I
.end method

.method public native setTaskAllowUseResource(JI)I
.end method

.method public native setTaskAppInfo(JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
.end method

.method public native setTaskGsState(JII)I
.end method

.method public native setTaskLxState(JII)I
.end method

.method public native setTaskSpeedLimit(JJ)I
.end method

.method public native setTaskUid(JI)I
.end method

.method public native setUploadControlParam(Lcom/xunlei/downloadlib/parameter/UploadControlParam;)I
.end method

.method public native setUploadInfo(Lcom/xunlei/downloadlib/parameter/UploadInfo;)I
.end method

.method public native setUploadSwitch(Z)I
.end method

.method public native setUserId(Ljava/lang/String;)I
.end method

.method public native setVipType(Ljava/lang/String;)I
.end method

.method public native startDcdn(JILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
.end method

.method public native startTask(JZ)I
.end method

.method public native statExternalInfo(JILjava/lang/String;Ljava/lang/String;)I
.end method

.method public native statExternalInfoU64(JILjava/lang/String;JI)I
.end method

.method public native stopDcdn(JI)I
.end method

.method public native stopTask(J)I
.end method

.method public native stopTaskWithReason(JI)I
.end method

.method public native switchOriginToAllResDownload(J)I
.end method

.method public native unInit()I
.end method
