.class public Lcom/xunlei/downloadlib/parameter/XLProductInfo;
.super Ljava/lang/Object;
.source ""


# instance fields
.field public mProductKey:Ljava/lang/String;

.field public mProductName:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;)V
    .registers 3

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/parameter/XLProductInfo;->mProductKey:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/downloadlib/parameter/XLProductInfo;->mProductName:Ljava/lang/String;

    return-void
.end method
