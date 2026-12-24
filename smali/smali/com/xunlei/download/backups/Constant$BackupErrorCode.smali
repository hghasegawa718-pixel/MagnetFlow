.class public Lcom/xunlei/download/backups/Constant$BackupErrorCode;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/backups/Constant;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "BackupErrorCode"
.end annotation


# static fields
.field public static final ERROR_BACKUP_ARGS_INVALID:I = 0x2711

.field public static final ERROR_BACKUP_FILE_PATH_NOT_EXIST:I = 0x2712

.field public static final ERROR_BACKUP_FILE_WRITE_FAILED:I = 0x2711

.field public static final ERROR_RECOVERY_FILE_NOT_EXIT:I = 0x4e21

.field public static final FAILED:I = 0x1

.field public static final SUCCESS:I


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method
