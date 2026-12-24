.class public Lcom/xunlei/util/StatHelper;
.super Ljava/lang/Object;


# static fields
.field private static final a:Ljava/lang/String; = "StatHelper"

.field private static final b:Ljava/lang/String; = "eGxfZGxfc2RrX2FuZHJvaWQAEgAC"

.field private static final c:Ljava/lang/String; = "xl_dl_sdk_android"

.field private static final d:Ljava/lang/String; = "xl_dl_sdk_android"

.field private static final e:Ljava/lang/String; = "download_sdk"

.field private static final f:Ljava/lang/String; = "android_sdk_stat_config.xml"

.field private static final h:Ljava/lang/String; = "DBException"

.field private static final i:Ljava/lang/String; = "PeeridException"

.field private static final l:Ljava/lang/String; = "<config><server><tcp host=\"dlandroid.rcv.sandai.net\" port=\"80\"/></server><priority><level id=\"0\" report_time=\"0\"/><level id=\"1\" report_time=\"0\"/><level id=\"2\" report_time=\"1\"/><level id=\"3\" report_time=\"-1\"/><level id=\"4\" report_time=\"-2\"/></priority><stat><event index=\"4711\" key=\"download_sdk\" priority=\"2\"/></stat><max_storage_records>2000</max_storage_records><max_send_records>200</max_send_records><storage_name>statstorage_andriod_sdk.xml</storage_name><seq_id_file_name>andriod_sdk_seq_id</seq_id_file_name></config>"

.field private static p:Lcom/xunlei/util/StatHelper;


# instance fields
.field private g:Ljava/util/concurrent/atomic/AtomicLong;

.field private j:Z

.field private k:Lcom/xunlei/android/xlstat/XLStatManager;

.field private m:Landroid/content/Context;

.field private n:Lcom/xunlei/android/xlstat/param/XLStatKey;

.field private o:Z


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x38

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/util/StatHelper;

    invoke-direct {v0}, Lcom/xunlei/util/StatHelper;-><init>()V

    sput-object v0, Lcom/xunlei/util/StatHelper;->p:Lcom/xunlei/util/StatHelper;

    return-void
.end method

.method public constructor <init>()V
    .locals 3

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/concurrent/atomic/AtomicLong;

    const-wide/16 v1, 0x3e8

    invoke-direct {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicLong;-><init>(J)V

    iput-object v0, p0, Lcom/xunlei/util/StatHelper;->g:Ljava/util/concurrent/atomic/AtomicLong;

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/xunlei/util/StatHelper;->j:Z

    const/4 v1, 0x0

    iput-object v1, p0, Lcom/xunlei/util/StatHelper;->n:Lcom/xunlei/android/xlstat/param/XLStatKey;

    iput-boolean v0, p0, Lcom/xunlei/util/StatHelper;->o:Z

    return-void
.end method

.method private native a(Ljava/lang/String;Ljava/util/HashMap;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)",
            "Ljava/lang/String;"
        }
    .end annotation
.end method

.method private native a()V
.end method

.method private native a(Ljava/util/HashMap;)V
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation
.end method

.method private native a(Ljava/lang/String;Ljava/lang/String;)Z
.end method

.method private native b()Z
.end method

.method private native c()V
.end method

.method public static native getInstance()Lcom/xunlei/util/StatHelper;
.end method


# virtual methods
.method public native generateUniqueId()J
.end method

.method public native init(Landroid/content/Context;Lcom/xunlei/android/xlstat/XLStatManager;)V
.end method

.method public native reportDBException(Ljava/lang/String;)V
.end method

.method public native reportPeeridException()V
.end method

.method public native trackStatusChange(Ljava/lang/String;)V
.end method
