.class Lcom/coretools/magnet/line/P2spEngine$1;
.super Ljava/lang/Object;
.source "P2spEngine.java"

# interfaces
.implements Ljavax/net/ssl/HostnameVerifier;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/line/P2spEngine;->httpPost(Ljava/lang/String;ILjava/lang/String;[BZ)[B
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/line/P2spEngine;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/line/P2spEngine;)V
    .locals 0

    .line 444
    iput-object p1, p0, Lcom/coretools/magnet/line/P2spEngine$1;->this$0:Lcom/coretools/magnet/line/P2spEngine;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public verify(Ljava/lang/String;Ljavax/net/ssl/SSLSession;)Z
    .locals 0

    const/4 p1, 0x1

    return p1
.end method
