.class final Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;
.super Ljava/lang/Object;
.source "WebRegistrarHost.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/WebRegistrarHost;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Pending"
.end annotation


# instance fields
.field final latch:Ljava/util/concurrent/CountDownLatch;

.field final value:Ljava/util/concurrent/atomic/AtomicReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/atomic/AtomicReference<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method private constructor <init>()V
    .locals 2

    .line 375
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 376
    new-instance v0, Ljava/util/concurrent/CountDownLatch;

    const/4 v1, 0x1

    invoke-direct {v0, v1}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    iput-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;->latch:Ljava/util/concurrent/CountDownLatch;

    .line 377
    new-instance v0, Ljava/util/concurrent/atomic/AtomicReference;

    const-string v1, ""

    invoke-direct {v0, v1}, Ljava/util/concurrent/atomic/AtomicReference;-><init>(Ljava/lang/Object;)V

    iput-object v0, p0, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;->value:Ljava/util/concurrent/atomic/AtomicReference;

    return-void
.end method

.method synthetic constructor <init>(Lcom/coretools/magnet/cred/WebRegistrarHost$1;)V
    .locals 0

    .line 375
    invoke-direct {p0}, Lcom/coretools/magnet/cred/WebRegistrarHost$Pending;-><init>()V

    return-void
.end method
