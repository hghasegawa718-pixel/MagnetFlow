.class public Lcom/xunlei/downloadlib/parameter/GetBooleanParam;
.super Ljava/lang/Object;
.source ""


# instance fields
.field private mValue:Z


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public getValue()Z
    .registers 2

    iget-boolean v0, p0, Lcom/xunlei/downloadlib/parameter/GetBooleanParam;->mValue:Z

    return v0
.end method
