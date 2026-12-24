.class public Lcom/xunlei/download/proguard/z;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/proguard/z$a;,
        Lcom/xunlei/download/proguard/z$b;,
        Lcom/xunlei/download/proguard/z$c;,
        Lcom/xunlei/download/proguard/z$d;
    }
.end annotation


# instance fields
.field public a:Ljava/lang/String;

.field public b:I

.field public c:Ljava/lang/String;

.field public d:Ljava/lang/String;

.field public e:J

.field public f:J

.field public g:J

.field public h:J

.field public i:Ljava/lang/String;

.field public j:Ljava/lang/String;

.field public k:Ljava/lang/String;

.field public l:I

.field public m:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/xunlei/download/proguard/z$a;",
            ">;"
        }
    .end annotation
.end field

.field public n:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lcom/xunlei/download/proguard/z$b;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method public constructor <init>()V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string v0, ""

    iput-object v0, p0, Lcom/xunlei/download/proguard/z;->a:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/proguard/z;->c:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/proguard/z;->d:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/proguard/z;->i:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/proguard/z;->j:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/proguard/z;->k:Ljava/lang/String;

    return-void
.end method
