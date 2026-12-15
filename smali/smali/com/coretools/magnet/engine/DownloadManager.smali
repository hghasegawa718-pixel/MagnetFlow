.class public Lcom/coretools/magnet/engine/DownloadManager;
.super Ljava/lang/Object;
.source "DownloadManager.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/engine/DownloadManager$Relay;
    }
.end annotation


# instance fields
.field private volatile cancelled:Z

.field private volatile current:Lcom/coretools/magnet/engine/HttpDownloader;

.field private volatile currentUrl:Ljava/lang/String;

.field private final proxy:Ljava/net/Proxy;


# direct methods
.method public constructor <init>()V
    .locals 1

    const/4 v0, 0x0

    .line 35
    invoke-direct {p0, v0}, Lcom/coretools/magnet/engine/DownloadManager;-><init>(Ljava/net/Proxy;)V

    return-void
.end method

.method public constructor <init>(Ljava/net/Proxy;)V
    .locals 0

    .line 39
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 40
    iput-object p1, p0, Lcom/coretools/magnet/engine/DownloadManager;->proxy:Ljava/net/Proxy;

    return-void
.end method

.method public static defaultDir(Landroid/content/Context;)Ljava/io/File;
    .locals 3

    const-string v0, "."

    const-string v1, "downloads"

    if-nez p0, :cond_0

    .line 153
    new-instance p0, Ljava/io/File;

    const-string v2, "java.io.tmpdir"

    invoke-static {v2, v0}, Ljava/lang/System;->getProperty(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    return-object p0

    .line 157
    :cond_0
    :try_start_0
    invoke-virtual {p0, v1}, Landroid/content/Context;->getExternalFilesDir(Ljava/lang/String;)Ljava/io/File;

    move-result-object v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    :catchall_0
    const/4 v2, 0x0

    :goto_0
    if-nez v2, :cond_2

    .line 162
    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object p0

    .line 163
    new-instance v2, Ljava/io/File;

    if-nez p0, :cond_1

    new-instance p0, Ljava/io/File;

    invoke-direct {p0, v0}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    :cond_1
    invoke-direct {v2, p0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 165
    :cond_2
    invoke-virtual {v2}, Ljava/io/File;->exists()Z

    move-result p0

    if-nez p0, :cond_3

    .line 166
    invoke-virtual {v2}, Ljava/io/File;->mkdirs()Z

    :cond_3
    return-object v2
.end method

.method public static targetFile(Ljava/io/File;Ljava/lang/String;Ljava/lang/String;)Ljava/io/File;
    .locals 1

    if-nez p1, :cond_0

    const-string p1, ""

    goto :goto_0

    .line 173
    :cond_0
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    .line 174
    :goto_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    if-nez v0, :cond_2

    if-nez p2, :cond_1

    const-string p2, "download.bin"

    :cond_1
    move-object p1, p2

    :cond_2
    const/16 p2, 0x5c

    const/16 v0, 0x5f

    .line 177
    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0x2f

    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0x3a

    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0x2a

    .line 178
    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0x3f

    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0x22

    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0x3c

    .line 179
    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0x3e

    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0x7c

    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    const/16 p2, 0xa

    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p1

    .line 180
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2

    const/16 v0, 0x78

    if-le p2, v0, :cond_3

    const/4 p2, 0x0

    .line 181
    invoke-virtual {p1, p2, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p1

    .line 183
    :cond_3
    new-instance p2, Ljava/io/File;

    invoke-direct {p2, p0, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object p2
.end method


# virtual methods
.method public cancel()V
    .locals 1

    const/4 v0, 0x1

    .line 126
    iput-boolean v0, p0, Lcom/coretools/magnet/engine/DownloadManager;->cancelled:Z

    .line 127
    iget-object v0, p0, Lcom/coretools/magnet/engine/DownloadManager;->current:Lcom/coretools/magnet/engine/HttpDownloader;

    if-eqz v0, :cond_0

    .line 129
    invoke-virtual {v0}, Lcom/coretools/magnet/engine/HttpDownloader;->cancel()V

    :cond_0
    return-void
.end method

.method public downloadAny(Ljava/util/List;Ljava/io/File;JILcom/coretools/magnet/engine/DownloadListener;)Z
    .locals 20
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;",
            "Ljava/io/File;",
            "JI",
            "Lcom/coretools/magnet/engine/DownloadListener;",
            ")Z"
        }
    .end annotation

    move-object/from16 v1, p0

    move-object/from16 v2, p1

    move-object/from16 v10, p2

    move-object/from16 v11, p6

    const/4 v12, 0x0

    .line 59
    iput-boolean v12, v1, Lcom/coretools/magnet/engine/DownloadManager;->cancelled:Z

    const-string v13, "\u6ca1\u6709\u53ef\u7528\u7684\u4e0b\u8f7d\u6e90"

    if-eqz v2, :cond_d

    .line 60
    invoke-interface/range {p1 .. p1}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto/16 :goto_6

    :cond_0
    const/4 v14, 0x0

    move v0, v12

    move v15, v0

    move-object v3, v14

    .line 70
    :goto_0
    invoke-interface/range {p1 .. p1}, Ljava/util/List;->size()I

    move-result v4

    if-ge v15, v4, :cond_a

    .line 71
    invoke-interface {v2, v15}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/String;

    if-eqz v4, :cond_9

    .line 72
    invoke-virtual {v4}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v5

    if-nez v5, :cond_1

    goto/16 :goto_4

    .line 75
    :cond_1
    iget-boolean v3, v1, Lcom/coretools/magnet/engine/DownloadManager;->cancelled:Z

    if-eqz v3, :cond_3

    if-eqz v11, :cond_2

    const-string v0, "\u5df2\u53d6\u6d88"

    .line 77
    invoke-interface {v11, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    :cond_2
    return v12

    :cond_3
    add-int/lit8 v16, v0, 0x1

    .line 83
    iput-object v4, v1, Lcom/coretools/magnet/engine/DownloadManager;->currentUrl:Ljava/lang/String;

    const/4 v9, 0x1

    new-array v8, v9, [Ljava/lang/String;

    new-array v6, v9, [Z

    .line 87
    new-instance v0, Lcom/coretools/magnet/engine/DownloadManager$Relay;

    invoke-direct {v0, v11, v8, v6}, Lcom/coretools/magnet/engine/DownloadManager$Relay;-><init>(Lcom/coretools/magnet/engine/DownloadListener;[Ljava/lang/String;[Z)V

    .line 89
    new-instance v3, Lcom/coretools/magnet/engine/HttpDownloader;

    iget-object v5, v1, Lcom/coretools/magnet/engine/DownloadManager;->proxy:Ljava/net/Proxy;

    invoke-direct {v3, v5}, Lcom/coretools/magnet/engine/HttpDownloader;-><init>(Ljava/net/Proxy;)V

    .line 90
    iput-object v3, v1, Lcom/coretools/magnet/engine/DownloadManager;->current:Lcom/coretools/magnet/engine/HttpDownloader;

    move-object/from16 v5, p2

    move-object/from16 v17, v6

    move-wide/from16 v6, p3

    move-object/from16 v18, v8

    move/from16 v8, p5

    move/from16 v19, v9

    move-object v9, v0

    .line 94
    :try_start_0
    invoke-virtual/range {v3 .. v9}, Lcom/coretools/magnet/engine/HttpDownloader;->download(Ljava/lang/String;Ljava/io/File;JILcom/coretools/magnet/engine/DownloadListener;)Z

    move-result v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 100
    iput-object v14, v1, Lcom/coretools/magnet/engine/DownloadManager;->current:Lcom/coretools/magnet/engine/HttpDownloader;

    goto :goto_2

    :catchall_0
    move-exception v0

    move-object v3, v0

    .line 96
    :try_start_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 97
    invoke-virtual {v3}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v4

    if-nez v4, :cond_4

    const-string v3, ""

    goto :goto_1

    :cond_4
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, ": "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    :goto_1
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    aput-object v0, v18, v12
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 100
    iput-object v14, v1, Lcom/coretools/magnet/engine/DownloadManager;->current:Lcom/coretools/magnet/engine/HttpDownloader;

    move v0, v12

    :goto_2
    if-eqz v0, :cond_7

    aget-boolean v0, v17, v12

    if-eqz v0, :cond_7

    if-eqz v11, :cond_6

    if-eqz v10, :cond_5

    .line 105
    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_5

    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->length()J

    move-result-wide v2

    goto :goto_3

    :cond_5
    move-wide/from16 v2, p3

    .line 106
    :goto_3
    invoke-interface {v11, v10, v2, v3}, Lcom/coretools/magnet/engine/DownloadListener;->onDone(Ljava/io/File;J)V

    :cond_6
    return v19

    :cond_7
    aget-object v0, v18, v12

    if-nez v0, :cond_8

    const-string v0, "\u672a\u77e5\u5931\u8d25"

    :cond_8
    move-object v3, v0

    move/from16 v0, v16

    goto :goto_4

    :catchall_1
    move-exception v0

    .line 100
    iput-object v14, v1, Lcom/coretools/magnet/engine/DownloadManager;->current:Lcom/coretools/magnet/engine/HttpDownloader;

    .line 101
    throw v0

    :cond_9
    :goto_4
    add-int/lit8 v15, v15, 0x1

    goto/16 :goto_0

    :cond_a
    if-eqz v11, :cond_c

    if-nez v0, :cond_b

    .line 116
    invoke-interface {v11, v13}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    goto :goto_5

    .line 118
    :cond_b
    new-instance v2, Ljava/lang/StringBuilder;

    const-string v4, "\u5168\u90e8 "

    invoke-direct {v2, v4}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v0, " \u4e2a\u6e90\u5747\u5931\u8d25\uff1a"

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v11, v0}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    :cond_c
    :goto_5
    return v12

    :cond_d
    :goto_6
    if-eqz v11, :cond_e

    .line 62
    invoke-interface {v11, v13}, Lcom/coretools/magnet/engine/DownloadListener;->onError(Ljava/lang/String;)V

    :cond_e
    return v12
.end method

.method public getCurrentUrl()Ljava/lang/String;
    .locals 1

    .line 139
    iget-object v0, p0, Lcom/coretools/magnet/engine/DownloadManager;->currentUrl:Ljava/lang/String;

    return-object v0
.end method

.method public isCancelled()Z
    .locals 1

    .line 134
    iget-boolean v0, p0, Lcom/coretools/magnet/engine/DownloadManager;->cancelled:Z

    return v0
.end method
