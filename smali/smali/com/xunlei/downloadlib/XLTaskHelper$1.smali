.class Lcom/xunlei/downloadlib/XLTaskHelper$1;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/xunlei/downloadlib/XLTaskHelper;->postDeleteTask(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/xunlei/downloadlib/XLTaskHelper;

.field final synthetic val$filePath:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xfa

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method constructor <init>(Lcom/xunlei/downloadlib/XLTaskHelper;Ljava/lang/String;)V
    .locals 0

    .line 123
    iput-object p1, p0, Lcom/xunlei/downloadlib/XLTaskHelper$1;->this$0:Lcom/xunlei/downloadlib/XLTaskHelper;

    iput-object p2, p0, Lcom/xunlei/downloadlib/XLTaskHelper$1;->val$filePath:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public native run()V
.end method
