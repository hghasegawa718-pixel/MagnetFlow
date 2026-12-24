.class public Lcom/xunlei/download/proguard/z$a;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/z;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "a"
.end annotation


# instance fields
.field public a:I

.field public b:Ljava/lang/String;

.field public c:I

.field public d:J

.field public e:J

.field public f:Ljava/lang/String;

.field public g:Ljava/lang/String;

.field public h:I


# direct methods
.method public constructor <init>()V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const-string v0, ""

    iput-object v0, p0, Lcom/xunlei/download/proguard/z$a;->b:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/proguard/z$a;->f:Ljava/lang/String;

    iput-object v0, p0, Lcom/xunlei/download/proguard/z$a;->g:Ljava/lang/String;

    return-void
.end method
