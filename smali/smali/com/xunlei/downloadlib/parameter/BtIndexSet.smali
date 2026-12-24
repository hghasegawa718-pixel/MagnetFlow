.class public Lcom/xunlei/downloadlib/parameter/BtIndexSet;
.super Ljava/lang/Object;


# instance fields
.field public mIndexSet:[I


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(I)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-array p1, p1, [I

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/BtIndexSet;->mIndexSet:[I

    return-void
.end method
