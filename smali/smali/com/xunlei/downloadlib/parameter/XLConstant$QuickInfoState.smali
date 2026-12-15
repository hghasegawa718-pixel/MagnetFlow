.class public Lcom/xunlei/downloadlib/parameter/XLConstant$QuickInfoState;
.super Ljava/lang/Object;
.source ""


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/parameter/XLConstant;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "QuickInfoState"
.end annotation


# static fields
.field public static final QI_FAILED:I = 0x3

.field public static final QI_FINISH:I = 0x2

.field public static final QI_STOP:I = 0x0

.field public static final QI_TRY:I = 0x1


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method
