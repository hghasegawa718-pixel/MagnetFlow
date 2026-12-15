.class public Lcom/xunlei/downloadlib/android/XLEngine$DownloadBinder;
.super Landroid/os/Binder;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/android/XLEngine;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "DownloadBinder"
.end annotation


# static fields
.field private static final lllIl:[Ljava/lang/String;

.field private static final llllI:[I


# instance fields
.field final this$0:Lcom/xunlei/downloadlib/android/XLEngine;


# direct methods
.method static constructor <clinit>()V
    .registers 1

    const/16 v0, 0x56

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    invoke-static {}, Lcom/xunlei/downloadlib/android/XLEngine$DownloadBinder;->lIIIIlI()V

    invoke-static {}, Lcom/xunlei/downloadlib/android/XLEngine$DownloadBinder;->lIIIIIl()V

    return-void
.end method

.method public constructor <init>(Lcom/xunlei/downloadlib/android/XLEngine;)V
    .registers 2

    invoke-direct {p0}, Landroid/os/Binder;-><init>()V

    iput-object p1, p0, Lcom/xunlei/downloadlib/android/XLEngine$DownloadBinder;->this$0:Lcom/xunlei/downloadlib/android/XLEngine;

    return-void
.end method

.method private static native lIIIIII(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native lIIIIIl()V
.end method

.method private static native lIIIIlI()V
.end method

.method private static native lIIIIll(I)Z
.end method

.method private static native lIIIlII(II)Z
.end method

.method private static native lIIIlIl(II)Z
.end method

.method private static native lIIIllI(II)Z
.end method

.method private static native lllllI(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method private static native llllll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method


# virtual methods
.method public native OOO00000O0(Lcom/xunlei/downloadlib/android/XLEngine$InitListener;)V
.end method

.method public native OOOO00000O0(Ljava/lang/String;)Ljava/lang/String;
.end method
