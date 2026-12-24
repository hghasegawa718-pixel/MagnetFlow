.class public Lcom/xunlei/download/proguard/y;
.super Ljava/lang/Object;

# interfaces
.implements Lcom/xunlei/download/backups/IBackupInterface;


# instance fields
.field private a:Lcom/xunlei/download/DownloadManager;

.field private b:Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayList<",
            "Lcom/xunlei/download/proguard/z;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x68

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Lcom/xunlei/download/DownloadManager;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/y;->b:Ljava/util/ArrayList;

    iput-object p1, p0, Lcom/xunlei/download/proguard/y;->a:Lcom/xunlei/download/DownloadManager;

    return-void
.end method

.method private native a(I)I
.end method

.method private native a(Lcom/xunlei/download/DownloadManager$TaskType;)I
.end method

.method private native a(Ljava/lang/String;)Ljava/lang/String;
.end method

.method private native a(Ljava/util/List;)Lorg/json/JSONArray;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/xunlei/download/proguard/z$a;",
            ">;)",
            "Lorg/json/JSONArray;"
        }
    .end annotation
.end method

.method private native a(Lcom/xunlei/download/proguard/z;)Lorg/json/JSONObject;
.end method

.method private native a(JLcom/xunlei/download/proguard/z;)V
.end method

.method private native a(JLjava/lang/String;)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/backups/BackupException;
        }
    .end annotation
.end method

.method private native a(Landroid/database/Cursor;Lcom/xunlei/download/proguard/z;)V
.end method

.method private native b(Ljava/util/List;)Lorg/json/JSONArray;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/xunlei/download/proguard/z$b;",
            ">;)",
            "Lorg/json/JSONArray;"
        }
    .end annotation
.end method

.method private native b(JLcom/xunlei/download/proguard/z;)V
.end method

.method private native b(Landroid/database/Cursor;Lcom/xunlei/download/proguard/z;)V
.end method

.method private native b(Ljava/lang/String;)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/backups/BackupException;
        }
    .end annotation
.end method

.method private native c(Landroid/database/Cursor;Lcom/xunlei/download/proguard/z;)V
.end method

.method private native d(Landroid/database/Cursor;Lcom/xunlei/download/proguard/z;)V
.end method


# virtual methods
.method public native backup(Ljava/util/Map;Ljava/lang/String;)I
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/Long;",
            "Ljava/lang/String;",
            ">;",
            "Ljava/lang/String;",
            ")I"
        }
    .end annotation
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/backups/BackupException;
        }
    .end annotation
.end method
