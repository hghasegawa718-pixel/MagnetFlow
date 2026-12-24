.class public final enum Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;
.super Ljava/lang/Enum;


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
.method static constructor <clinit>()V
    .locals 3

    const/16 v0, 0xb3

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    const-string v1, "RUS_PRIOR_USE"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;->RUS_PRIOR_USE:Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    const/4 v1, 0x1

    new-array v1, v1, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

    aput-object v0, v1, v2

    sput-object v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;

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

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;
.end method

.method public static native values()[Lcom/xunlei/downloadlib/parameter/XLConstant$XLResStrategy;
.end method
