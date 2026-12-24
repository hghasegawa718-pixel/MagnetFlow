.class public final Lcom/xunlei/download/Downloads$Impl;
.super Ljava/lang/Object;

# interfaces
.implements Landroid/provider/BaseColumns;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/Downloads;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Impl"
.end annotation

.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/Downloads$Impl$RequestHeaders;
    }
.end annotation


# static fields
.field public static final ACTION_DOWNLOAD_COMPLETED:Ljava/lang/String; = "android.intent.action.DOWNLOAD_COMPLETED"

.field public static final ACTION_NOTIFICATION_CLICKED:Ljava/lang/String; = "android.intent.action.DOWNLOAD_NOTIFICATION_CLICKED"

.field public static final ALL_DOWNLOADS_CONTENT_URI:Landroid/net/Uri;

.field public static final COLUMN_ADDITION_LX_SPEED:Ljava/lang/String; = "addition_lx_speed"

.field public static final COLUMN_ADDITION_VIP_SPEED:Ljava/lang/String; = "addition_vip_speed"

.field public static final COLUMN_ALLOWED_NETWORK_TYPES:Ljava/lang/String; = "allowed_network_types"

.field public static final COLUMN_ALLOW_AUTO_RESUME:Ljava/lang/String; = "allow_auto_resume"

.field public static final COLUMN_ALLOW_METERED:Ljava/lang/String; = "allow_metered"

.field public static final COLUMN_ALLOW_RES_TYPES:Ljava/lang/String; = "allow_res_types"

.field public static final COLUMN_ALLOW_ROAMING:Ljava/lang/String; = "allow_roaming"

.field public static final COLUMN_ALLOW_WRITE:Ljava/lang/String; = "allow_write"

.field public static final COLUMN_APK_PACKAGE:Ljava/lang/String; = "apk_package"

.field public static final COLUMN_APK_VERSION:Ljava/lang/String; = "apk_version"

.field public static final COLUMN_APP_DATA:Ljava/lang/String; = "entity"

.field public static final COLUMN_BT_INFO_HASH:Ljava/lang/String; = "etag"

.field public static final COLUMN_BT_PARENT_ID:Ljava/lang/String; = "bt_parent_id"

.field public static final COLUMN_BT_REAL_SUB_INDEX:Ljava/lang/String; = "bt_real_sub_index"

.field public static final COLUMN_BT_SELECT_SET:Ljava/lang/String; = "bt_select_set"

.field public static final COLUMN_BT_SUB_INDEX:Ljava/lang/String; = "bt_sub_index"

.field public static final COLUMN_BT_SUB_IS_SELECTED:Ljava/lang/String; = "bt_sub_is_selected"

.field public static final COLUMN_BYPASS_RECOMMENDED_SIZE_LIMIT:Ljava/lang/String; = "bypass_recommended_size_limit"

.field public static final COLUMN_CDN_SPEED:Ljava/lang/String; = "cdn_speed"

.field public static final COLUMN_CHANGE_ORIGIN_URL:Ljava/lang/String; = "change_origin_url"

.field public static final COLUMN_CID:Ljava/lang/String; = "cid"

.field public static final COLUMN_CONTROL:Ljava/lang/String; = "control"

.field public static final COLUMN_COOKIE_DATA:Ljava/lang/String; = "cookiedata"

.field public static final COLUMN_CREATE_TIME:Ljava/lang/String; = "create_time"

.field public static final COLUMN_CURRENT_BYTES:Ljava/lang/String; = "current_bytes"

.field public static final COLUMN_CUSTOM_FLAGS:Ljava/lang/String; = "custom_flags"

.field public static final COLUMN_DCDN_RECEIVE_SIZE:Ljava/lang/String; = "dcdn_receive_size"

.field public static final COLUMN_DCDN_SPEED:Ljava/lang/String; = "dcdn_speed"

.field public static final COLUMN_DELETED:Ljava/lang/String; = "deleted"

.field public static final COLUMN_DESCRIPTION:Ljava/lang/String; = "description"

.field public static final COLUMN_DESTINATION:Ljava/lang/String; = "destination"

.field public static final COLUMN_DOWNLOAD_DURATION:Ljava/lang/String; = "download_duration"

.field public static final COLUMN_DOWNLOAD_FILE_COUNT:Ljava/lang/String; = "download_file_count"

.field public static final COLUMN_DOWNLOAD_SPEED:Ljava/lang/String; = "download_speed"

.field public static final COLUMN_ERROR_MSG:Ljava/lang/String; = "errorMsg"

.field public static final COLUMN_EXTRA:Ljava/lang/String; = "extra"

.field public static final COLUMN_FAILED_CONNECTIONS:Ljava/lang/String; = "numfailed"

.field public static final COLUMN_FILE_NAME_HINT:Ljava/lang/String; = "hint"

.field public static final COLUMN_FIRST_MEDIA_STATE:Ljava/lang/String; = "fm_state"

.field public static final COLUMN_GCID:Ljava/lang/String; = "gcid"

.field public static final COLUMN_GROUP_ID:Ljava/lang/String; = "group_id"

.field public static final COLUMN_GROUP_PRIORITY:Ljava/lang/String; = "group_priority"

.field public static final COLUMN_IS_DCDN_SPEEDUP:Ljava/lang/String; = "is_dcdn_speedup"

.field public static final COLUMN_IS_LX_SPEEDUP:Ljava/lang/String; = "is_lx_speedup"

.field public static final COLUMN_IS_PUBLIC_API:Ljava/lang/String; = "is_public_api"

.field public static final COLUMN_IS_VIP_SPEEDUP:Ljava/lang/String; = "is_vip_speedup"

.field public static final COLUMN_IS_VISIBLE_IN_DOWNLOADS_UI:Ljava/lang/String; = "is_visible_in_downloads_ui"

.field public static final COLUMN_LAN_ACC_STATE:Ljava/lang/String; = "lan_acc_state"

.field public static final COLUMN_LAN_PEER_INFO:Ljava/lang/String; = "lan_peer_info"

.field public static final COLUMN_LAST_MODIFICATION:Ljava/lang/String; = "lastmod"

.field public static final COLUMN_LAST_UPDATESRC:Ljava/lang/String; = "lastUpdateSrc"

.field public static final COLUMN_LX_PROGRESS:Ljava/lang/String; = "lx_progress"

.field public static final COLUMN_LX_RECEIVE_SIZE:Ljava/lang/String; = "lx_receive_size"

.field public static final COLUMN_LX_STATUS:Ljava/lang/String; = "lx_status"

.field public static final COLUMN_MEDIAPROVIDER_URI:Ljava/lang/String; = "mediaprovider_uri"

.field public static final COLUMN_MEDIA_SCANNED:Ljava/lang/String; = "scanned"

.field public static final COLUMN_MIME_TYPE:Ljava/lang/String; = "mimetype"

.field public static final COLUMN_NOTIFICATION_CLASS:Ljava/lang/String; = "notificationclass"

.field public static final COLUMN_NOTIFICATION_EXTRAS:Ljava/lang/String; = "notificationextras"

.field public static final COLUMN_NOTIFICATION_PACKAGE:Ljava/lang/String; = "notificationpackage"

.field public static final COLUMN_NO_INTEGRITY:Ljava/lang/String; = "no_integrity"

.field public static final COLUMN_ORIGIN_ERRCODE:Ljava/lang/String; = "origin_errcode"

.field public static final COLUMN_ORIGIN_RECEIVE_SIZE:Ljava/lang/String; = "origin_receive_size"

.field public static final COLUMN_ORIGIN_SPEED:Ljava/lang/String; = "origin_speed"

.field public static final COLUMN_OTHER_UID:Ljava/lang/String; = "otheruid"

.field public static final COLUMN_P2P_RECEIVE_SIZE:Ljava/lang/String; = "p2p_receive_size"

.field public static final COLUMN_P2P_SPEED:Ljava/lang/String; = "p2p_speed"

.field public static final COLUMN_P2S_RECEIVE_SIZE:Ljava/lang/String; = "p2s_receive_size"

.field public static final COLUMN_P2S_SPEED:Ljava/lang/String; = "p2s_speed"

.field public static final COLUMN_PLAY_MODE:Ljava/lang/String; = "play_mode"

.field public static final COLUMN_PREMIUM_BYTES:Ljava/lang/String; = "premium_bytes"

.field public static final COLUMN_PREMIUM_COUNT:Ljava/lang/String; = "premium_count"

.field public static final COLUMN_PREMIUM_EMERGENCY:Ljava/lang/String; = "premium_emergency"

.field public static final COLUMN_PREMIUM_USING:Ljava/lang/String; = "premium_using"

.field public static final COLUMN_PRIORITY:Ljava/lang/String; = "priority"

.field public static final COLUMN_RANGE_INFO:Ljava/lang/String; = "range_info"

.field public static final COLUMN_REFERER:Ljava/lang/String; = "referer"

.field public static final COLUMN_RES_TOTAL:Ljava/lang/String; = "res_total"

.field public static final COLUMN_RES_USED_TOTAL:Ljava/lang/String; = "res_used_total"

.field public static final COLUMN_SLOW_ACC_ERRNO:Ljava/lang/String; = "slow_acc_errno"

.field public static final COLUMN_SLOW_ACC_SPEED:Ljava/lang/String; = "slow_acc_speed"

.field public static final COLUMN_SLOW_ACC_STATUS:Ljava/lang/String; = "slow_acc_status"

.field public static final COLUMN_STATUS:Ljava/lang/String; = "status"

.field public static final COLUMN_SYNCRO_LX_TASK_TO_SERVER:Ljava/lang/String; = "syncro_lxtask2server"

.field public static final COLUMN_TASK_ACC_TYPE:Ljava/lang/String; = "acc_type"

.field public static final COLUMN_TASK_MAX_DOWNLOAD_SPEED:Ljava/lang/String; = "task_max_download_speed"

.field public static final COLUMN_TASK_PRODUCT_TYPE:Ljava/lang/String; = "product_type"

.field public static final COLUMN_TASK_TOKEN:Ljava/lang/String; = "task_token"

.field public static final COLUMN_TASK_TYPE:Ljava/lang/String; = "task_type"

.field public static final COLUMN_TASK_TYPE_EXT:Ljava/lang/String; = "task_type_ext"

.field public static final COLUMN_TITLE:Ljava/lang/String; = "title"

.field public static final COLUMN_TOTAL_BYTES:Ljava/lang/String; = "total_bytes"

.field public static final COLUMN_TOTAL_FILE_COUNT:Ljava/lang/String; = "total_file_count"

.field public static final COLUMN_URI:Ljava/lang/String; = "uri"

.field public static final COLUMN_USER_AGENT:Ljava/lang/String; = "useragent"

.field public static final COLUMN_VIP_ERRNO:Ljava/lang/String; = "vip_errno"

.field public static final COLUMN_VIP_RECEIVE_SIZE:Ljava/lang/String; = "vip_receive_size"

.field public static final COLUMN_VIP_STATUS:Ljava/lang/String; = "vip_status"

.field public static final COLUMN_VIP_TRIAL_ERRNO:Ljava/lang/String; = "vip_trial_errno"

.field public static final COLUMN_VIP_TRIAL_STATUS:Ljava/lang/String; = "vip_trial_status"

.field public static final COLUMN_VISIBILITY:Ljava/lang/String; = "visibility"

.field public static final COLUMN_XL_ORIGIN:Ljava/lang/String; = "xl_origin"

.field public static final COLUMN_XUNLEI_SPDY:Ljava/lang/String; = "xunlei_spdy"

.field public static final CONTENT_URI:Landroid/net/Uri;

.field public static final CONTROL_INVALID_TASK:I = 0x2

.field public static final CONTROL_PAUSED:I = 0x1

.field public static final CONTROL_RUN:I = 0x0

.field public static final CONTROL_SUSPEND:I = 0xa

.field public static final DESTINATION_CACHE_PARTITION:I = 0x1

.field public static final DESTINATION_CACHE_PARTITION_NOROAMING:I = 0x3

.field public static final DESTINATION_CACHE_PARTITION_PURGEABLE:I = 0x2

.field public static final DESTINATION_EXTERNAL:I = 0x0

.field public static final DESTINATION_FILE_URI:I = 0x4

.field public static final DESTINATION_NON_DOWNLOADMANAGER_DOWNLOAD:I = 0x6

.field public static final DESTINATION_SYSTEMCACHE_PARTITION:I = 0x5

.field public static final LAST_UPDATESRC_DONT_NOTIFY_DOWNLOADSVC:I = 0x1

.field public static final LAST_UPDATESRC_NOT_RELEVANT:I = 0x0

.field public static final MIN_ARTIFICIAL_ERROR_STATUS:I = 0x1e8

.field public static final PERMISSION_ACCESS:Ljava/lang/String; = "android.permission.ACCESS_DOWNLOAD_MANAGER"

.field public static final PERMISSION_ACCESS_ADVANCED:Ljava/lang/String; = "android.permission.ACCESS_DOWNLOAD_MANAGER_ADVANCED"

.field public static final PERMISSION_ACCESS_ALL:Ljava/lang/String; = "android.permission.ACCESS_ALL_DOWNLOADS"

.field public static final PERMISSION_CACHE:Ljava/lang/String; = "android.permission.ACCESS_CACHE_FILESYSTEM"

.field public static final PERMISSION_CACHE_NON_PURGEABLE:Ljava/lang/String; = "android.permission.DOWNLOAD_CACHE_NON_PURGEABLE"

.field public static final PERMISSION_NO_NOTIFICATION:Ljava/lang/String; = "android.permission.DOWNLOAD_WITHOUT_NOTIFICATION"

.field public static final PERMISSION_SEND_INTENTS:Ljava/lang/String; = "android.permission.SEND_DOWNLOAD_COMPLETED_INTENTS"

.field public static final PUBLICLY_ACCESSIBLE_DOWNLOADS_URI:Landroid/net/Uri;

.field public static final PUBLICLY_ACCESSIBLE_DOWNLOADS_URI_SEGMENT:Ljava/lang/String; = "public_downloads"

.field public static final STATUS_BAD_REQUEST:I = 0x190

.field public static final STATUS_BLOCKED:I = 0x1f2
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end field

.field public static final STATUS_CANCELED:I = 0x1ea

.field public static final STATUS_CANNOT_RESUME:I = 0x1e9

.field public static final STATUS_DELETE:I = 0x1

.field public static final STATUS_DEVICE_NOT_FOUND_ERROR:I = 0xc7

.field public static final STATUS_DOWNLOADSDK_NOT_INIT:I = 0x1f6

.field public static final STATUS_FILE_ALREADY_EXISTS_ERROR:I = 0x1e8

.field public static final STATUS_FILE_ERROR:I = 0x1ec

.field public static final STATUS_HTTP_DATA_ERROR:I = 0x1ef

.field public static final STATUS_HTTP_EXCEPTION:I = 0x1f0

.field public static final STATUS_INSERT:I = 0x0

.field public static final STATUS_INSUFFICIENT_SPACE_ERROR:I = 0xc6

.field public static final STATUS_LENGTH_REQUIRED:I = 0x19b

.field public static final STATUS_LX_VIP_ERROR_START:I = 0x258

.field public static final STATUS_NOT_ACCEPTABLE:I = 0x196

.field public static final STATUS_PAUSED_BY_APP:I = 0xc1

.field public static final STATUS_PEER_NOT_FOUND_ERROR:I = 0x1f4

.field public static final STATUS_PENDING:I = 0xbe

.field public static final STATUS_PENDING_PLAY_STAT:I = 0xbf

.field public static final STATUS_PRECONDITION_FAILED:I = 0x19c

.field public static final STATUS_QUEUED_FOR_WIFI:I = 0xc4

.field public static final STATUS_RUNNING:I = 0xc0

.field public static final STATUS_SUCCESS:I = 0xc8

.field public static final STATUS_TASK_INVALID:I = 0x259

.field public static final STATUS_TIME_OUT:I = 0x1f5

.field public static final STATUS_TOO_MANY_REDIRECTS:I = 0x1f1

.field public static final STATUS_UNHANDLED_HTTP_CODE:I = 0x1ee

.field public static final STATUS_UNHANDLED_REDIRECT:I = 0x1ed

.field public static final STATUS_UNKNOWN_ERROR:I = 0x1eb

.field public static final STATUS_WAITING_FOR_NETWORK:I = 0xc3

.field public static final STATUS_WAITING_TO_RETRY:I = 0xc2

.field public static final STATUS_XUNLEI_SPDY_EXCEPTION:I = 0x1f3

.field public static final VISIBILITY_HIDDEN:I = 0x2

.field public static final VISIBILITY_VISIBLE:I = 0x0

.field public static final VISIBILITY_VISIBLE_NOTIFY_COMPLETED:I = 0x1

.field public static final _DATA:Ljava/lang/String; = "_data"


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xf4

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    const-string v0, "content://downloads/my_downloads"

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    sput-object v0, Lcom/xunlei/download/Downloads$Impl;->CONTENT_URI:Landroid/net/Uri;

    const-string v0, "content://downloads/all_downloads"

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    sput-object v0, Lcom/xunlei/download/Downloads$Impl;->ALL_DOWNLOADS_CONTENT_URI:Landroid/net/Uri;

    const-string v0, "content://downloads/public_downloads"

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    sput-object v0, Lcom/xunlei/download/Downloads$Impl;->PUBLICLY_ACCESSIBLE_DOWNLOADS_URI:Landroid/net/Uri;

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native isNotificationToBeDisplayed(I)Z
.end method

.method public static native isStatusClientError(I)Z
.end method

.method public static native isStatusCompleted(I)Z
.end method

.method public static native isStatusError(I)Z
.end method

.method public static native isStatusInformational(I)Z
.end method

.method public static native isStatusServerError(I)Z
.end method

.method public static native isStatusSuccess(I)Z
.end method

.method public static native statusToString(I)Ljava/lang/String;
.end method
