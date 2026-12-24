.class public Lcom/xunlei/download/DownloadManager$VodPlayRequest;
.super Lcom/xunlei/download/DownloadManager$Request;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "VodPlayRequest"
.end annotation


# instance fields
.field private g:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x19

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/net/Uri;I)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/xunlei/download/DownloadManager$Request;-><init>(Landroid/net/Uri;)V

    iput p2, p0, Lcom/xunlei/download/DownloadManager$VodPlayRequest;->g:I

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;I)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/xunlei/download/DownloadManager$Request;-><init>(Ljava/lang/String;)V

    iput p2, p0, Lcom/xunlei/download/DownloadManager$VodPlayRequest;->g:I

    return-void
.end method


# virtual methods
.method native a(Landroid/content/Context;Ljava/lang/String;)Landroid/content/ContentValues;
.end method
