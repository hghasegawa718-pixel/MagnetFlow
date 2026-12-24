.class public final enum Lcom/xunlei/download/DownloadManager$TaskType;
.super Ljava/lang/Enum;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "TaskType"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/download/DownloadManager$TaskType;",
        ">;"
    }
.end annotation


# static fields
.field public static final enum BT:Lcom/xunlei/download/DownloadManager$TaskType;

.field public static final enum CDN:Lcom/xunlei/download/DownloadManager$TaskType;

.field public static final enum CID:Lcom/xunlei/download/DownloadManager$TaskType;

.field public static final enum ED2K:Lcom/xunlei/download/DownloadManager$TaskType;

.field public static final enum FTP:Lcom/xunlei/download/DownloadManager$TaskType;

.field public static final enum GROUP:Lcom/xunlei/download/DownloadManager$TaskType;

.field public static final enum HLS:Lcom/xunlei/download/DownloadManager$TaskType;

.field public static final enum HTTP:Lcom/xunlei/download/DownloadManager$TaskType;

.field public static final enum MAGNET:Lcom/xunlei/download/DownloadManager$TaskType;

.field public static final enum UNKOWN:Lcom/xunlei/download/DownloadManager$TaskType;

.field private static final a:[Lcom/xunlei/download/DownloadManager$TaskType;


# direct methods
.method static constructor <clinit>()V
    .locals 16

    const/16 v0, 0xb6

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v1, "UNKOWN"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/download/DownloadManager$TaskType;->UNKOWN:Lcom/xunlei/download/DownloadManager$TaskType;

    new-instance v1, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v3, "HTTP"

    const/4 v4, 0x1

    invoke-direct {v1, v3, v4}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/download/DownloadManager$TaskType;->HTTP:Lcom/xunlei/download/DownloadManager$TaskType;

    new-instance v3, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v5, "FTP"

    const/4 v6, 0x2

    invoke-direct {v3, v5, v6}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v3, Lcom/xunlei/download/DownloadManager$TaskType;->FTP:Lcom/xunlei/download/DownloadManager$TaskType;

    new-instance v5, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v7, "MAGNET"

    const/4 v8, 0x3

    invoke-direct {v5, v7, v8}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v5, Lcom/xunlei/download/DownloadManager$TaskType;->MAGNET:Lcom/xunlei/download/DownloadManager$TaskType;

    new-instance v7, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v9, "BT"

    const/4 v10, 0x4

    invoke-direct {v7, v9, v10}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v7, Lcom/xunlei/download/DownloadManager$TaskType;->BT:Lcom/xunlei/download/DownloadManager$TaskType;

    new-instance v9, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v11, "ED2K"

    const/4 v12, 0x5

    invoke-direct {v9, v11, v12}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v9, Lcom/xunlei/download/DownloadManager$TaskType;->ED2K:Lcom/xunlei/download/DownloadManager$TaskType;

    new-instance v11, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v13, "CID"

    const/4 v14, 0x6

    invoke-direct {v11, v13, v14}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v11, Lcom/xunlei/download/DownloadManager$TaskType;->CID:Lcom/xunlei/download/DownloadManager$TaskType;

    new-instance v13, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v15, "GROUP"

    const/4 v14, 0x7

    invoke-direct {v13, v15, v14}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v13, Lcom/xunlei/download/DownloadManager$TaskType;->GROUP:Lcom/xunlei/download/DownloadManager$TaskType;

    new-instance v15, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v14, "CDN"

    const/16 v12, 0x8

    invoke-direct {v15, v14, v12}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v15, Lcom/xunlei/download/DownloadManager$TaskType;->CDN:Lcom/xunlei/download/DownloadManager$TaskType;

    new-instance v14, Lcom/xunlei/download/DownloadManager$TaskType;

    const-string v12, "HLS"

    const/16 v10, 0x9

    invoke-direct {v14, v12, v10}, Lcom/xunlei/download/DownloadManager$TaskType;-><init>(Ljava/lang/String;I)V

    sput-object v14, Lcom/xunlei/download/DownloadManager$TaskType;->HLS:Lcom/xunlei/download/DownloadManager$TaskType;

    const/16 v12, 0xa

    new-array v12, v12, [Lcom/xunlei/download/DownloadManager$TaskType;

    aput-object v0, v12, v2

    aput-object v1, v12, v4

    aput-object v3, v12, v6

    aput-object v5, v12, v8

    const/4 v0, 0x4

    aput-object v7, v12, v0

    const/4 v0, 0x5

    aput-object v9, v12, v0

    const/4 v0, 0x6

    aput-object v11, v12, v0

    const/4 v0, 0x7

    aput-object v13, v12, v0

    const/16 v0, 0x8

    aput-object v15, v12, v0

    aput-object v14, v12, v10

    sput-object v12, Lcom/xunlei/download/DownloadManager$TaskType;->a:[Lcom/xunlei/download/DownloadManager$TaskType;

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

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$TaskType;
.end method

.method public static native values()[Lcom/xunlei/download/DownloadManager$TaskType;
.end method
