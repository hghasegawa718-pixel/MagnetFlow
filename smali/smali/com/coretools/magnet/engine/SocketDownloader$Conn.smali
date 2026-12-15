.class final Lcom/coretools/magnet/engine/SocketDownloader$Conn;
.super Ljava/lang/Object;
.source "SocketDownloader.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/engine/SocketDownloader;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Conn"
.end annotation


# instance fields
.field chunked:Z

.field final headers:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field in:Ljava/io/InputStream;

.field out:Ljava/io/OutputStream;

.field socket:Ljava/net/Socket;

.field status:I


# direct methods
.method private constructor <init>()V
    .locals 1

    .line 81
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 87
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    iput-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->headers:Ljava/util/Map;

    return-void
.end method

.method synthetic constructor <init>(Lcom/coretools/magnet/engine/SocketDownloader$1;)V
    .locals 0

    .line 81
    invoke-direct {p0}, Lcom/coretools/magnet/engine/SocketDownloader$Conn;-><init>()V

    return-void
.end method


# virtual methods
.method close()V
    .locals 1

    .line 91
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->in:Ljava/io/InputStream;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Ljava/io/InputStream;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 95
    :catchall_0
    :cond_0
    :try_start_1
    iget-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->out:Ljava/io/OutputStream;

    if-eqz v0, :cond_1

    invoke-virtual {v0}, Ljava/io/OutputStream;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    .line 99
    :catchall_1
    :cond_1
    :try_start_2
    iget-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->socket:Ljava/net/Socket;

    if-eqz v0, :cond_2

    invoke-virtual {v0}, Ljava/net/Socket;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    :catchall_2
    :cond_2
    return-void
.end method

.method header(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 105
    iget-object v0, p0, Lcom/coretools/magnet/engine/SocketDownloader$Conn;->headers:Ljava/util/Map;

    sget-object v1, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p1, v1}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p1

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    return-object p1
.end method
