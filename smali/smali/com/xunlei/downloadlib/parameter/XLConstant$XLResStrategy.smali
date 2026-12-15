.class public final enum Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;
.super Ljava/lang/Enum;
.source ""


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/parameter/XLConstant;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "XLResStrategy"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;",
        ">;"
    }
.end annotation


# static fields
.field private static final $VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

.field public static final enum RUS_PRIOR_USE:Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;


# direct methods
.method public static constructor <clinit>()V
    .registers 3

    new-instance v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    const/16 v1, 0xd

    new-array v1, v1, [B

    fill-array-data v1, :array_22

    const/4 v2, 0x2

    new-array v2, v2, [B

    fill-array-data v2, :array_2e

    invoke-static {v1, v2}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;->RUS_PRIOR_USE:Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    const/4 v1, 0x1

    new-array v1, v1, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    aput-object v0, v1, v2

    sput-object v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    return-void

    nop

    :array_22
    .array-data 1
        -0x7et
        0x5t
        -0x7dt
        0xft
        -0x80t
        0x2t
        -0x67t
        0x1ft
        -0x7et
        0xft
        -0x7bt
        0x3t
        -0x6bt
    .end array-data

    nop

    :array_2e
    .array-data 1
        -0x30t
        0x50t
    .end array-data
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;
    .registers 2

    const-class v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    return-object p0
.end method

.method public static values()[Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;
    .registers 1

    sget-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    invoke-virtual {v0}, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    return-object v0
.end method
