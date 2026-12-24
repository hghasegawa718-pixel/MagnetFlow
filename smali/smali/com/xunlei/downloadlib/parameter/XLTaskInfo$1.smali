.class final Lcom/xunlei/downloadlib/parameter/XLTaskInfo$1;
.super Ljava/lang/Object;

# interfaces
.implements Landroid/os/Parcelable$Creator;


# annotations
.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Landroid/os/Parcelable$Creator<",
        "Lcom/xunlei/downloadlib/parameter/XLTaskInfo;",
        ">;"
    }
.end annotation


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x10f

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public final native createFromParcel(Landroid/os/Parcel;)Lcom/xunlei/downloadlib/parameter/XLTaskInfo;
.end method

.method public final bridge synthetic createFromParcel(Landroid/os/Parcel;)Ljava/lang/Object;
    .locals 0

    invoke-virtual {p0, p1}, Lcom/xunlei/downloadlib/parameter/XLTaskInfo$1;->createFromParcel(Landroid/os/Parcel;)Lcom/xunlei/downloadlib/parameter/XLTaskInfo;

    move-result-object p1

    return-object p1
.end method

.method public final native newArray(I)[Lcom/xunlei/downloadlib/parameter/XLTaskInfo;
.end method

.method public final bridge synthetic newArray(I)[Ljava/lang/Object;
    .locals 0

    invoke-virtual {p0, p1}, Lcom/xunlei/downloadlib/parameter/XLTaskInfo$1;->newArray(I)[Lcom/xunlei/downloadlib/parameter/XLTaskInfo;

    move-result-object p1

    return-object p1
.end method
