.class public final enum Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;
.super Ljava/lang/Enum;
.source ""


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/parameter/XLConstant;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "XLDownloadHeaderState"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;",
        ">;"
    }
.end annotation


# static fields
.field private static final $VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

.field public static final enum GDHS_ERROR:Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

.field public static final enum GDHS_REQUESTING:Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

.field public static final enum GDHS_SUCCESS:Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

.field public static final enum GDHS_UNKOWN:Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;


# direct methods
.method public static constructor <clinit>()V
    .registers 9

    new-instance v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    const/16 v1, 0xb

    new-array v1, v1, [B

    fill-array-data v1, :array_6e

    const/4 v2, 0x2

    new-array v3, v2, [B

    fill-array-data v3, :array_78

    invoke-static {v1, v3}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v1

    const/4 v3, 0x0

    invoke-direct {v0, v1, v3}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;->GDHS_UNKOWN:Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    new-instance v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    const/16 v4, 0xf

    new-array v4, v4, [B

    fill-array-data v4, :array_7e

    new-array v5, v2, [B

    fill-array-data v5, :array_8a

    invoke-static {v4, v5}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v4

    const/4 v5, 0x1

    invoke-direct {v1, v4, v5}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;->GDHS_REQUESTING:Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    new-instance v4, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    const/16 v6, 0xc

    new-array v6, v6, [B

    fill-array-data v6, :array_90

    new-array v7, v2, [B

    fill-array-data v7, :array_9a

    invoke-static {v6, v7}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v6

    invoke-direct {v4, v6, v2}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;-><init>(Ljava/lang/String;I)V

    sput-object v4, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;->GDHS_SUCCESS:Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    new-instance v6, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    const/16 v7, 0xa

    new-array v7, v7, [B

    fill-array-data v7, :array_a0

    new-array v8, v2, [B

    fill-array-data v8, :array_aa

    invoke-static {v7, v8}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v7

    const/4 v8, 0x3

    invoke-direct {v6, v7, v8}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;-><init>(Ljava/lang/String;I)V

    sput-object v6, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;->GDHS_ERROR:Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    const/4 v7, 0x4

    new-array v7, v7, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    aput-object v0, v7, v3

    aput-object v1, v7, v5

    aput-object v4, v7, v2

    aput-object v6, v7, v8

    sput-object v7, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    return-void

    :array_6e
    .array-data 1
        0x65t
        0x6t
        0x6at
        0x11t
        0x7dt
        0x17t
        0x6ct
        0x9t
        0x6dt
        0x15t
        0x6ct
    .end array-data

    :array_78
    .array-data 1
        0x22t
        0x42t
    .end array-data

    nop

    :array_7e
    .array-data 1
        -0x3ft
        0x3et
        -0x32t
        0x29t
        -0x27t
        0x28t
        -0x3dt
        0x2bt
        -0x2dt
        0x3ft
        -0x2bt
        0x2et
        -0x31t
        0x34t
        -0x3ft
    .end array-data

    :array_8a
    .array-data 1
        -0x7at
        0x7at
    .end array-data

    nop

    :array_90
    .array-data 1
        0x4ft
        0x69t
        0x40t
        0x7et
        0x57t
        0x7et
        0x5dt
        0x6et
        0x4bt
        0x68t
        0x5bt
        0x7et
    .end array-data

    :array_9a
    .array-data 1
        0x8t
        0x2dt
    .end array-data

    nop

    :array_a0
    .array-data 1
        -0x4t
        0x7at
        -0xdt
        0x6dt
        -0x1ct
        0x7bt
        -0x17t
        0x6ct
        -0xct
        0x6ct
    .end array-data

    nop

    :array_aa
    .array-data 1
        -0x45t
        0x3et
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

.method public static valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;
    .registers 2

    const-class v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    return-object p0
.end method

.method public static values()[Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;
    .registers 1

    sget-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    invoke-virtual {v0}, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLDownloadHeaderState;

    return-object v0
.end method
