.class public interface abstract Lcom/coretools/magnet/cred/AccountRegistrar;
.super Ljava/lang/Object;
.source "AccountRegistrar.java"


# virtual methods
.method public abstract line()Ljava/lang/String;
.end method

.method public abstract register()Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation
.end method
