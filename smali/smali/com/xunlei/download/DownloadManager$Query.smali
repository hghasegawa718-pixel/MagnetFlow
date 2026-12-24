.class public Lcom/xunlei/download/DownloadManager$Query;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "Query"
.end annotation


# static fields
.field public static final ORDER_ASCENDING:I = 0x1

.field public static final ORDER_DESCENDING:I = 0x2


# instance fields
.field private a:[J

.field private b:Ljava/lang/Integer;

.field private c:Ljava/lang/String;

.field private d:I

.field private e:Z

.field private f:Z

.field private g:[Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x29

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager$Query;->a:[J

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager$Query;->b:Ljava/lang/Integer;

    const-string v1, "lastmod"

    iput-object v1, p0, Lcom/xunlei/download/DownloadManager$Query;->c:Ljava/lang/String;

    const/4 v1, 0x2

    iput v1, p0, Lcom/xunlei/download/DownloadManager$Query;->d:I

    const/4 v1, 0x0

    iput-boolean v1, p0, Lcom/xunlei/download/DownloadManager$Query;->e:Z

    iput-boolean v1, p0, Lcom/xunlei/download/DownloadManager$Query;->f:Z

    iput-object v0, p0, Lcom/xunlei/download/DownloadManager$Query;->g:[Ljava/lang/String;

    return-void
.end method

.method private native a(Ljava/lang/String;I)Ljava/lang/String;
.end method

.method private native a(Ljava/lang/String;Ljava/lang/Iterable;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/lang/Iterable<",
            "Ljava/lang/String;",
            ">;)",
            "Ljava/lang/String;"
        }
    .end annotation
.end method


# virtual methods
.method native a(Landroid/content/ContentResolver;Landroid/net/Uri;)Landroid/database/Cursor;
.end method

.method public native getProjection()[Ljava/lang/String;
.end method

.method public native getSelection()Ljava/lang/String;
.end method

.method public native getSelectionArgs()[Ljava/lang/String;
.end method

.method public native getSortOrder()Ljava/lang/String;
.end method

.method public native orderBy(Ljava/lang/String;I)Lcom/xunlei/download/DownloadManager$Query;
.end method

.method public varargs native setFilterById([J)Lcom/xunlei/download/DownloadManager$Query;
.end method

.method public native setFilterByStatus(I)Lcom/xunlei/download/DownloadManager$Query;
.end method

.method public native setOnlyIncludeMainTasks(Z)Lcom/xunlei/download/DownloadManager$Query;
.end method

.method public native setOnlyIncludeVisibleInDownloadsUi(Z)Lcom/xunlei/download/DownloadManager$Query;
.end method

.method public varargs native setProjection([Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$Query;
.end method
