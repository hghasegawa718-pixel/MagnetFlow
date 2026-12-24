.class public Lcom/xunlei/download/proguard/c;
.super Ljava/lang/Object;


# static fields
.field public static final A:I = 0x1e

.field public static final B:I = 0x15180

.field public static final C:I = 0x5

.field public static final D:I = 0x1e

.field static final E:Z = false

.field public static final F:Z = true

.field public static final G:Z = false

.field public static final H:Ljava/lang/String; = "com.android.providers.downloads.documents"

.field public static final I:Ljava/lang/String; = "downloads"

.field public static final J:I = 0x1f4

.field public static final K:Ljava/lang/String; = "special_task_type"

.field public static final L:Ljava/lang/String; = "xunlei.com/xunlei"

.field public static final M:Ljava/lang/String; = "http://group.task.url.placeholder."

.field public static final N:Ljava/lang/String; = "/grouptask/dumny/subgrouptask/"

.field private static final O:Z = false

.field private static final P:Z = false

.field public static final a:Ljava/lang/String; = "DownloadManager"

.field public static final b:Ljava/lang/String; = "method"

.field public static final c:Ljava/lang/String; = "otaupdate"

.field public static final d:Ljava/lang/String; = "no_system"

.field public static final e:Ljava/lang/String; = "etag"

.field public static final f:Ljava/lang/String; = "uid"

.field public static final g:Ljava/lang/String; = "scanned"

.field public static final h:Ljava/lang/String; = "android.intent.action.DOWNLOAD_WAKEUP"

.field public static final i:Ljava/lang/String; = "android.intent.action.DOWNLOAD_OPEN"

.field public static final j:Ljava/lang/String; = "android.intent.action.DOWNLOAD_LIST"

.field public static final k:Ljava/lang/String; = "android.intent.action.DOWNLOAD_HIDE"

.field public static final l:Ljava/lang/String; = "downloadfile"

.field public static final m:Ljava/lang/String; = ".html"

.field public static final n:Ljava/lang/String; = ".txt"

.field public static final o:Ljava/lang/String; = ".bin"

.field public static final p:Ljava/lang/String; = "com.android.providers.downloads"

.field public static final q:Ljava/lang/String; = "-"

.field public static final r:Ljava/lang/String;

.field public static final s:Ljava/lang/String; = "recovery"

.field public static final t:Ljava/lang/String;

.field public static final u:Ljava/lang/String; = "application/vnd.android.package"

.field public static final v:I = 0x1000

.field public static final w:I = 0x1000

.field public static final x:J = 0x5dcL

.field public static final y:I = 0x7a120

.field public static final z:I = 0x5


# direct methods
.method static constructor <clinit>()V
    .locals 7

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "/"

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v2, Landroid/os/Environment;->DIRECTORY_DOWNLOADS:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/xunlei/download/proguard/c;->r:Ljava/lang/String;

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v2, "AndroidDownloadManager"

    invoke-direct {v0, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    sget-object v2, Landroid/os/Build$VERSION;->RELEASE:Ljava/lang/String;

    invoke-static {v2}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v2

    const/4 v3, 0x1

    xor-int/2addr v2, v3

    sget-object v4, Landroid/os/Build;->ID:Ljava/lang/String;

    invoke-static {v4}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v4

    xor-int/2addr v4, v3

    const-string v5, "REL"

    sget-object v6, Landroid/os/Build$VERSION;->CODENAME:Ljava/lang/String;

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_0

    sget-object v5, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-static {v5}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v5

    if-nez v5, :cond_0

    goto :goto_0

    :cond_0
    const/4 v3, 0x0

    :goto_0
    if-eqz v2, :cond_1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sget-object v1, Landroid/os/Build$VERSION;->RELEASE:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_1
    const-string v1, " (Linux; U; Android"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " "

    if-eqz v2, :cond_2

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sget-object v2, Landroid/os/Build$VERSION;->RELEASE:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_2
    if-nez v3, :cond_3

    if-eqz v4, :cond_5

    :cond_3
    const-string v2, ";"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    if-eqz v3, :cond_4

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sget-object v1, Landroid/os/Build;->MODEL:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_4
    if-eqz v4, :cond_5

    const-string v1, " Build/"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    sget-object v1, Landroid/os/Build;->ID:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    :cond_5
    const-string v1, ")"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lcom/xunlei/download/proguard/c;->t:Ljava/lang/String;

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method
