.class public Lcom/xunlei/download/proguard/ab;
.super Ljava/lang/Object;

# interfaces
.implements Lcom/xunlei/download/backups/IRecoveryInterface;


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

.field private c:Ljava/lang/String;

.field private d:Ljava/lang/String;

.field private e:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x11c

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Lcom/xunlei/download/DownloadManager;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/ab;->b:Ljava/util/ArrayList;

    const-string v0, "1.0"

    iput-object v0, p0, Lcom/xunlei/download/proguard/ab;->c:Ljava/lang/String;

    const-string v0, ""

    iput-object v0, p0, Lcom/xunlei/download/proguard/ab;->d:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/proguard/ab;->e:Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/proguard/ab;->a:Lcom/xunlei/download/DownloadManager;

    return-void
.end method

.method private native a(I)I
.end method

.method private native a(Lcom/xunlei/download/proguard/z;)J
.end method

.method private native a()V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/backups/BackupException;
        }
    .end annotation
.end method

.method private native a(Lcom/xunlei/download/backups/IRecoveryObserver;)V
.end method

.method private native a(Lorg/json/JSONArray;)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation
.end method

.method private native a(Lorg/json/JSONArray;Ljava/util/List;)V
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lorg/json/JSONArray;",
            "Ljava/util/List<",
            "Lcom/xunlei/download/proguard/z$a;",
            ">;)V"
        }
    .end annotation
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation
.end method

.method private native a(Lorg/json/JSONObject;)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation
.end method

.method private native b(Lcom/xunlei/download/proguard/z;)J
.end method

.method private native b(Lorg/json/JSONArray;Ljava/util/List;)V
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lorg/json/JSONArray;",
            "Ljava/util/List<",
            "Lcom/xunlei/download/proguard/z$b;",
            ">;)V"
        }
    .end annotation
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lorg/json/JSONException;
        }
    .end annotation
.end method

.method private native c(Lcom/xunlei/download/proguard/z;)J
.end method

.method private native d(Lcom/xunlei/download/proguard/z;)J
.end method


# virtual methods
.method public native recovery(Ljava/lang/String;Lcom/xunlei/download/backups/IRecoveryObserver;)I
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/backups/BackupException;
        }
    .end annotation
.end method
