.class public Lcom/xunlei/downloadlib/parameter/GetFileName;
.super Ljava/lang/Object;
.source ""


# instance fields
.field private mFileName:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public getFileName()Ljava/lang/String;
    .registers 2

    iget-object v0, p0, Lcom/xunlei/downloadlib/parameter/GetFileName;->mFileName:Ljava/lang/String;

    return-object v0
.end method
