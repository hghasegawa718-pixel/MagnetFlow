.class public Lcom/xunlei/download/proguard/q;
.super Ljava/lang/Exception;


# instance fields
.field private final a:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xa7

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(ILjava/lang/String;)V
    .locals 0

    invoke-direct {p0, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    iput p1, p0, Lcom/xunlei/download/proguard/q;->a:I

    return-void
.end method

.method public constructor <init>(ILjava/lang/String;Ljava/lang/Throwable;)V
    .locals 0

    invoke-direct {p0, p2, p3}, Ljava/lang/Exception;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    iput p1, p0, Lcom/xunlei/download/proguard/q;->a:I

    return-void
.end method

.method public constructor <init>(ILjava/lang/Throwable;)V
    .locals 0

    invoke-direct {p0, p2}, Ljava/lang/Exception;-><init>(Ljava/lang/Throwable;)V

    iput p1, p0, Lcom/xunlei/download/proguard/q;->a:I

    return-void
.end method

.method public static native throwUnhandledHttpError(ILjava/lang/String;)Lcom/xunlei/download/proguard/q;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method


# virtual methods
.method public native getFinalStatus()I
.end method
