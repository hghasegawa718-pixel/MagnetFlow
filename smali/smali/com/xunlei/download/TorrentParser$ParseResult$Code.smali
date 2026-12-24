.class public final enum Lcom/xunlei/download/TorrentParser$ParseResult$Code;
.super Ljava/lang/Enum;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/TorrentParser;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Code"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/download/TorrentParser$ParseResult$Code;",
        ">;"
    }
.end annotation


# static fields
.field public static final enum DOWNLOADLIB_NOT_INIT:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

.field public static final enum NO_ERROR:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

.field public static final enum PARAM_ERROR:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

.field public static final enum TORRENT_FILE_INVALID:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

.field public static final enum TORRENT_FILE_NOT_EXIST:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

.field public static final enum UNKNOWN_ERROR:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

.field public static final enum USER_CANCEL:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

.field private static final a:[Lcom/xunlei/download/TorrentParser$ParseResult$Code;


# direct methods
.method static constructor <clinit>()V
    .locals 15

    const/16 v0, 0x5f

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    const-string v1, "NO_ERROR"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/xunlei/download/TorrentParser$ParseResult$Code;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/download/TorrentParser$ParseResult$Code;->NO_ERROR:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    new-instance v1, Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    const-string v3, "UNKNOWN_ERROR"

    const/4 v4, 0x1

    invoke-direct {v1, v3, v4}, Lcom/xunlei/download/TorrentParser$ParseResult$Code;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/download/TorrentParser$ParseResult$Code;->UNKNOWN_ERROR:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    new-instance v3, Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    const-string v5, "PARAM_ERROR"

    const/4 v6, 0x2

    invoke-direct {v3, v5, v6}, Lcom/xunlei/download/TorrentParser$ParseResult$Code;-><init>(Ljava/lang/String;I)V

    sput-object v3, Lcom/xunlei/download/TorrentParser$ParseResult$Code;->PARAM_ERROR:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    new-instance v5, Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    const-string v7, "USER_CANCEL"

    const/4 v8, 0x3

    invoke-direct {v5, v7, v8}, Lcom/xunlei/download/TorrentParser$ParseResult$Code;-><init>(Ljava/lang/String;I)V

    sput-object v5, Lcom/xunlei/download/TorrentParser$ParseResult$Code;->USER_CANCEL:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    new-instance v7, Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    const-string v9, "TORRENT_FILE_NOT_EXIST"

    const/4 v10, 0x4

    invoke-direct {v7, v9, v10}, Lcom/xunlei/download/TorrentParser$ParseResult$Code;-><init>(Ljava/lang/String;I)V

    sput-object v7, Lcom/xunlei/download/TorrentParser$ParseResult$Code;->TORRENT_FILE_NOT_EXIST:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    new-instance v9, Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    const-string v11, "TORRENT_FILE_INVALID"

    const/4 v12, 0x5

    invoke-direct {v9, v11, v12}, Lcom/xunlei/download/TorrentParser$ParseResult$Code;-><init>(Ljava/lang/String;I)V

    sput-object v9, Lcom/xunlei/download/TorrentParser$ParseResult$Code;->TORRENT_FILE_INVALID:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    new-instance v11, Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    const-string v13, "DOWNLOADLIB_NOT_INIT"

    const/4 v14, 0x6

    invoke-direct {v11, v13, v14}, Lcom/xunlei/download/TorrentParser$ParseResult$Code;-><init>(Ljava/lang/String;I)V

    sput-object v11, Lcom/xunlei/download/TorrentParser$ParseResult$Code;->DOWNLOADLIB_NOT_INIT:Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    const/4 v13, 0x7

    new-array v13, v13, [Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    aput-object v0, v13, v2

    aput-object v1, v13, v4

    aput-object v3, v13, v6

    aput-object v5, v13, v8

    aput-object v7, v13, v10

    aput-object v9, v13, v12

    aput-object v11, v13, v14

    sput-object v13, Lcom/xunlei/download/TorrentParser$ParseResult$Code;->a:[Lcom/xunlei/download/TorrentParser$ParseResult$Code;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/download/TorrentParser$ParseResult$Code;
.end method

.method public static native values()[Lcom/xunlei/download/TorrentParser$ParseResult$Code;
.end method
