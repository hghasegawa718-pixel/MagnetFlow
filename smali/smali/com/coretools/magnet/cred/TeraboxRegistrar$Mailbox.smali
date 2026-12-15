.class final Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;
.super Ljava/lang/Object;
.source "TeraboxRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/TeraboxRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Mailbox"
.end annotation


# instance fields
.field final email:Ljava/lang/String;

.field final password:Ljava/lang/String;

.field final token:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 255
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 256
    iput-object p1, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;->email:Ljava/lang/String;

    .line 257
    iput-object p2, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;->password:Ljava/lang/String;

    .line 258
    iput-object p3, p0, Lcom/coretools/magnet/cred/TeraboxRegistrar$Mailbox;->token:Ljava/lang/String;

    return-void
.end method
