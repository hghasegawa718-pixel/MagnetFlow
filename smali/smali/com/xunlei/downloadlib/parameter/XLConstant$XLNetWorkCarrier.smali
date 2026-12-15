.class public final enum Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;
.super Ljava/lang/Enum;
.source ""


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/parameter/XLConstant;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "XLNetWorkCarrier"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;",
        ">;"
    }
.end annotation


# static fields
.field private static final $VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

.field public static final enum NWC_CMCC:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

.field public static final enum NWC_CT:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

.field public static final enum NWC_CU:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

.field public static final enum NWC_Unknow:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;


# direct methods
.method public static constructor <clinit>()V
    .registers 9

    new-instance v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    const/16 v1, 0xa

    new-array v1, v1, [B

    fill-array-data v1, :array_6c

    const/4 v2, 0x2

    new-array v3, v2, [B

    fill-array-data v3, :array_76

    invoke-static {v1, v3}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v1

    const/4 v3, 0x0

    invoke-direct {v0, v1, v3}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->NWC_Unknow:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    new-instance v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    const/16 v4, 0x8

    new-array v4, v4, [B

    fill-array-data v4, :array_7c

    new-array v5, v2, [B

    fill-array-data v5, :array_84

    invoke-static {v4, v5}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v4

    const/4 v5, 0x1

    invoke-direct {v1, v4, v5}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->NWC_CMCC:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    new-instance v4, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    const/4 v6, 0x6

    new-array v7, v6, [B

    fill-array-data v7, :array_8a

    new-array v8, v2, [B

    fill-array-data v8, :array_92

    invoke-static {v7, v8}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v7

    invoke-direct {v4, v7, v2}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;-><init>(Ljava/lang/String;I)V

    sput-object v4, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->NWC_CU:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    new-instance v7, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    new-array v6, v6, [B

    fill-array-data v6, :array_98

    new-array v8, v2, [B

    fill-array-data v8, :array_a0

    invoke-static {v6, v8}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v6

    const/4 v8, 0x3

    invoke-direct {v7, v6, v8}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;-><init>(Ljava/lang/String;I)V

    sput-object v7, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->NWC_CT:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    const/4 v6, 0x4

    new-array v6, v6, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    aput-object v0, v6, v3

    aput-object v1, v6, v5

    aput-object v4, v6, v2

    aput-object v7, v6, v8

    sput-object v6, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    return-void

    nop

    :array_6c
    .array-data 1
        -0x51t
        0x41t
        -0x5et
        0x49t
        -0x4ct
        0x78t
        -0x76t
        0x78t
        -0x72t
        0x61t
    .end array-data

    nop

    :array_76
    .array-data 1
        -0x1ft
        0x16t
    .end array-data

    nop

    :array_7c
    .array-data 1
        -0x49t
        0x31t
        -0x46t
        0x39t
        -0x46t
        0x2bt
        -0x46t
        0x25t
    .end array-data

    :array_84
    .array-data 1
        -0x7t
        0x66t
    .end array-data

    nop

    :array_8a
    .array-data 1
        -0x7ft
        -0x45t
        -0x74t
        -0x4dt
        -0x74t
        -0x47t
    .end array-data

    nop

    :array_92
    .array-data 1
        -0x31t
        -0x14t
    .end array-data

    nop

    :array_98
    .array-data 1
        0x5et
        0x6bt
        0x53t
        0x63t
        0x53t
        0x68t
    .end array-data

    nop

    :array_a0
    .array-data 1
        0x10t
        0x3ct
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

.method public static valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;
    .registers 2

    const-class v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    return-object p0
.end method

.method public static values()[Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;
    .registers 1

    sget-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    invoke-virtual {v0}, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    return-object v0
.end method
