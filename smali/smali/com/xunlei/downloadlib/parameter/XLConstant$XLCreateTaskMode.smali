.class public final enum Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;
.super Ljava/lang/Enum;
.source ""


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/parameter/XLConstant;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "XLCreateTaskMode"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;",
        ">;"
    }
.end annotation


# static fields
.field private static final $VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

.field public static final enum CONTINUE_TASK:Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

.field public static final enum NEW_TASK:Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;


# direct methods
.method public static constructor <clinit>()V
    .registers 6

    new-instance v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    const/16 v1, 0x8

    new-array v1, v1, [B

    fill-array-data v1, :array_3a

    const/4 v2, 0x2

    new-array v3, v2, [B

    fill-array-data v3, :array_42

    invoke-static {v1, v3}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v1

    const/4 v3, 0x0

    invoke-direct {v0, v1, v3}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;->NEW_TASK:Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    new-instance v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    const/16 v4, 0xd

    new-array v4, v4, [B

    fill-array-data v4, :array_48

    new-array v5, v2, [B

    fill-array-data v5, :array_54

    invoke-static {v4, v5}, Lv2/d;->a([B[B)Ljava/lang/String;

    move-result-object v4

    const/4 v5, 0x1

    invoke-direct {v1, v4, v5}, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;->CONTINUE_TASK:Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    new-array v2, v2, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    aput-object v0, v2, v3

    aput-object v1, v2, v5

    sput-object v2, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    return-void

    :array_3a
    .array-data 1
        -0x53t
        0x49t
        -0x4ct
        0x53t
        -0x49t
        0x4dt
        -0x50t
        0x47t
    .end array-data

    :array_42
    .array-data 1
        -0x1dt
        0xct
    .end array-data

    nop

    :array_48
    .array-data 1
        0x53t
        0x46t
        0x5et
        0x5dt
        0x59t
        0x47t
        0x45t
        0x4ct
        0x4ft
        0x5dt
        0x51t
        0x5at
        0x5bt
    .end array-data

    nop

    :array_54
    .array-data 1
        0x10t
        0x9t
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

.method public static valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;
    .registers 2

    const-class v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    return-object p0
.end method

.method public static values()[Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;
    .registers 1

    sget-object v0, Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;->$VALUES:[Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    invoke-virtual {v0}, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lcom/xunlei/downloadlib/parameter/XLConstant$XLCreateTaskMode;

    return-object v0
.end method
