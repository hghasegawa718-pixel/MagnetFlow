.class public final enum Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;
.super Ljava/lang/Enum;
.source ""


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/parameter/XLConstant;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "XLManagerStatus"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;",
        ">;"
    }
.end annotation


# static fields
.field private static final $VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

.field public static final enum MANAGER_INIT_FAIL:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

.field public static final enum MANAGER_RUNNING:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

.field public static final enum MANAGER_UNINIT:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;


# direct methods
.method public static constructor <clinit>()V
    .registers 8

    new-instance v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    const/16 v1, 0xe

    new-array v1, v1, [B

    fill-array-data v1, :array_54

    const/4 v2, 0x2

    new-array v3, v2, [B

    fill-array-data v3, :array_60

    invoke-static {v1, v3}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v1

    const/4 v3, 0x0

    invoke-direct {v0, v1, v3}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->MANAGER_UNINIT:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    new-instance v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    const/16 v4, 0x11

    new-array v4, v4, [B

    fill-array-data v4, :array_66

    new-array v5, v2, [B

    fill-array-data v5, :array_74

    invoke-static {v4, v5}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v4

    const/4 v5, 0x1

    invoke-direct {v1, v4, v5}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->MANAGER_INIT_FAIL:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    new-instance v4, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    const/16 v6, 0xf

    new-array v6, v6, [B

    fill-array-data v6, :array_7a

    new-array v7, v2, [B

    fill-array-data v7, :array_86

    invoke-static {v6, v7}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v6

    invoke-direct {v4, v6, v2}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;-><init>(Ljava/lang/String;I)V

    sput-object v4, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->MANAGER_RUNNING:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    const/4 v6, 0x3

    new-array v6, v6, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    aput-object v0, v6, v3

    aput-object v1, v6, v5

    aput-object v4, v6, v2

    sput-object v6, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    return-void

    :array_54
    .array-data 1
        0x5at
        0x11t
        0x59t
        0x11t
        0x50t
        0x15t
        0x45t
        0xft
        0x42t
        0x1et
        0x5et
        0x1et
        0x5et
        0x4t
    .end array-data

    nop

    :array_60
    .array-data 1
        0x17t
        0x50t
    .end array-data

    nop

    :array_66
    .array-data 1
        0x21t
        0x64t
        0x22t
        0x64t
        0x2bt
        0x60t
        0x3et
        0x7at
        0x25t
        0x6bt
        0x25t
        0x71t
        0x33t
        0x63t
        0x2dt
        0x6ct
        0x20t
    .end array-data

    nop

    :array_74
    .array-data 1
        0x6ct
        0x25t
    .end array-data

    nop

    :array_7a
    .array-data 1
        -0x1at
        0x1ft
        -0x1bt
        0x1ft
        -0x14t
        0x1bt
        -0x7t
        0x1t
        -0x7t
        0xbt
        -0x1bt
        0x10t
        -0x1et
        0x10t
        -0x14t
    .end array-data

    :array_86
    .array-data 1
        -0x55t
        0x5et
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

.method public static valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;
    .registers 2

    const-class v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    return-object p0
.end method

.method public static values()[Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;
    .registers 1

    sget-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    invoke-virtual {v0}, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    return-object v0
.end method
