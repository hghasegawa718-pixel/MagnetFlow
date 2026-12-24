.class public final enum Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;
.super Ljava/lang/Enum;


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
.method static constructor <clinit>()V
    .locals 9

    const/16 v0, 0xe4

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    const-string v1, "NWC_Unknow"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->NWC_Unknow:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    new-instance v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    const-string v3, "NWC_CMCC"

    const/4 v4, 0x1

    invoke-direct {v1, v3, v4}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->NWC_CMCC:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    new-instance v3, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    const-string v5, "NWC_CU"

    const/4 v6, 0x2

    invoke-direct {v3, v5, v6}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;-><init>(Ljava/lang/String;I)V

    sput-object v3, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->NWC_CU:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    new-instance v5, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    const-string v7, "NWC_CT"

    const/4 v8, 0x3

    invoke-direct {v5, v7, v8}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;-><init>(Ljava/lang/String;I)V

    sput-object v5, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->NWC_CT:Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    const/4 v7, 0x4

    new-array v7, v7, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    aput-object v0, v7, v2

    aput-object v1, v7, v4

    aput-object v3, v7, v6

    aput-object v5, v7, v8

    sput-object v7, Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;
.end method

.method public static native values()[Lcom/xunlei/downloadlib/parameter/XLConstant$XLNetWorkCarrier;
.end method
