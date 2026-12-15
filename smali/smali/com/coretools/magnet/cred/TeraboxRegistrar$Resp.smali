.class final Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;
.super Ljava/lang/Object;
.source "TeraboxRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/TeraboxRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Resp"
.end annotation


# instance fields
.field final body:Ljava/lang/String;

.field final code:I

.field final cookies:Ljava/lang/String;


# direct methods
.method constructor <init>(ILjava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 582
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 583
    iput p1, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;->code:I

    .line 584
    iput-object p2, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;->body:Ljava/lang/String;

    .line 585
    iput-object p3, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Resp;->cookies:Ljava/lang/String;

    return-void
.end method
