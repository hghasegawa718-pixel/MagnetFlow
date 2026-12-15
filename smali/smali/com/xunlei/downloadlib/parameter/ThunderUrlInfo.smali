.class public Lcom/xunlei/downloadlib/parameter/ThunderUrlInfo;
.super Ljava/lang/Object;
.source ""


# instance fields
.field public mUrl:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;)V
    .registers 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/ThunderUrlInfo;->mUrl:Ljava/lang/String;

    return-void
.end method
