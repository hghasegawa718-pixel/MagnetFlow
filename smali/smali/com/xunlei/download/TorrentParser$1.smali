.class Lcom/xunlei/download/TorrentParser$1;
.super Landroid/os/Handler;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/TorrentParser;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final a:Lcom/xunlei/download/TorrentParser;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x144

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/download/TorrentParser;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/TorrentParser$1;->a:Lcom/xunlei/download/TorrentParser;

    invoke-direct {p0}, Landroid/os/Handler;-><init>()V

    return-void
.end method


# virtual methods
.method public native handleMessage(Landroid/os/Message;)V
.end method
