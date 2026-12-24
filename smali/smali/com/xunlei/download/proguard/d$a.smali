.class Lcom/xunlei/download/proguard/d$a;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/d;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x8
    name = "a"
.end annotation


# static fields
.field private static final a:Ljava/lang/String; = "DownloadManager.DownloadSchedule"


# instance fields
.field private b:I

.field private c:I

.field private d:I

.field private e:I

.field private f:I

.field private g:Ljava/util/HashSet;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashSet<",
            "Ljava/lang/Long;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x36

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    iput v0, p0, Lcom/xunlei/download/proguard/d$a;->b:I

    iput v0, p0, Lcom/xunlei/download/proguard/d$a;->c:I

    iput v0, p0, Lcom/xunlei/download/proguard/d$a;->d:I

    iput v0, p0, Lcom/xunlei/download/proguard/d$a;->e:I

    iput v0, p0, Lcom/xunlei/download/proguard/d$a;->f:I

    new-instance v0, Ljava/util/HashSet;

    invoke-direct {v0}, Ljava/util/HashSet;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/d$a;->g:Ljava/util/HashSet;

    return-void
.end method


# virtual methods
.method public native a()V
.end method

.method public native a(Lcom/xunlei/download/proguard/d;)Z
.end method

.method public native b(Lcom/xunlei/download/proguard/d;)V
.end method
