.class public Lcom/xunlei/downloadlib/parameter/XLConstant$XLTaskStatus;
.super Ljava/lang/Object;
.source ""


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/parameter/XLConstant;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "XLTaskStatus"
.end annotation


# static fields
.field public static final TASK_FAILED:I = 0x3

.field public static final TASK_IDLE:I = 0x0

.field public static final TASK_RUNNING:I = 0x1

.field public static final TASK_STOPPED:I = 0x4

.field public static final TASK_SUCCESS:I = 0x2


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method
