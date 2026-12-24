.class public Lcom/xunlei/download/proguard/v$a;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/v;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1
    name = "a"
.end annotation


# instance fields
.field public A:J

.field public B:J

.field public C:I

.field public D:J

.field public E:J

.field public F:J

.field public G:J

.field public H:J

.field public I:J

.field public J:J

.field public K:I

.field public L:I

.field public M:J

.field public N:J

.field public O:Ljava/lang/String;

.field public P:I

.field public Q:I

.field public R:I

.field public S:I

.field public T:I

.field public U:Z

.field public V:J

.field public W:I

.field public X:I

.field final Y:Lcom/xunlei/download/proguard/v;

.field public a:Ljava/lang/String;

.field public b:Ljava/lang/String;

.field public c:Ljava/lang/String;

.field public d:Ljava/lang/String;

.field public e:I

.field public f:I

.field public g:I

.field public h:J

.field public i:J

.field public j:J

.field public k:J

.field public l:Ljava/lang/String;

.field public m:Ljava/lang/String;

.field public n:J

.field public o:J

.field public p:J

.field public q:Ljava/lang/String;

.field public r:Ljava/lang/String;

.field public s:Ljava/lang/String;

.field public t:Z

.field public u:Z

.field public v:J

.field public w:I

.field public x:I

.field public y:I

.field public z:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x42

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Lcom/xunlei/download/proguard/v;Lcom/xunlei/download/proguard/d;)V
    .locals 2

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$a;->Y:Lcom/xunlei/download/proguard/v;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    if-nez p2, :cond_0

    return-void

    :cond_0
    iget-object p1, p2, Lcom/xunlei/download/proguard/d;->d:Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$a;->a:Ljava/lang/String;

    iget-object p1, p2, Lcom/xunlei/download/proguard/d;->J:Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$a;->b:Ljava/lang/String;

    iget-object p1, p2, Lcom/xunlei/download/proguard/d;->g:Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$a;->c:Ljava/lang/String;

    iget-object p1, p2, Lcom/xunlei/download/proguard/d;->h:Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$a;->d:Ljava/lang/String;

    iget p1, p2, Lcom/xunlei/download/proguard/d;->l:I

    iput p1, p0, Lcom/xunlei/download/proguard/v$a;->e:I

    iget p1, p2, Lcom/xunlei/download/proguard/d;->m:I

    iput p1, p0, Lcom/xunlei/download/proguard/v$a;->f:I

    iget p1, p2, Lcom/xunlei/download/proguard/d;->n:I

    iput p1, p0, Lcom/xunlei/download/proguard/v$a;->g:I

    iget-wide v0, p2, Lcom/xunlei/download/proguard/d;->v:J

    iput-wide v0, p0, Lcom/xunlei/download/proguard/v$a;->h:J

    iget-wide v0, p2, Lcom/xunlei/download/proguard/d;->w:J

    iput-wide v0, p0, Lcom/xunlei/download/proguard/v$a;->i:J

    iget-wide v0, p2, Lcom/xunlei/download/proguard/d;->x:J

    iput-wide v0, p0, Lcom/xunlei/download/proguard/v$a;->j:J

    iget-wide v0, p2, Lcom/xunlei/download/proguard/d;->y:J

    iput-wide v0, p0, Lcom/xunlei/download/proguard/v$a;->k:J

    iget-object p1, p2, Lcom/xunlei/download/proguard/d;->z:Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$a;->l:Ljava/lang/String;

    iget-object p1, p2, Lcom/xunlei/download/proguard/d;->M:Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$a;->q:Ljava/lang/String;

    iget-object p1, p2, Lcom/xunlei/download/proguard/d;->N:Ljava/lang/String;

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$a;->r:Ljava/lang/String;

    iget-boolean p1, p2, Lcom/xunlei/download/proguard/d;->Q:Z

    iput-boolean p1, p0, Lcom/xunlei/download/proguard/v$a;->t:Z

    iget-boolean p1, p2, Lcom/xunlei/download/proguard/d;->R:Z

    iput-boolean p1, p0, Lcom/xunlei/download/proguard/v$a;->u:Z

    iget p1, p2, Lcom/xunlei/download/proguard/d;->W:I

    iput p1, p0, Lcom/xunlei/download/proguard/v$a;->C:I

    iget-wide p1, p2, Lcom/xunlei/download/proguard/d;->X:J

    iput-wide p1, p0, Lcom/xunlei/download/proguard/v$a;->D:J

    const/16 p1, 0xbe

    iput p1, p0, Lcom/xunlei/download/proguard/v$a;->w:I

    const/4 p2, -0x1

    iput p2, p0, Lcom/xunlei/download/proguard/v$a;->x:I

    iput p1, p0, Lcom/xunlei/download/proguard/v$a;->y:I

    iput p2, p0, Lcom/xunlei/download/proguard/v$a;->z:I

    iput p1, p0, Lcom/xunlei/download/proguard/v$a;->P:I

    iput p2, p0, Lcom/xunlei/download/proguard/v$a;->Q:I

    iput p2, p0, Lcom/xunlei/download/proguard/v$a;->R:I

    const-string p1, ""

    iput-object p1, p0, Lcom/xunlei/download/proguard/v$a;->O:Ljava/lang/String;

    const/4 p1, 0x0

    iput-boolean p1, p0, Lcom/xunlei/download/proguard/v$a;->U:Z

    const-wide/16 v0, 0x0

    iput-wide v0, p0, Lcom/xunlei/download/proguard/v$a;->V:J

    iput p1, p0, Lcom/xunlei/download/proguard/v$a;->W:I

    iput p1, p0, Lcom/xunlei/download/proguard/v$a;->X:I

    return-void
.end method

.method static synthetic a(Lcom/xunlei/download/proguard/v$a;Ljava/lang/String;[Ljava/lang/String;)V
    .locals 0

    invoke-direct {p0, p1, p2}, Lcom/xunlei/download/proguard/v$a;->a(Ljava/lang/String;[Ljava/lang/String;)V

    return-void
.end method

.method private native a(Ljava/lang/String;[Ljava/lang/String;)V
.end method

.method private native b()Landroid/content/ContentValues;
.end method


# virtual methods
.method public native a()V
.end method
