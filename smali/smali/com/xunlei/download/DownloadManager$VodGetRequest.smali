.class public Lcom/xunlei/download/DownloadManager$VodGetRequest;
.super Lcom/xunlei/download/DownloadManager$Request;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "VodGetRequest"
.end annotation


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x53

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/net/Uri;)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/xunlei/download/DownloadManager$Request;-><init>(Landroid/net/Uri;)V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/xunlei/download/DownloadManager$Request;-><init>(Ljava/lang/String;)V

    return-void
.end method


# virtual methods
.method native a(Landroid/content/Context;Ljava/lang/String;)Landroid/content/ContentValues;
.end method
