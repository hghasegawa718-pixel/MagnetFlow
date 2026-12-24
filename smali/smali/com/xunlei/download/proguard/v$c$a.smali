.class public Lcom/xunlei/download/proguard/v$c$a;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/v$c;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1
    name = "a"
.end annotation


# instance fields
.field public a:I

.field public b:I

.field final c:Lcom/xunlei/download/proguard/v$c;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x63

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Lcom/xunlei/download/proguard/v$c;)V
    .locals 0

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$c$a;->c:Lcom/xunlei/download/proguard/v$c;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/16 p1, 0xbe

    iput p1, p0, Lcom/xunlei/download/proguard/v$c$a;->a:I

    iput p1, p0, Lcom/xunlei/download/proguard/v$c$a;->b:I

    return-void
.end method


# virtual methods
.method public native a(II)V
.end method
