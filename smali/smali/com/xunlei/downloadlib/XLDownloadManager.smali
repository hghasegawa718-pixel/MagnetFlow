.class public Lcom/xunlei/downloadlib/XLDownloadManager;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver;
    }
.end annotation


# static fields
.field private static final GET_GUID_FIRST_TIME:I = 0x1388

.field private static final GET_GUID_INTERVAL_TIME:I = 0xea60

.field private static final QUERY_GUID_COUNT:I = 0x5

.field private static final TAG:Ljava/lang/String; = "XLDownloadManager"

.field private static mAllowExecution:Z

.field public static mDownloadManagerState:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

.field private static mErrcodeStringMap:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation
.end field

.field private static mInstance:Lcom/xunlei/downloadlib/XLDownloadManager;

.field private static mIsLoadErrcodeMsg:Z

.field private static mRunningRefCount:I


# instance fields
.field private mContext:Landroid/content/Context;

.field private mGetGuidTimer:Ljava/util/Timer;

.field private mGetGuidTimerTask:Ljava/util/TimerTask;

.field private mLoader:Lcom/xunlei/downloadlib/XLLoader;

.field private mQueryGuidCount:I

.field private mReceiver:Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver;

.field private mSingleThreadExecutor:Ljava/util/concurrent/ExecutorService;


# direct methods
.method static constructor <clinit>()V
    .locals 2

    const/16 v0, 0x143

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    .line 69
    sget-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->MANAGER_UNINIT:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    sput-object v0, Lcom/xunlei/downloadlib/XLDownloadManager;->mDownloadManagerState:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    const/4 v0, 0x0

    .line 70
    sput-object v0, Lcom/xunlei/downloadlib/XLDownloadManager;->mInstance:Lcom/xunlei/downloadlib/XLDownloadManager;

    const/4 v1, 0x0

    .line 71
    sput v1, Lcom/xunlei/downloadlib/XLDownloadManager;->mRunningRefCount:I

    .line 72
    sput-object v0, Lcom/xunlei/downloadlib/XLDownloadManager;->mErrcodeStringMap:Ljava/util/Map;

    .line 73
    sput-boolean v1, Lcom/xunlei/downloadlib/XLDownloadManager;->mIsLoadErrcodeMsg:Z

    const/4 v0, 0x1

    .line 74
    sput-boolean v0, Lcom/xunlei/downloadlib/XLDownloadManager;->mAllowExecution:Z

    return-void
.end method

.method private constructor <init>()V
    .locals 2

    .line 96
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    .line 75
    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mContext:Landroid/content/Context;

    .line 76
    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mReceiver:Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver;

    const/4 v1, 0x0

    .line 77
    iput v1, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mQueryGuidCount:I

    .line 78
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v1

    iput-object v1, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mSingleThreadExecutor:Ljava/util/concurrent/ExecutorService;

    .line 97
    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mLoader:Lcom/xunlei/downloadlib/XLLoader;

    .line 98
    new-instance v0, Lcom/xunlei/downloadlib/XLLoader;

    invoke-direct {v0}, Lcom/xunlei/downloadlib/XLLoader;-><init>()V

    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mLoader:Lcom/xunlei/downloadlib/XLLoader;

    .line 99
    invoke-static {}, Lcom/xunlei/downloadlib/android/XLLog;->init()Z

    return-void
.end method

.method private constructor <init>(Landroid/content/Context;)V
    .locals 2

    .line 102
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    .line 75
    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mContext:Landroid/content/Context;

    .line 76
    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mReceiver:Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver;

    const/4 v1, 0x0

    .line 77
    iput v1, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mQueryGuidCount:I

    .line 78
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v1

    iput-object v1, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mSingleThreadExecutor:Ljava/util/concurrent/ExecutorService;

    .line 103
    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mLoader:Lcom/xunlei/downloadlib/XLLoader;

    .line 104
    new-instance v1, Lcom/xunlei/downloadlib/XLLoader;

    invoke-direct {v1, p1}, Lcom/xunlei/downloadlib/XLLoader;-><init>(Landroid/content/Context;)V

    iput-object v1, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mLoader:Lcom/xunlei/downloadlib/XLLoader;

    .line 105
    invoke-virtual {p1, v0}, Landroid/content/Context;->getExternalFilesDir(Ljava/lang/String;)Ljava/io/File;

    move-result-object p1

    if-nez p1, :cond_0

    move-object p1, v0

    goto :goto_0

    .line 106
    :cond_0
    invoke-virtual {p1}, Ljava/io/File;->getPath()Ljava/lang/String;

    move-result-object p1

    :goto_0
    move-object v1, v0

    check-cast v1, Ljava/lang/String;

    invoke-static {p1, v0}, Lcom/xunlei/downloadlib/android/XLLog;->init(Ljava/lang/String;Ljava/lang/String;)Z

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;)V
    .locals 2

    .line 109
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    .line 75
    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mContext:Landroid/content/Context;

    .line 76
    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mReceiver:Lcom/xunlei/downloadlib/XLDownloadManager$NetworkChangeReceiver;

    const/4 v1, 0x0

    .line 77
    iput v1, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mQueryGuidCount:I

    .line 78
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v1

    iput-object v1, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mSingleThreadExecutor:Ljava/util/concurrent/ExecutorService;

    .line 110
    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mLoader:Lcom/xunlei/downloadlib/XLLoader;

    .line 111
    new-instance v0, Lcom/xunlei/downloadlib/XLLoader;

    invoke-direct {v0, p1}, Lcom/xunlei/downloadlib/XLLoader;-><init>(Ljava/lang/String;)V

    iput-object v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mLoader:Lcom/xunlei/downloadlib/XLLoader;

    .line 112
    invoke-static {}, Lcom/xunlei/downloadlib/android/XLLog;->init()Z

    return-void
.end method

.method static synthetic access$000(Lcom/xunlei/downloadlib/XLDownloadManager;)Ljava/util/concurrent/ExecutorService;
    .locals 0

    .line 61
    iget-object p0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mSingleThreadExecutor:Ljava/util/concurrent/ExecutorService;

    return-object p0
.end method

.method static synthetic access$100(Lcom/xunlei/downloadlib/XLDownloadManager;)I
    .locals 0

    .line 61
    iget p0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mQueryGuidCount:I

    return p0
.end method

.method static synthetic access$108(Lcom/xunlei/downloadlib/XLDownloadManager;)I
    .locals 2

    .line 61
    iget v0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mQueryGuidCount:I

    add-int/lit8 v1, v0, 0x1

    iput v1, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mQueryGuidCount:I

    return v0
.end method

.method static synthetic access$200(Lcom/xunlei/downloadlib/XLDownloadManager;)Landroid/content/Context;
    .locals 0

    .line 61
    iget-object p0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mContext:Landroid/content/Context;

    return-object p0
.end method

.method static native access$208(Lcom/xunlei/downloadlib/XLDownloadManager;)I
.end method

.method static synthetic access$300(Lcom/xunlei/downloadlib/XLDownloadManager;)Lcom/xunlei/downloadlib/XLLoader;
    .locals 0

    .line 61
    iget-object p0, p0, Lcom/xunlei/downloadlib/XLDownloadManager;->mLoader:Lcom/xunlei/downloadlib/XLLoader;

    return-object p0
.end method

.method private native decreRefCount()V
.end method

.method private native doMonitorNetworkChange()V
.end method

.method private native getGuid()Ljava/lang/String;
.end method

.method public static native getInitialApplication()Landroid/app/Application;
.end method

.method public static native getInstance()Lcom/xunlei/downloadlib/XLDownloadManager;
.end method

.method public static native getInstance(Landroid/content/Context;)Lcom/xunlei/downloadlib/XLDownloadManager;
.end method

.method public static native getInstance(Ljava/lang/String;)Lcom/xunlei/downloadlib/XLDownloadManager;
.end method

.method private native increRefCount()V
.end method

.method private native loadErrcodeString(Landroid/content/Context;)V
.end method

.method private native reportLinkError()V
.end method

.method private native setLocalProperty(Ljava/lang/String;Ljava/lang/String;)I
.end method

.method private native startGetGuidTimer()V
.end method

.method private native undoMonitorNetworkChange()V
.end method


# virtual methods
.method public native addBatchDcdnPeerRes(JIJ[Lcom/xunlei/downloadlib/parameter/DcdnPeerResParam;)I
.end method

.method public native addBtTrackerNodes(JLjava/lang/String;)I
.end method

.method public native addPeerResource(JLcom/xunlei/downloadlib/parameter/PeerResourceParam;)I
.end method

.method public native addServerResource(JILcom/xunlei/downloadlib/parameter/ServerResourceParam;)I
.end method

.method public native btAddPeerResource(JILcom/xunlei/downloadlib/parameter/PeerResourceParam;)I
.end method

.method public native btRemoveAddedResource(JII)I
.end method

.method public native changeOriginRes(JLjava/lang/String;)I
.end method

.method public native clearTaskFile(Ljava/lang/String;)I
.end method

.method public native createBtMagnetTask(Lcom/xunlei/downloadlib/parameter/MagnetTaskParam;Lcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createBtTask(Lcom/xunlei/downloadlib/parameter/BtTaskParam;Lcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createCDNTask(Lcom/xunlei/downloadlib/parameter/P2spTaskParam;Lcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createCIDTask(Lcom/xunlei/downloadlib/parameter/CIDTaskParam;Lcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createEmuleTask(Lcom/xunlei/downloadlib/parameter/EmuleTaskParam;Lcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createHLSTask(Lcom/xunlei/downloadlib/parameter/HLSTaskParam;Lcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createP2spTask(Lcom/xunlei/downloadlib/parameter/P2spTaskParam;Lcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createShortVideoTask(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IIILcom/xunlei/downloadlib/parameter/GetTaskId;)I
.end method

.method public native createVodTask(Lcom/xunlei/downloadlib/parameter/P2spTaskParam;ILcom/xunlei/downloadlib/parameter/GetTaskId;)I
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

.method public native getErrorCodeMsg(I)Ljava/lang/String;
.end method

.method public native getFileNameFromUrl(Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/GetFileName;)I
.end method

.method public native getFirstMediaState(JILcom/xunlei/downloadlib/parameter/XLFirstMediaState;)I
.end method

.method public native getLocalUrl(Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/XLTaskLocalUrl;)I
.end method

.method public native getManagerStatus()Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;
.end method

.method public native getMaxDownloadSpeed(Lcom/xunlei/downloadlib/parameter/MaxDownloadSpeedParam;)I
.end method

.method public native getNameFromUrl(Ljava/lang/String;Ljava/lang/String;)I
.end method

.method public native getPeerid()Ljava/lang/String;
.end method

.method public native getPremiumResInfo(JILcom/xunlei/downloadlib/parameter/XLPremiumResInfo;)I
.end method

.method public native getSessionInfoByUrl(Ljava/lang/String;Lcom/xunlei/downloadlib/parameter/XLSessionInfo;)I
.end method

.method public native getSettingValue(Ljava/lang/String;Ljava/lang/String;Z)Z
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

.method public native init(Landroid/content/Context;Lcom/xunlei/downloadlib/parameter/InitParam;)I
.end method

.method public native init(Landroid/content/Context;Lcom/xunlei/downloadlib/parameter/InitParam;Z)I
.end method

.method public native isLogTurnOn()Z
.end method

.method native notifyNetWorkCarrier(I)I
.end method

.method public native notifyNetWorkInfo(Landroid/content/Context;)V
.end method

.method native notifyNetWorkType(I)I
.end method

.method public native notifyUploadFileChanged(Ljava/lang/String;Ljava/lang/String;J)I
.end method

.method native notifyWifiBSSID(Ljava/lang/String;)I
.end method

.method public native parserThunderUrl(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public native playShortVideoBegin(J)I
.end method

.method public native releaseTask(J)I
.end method

.method public native removeAccelerateToken(JI)I
.end method

.method public native removeAddedResource(JI)I
.end method

.method public native removeServerResource(JI)I
.end method

.method native requeryTaskIndex(J)I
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

.method native setImei(Ljava/lang/String;)I
.end method

.method public native setIndexInfo(JLcom/xunlei/downloadlib/parameter/SetIndexInfoParam;)I
.end method

.method native setMac(Ljava/lang/String;)I
.end method

.method public native setOSVersion(Ljava/lang/String;)I
.end method

.method public native setOriginUserAgent(JLjava/lang/String;)I
.end method

.method public native setPlayerMode(JI)I
.end method

.method public native setReleaseLog(ZLjava/lang/String;)I
.end method

.method public native setReleaseLog(ZLjava/lang/String;II)I
.end method

.method public native setSlowAccelerateSpeed(JJ)I
.end method

.method public native setSpeedLimit(JJ)I
.end method

.method public native setStatReportSwitch(Z)I
.end method

.method public native setTaskAllowUseResource(JI)I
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

.method public native startTask(J)I
.end method

.method public native startTask(JZ)I
.end method

.method public native statExternalInfo(JILjava/lang/String;I)I
.end method

.method public native statExternalInfo(JILjava/lang/String;Ljava/lang/String;)I
.end method

.method public native statExternalInfoU64(JILjava/lang/String;JI)I
.end method

.method public native stopDcdn(JI)I
.end method

.method public native stopGetGuidTimer()V
.end method

.method public native stopTask(J)I
.end method

.method public native stopTaskWithReason(JI)I
.end method

.method native switchOriginToAllResDownload(J)I
.end method

.method public native uninit()I
.end method
