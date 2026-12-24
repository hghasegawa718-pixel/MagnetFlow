.class public final enum Lcom/xunlei/download/DownloadManager$TaskTypeExt;
.super Ljava/lang/Enum;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "TaskTypeExt"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/download/DownloadManager$TaskTypeExt;",
        ">;"
    }
.end annotation


# static fields
.field public static final enum CDN:Lcom/xunlei/download/DownloadManager$TaskTypeExt;

.field public static final enum NORMAL:Lcom/xunlei/download/DownloadManager$TaskTypeExt;

.field public static final enum VOD:Lcom/xunlei/download/DownloadManager$TaskTypeExt;

.field public static final enum VODGET:Lcom/xunlei/download/DownloadManager$TaskTypeExt;

.field private static final a:[Lcom/xunlei/download/DownloadManager$TaskTypeExt;


# direct methods
.method static constructor <clinit>()V
    .locals 9

    const/16 v0, 0x33

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/download/DownloadManager$TaskTypeExt;

    const-string v1, "NORMAL"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/xunlei/download/DownloadManager$TaskTypeExt;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/download/DownloadManager$TaskTypeExt;->NORMAL:Lcom/xunlei/download/DownloadManager$TaskTypeExt;

    new-instance v1, Lcom/xunlei/download/DownloadManager$TaskTypeExt;

    const-string v3, "CDN"

    const/4 v4, 0x1

    invoke-direct {v1, v3, v4}, Lcom/xunlei/download/DownloadManager$TaskTypeExt;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/download/DownloadManager$TaskTypeExt;->CDN:Lcom/xunlei/download/DownloadManager$TaskTypeExt;

    new-instance v3, Lcom/xunlei/download/DownloadManager$TaskTypeExt;

    const-string v5, "VOD"

    const/4 v6, 0x2

    invoke-direct {v3, v5, v6}, Lcom/xunlei/download/DownloadManager$TaskTypeExt;-><init>(Ljava/lang/String;I)V

    sput-object v3, Lcom/xunlei/download/DownloadManager$TaskTypeExt;->VOD:Lcom/xunlei/download/DownloadManager$TaskTypeExt;

    new-instance v5, Lcom/xunlei/download/DownloadManager$TaskTypeExt;

    const-string v7, "VODGET"

    const/4 v8, 0x3

    invoke-direct {v5, v7, v8}, Lcom/xunlei/download/DownloadManager$TaskTypeExt;-><init>(Ljava/lang/String;I)V

    sput-object v5, Lcom/xunlei/download/DownloadManager$TaskTypeExt;->VODGET:Lcom/xunlei/download/DownloadManager$TaskTypeExt;

    const/4 v7, 0x4

    new-array v7, v7, [Lcom/xunlei/download/DownloadManager$TaskTypeExt;

    aput-object v0, v7, v2

    aput-object v1, v7, v4

    aput-object v3, v7, v6

    aput-object v5, v7, v8

    sput-object v7, Lcom/xunlei/download/DownloadManager$TaskTypeExt;->a:[Lcom/xunlei/download/DownloadManager$TaskTypeExt;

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

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/download/DownloadManager$TaskTypeExt;
.end method

.method public static native values()[Lcom/xunlei/download/DownloadManager$TaskTypeExt;
.end method
