.class public final enum Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;
.super Ljava/lang/Enum;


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
.method static constructor <clinit>()V
    .locals 7

    const/16 v0, 0xf1

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    const-string v1, "MANAGER_UNINIT"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->MANAGER_UNINIT:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    new-instance v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    const-string v3, "MANAGER_INIT_FAIL"

    const/4 v4, 0x1

    invoke-direct {v1, v3, v4}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->MANAGER_INIT_FAIL:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    new-instance v3, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    const-string v5, "MANAGER_RUNNING"

    const/4 v6, 0x2

    invoke-direct {v3, v5, v6}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;-><init>(Ljava/lang/String;I)V

    sput-object v3, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->MANAGER_RUNNING:Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    const/4 v5, 0x3

    new-array v5, v5, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

    aput-object v0, v5, v2

    aput-object v1, v5, v4

    aput-object v3, v5, v6

    sput-object v5, Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;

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

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;
.end method

.method public static native values()[Lcom/xunlei/downloadlib/parameter/XLConstant$XLManagerStatus;
.end method
