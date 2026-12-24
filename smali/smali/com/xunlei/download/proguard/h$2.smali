.class Lcom/xunlei/download/proguard/h$2;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/download/proguard/h;->b(Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final a:Lcom/xunlei/download/DownloadManager;

.field final b:Lcom/xunlei/download/proguard/h;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xc4

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/download/proguard/h;Lcom/xunlei/download/DownloadManager;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/proguard/h$2;->b:Lcom/xunlei/download/proguard/h;

    iput-object p2, p0, Lcom/xunlei/download/proguard/h$2;->a:Lcom/xunlei/download/DownloadManager;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
