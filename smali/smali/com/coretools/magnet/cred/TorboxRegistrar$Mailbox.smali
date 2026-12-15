.class final Lcom/coretools/magnet/cred/TorboxRegistrar$Mailbox;
.super Ljava/lang/Object;
.source "TorboxRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/TorboxRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Mailbox"
.end annotation


# instance fields
.field final address:Ljava/lang/String;

.field final password:Ljava/lang/String;

.field final token:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 202
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 203
    iput-object p1, p0, Lcom/coretools/magnet/cred/TorboxRegistrar$Mailbox;->address:Ljava/lang/String;

    .line 204
    iput-object p2, p0, Lcom/coretools/magnet/cred/TorboxRegistrar$Mailbox;->password:Ljava/lang/String;

    .line 205
    iput-object p3, p0, Lcom/coretools/magnet/cred/TorboxRegistrar$Mailbox;->token:Ljava/lang/String;

    return-void
.end method
