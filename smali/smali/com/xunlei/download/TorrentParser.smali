.class public Lcom/xunlei/download/TorrentParser;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/TorrentParser$OnTorrentParserListener;,
        Lcom/xunlei/download/TorrentParser$ParseResult;,
        Lcom/xunlei/download/TorrentParser$ParseResult$Code;
    }
.end annotation


# static fields
.field private static final a:Ljava/lang/String; = "TorrentParser"

.field private static final b:I = 0x1988

.field private static final c:I = 0x1989


# instance fields
.field private d:Lcom/xunlei/download/TorrentParser$OnTorrentParserListener;

.field private e:Landroid/content/Context;

.field private f:Ljava/io/File;

.field private g:Ljava/lang/Thread;

.field private h:J

.field private i:Z

.field private j:Ljava/util/concurrent/ExecutorService;

.field private k:Landroid/os/Handler;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x10b

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Lcom/xunlei/download/TorrentParser$OnTorrentParserListener;)V
    .locals 1

    const/4 v0, 0x0

    invoke-direct {p0, p1, p2, v0}, Lcom/xunlei/download/TorrentParser;-><init>(Landroid/content/Context;Lcom/xunlei/download/TorrentParser$OnTorrentParserListener;Ljava/util/concurrent/ExecutorService;)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Lcom/xunlei/download/TorrentParser$OnTorrentParserListener;Ljava/util/concurrent/ExecutorService;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Lcom/xunlei/download/TorrentParser$1;

    invoke-direct {v0, p0}, Lcom/xunlei/download/TorrentParser$1;-><init>(Lcom/xunlei/download/TorrentParser;)V

    iput-object v0, p0, Lcom/xunlei/download/TorrentParser;->k:Landroid/os/Handler;

    iput-object p1, p0, Lcom/xunlei/download/TorrentParser;->e:Landroid/content/Context;

    iput-object p2, p0, Lcom/xunlei/download/TorrentParser;->d:Lcom/xunlei/download/TorrentParser$OnTorrentParserListener;

    const-wide/16 p1, -0x1

    iput-wide p1, p0, Lcom/xunlei/download/TorrentParser;->h:J

    iput-object p3, p0, Lcom/xunlei/download/TorrentParser;->j:Ljava/util/concurrent/ExecutorService;

    return-void
.end method

.method static synthetic a(Lcom/xunlei/download/TorrentParser;)Lcom/xunlei/download/TorrentParser$OnTorrentParserListener;
    .locals 0

    iget-object p0, p0, Lcom/xunlei/download/TorrentParser;->d:Lcom/xunlei/download/TorrentParser$OnTorrentParserListener;

    return-object p0
.end method


# virtual methods
.method public native cancel()V
.end method

.method public native parse(Ljava/io/File;)V
.end method

.method public native parse(Ljava/io/File;J)V
.end method

.method public native parse(Ljava/io/File;JZ)V
.end method

.method public native run()V
.end method
