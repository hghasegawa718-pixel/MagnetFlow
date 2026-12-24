.class public Lcom/xunlei/download/backups/BackupException;
.super Ljava/lang/Exception;


# static fields
.field public static final GENERATE_BACKUP_FILE_FAILED:Ljava/lang/String; = "generate backup file failed"

.field public static final PARSE_BACKUP_FILE_FAILED:Ljava/lang/String; = "parse backup file failed"

.field public static final READ_DATABASE_ERROR:Ljava/lang/String; = "read database error"


# direct methods
.method public constructor <init>(Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    return-void
.end method
