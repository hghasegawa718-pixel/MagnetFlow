.class public Lcom/xunlei/download/DownloadManager$GroupRequest;
.super Lcom/xunlei/download/DownloadManager$Request;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "GroupRequest"
.end annotation


# static fields
.field public static final GROUP_TASK_SCHEME:Ljava/lang/String; = "group"


# instance fields
.field private g:Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayList<",
            "Lcom/xunlei/download/DownloadManager$Request;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x39

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/net/Uri;)V
    .locals 1

    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lcom/xunlei/download/DownloadManager$GroupRequest;-><init>(Landroid/net/Uri;[Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>(Landroid/net/Uri;[Ljava/lang/String;)V
    .locals 3

    invoke-direct {p0, p1}, Lcom/xunlei/download/DownloadManager$Request;-><init>(Landroid/net/Uri;)V

    new-instance p1, Ljava/util/ArrayList;

    invoke-direct {p1}, Ljava/util/ArrayList;-><init>()V

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager$GroupRequest;->g:Ljava/util/ArrayList;

    iget-object p1, p0, Lcom/xunlei/download/DownloadManager$GroupRequest;->a:Landroid/net/Uri;

    invoke-virtual {p1}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object p1

    const-string v0, "group"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_2

    iget-object p1, p0, Lcom/xunlei/download/DownloadManager$GroupRequest;->a:Landroid/net/Uri;

    invoke-virtual {p1}, Landroid/net/Uri;->getHost()Ljava/lang/String;

    move-result-object p1

    iput-object p1, p0, Lcom/xunlei/download/DownloadManager$GroupRequest;->d:Ljava/lang/CharSequence;

    if-eqz p2, :cond_1

    array-length p1, p2

    const/4 v0, 0x0

    :goto_0
    if-ge v0, p1, :cond_1

    aget-object v1, p2, v0

    const-string v2, "file://"

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_0

    const-string v1, "DownloadManager"

    const-string v2, "BTTask can not be added as a subtask."

    invoke-static {v1, v2}, Lcom/xunlei/util/XLLog;->e(Ljava/lang/String;Ljava/lang/String;)V

    goto :goto_1

    :cond_0
    new-instance v2, Lcom/xunlei/download/DownloadManager$Request;

    invoke-static {v1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v1

    invoke-direct {v2, v1}, Lcom/xunlei/download/DownloadManager$Request;-><init>(Landroid/net/Uri;)V

    iget-object v1, p0, Lcom/xunlei/download/DownloadManager$GroupRequest;->g:Ljava/util/ArrayList;

    invoke-virtual {v1, v2}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :goto_1
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    :cond_1
    return-void

    :cond_2
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string/jumbo p2, "uri is not group task"

    invoke-direct {p1, p2}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1
.end method


# virtual methods
.method public native addSubRequest(Lcom/xunlei/download/DownloadManager$Request;)Lcom/xunlei/download/DownloadManager$GroupRequest;
.end method

.method public native getSubList()Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/ArrayList<",
            "Lcom/xunlei/download/DownloadManager$Request;",
            ">;"
        }
    .end annotation
.end method
