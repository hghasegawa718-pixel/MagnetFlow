.class public Lcom/xunlei/download/DownloadManager$Request;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "Request"
.end annotation


# static fields
.field private static final A:I = 0x2

.field public static final NETWORK_BLUETOOTH:I = 0x4

.field public static final NETWORK_MOBILE:I = 0x1

.field public static final NETWORK_MOBILE_ONCE:I = 0x8

.field public static final NETWORK_WIFI:I = 0x2

.field public static final VISIBILITY_HIDDEN:I = 0x2

.field public static final VISIBILITY_VISIBLE:I = 0x0

.field public static final VISIBILITY_VISIBLE_NOTIFY_COMPLETED:I = 0x1

.field public static final VISIBILITY_VISIBLE_NOTIFY_ONLY_COMPLETION:I = 0x3

.field static final f:Z

.field private static final z:I


# instance fields
.field private B:I

.field protected a:Landroid/net/Uri;

.field protected b:Landroid/net/Uri;

.field c:Z

.field d:Ljava/lang/CharSequence;

.field e:Ljava/lang/String;

.field private g:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Landroid/util/Pair<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;>;"
        }
    .end annotation
.end field

.field private h:Ljava/lang/CharSequence;

.field private i:Ljava/lang/String;

.field private j:I

.field private k:Z

.field private l:Z

.field private m:Z

.field private n:Z

.field private o:Z

.field private p:Z

.field private q:Z

.field private r:Z

.field private s:Ljava/lang/String;

.field private t:Ljava/lang/String;

.field private u:Z

.field private v:J

.field private w:Z

.field private x:J

.field private y:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xf9

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    const-class v0, Lcom/xunlei/download/DownloadManager;

    const/4 v0, 0x1

    sput-boolean v0, Lcom/xunlei/download/DownloadManager$Request;->f:Z

    return-void
.end method

.method public constructor <init>(Landroid/net/Uri;)V
    .locals 6

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    iput-boolean v0, p0, Lcom/xunlei/download/DownloadManager$Request;->c:Z

    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    iput-object v1, p0, Lcom/xunlei/download/DownloadManager$Request;->g:Ljava/util/List;

    const/4 v1, -0x1

    iput v1, p0, Lcom/xunlei/download/DownloadManager$Request;->j:I

    const/4 v2, 0x1

    iput-boolean v2, p0, Lcom/xunlei/download/DownloadManager$Request;->k:Z

    iput-boolean v2, p0, Lcom/xunlei/download/DownloadManager$Request;->l:Z

    iput-boolean v2, p0, Lcom/xunlei/download/DownloadManager$Request;->m:Z

    iput-boolean v0, p0, Lcom/xunlei/download/DownloadManager$Request;->n:Z

    iput-boolean v0, p0, Lcom/xunlei/download/DownloadManager$Request;->o:Z

    iput-boolean v0, p0, Lcom/xunlei/download/DownloadManager$Request;->p:Z

    iput-boolean v2, p0, Lcom/xunlei/download/DownloadManager$Request;->q:Z

    iput-boolean v0, p0, Lcom/xunlei/download/DownloadManager$Request;->r:Z

    const/4 v3, 0x0

    iput-object v3, p0, Lcom/xunlei/download/DownloadManager$Request;->s:Ljava/lang/String;

    iput-object v3, p0, Lcom/xunlei/download/DownloadManager$Request;->t:Ljava/lang/String;

    iput-boolean v2, p0, Lcom/xunlei/download/DownloadManager$Request;->u:Z

    const-wide/16 v4, 0x0

    iput-wide v4, p0, Lcom/xunlei/download/DownloadManager$Request;->v:J

    iput-boolean v0, p0, Lcom/xunlei/download/DownloadManager$Request;->w:Z

    iput-wide v4, p0, Lcom/xunlei/download/DownloadManager$Request;->x:J

    iput v1, p0, Lcom/xunlei/download/DownloadManager$Request;->y:I

    iput-object v3, p0, Lcom/xunlei/download/DownloadManager$Request;->e:Ljava/lang/String;

    iput v0, p0, Lcom/xunlei/download/DownloadManager$Request;->B:I

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager$Request;->a:Landroid/net/Uri;

    return-void
.end method

.method constructor <init>(Ljava/lang/String;)V
    .locals 0

    invoke-static {p1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p1

    invoke-direct {p0, p1}, Lcom/xunlei/download/DownloadManager$Request;-><init>(Landroid/net/Uri;)V

    return-void
.end method

.method private native a(Landroid/content/ContentValues;)V
.end method

.method private native a(Landroid/content/ContentValues;Ljava/lang/String;Ljava/lang/Object;)V
.end method

.method private native a(Ljava/io/File;Ljava/lang/String;)V
.end method


# virtual methods
.method native a(Landroid/content/Context;Ljava/lang/String;)Landroid/content/ContentValues;
.end method

.method native a()Z
.end method

.method public native addRequestHeader(Ljava/lang/String;Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native allowScanningByMediaScanner()V
.end method

.method public native forceDownloadInMobileNetwork()Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public final native getRequestHeader()Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/List<",
            "Landroid/util/Pair<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;>;"
        }
    .end annotation
.end method

.method public native setAllowResType(I)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setAllowedAutoResume(Z)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setAllowedNetworkTypes(I)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setAllowedOverMetered(Z)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setAllowedOverRoaming(Z)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setBtInfoHash(Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setBtSelectSet([I)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setBtSelectSet([J)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setCustomFlags(J)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setDescription(Ljava/lang/CharSequence;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setDestinationInExternalFilesDir(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setDestinationInExternalPublicDir(Ljava/lang/String;Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setDestinationToSystemCache()Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setDestinationUri(Landroid/net/Uri;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setDestinationUri(Ljava/lang/String;Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setDownloadDelay(Z)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setDownloadSpdy(Z)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setDownloadTaskXLOrigin(Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setMimeType(Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setNotificationVisibility(I)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setShowRunningNotification(Z)Lcom/xunlei/download/DownloadManager$Request;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation
.end method

.method public native setSynchroLxTask2Server(Z)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setTaskGroup(J)V
.end method

.method public native setTitle(Ljava/lang/CharSequence;)Lcom/xunlei/download/DownloadManager$Request;
.end method

.method public native setVisibleInDownloadsUi(Z)Lcom/xunlei/download/DownloadManager$Request;
.end method
