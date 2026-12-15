.class public final enum Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;
.super Ljava/lang/Enum;
.source ""


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/parameter/XLConstant;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "XLQueryIndexStatus"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;",
        ">;"
    }
.end annotation


# static fields
.field private static final $VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

.field public static final enum QIS_QUERYING:Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

.field public static final enum QIS_QUERY_HAVENT_INFO:Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

.field public static final enum QIS_QUERY_HAVE_INFO:Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

.field public static final enum QIS_UNQUERY:Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;


# direct methods
.method public static constructor <clinit>()V
    .registers 9

    new-instance v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    const/16 v1, 0xb

    new-array v1, v1, [B

    fill-array-data v1, :array_6e

    const/4 v2, 0x2

    new-array v3, v2, [B

    fill-array-data v3, :array_78

    invoke-static {v1, v3}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v1

    const/4 v3, 0x0

    invoke-direct {v0, v1, v3}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;->QIS_UNQUERY:Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    new-instance v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    const/16 v4, 0xc

    new-array v4, v4, [B

    fill-array-data v4, :array_7e

    new-array v5, v2, [B

    fill-array-data v5, :array_88

    invoke-static {v4, v5}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v4

    const/4 v5, 0x1

    invoke-direct {v1, v4, v5}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;->QIS_QUERYING:Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    new-instance v4, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    const/16 v6, 0x13

    new-array v6, v6, [B

    fill-array-data v6, :array_8e

    new-array v7, v2, [B

    fill-array-data v7, :array_9c

    invoke-static {v6, v7}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v6

    invoke-direct {v4, v6, v2}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;-><init>(Ljava/lang/String;I)V

    sput-object v4, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;->QIS_QUERY_HAVE_INFO:Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    new-instance v6, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    const/16 v7, 0x15

    new-array v7, v7, [B

    fill-array-data v7, :array_a2

    new-array v8, v2, [B

    fill-array-data v8, :array_b2

    invoke-static {v7, v8}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v7

    const/4 v8, 0x3

    invoke-direct {v6, v7, v8}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;-><init>(Ljava/lang/String;I)V

    sput-object v6, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;->QIS_QUERY_HAVENT_INFO:Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    const/4 v7, 0x4

    new-array v7, v7, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    aput-object v0, v7, v3

    aput-object v1, v7, v5

    aput-object v4, v7, v2

    aput-object v6, v7, v8

    sput-object v7, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    return-void

    :array_6e
    .array-data 1
        0x2ft
        0x2t
        0x2dt
        0x14t
        0x2bt
        0x5t
        0x2ft
        0x1et
        0x3bt
        0x19t
        0x27t
    .end array-data

    :array_78
    .array-data 1
        0x7et
        0x4bt
    .end array-data

    nop

    :array_7e
    .array-data 1
        0x61t
        0x26t
        0x63t
        0x30t
        0x61t
        0x3at
        0x75t
        0x3dt
        0x69t
        0x26t
        0x7et
        0x28t
    .end array-data

    :array_88
    .array-data 1
        0x30t
        0x6ft
    .end array-data

    nop

    :array_8e
    .array-data 1
        0x4at
        0xdt
        0x48t
        0x1bt
        0x4at
        0x11t
        0x5et
        0x16t
        0x42t
        0x1bt
        0x53t
        0x5t
        0x4dt
        0x1t
        0x44t
        0xdt
        0x55t
        0x2t
        0x54t
    .end array-data

    :array_9c
    .array-data 1
        0x1bt
        0x44t
    .end array-data

    nop

    :array_a2
    .array-data 1
        0xdt
        -0x27t
        0xft
        -0x31t
        0xdt
        -0x3bt
        0x19t
        -0x3et
        0x5t
        -0x31t
        0x14t
        -0x2ft
        0xat
        -0x2bt
        0x12t
        -0x3ct
        0x3t
        -0x27t
        0x12t
        -0x2at
        0x13t
    .end array-data

    nop

    :array_b2
    .array-data 1
        0x5ct
        -0x70t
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

.method public static valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;
    .registers 2

    const-class v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    return-object p0
.end method

.method public static values()[Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;
    .registers 1

    sget-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    invoke-virtual {v0}, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLQueryIndexStatus;

    return-object v0
.end method
