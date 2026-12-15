.class public Lcom/xunlei/downloadlib/parameter/XLRangeInfo;
.super Ljava/lang/Object;
.source ""


# instance fields
.field public mRangeInfo:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public toString()Ljava/lang/String;
    .registers 4

    new-instance v0, Ljava/lang/StringBuilder;

    const/16 v1, 0x18

    new-array v1, v1, [B

    fill-array-data v1, :array_2a

    const/4 v2, 0x2

    new-array v2, v2, [B

    fill-array-data v2, :array_3a

    invoke-static {v1, v2}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v1, p0, Lcom/xunlei/downloadlib/parameter/XLRangeInfo;->mRangeInfo:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/16 v1, 0x27

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    const/16 v1, 0x7d

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0

    :array_2a
    .array-data 1
        -0x27t
        0x3t
        -0x2dt
        0x2et
        -0x11t
        0x28t
        -0x1ct
        0x6t
        -0x11t
        0x29t
        -0x12t
        0x34t
        -0x14t
        0x1dt
        -0x20t
        0x21t
        -0x1at
        0x2at
        -0x38t
        0x21t
        -0x19t
        0x20t
        -0x44t
        0x68t
    .end array-data

    :array_3a
    .array-data 1
        -0x7ft
        0x4ft
    .end array-data
.end method
