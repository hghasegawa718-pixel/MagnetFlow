.class public interface abstract Lcom/coretools/magnet/engine/LineEngine;
.super Ljava/lang/Object;
.source "LineEngine.java"


# virtual methods
.method public abstract download(Ljava/lang/String;Ljava/io/File;Lcom/coretools/magnet/engine/DownloadListener;)Z
.end method

.method public abstract name()Ljava/lang/String;
.end method

.method public abstract probe(Ljava/lang/String;)Lcom/coretools/magnet/model/LineProbe;
.end method

.method public setCredential(Ljava/util/Map;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation

    return-void
.end method

.method public setCredentialPool(Ljava/util/List;)V
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;>;)V"
        }
    .end annotation

    if-eqz p1, :cond_0

    .line 32
    invoke-interface {p1}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    const/4 v0, 0x0

    .line 33
    invoke-interface {p1, v0}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/util/Map;

    invoke-interface {p0, p1}, Lcom/coretools/magnet/engine/LineEngine;->setCredential(Ljava/util/Map;)V

    :cond_0
    return-void
.end method

.method public abstract setProxy(Ljava/net/Proxy;)V
.end method
