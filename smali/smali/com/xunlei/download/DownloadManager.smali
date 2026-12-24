.class public Lcom/xunlei/download/DownloadManager;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/DownloadManager$CursorTranslator;,
        Lcom/xunlei/download/DownloadManager$DownloadManagerException;,
        Lcom/xunlei/download/DownloadManager$GroupRequest;,
        Lcom/xunlei/download/DownloadManager$IDownloadlibSdkInitObserver;,
        Lcom/xunlei/download/DownloadManager$ImportRecords;,
        Lcom/xunlei/download/DownloadManager$ImportRequest;,
        Lcom/xunlei/download/DownloadManager$PlayRequest;,
        Lcom/xunlei/download/DownloadManager$Property;,
        Lcom/xunlei/download/DownloadManager$Query;,
        Lcom/xunlei/download/DownloadManager$Request;,
        Lcom/xunlei/download/DownloadManager$SyncObject;,
        Lcom/xunlei/download/DownloadManager$TaskType;,
        Lcom/xunlei/download/DownloadManager$TaskTypeExt;,
        Lcom/xunlei/download/DownloadManager$VodGetGroupRequest;,
        Lcom/xunlei/download/DownloadManager$VodGetRequest;,
        Lcom/xunlei/download/DownloadManager$VodPlayRequest;
    }
.end annotation


# static fields
.field public static final ACC_TYPE_DEFAULT:I = 0x0

.field public static final ACC_TYPE_NORMAL:I = 0x3

.field public static final ACC_TYPE_TRIAL:I = 0x2

.field public static final ACC_TYPE_VIP:I = 0x1

.field public static final ACTION_DOWNLOAD_COMPLETE:Ljava/lang/String; = "android.intent.action.DOWNLOAD_COMPLETE"

.field public static final ACTION_DOWNLOAD_START_OR_COMPLETE:Ljava/lang/String; = "android.intent.action.DOWNLOAD_START_OR_COMPLETE"
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end field

.field public static final ACTION_NOTIFICATION_CLICKED:Ljava/lang/String; = "android.intent.action.DOWNLOAD_NOTIFICATION_CLICKED"

.field public static final ACTION_VIEW_DOWNLOADS:Ljava/lang/String; = "android.intent.action.VIEW_DOWNLOADS"

.field public static final COLUMN_ADDITION_LX_SPEED:Ljava/lang/String; = "addition_lx_speed"

.field public static final COLUMN_ADDITION_VIP_SPEED:Ljava/lang/String; = "addition_vip_speed"

.field public static final COLUMN_ALLOW_WRITE:Ljava/lang/String; = "allow_write"

.field public static final COLUMN_APK_PACKAGE:Ljava/lang/String; = "apk_package"

.field public static final COLUMN_APK_VERSION:Ljava/lang/String; = "apk_version"

.field public static final COLUMN_BT_PARENT_ID:Ljava/lang/String; = "bt_parent_id"

.field public static final COLUMN_BT_SELECT_SET:Ljava/lang/String; = "bt_select_set"

.field public static final COLUMN_BT_SUB_INDEX:Ljava/lang/String; = "bt_sub_index"

.field public static final COLUMN_BT_SUB_IS_SELECTED:Ljava/lang/String; = "bt_sub_is_selected"

.field public static final COLUMN_BYTES_DOWNLOADED_SO_FAR:Ljava/lang/String; = "bytes_so_far"

.field public static final COLUMN_CID:Ljava/lang/String; = "cid"

.field public static final COLUMN_CREATE_TIME:Ljava/lang/String; = "create_time"

.field public static final COLUMN_DCDN_RECEIVE_SIZE:Ljava/lang/String; = "dcdn_receive_size"

.field public static final COLUMN_DCDN_SPEED:Ljava/lang/String; = "dcdn_speed"

.field public static final COLUMN_DESCRIPTION:Ljava/lang/String; = "description"

.field public static final COLUMN_DOWNLOAD_DURATION:Ljava/lang/String; = "download_duration"

.field public static final COLUMN_DOWNLOAD_SPEED:Ljava/lang/String; = "download_speed"

.field public static final COLUMN_ERROR_MSG:Ljava/lang/String; = "errorMsg"

.field public static final COLUMN_GCID:Ljava/lang/String; = "gcid"

.field public static final COLUMN_ID:Ljava/lang/String; = "_id"

.field public static final COLUMN_IS_DCDN_SPEEDUP:Ljava/lang/String; = "is_dcdn_speedup"

.field public static final COLUMN_IS_LX_SPEEDUP:Ljava/lang/String; = "is_lx_speedup"

.field public static final COLUMN_IS_VIP_SPEEDUP:Ljava/lang/String; = "is_vip_speedup"

.field public static final COLUMN_LAST_MODIFIED_TIMESTAMP:Ljava/lang/String; = "last_modified_timestamp"

.field public static final COLUMN_LOCAL_FILENAME:Ljava/lang/String; = "local_filename"

.field public static final COLUMN_LOCAL_URI:Ljava/lang/String; = "local_uri"

.field public static final COLUMN_LX_PROGRESS:Ljava/lang/String; = "lx_progress"

.field public static final COLUMN_LX_RECEIVE_SIZE:Ljava/lang/String; = "lx_receive_size"

.field public static final COLUMN_LX_STATUS:Ljava/lang/String; = "lx_status"

.field public static final COLUMN_MEDIAPROVIDER_URI:Ljava/lang/String; = "mediaprovider_uri"

.field public static final COLUMN_MEDIA_TYPE:Ljava/lang/String; = "media_type"

.field public static final COLUMN_ORIGIN_RECEIVE_SIZE:Ljava/lang/String; = "origin_receive_size"

.field public static final COLUMN_ORIGIN_SPEED:Ljava/lang/String; = "origin_speed"

.field public static final COLUMN_P2P_RECEIVE_SIZE:Ljava/lang/String; = "p2p_receive_size"

.field public static final COLUMN_P2P_SPEED:Ljava/lang/String; = "p2p_speed"

.field public static final COLUMN_P2S_RECEIVE_SIZE:Ljava/lang/String; = "p2s_receive_size"

.field public static final COLUMN_P2S_SPEED:Ljava/lang/String; = "p2s_speed"

.field public static final COLUMN_REASON:Ljava/lang/String; = "reason"

.field public static final COLUMN_STATUS:Ljava/lang/String; = "status"

.field public static final COLUMN_STATUS_ORIGINAL:Ljava/lang/String; = "status_original"

.field public static final COLUMN_TASK_TYPE:Ljava/lang/String; = "task_type"

.field public static final COLUMN_TITLE:Ljava/lang/String; = "title"

.field public static final COLUMN_TOTAL_FILE_COUNT:Ljava/lang/String; = "total_file_count"

.field public static final COLUMN_TOTAL_SIZE_BYTES:Ljava/lang/String; = "total_size"

.field public static final COLUMN_URI:Ljava/lang/String; = "uri"

.field public static final COLUMN_VIP_ERRNO:Ljava/lang/String; = "vip_errno"

.field public static final COLUMN_VIP_RECEIVE_SIZE:Ljava/lang/String; = "vip_receive_size"

.field public static final COLUMN_VIP_STATUS:Ljava/lang/String; = "vip_status"

.field public static final COLUMN_VIP_TRIAL_ERRNO:Ljava/lang/String; = "vip_trial_errno"

.field public static final COLUMN_VIP_TRIAL_STATUS:Ljava/lang/String; = "vip_trial_status"

.field public static final COLUMN_XUNLEI_SPDY:Ljava/lang/String; = "xunlei_spdy"

.field public static final DB_PATH_KEY:Ljava/lang/String; = "db_path"

.field public static final ERROR_BLOCKED:I = 0x3f2

.field public static final ERROR_CANNOT_RESUME:I = 0x3f0

.field public static final ERROR_DEVICE_NOT_FOUND:I = 0x3ef

.field public static final ERROR_FILE_ALREADY_EXISTS:I = 0x3f1

.field public static final ERROR_FILE_ERROR:I = 0x3e9

.field public static final ERROR_HTTP_CLIENT_ERROR:I = 0x3f4

.field public static final ERROR_HTTP_DATA_ERROR:I = 0x3ec

.field public static final ERROR_HTTP_SERVER_ERROR:I = 0x3f3

.field public static final ERROR_INSUFFICIENT_SPACE:I = 0x3ee

.field public static final ERROR_TASK_INVALID:I = 0x3f5

.field public static final ERROR_TOO_MANY_REDIRECTS:I = 0x3ed

.field public static final ERROR_UNHANDLED_HTTP_CODE:I = 0x3ea

.field public static final ERROR_UNKNOWN:I = 0x3e8

.field public static final EXTRA_DOWNLOAD_ID:Ljava/lang/String; = "extra_download_id"

.field public static final EXTRA_DOWNLOAD_STATE:Ljava/lang/String; = "extra_download_state"

.field public static final EXTRA_DOWNLOAD_STATE_ORIGINAL:Ljava/lang/String; = "extra_download_state_original"

.field public static final EXTRA_NOTIFICATION_CLICK_DOWNLOAD_IDS:Ljava/lang/String; = "extra_click_download_ids"

.field public static final INTENT_EXTRAS_SORT_BY_SIZE:Ljava/lang/String; = "android.app.DownloadManager.extra_sortBySize"

.field public static final INVAlID_TASK_ID:I = -0x1

.field public static final KEY_ALLOW_USE_RESOURCE:Ljava/lang/String; = "com.xunlei.download.ALLOW_USE_RESOURCE"

.field public static final KEY_APP_KEY:Ljava/lang/String; = "com.xunlei.download.APP_KEY"

.field public static final KEY_BT_SWITCH:Ljava/lang/String; = "com.xunlei.download.BT_SWITCH"

.field public static final KEY_DOWNLOAD_SPEED_LIMIT:Ljava/lang/String; = "com.xunlei.download.DOWNLOAD_SPEED_LIMIT"

.field public static final KEY_EMULE_SWITCH:Ljava/lang/String; = "com.xunlei.download.EMULE_SWITCH"

.field public static final KEY_MAX_BYTES_OVER_MOBILE:Ljava/lang/String; = "com.xunlei.download.MAX_BYTES_OVER_MOBILE"

.field public static final KEY_PRODUCT_NAME:Ljava/lang/String; = "com.xunlei.download.PRODUCT_NAME"

.field public static final KEY_RECOMMENDED_MAX_BYTES_OVER_MOBILE:Ljava/lang/String; = "com.xunlei.download.RECOMMENDED_MAX_BYTES_OVER_MOBILE"

.field public static final KEY_SHOW_NOTIFY:Ljava/lang/String; = "com.xunlei.download.SHOW_NOTIFY"

.field public static final KEY_UPLOAD_SPEED_LIMIT:Ljava/lang/String; = "com.xunlei.download.UPLOAD_SPEED_LIMIT"

.field public static final LOG_TAG:Ljava/lang/String; = "DownloadManager"

.field public static final MAX_BYTES_OVER_MOBILE:J = 0x400000L

.field public static final PAUSED_BY_APP:I = 0x5

.field public static final PAUSED_QUEUED_FOR_WIFI:I = 0x3

.field public static final PAUSED_UNKNOWN:I = 0x4

.field public static final PAUSED_WAITING_FOR_NETWORK:I = 0x2

.field public static final PAUSED_WAITING_TO_RETRY:I = 0x1

.field public static final RECOMMENDED_MAX_BYTES_OVERMOBILE:J = 0x80000L

.field public static final SDK_VERSION:Ljava/lang/String; = "1.0.0.9"

.field public static final SHOW_NOTIFY:Z = true

.field public static final STATUS_FAILED:I = 0x10

.field public static final STATUS_PAUSED:I = 0x4

.field public static final STATUS_PENDING:I = 0x1

.field public static final STATUS_RUNNING:I = 0x2

.field public static final STATUS_SUCCESSFUL:I = 0x8

.field public static final TASK_GROUP_URI_PREFIX:Ljava/lang/String; = "group://"

.field public static final TASK_MAX_PRIORITY:I = 0x9

.field public static final TASK_MIN_PRIORITY:I = 0x0

.field public static final TASK_NORM_PRIORITY:I = 0x5

.field public static final UNDERLYING_COLUMNS:[Ljava/lang/String;

.field static final b:Z = true

.field private static final c:I = 0x1f

.field private static h:J

.field private static i:J

.field private static j:Lcom/xunlei/download/DownloadManager;

.field private static final m:Ljava/lang/String; = "non-dwnldmngr-download-dont-retry2download"

.field private static final n:J = 0xbb8L


# instance fields
.field a:Ljava/util/concurrent/ExecutorService;

.field private d:Landroid/content/ContentResolver;

.field private e:Landroid/content/Context;

.field private f:Ljava/lang/String;

.field private g:Landroid/net/Uri;

.field private k:Ljava/lang/String;

.field private l:Lcom/xunlei/download/DownloadManager$IDownloadlibSdkInitObserver;


# direct methods
.method static constructor <clinit>()V
    .locals 83

    const/16 v0, 0x131

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    const-string v0, "_id"

    const-string v1, "_data"

    const-string v2, "_data AS local_filename"

    const-string v3, "mediaprovider_uri"

    const-string v4, "destination"

    const-string/jumbo v5, "title"

    const-string v6, "description"

    const-string/jumbo v7, "uri"

    const-string/jumbo v8, "status"

    const-string v9, "hint"

    const-string v10, "mimetype"

    const-string v11, "mimetype AS media_type"

    const-string/jumbo v12, "total_bytes"

    const-string/jumbo v13, "total_bytes AS total_size"

    const-string v14, "lastmod"

    const-string v15, "lastmod AS last_modified_timestamp"

    const-string v16, "current_bytes"

    const-string v17, "current_bytes AS bytes_so_far"

    const-string/jumbo v18, "total_file_count"

    const-string v19, "download_file_count"

    const-string v20, "download_speed"

    const-string v21, "origin_speed"

    const-string v22, "p2s_speed"

    const-string v23, "addition_vip_speed"

    const-string v24, "cid"

    const-string v25, "gcid"

    const-string v26, "errorMsg"

    const-string v27, "extra"

    const-string v28, "allow_write"

    const-string v29, "allow_auto_resume"

    const-string v30, "allow_res_types"

    const-string v31, "apk_version"

    const-string v32, "apk_package"

    const-string/jumbo v33, "vip_receive_size"

    const-string/jumbo v34, "vip_status"

    const-string/jumbo v35, "vip_errno"

    const-string/jumbo v36, "vip_trial_status"

    const-string/jumbo v37, "vip_trial_errno"

    const-string v38, "addition_lx_speed"

    const-string v39, "lx_receive_size"

    const-string v40, "lx_status"

    const-string v41, "lx_progress"

    const-string v42, "p2p_speed"

    const-string v43, "p2p_receive_size"

    const-string v44, "p2s_receive_size"

    const-string v45, "origin_receive_size"

    const-string/jumbo v46, "task_type"

    const-string v47, "group_id"

    const-string v48, "res_total"

    const-string v49, "res_used_total"

    const-string v50, "etag"

    const-string/jumbo v51, "xunlei_spdy"

    const-string v52, "bt_select_set"

    const-string v53, "is_vip_speedup"

    const-string v54, "is_lx_speedup"

    const-string v55, "create_time"

    const-string v56, "download_duration"

    const-string v57, "dcdn_speed"

    const-string v58, "dcdn_receive_size"

    const-string v59, "is_visible_in_downloads_ui"

    const-string v60, "is_dcdn_speedup"

    const-string v61, "custom_flags"

    const-string v62, "range_info"

    const-string v63, "group_priority"

    const-string/jumbo v64, "task_token"

    const-string v65, "product_type"

    const-string v66, "acc_type"

    const-string/jumbo v67, "slow_acc_speed"

    const-string/jumbo v68, "slow_acc_status"

    const-string/jumbo v69, "slow_acc_errno"

    const-string v70, "fm_state"

    const-string v71, "cdn_speed"

    const-string v72, "lan_acc_state"

    const-string v73, "origin_errcode"

    const-string/jumbo v74, "task_type_ext"

    const-string v75, "priority"

    const-string v76, "premium_emergency"

    const-string v77, "premium_bytes"

    const-string v78, "premium_using"

    const-string v79, "premium_count"

    const-string v80, "\'placeholder\' AS local_uri"

    const-string v81, "\'placeholder\' AS reason"

    const-string v82, "\'placeholder\' AS status_original"

    filled-new-array/range {v0 .. v82}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/xunlei/download/DownloadManager;->UNDERLYING_COLUMNS:[Ljava/lang/String;

    const-wide/32 v0, 0x80000

    sput-wide v0, Lcom/xunlei/download/DownloadManager;->h:J

    const-wide/32 v0, 0x400000

    sput-wide v0, Lcom/xunlei/download/DownloadManager;->i:J

    const/4 v0, 0x0

    sput-object v0, Lcom/xunlei/download/DownloadManager;->j:Lcom/xunlei/download/DownloadManager;

    return-void
.end method

.method private constructor <init>(Landroid/content/ContentResolver;Ljava/lang/String;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager;->a:Ljava/util/concurrent/ExecutorService;

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager;->k:Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager;->d:Landroid/content/ContentResolver;

    iput-object p2, p0, Lcom/xunlei/download/DownloadManager;->f:Ljava/lang/String;

    sget-object p1, Lcom/xunlei/download/Downloads$Impl;->ALL_DOWNLOADS_CONTENT_URI:Landroid/net/Uri;

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager;->g:Landroid/net/Uri;

    return-void
.end method

.method private constructor <init>(Landroid/content/ContentResolver;Ljava/lang/String;Landroid/net/Uri;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager;->a:Ljava/util/concurrent/ExecutorService;

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager;->k:Ljava/lang/String;

    if-eqz p3, :cond_0

    if-eqz p1, :cond_0

    invoke-static {p2}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v0

    if-nez v0, :cond_0

    iput-object p3, p0, Lcom/xunlei/download/DownloadManager;->g:Landroid/net/Uri;

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager;->d:Landroid/content/ContentResolver;

    iput-object p2, p0, Lcom/xunlei/download/DownloadManager;->f:Ljava/lang/String;

    return-void

    :cond_0
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string p2, "input param can\'t be null"

    invoke-direct {p1, p2}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private constructor <init>(Landroid/content/ContentResolver;Ljava/lang/String;Landroid/net/Uri;JJ)V
    .locals 0

    invoke-direct {p0, p1, p2, p3}, Lcom/xunlei/download/DownloadManager;-><init>(Landroid/content/ContentResolver;Ljava/lang/String;Landroid/net/Uri;)V

    sput-wide p4, Lcom/xunlei/download/DownloadManager;->h:J

    sput-wide p6, Lcom/xunlei/download/DownloadManager;->i:J

    return-void
.end method

.method private constructor <init>(Landroid/content/ContentResolver;Ljava/lang/String;Landroid/net/Uri;Ljava/lang/String;Lcom/xunlei/download/DownloadManager$IDownloadlibSdkInitObserver;)V
    .locals 0

    invoke-direct {p0, p1, p2, p3}, Lcom/xunlei/download/DownloadManager;-><init>(Landroid/content/ContentResolver;Ljava/lang/String;Landroid/net/Uri;)V

    iput-object p4, p0, Lcom/xunlei/download/DownloadManager;->k:Ljava/lang/String;

    if-eqz p4, :cond_0

    iput-object p5, p0, Lcom/xunlei/download/DownloadManager;->l:Lcom/xunlei/download/DownloadManager$IDownloadlibSdkInitObserver;

    :cond_0
    return-void
.end method

.method private native a(JILjava/lang/String;I)I
.end method

.method private native a(J[JZ)I
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method private native a(Ljava/util/ArrayList;)I
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/ArrayList<",
            "Ljava/lang/Long;",
            ">;)I"
        }
    .end annotation
.end method

.method private native a(ZLjava/util/List;)I
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(Z",
            "Ljava/util/List<",
            "Ljava/lang/Long;",
            ">;)I"
        }
    .end annotation
.end method

.method private varargs native a(Z[J)I
.end method

.method private varargs native a([Lcom/xunlei/download/DownloadManager$Request;)I
.end method

.method private static native a(I)J
.end method

.method private native a(Lcom/xunlei/download/DownloadManager$GroupRequest;)J
.end method

.method private native a(Lcom/xunlei/download/DownloadManager$Request;)J
.end method

.method static synthetic a(Lcom/xunlei/download/DownloadManager;)Landroid/content/Context;
    .locals 0

    iget-object p0, p0, Lcom/xunlei/download/DownloadManager;->e:Landroid/content/Context;

    return-object p0
.end method

.method private static native a([Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;
.end method

.method private static native a(Landroid/content/Context;)Ljava/lang/String;
.end method

.method private static native a(Ljava/util/List;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/Long;",
            ">;)",
            "Ljava/lang/String;"
        }
    .end annotation
.end method

.method static synthetic a([J)Ljava/lang/String;
    .locals 0

    invoke-static {p0}, Lcom/xunlei/download/DownloadManager;->d([J)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static native a([Ljava/lang/String;)Ljava/lang/String;
.end method

.method private native a(IJ)Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(IJ)",
            "Ljava/util/ArrayList<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method private native a(J)V
.end method

.method private native a(Landroid/os/Bundle;)V
.end method

.method private native a(Ljava/io/File;)V
.end method

.method private native a(Ljava/lang/String;)V
.end method

.method private static native a(Ljava/lang/String;Ljava/lang/String;)V
.end method

.method private native a([Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroid/os/RemoteException;,
            Landroid/content/OperationApplicationException;
        }
    .end annotation
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method private native a(JLcom/xunlei/download/DownloadManager$TaskType;)Z
.end method

.method private native a(JLjava/lang/String;)Z
.end method

.method private static native b(I)J
.end method

.method private native b(Ljava/util/ArrayList;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/ArrayList<",
            "Ljava/lang/String;",
            ">;)",
            "Ljava/lang/String;"
        }
    .end annotation
.end method

.method private static native b(Landroid/content/Context;)V
.end method

.method private native b(Ljava/lang/String;)V
.end method

.method private static native b(Ljava/util/List;)[Ljava/lang/String;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/Long;",
            ">;)[",
            "Ljava/lang/String;"
        }
    .end annotation
.end method

.method static synthetic b([J)[Ljava/lang/String;
    .locals 0

    invoke-static {p0}, Lcom/xunlei/download/DownloadManager;->e([J)[Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private varargs native c([J)I
.end method

.method private native c(Ljava/lang/String;)V
.end method

.method private native c(Ljava/util/List;)[J
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/Long;",
            ">;)[J"
        }
    .end annotation
.end method

.method private static native d([J)Ljava/lang/String;
.end method

.method private native d(Ljava/util/List;)Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/Long;",
            ">;)",
            "Ljava/util/List<",
            "Ljava/util/List<",
            "Ljava/lang/Long;",
            ">;>;"
        }
    .end annotation
.end method

.method private static native e([J)[Ljava/lang/String;
.end method

.method private native f([J)Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([J)",
            "Ljava/util/List<",
            "Ljava/util/List<",
            "Ljava/lang/Long;",
            ">;>;"
        }
    .end annotation
.end method

.method public static native getDumnyGroupSubtaskUri(Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native getDumnyGroupSubtaskUri(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native getInstanceFor(Landroid/content/Context;)Lcom/xunlei/download/DownloadManager;
.end method

.method public static native getInstanceFor(Landroid/content/Context;Landroid/net/Uri;)Lcom/xunlei/download/DownloadManager;
.end method

.method public static native getInstanceFor(Landroid/content/Context;Ljava/lang/Class;)Lcom/xunlei/download/DownloadManager;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            "Ljava/lang/Class<",
            "+",
            "Lcom/android/providers/downloads/DownloadProvider;",
            ">;)",
            "Lcom/xunlei/download/DownloadManager;"
        }
    .end annotation
.end method

.method public static native getInstanceFor(Landroid/content/Context;Ljava/lang/Class;Ljava/io/File;)Lcom/xunlei/download/DownloadManager;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            "Ljava/lang/Class<",
            "+",
            "Lcom/android/providers/downloads/DownloadProvider;",
            ">;",
            "Ljava/io/File;",
            ")",
            "Lcom/xunlei/download/DownloadManager;"
        }
    .end annotation
.end method

.method public static native getInstanceFor(Landroid/content/Context;Ljava/lang/Class;Ljava/io/File;Ljava/lang/String;Lcom/xunlei/download/DownloadManager$IDownloadlibSdkInitObserver;)Lcom/xunlei/download/DownloadManager;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            "Ljava/lang/Class<",
            "+",
            "Lcom/android/providers/downloads/DownloadProvider;",
            ">;",
            "Ljava/io/File;",
            "Ljava/lang/String;",
            "Lcom/xunlei/download/DownloadManager$IDownloadlibSdkInitObserver;",
            ")",
            "Lcom/xunlei/download/DownloadManager;"
        }
    .end annotation
.end method

.method public static native getInstanceFor(Landroid/content/Context;Ljava/lang/Class;Ljava/io/File;Ljava/lang/String;Lcom/xunlei/download/DownloadManager$IDownloadlibSdkInitObserver;Ljava/lang/String;Ljava/lang/String;)Lcom/xunlei/download/DownloadManager;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            "Ljava/lang/Class<",
            "+",
            "Lcom/android/providers/downloads/DownloadProvider;",
            ">;",
            "Ljava/io/File;",
            "Ljava/lang/String;",
            "Lcom/xunlei/download/DownloadManager$IDownloadlibSdkInitObserver;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ")",
            "Lcom/xunlei/download/DownloadManager;"
        }
    .end annotation
.end method

.method public static native getMaxBytesOverMobile(Landroid/content/Context;)Ljava/lang/Long;
.end method

.method public static native getReason(I)J
.end method

.method public static native getRecommendedMaxBytesOverMobile(Landroid/content/Context;)Ljava/lang/Long;
.end method

.method public static native translateStatus(I)I
.end method


# virtual methods
.method public native addBtTrackerNodes(Ljava/util/List;)I
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;)I"
        }
    .end annotation
.end method

.method public native addCompletedBtSubTask(JILjava/lang/String;Ljava/lang/String;Ljava/lang/String;J)J
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native addCompletedDownload(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;ZLjava/lang/String;Ljava/lang/String;JZZ)J
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native addCompletedDownload(Ljava/lang/String;Ljava/lang/String;ZLjava/lang/String;Ljava/lang/String;JZ)J
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native addCompletedDownload(Ljava/lang/String;Ljava/lang/String;ZLjava/lang/String;Ljava/lang/String;JZZ)J
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native addLanPeerResource(JLjava/lang/String;Ljava/lang/String;III)I
.end method

.method public native addServerResource(JILjava/lang/String;Ljava/lang/String;Ljava/lang/String;II)I
.end method

.method public native changeOriginRes(JLjava/lang/String;)I
.end method

.method public native changeTaskPath(JLjava/lang/String;)I
.end method

.method public native checkHighSpeedTrialResource(J)I
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native enqueue(Lcom/xunlei/download/DownloadManager$Request;)J
.end method

.method public native enterHighSpeedTrial(J)V
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native enterVodMode()I
.end method

.method public native existVodMode()V
.end method

.method public native forceDownloadBtTask(J)I
.end method

.method public native getAllowUseResource()I
.end method

.method public native getBackupGroupUri(J)Landroid/net/Uri;
.end method

.method public native getBackupInterface()Lcom/xunlei/download/backups/IBackupInterface;
.end method

.method public native getBackupUri()Landroid/net/Uri;
.end method

.method public native getBtSubTaskUri()Landroid/net/Uri;
.end method

.method public native getBtSwitch()I
.end method

.method public native getContext()Landroid/content/Context;
.end method

.method public native getDownloadSpeedLimit()J
.end method

.method public native getDownloadUri()Landroid/net/Uri;
.end method

.method public native getDownloadUri(J)Landroid/net/Uri;
.end method

.method public native getDownloadlibPath()Ljava/lang/String;
.end method

.method public native getDownloadlibSdkInitObserver()Lcom/xunlei/download/DownloadManager$IDownloadlibSdkInitObserver;
.end method

.method public native getEmuleSwitch()I
.end method

.method public native getHighSpeedDuration(J)I
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native getHighSpeedTrialEnable()Z
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native getHighSpeedTrialTimes(J)I
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native getHighSpeedType(J)I
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native getMaxConcurrentHLSSubDownloads()I
.end method

.method public native getMaxConcurrentSubDownloads()I
.end method

.method public native getMaxDownloadSpeed()J
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/DownloadManager$DownloadManagerException;
        }
    .end annotation
.end method

.method public native getMimeTypeForDownloadedFile(J)Ljava/lang/String;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native getPeerid()Ljava/lang/String;
.end method

.method public native getPlayUrl(Ljava/lang/String;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/DownloadManager$DownloadManagerException;
        }
    .end annotation
.end method

.method public native getProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method public native getRecommandMaxConcurrentBtSubDownloads()I
.end method

.method public native getRecommandMaxConcurrentDownloads()I
.end method

.method public native getRecommandMaxConcurrentHLSSubDownloads()I
.end method

.method public native getRecommandMaxVodConcurrentDownloads()I
.end method

.method public native getRecommendMaxTotalConcurrentDownloads()I
.end method

.method public native getRecoveryInterface()Lcom/xunlei/download/backups/IRecoveryInterface;
.end method

.method public native getTaskDBFile(Landroid/content/Context;)Ljava/io/File;
.end method

.method public native getTaskDownloadSpeedLimit(J)J
.end method

.method public native getTaskGroupUri(J)Landroid/net/Uri;
.end method

.method public native getTaskSeqId(J)J
.end method

.method public native getUploadInfo()Lcom/xunlei/downloadlib/parameter/UploadInfo;
.end method

.method public native getUploadSpeedLimit()J
.end method

.method public native getUriForDownloadedFile(J)Landroid/net/Uri;
.end method

.method public native importBtTaskRecord(Lcom/xunlei/download/DownloadManager$ImportRequest;Ljava/util/List;)J
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/xunlei/download/DownloadManager$ImportRequest;",
            "Ljava/util/List<",
            "Lcom/xunlei/download/DownloadManager$ImportRecords;",
            ">;)J"
        }
    .end annotation
.end method

.method public native importDownloadRecord(Lcom/xunlei/download/DownloadManager$ImportRequest;)J
.end method

.method public native importGroupTaskRecord(Lcom/xunlei/download/DownloadManager$ImportRequest;Ljava/util/List;)J
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/xunlei/download/DownloadManager$ImportRequest;",
            "Ljava/util/List<",
            "Lcom/xunlei/download/DownloadManager$ImportRequest;",
            ">;)J"
        }
    .end annotation
.end method

.method public native invalidTask(J)I
.end method

.method public native isDownloadlibSDKInit()Z
.end method

.method public native isEnteredHighSpeedTrial(J)Z
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native moveTask(JLjava/lang/String;)I
.end method

.method public native openDownloadedFile(J)Landroid/os/ParcelFileDescriptor;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/FileNotFoundException;
        }
    .end annotation
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public varargs native openLXSpeedUp([J)I
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public varargs native openSynchroLXTaskToServer([J)I
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public varargs native openVIPSpeedUp([J)I
.end method

.method public varargs native openVIPSpeedUpWithoutDCDN([J)I
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public varargs native pauseDownload([J)I
.end method

.method public native query(Lcom/xunlei/download/DownloadManager$Query;)Landroid/database/Cursor;
.end method

.method public varargs native remove(ZZ[J)I
.end method

.method public varargs native remove(Z[J)I
.end method

.method public varargs native remove([J)I
.end method

.method public native removeAccelerateToken(JI)I
.end method

.method public native removeAllPriorTask()V
.end method

.method public native removeLanPeer(J)I
.end method

.method public native removePriorTask(J)V
.end method

.method public native resetUploadInfo()I
.end method

.method public varargs native restartDownload(ZZ[J)I
.end method

.method public varargs native restartDownload(Z[J)I
.end method

.method public varargs native restartDownload([J)I
.end method

.method public varargs native resumeDownload(ZZ[J)I
.end method

.method public varargs native resumeDownload(Z[J)I
.end method

.method public varargs native resumeDownload([J)I
.end method

.method public native retryLanPeer(J)V
.end method

.method public native selectBtSubTask(J[J)I
.end method

.method public native setAccelerateToken(JILjava/lang/String;I)I
.end method

.method public native setAccelerateToken(JILjava/lang/String;Ljava/lang/String;I)I
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native setAllowUseResource(I)I
.end method

.method public varargs native setAllowedNetworkTypes(I[J)I
.end method

.method public native setBatchProperty(Ljava/util/HashMap;)I
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)I"
        }
    .end annotation
.end method

.method public native setBtSwitch(I)Z
.end method

.method public native setCandidateResSpeed(JI)I
.end method

.method public native setCreateTime(JJ)J
.end method

.method public native setCustomFlags(JJ)J
.end method

.method public native setEmuleSwitch(I)Z
.end method

.method public varargs native setHideTaskVisible([J)I
.end method

.method public native setHighSpeedTrialEnable(Z)V
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native setMaxConcurrentHLSSubDownloads(I)I
.end method

.method public native setMaxConcurrentSubDownloads(I)I
.end method

.method public native setPlayerMode(JI)I
.end method

.method public native setPriorTask(J)I
.end method

.method public native setPriorTask(JJ)I
.end method

.method public native setPriorityGroupSubtask(J[J)I
.end method

.method public native setProperty(Ljava/lang/String;Ljava/lang/String;)I
.end method

.method public native setRecommandMaxConcurrentBtSubDownloads(I)V
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native setRecommandMaxConcurrentDownloads(I)I
.end method

.method public native setRecommandMaxConcurrentHLSSubDownloads(I)V
.end method

.method public native setRecommandMaxVodConcurrentDownloads(I)I
.end method

.method public native setRecommendMaxTotalConcurrentDownloads(I)I
.end method

.method public native setReleaseLog(ZLjava/lang/String;II)Z
.end method

.method public native setSlowAccelerateSpeed(JJ)I
.end method

.method public native setSpeedLimit(JJ)Z
.end method

.method public native setTaskAllowUseResource(JI)I
.end method

.method public native setTaskInvalid(J)I
.end method

.method public native setTaskPriority(J)I
.end method

.method public native setTaskSpeedLimit(JJ)Z
.end method

.method public native setTrialSwitch(JI)V
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native setUploadControlParam(JJJZI)I
.end method

.method public native setUploadSwitch(Z)I
.end method

.method public native setVipType(Ljava/lang/String;)I
.end method

.method public native statExternalInfoU64(JILjava/lang/String;JI)V
.end method

.method public native stopHighSpeedTrial(J)V
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public varargs native suspendDownload([J)I
.end method
