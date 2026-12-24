.class public Lcom/xunlei/download/TorrentParser$ParseResult;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/TorrentParser;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "ParseResult"
.end annotation

.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/TorrentParser$ParseResult$Code;
    }
.end annotation


# instance fields
.field public code:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

.field public mTaskId:J

.field public selectedSet:Lcom/xunlei/downloadlib/parameter/BtIndexSet;

.field public torrentInfo:Lcom/xunlei/downloadlib/parameter/TorrentInfo;


# direct methods
.method constructor <init>(Lcom/xunlei/download/TorrentParser$ParseResult$Code;Lcom/xunlei/downloadlib/parameter/TorrentInfo;Lcom/xunlei/downloadlib/parameter/BtIndexSet;)V
    .locals 6

    const-wide/16 v4, -0x1

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    invoke-direct/range {v0 .. v5}, Lcom/xunlei/download/TorrentParser$ParseResult;-><init>(Lcom/xunlei/download/TorrentParser$ParseResult$Code;Lcom/xunlei/downloadlib/parameter/TorrentInfo;Lcom/xunlei/downloadlib/parameter/BtIndexSet;J)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/download/TorrentParser$ParseResult$Code;Lcom/xunlei/downloadlib/parameter/TorrentInfo;Lcom/xunlei/downloadlib/parameter/BtIndexSet;J)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/download/TorrentParser$ParseResult;->code:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    iput-object p2, p0, Lcom/xunlei/download/TorrentParser$ParseResult;->torrentInfo:Lcom/xunlei/downloadlib/parameter/TorrentInfo;

    iput-object p3, p0, Lcom/xunlei/download/TorrentParser$ParseResult;->selectedSet:Lcom/xunlei/downloadlib/parameter/BtIndexSet;

    iput-wide p4, p0, Lcom/xunlei/download/TorrentParser$ParseResult;->mTaskId:J

    return-void
.end method
