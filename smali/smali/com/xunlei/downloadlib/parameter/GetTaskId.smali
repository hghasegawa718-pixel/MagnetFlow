.class public Lcom/xunlei/downloadlib/parameter/GetTaskId;
.super Ljava/lang/Object;


# instance fields
.field private mTaskId:J


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x14c

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native getTaskId()J
.end method
