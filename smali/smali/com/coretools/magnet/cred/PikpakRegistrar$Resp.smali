.class final Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Resp"
.end annotation


# instance fields
.field final body:Ljava/lang/String;

.field final code:I


# direct methods
.method constructor <init>(ILjava/lang/String;)V
    .locals 0

    .line 1236
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 1237
    iput p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->code:I

    .line 1238
    iput-object p2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method json()Lorg/json/JSONObject;
    .locals 3

    .line 1242
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    const/4 v1, 0x0

    if-eqz v0, :cond_1

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-nez v0, :cond_0

    goto :goto_0

    .line 1243
    :cond_0
    :try_start_0
    new-instance v0, Lorg/json/JSONObject;

    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$Resp;->body:Ljava/lang/String;

    invoke-direct {v0, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object v0

    :catchall_0
    :cond_1
    :goto_0
    return-object v1
.end method
