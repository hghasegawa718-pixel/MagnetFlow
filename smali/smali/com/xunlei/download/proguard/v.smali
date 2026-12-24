.class public Lcom/xunlei/download/proguard/v;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/proguard/v$a;,
        Lcom/xunlei/download/proguard/v$b;,
        Lcom/xunlei/download/proguard/v$c;,
        Lcom/xunlei/download/proguard/v$c$a;
    }
.end annotation


# static fields
.field private static final a:I = 0x1f4

.field public static final h:J = -0x1L

.field public static final i:Ljava/lang/String; = "DeviceID"


# instance fields
.field private A:J

.field private B:J

.field private C:J

.field private D:J

.field private E:Lcom/xunlei/download/proguard/v$b;

.field private F:J

.field private G:I

.field private H:Ljava/lang/String;

.field private I:Lcom/xunlei/downloadlib/parameter/PeerResourceParam;

.field private J:Z

.field private K:I

.field private L:Z

.field private final M:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Ljava/lang/Runnable;",
            ">;"
        }
    .end annotation
.end field

.field private b:Lcom/xunlei/downloadlib/XLDownloadManager;

.field private c:J

.field private d:J

.field private e:Z

.field private f:I

.field private g:Z

.field protected final j:Lcom/xunlei/download/proguard/d;

.field protected final k:Lcom/xunlei/download/proguard/v$a;

.field protected final l:Lcom/android/providers/downloads/XlTaskHelper;

.field protected final m:Landroid/content/Context;

.field protected final n:Lcom/xunlei/download/proguard/s;

.field protected final o:Lcom/xunlei/download/proguard/f;

.field protected final p:J

.field protected final q:Lcom/xunlei/download/proguard/r;

.field protected r:Lcom/xunlei/downloadlib/parameter/GetTaskId;

.field protected s:J

.field protected t:Landroid/content/ContentValues;

.field protected u:J

.field protected v:J

.field protected w:Z

.field protected x:Z

.field private y:J

.field private z:J


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x6b

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Lcom/xunlei/download/proguard/s;Lcom/xunlei/download/proguard/d;Lcom/xunlei/download/proguard/r;Lcom/xunlei/download/proguard/f;)V
    .locals 5

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Lcom/xunlei/downloadlib/parameter/GetTaskId;

    invoke-direct {v0}, Lcom/xunlei/downloadlib/parameter/GetTaskId;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/v;->r:Lcom/xunlei/downloadlib/parameter/GetTaskId;

    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lcom/xunlei/download/proguard/v;->s:J

    const-wide/16 v2, 0x0

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->c:J

    new-instance v4, Landroid/content/ContentValues;

    invoke-direct {v4}, Landroid/content/ContentValues;-><init>()V

    iput-object v4, p0, Lcom/xunlei/download/proguard/v;->t:Landroid/content/ContentValues;

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->d:J

    const/4 v4, 0x0

    iput-boolean v4, p0, Lcom/xunlei/download/proguard/v;->e:Z

    iput v4, p0, Lcom/xunlei/download/proguard/v;->f:I

    iput-boolean v4, p0, Lcom/xunlei/download/proguard/v;->g:Z

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->u:J

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->y:J

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->z:J

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->A:J

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->B:J

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->C:J

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->D:J

    iput-wide v2, p0, Lcom/xunlei/download/proguard/v;->v:J

    iput-boolean v4, p0, Lcom/xunlei/download/proguard/v;->w:Z

    iput-wide v0, p0, Lcom/xunlei/download/proguard/v;->F:J

    const/4 v2, -0x1

    iput v2, p0, Lcom/xunlei/download/proguard/v;->G:I

    const-string v2, ""

    iput-object v2, p0, Lcom/xunlei/download/proguard/v;->H:Ljava/lang/String;

    iput-boolean v4, p0, Lcom/xunlei/download/proguard/v;->x:Z

    const/4 v2, 0x0

    iput-object v2, p0, Lcom/xunlei/download/proguard/v;->I:Lcom/xunlei/downloadlib/parameter/PeerResourceParam;

    iput-boolean v4, p0, Lcom/xunlei/download/proguard/v;->J:Z

    iput v4, p0, Lcom/xunlei/download/proguard/v;->K:I

    iput-boolean v4, p0, Lcom/xunlei/download/proguard/v;->L:Z

    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    iput-object v2, p0, Lcom/xunlei/download/proguard/v;->M:Ljava/util/List;

    iput-object p1, p0, Lcom/xunlei/download/proguard/v;->m:Landroid/content/Context;

    iput-object p2, p0, Lcom/xunlei/download/proguard/v;->n:Lcom/xunlei/download/proguard/s;

    iput-object p5, p0, Lcom/xunlei/download/proguard/v;->o:Lcom/xunlei/download/proguard/f;

    iput-object p3, p0, Lcom/xunlei/download/proguard/v;->j:Lcom/xunlei/download/proguard/d;

    iput-object p4, p0, Lcom/xunlei/download/proguard/v;->q:Lcom/xunlei/download/proguard/r;

    new-instance p1, Lcom/xunlei/download/proguard/v$a;

    invoke-direct {p1, p0, p3}, Lcom/xunlei/download/proguard/v$a;-><init>(Lcom/xunlei/download/proguard/v;Lcom/xunlei/download/proguard/d;)V

    iput-object p1, p0, Lcom/xunlei/download/proguard/v;->k:Lcom/xunlei/download/proguard/v$a;

    iput-wide v0, p0, Lcom/xunlei/download/proguard/v;->F:J

    if-eqz p3, :cond_0

    iget-wide v0, p3, Lcom/xunlei/download/proguard/d;->c:J

    :cond_0
    iput-wide v0, p0, Lcom/xunlei/download/proguard/v;->p:J

    invoke-static {}, Lcom/android/providers/downloads/XlTaskHelper;->a()Lcom/android/providers/downloads/XlTaskHelper;

    move-result-object p1

    iput-object p1, p0, Lcom/xunlei/download/proguard/v;->l:Lcom/android/providers/downloads/XlTaskHelper;

    return-void
.end method

.method private native a(Lcom/xunlei/downloadlib/parameter/XLTaskInfo;)V
.end method

.method private native a(ZLjava/lang/String;)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method private native b(Lcom/xunlei/downloadlib/parameter/XLTaskInfo;)V
.end method

.method private native b(J)Z
.end method

.method private static native c(Ljava/lang/String;)J
.end method

.method private native k()V
.end method

.method private native l()I
.end method

.method private native m()V
.end method

.method private native n()V
.end method

.method private native o()V
.end method

.method private native p()Lcom/xunlei/download/proguard/v$b;
.end method

.method private native q()Z
.end method

.method private native r()V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method private native s()Ljava/lang/String;
.end method

.method private native t()V
.end method


# virtual methods
.method public native a(JLandroid/content/ContentValues;)I
.end method

.method protected native a(JLjava/lang/String;)I
.end method

.method public native a(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)J
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method public native a(Landroid/content/Context;Landroid/content/ContentValues;)Landroid/content/ContentValues;
.end method

.method public native a()V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method public native a(ILcom/xunlei/downloadlib/parameter/XLTaskInfo;Lcom/xunlei/downloadlib/parameter/XLRangeInfo;)V
.end method

.method protected native a(J)V
.end method

.method public native a(Landroid/content/Context;JLjava/lang/String;Ljava/lang/String;)V
.end method

.method public native a(Landroid/content/Context;JLjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end method

.method protected native a(Lcom/xunlei/downloadlib/XLDownloadManager;ZJ)V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method public native a(Ljava/lang/Runnable;)V
.end method

.method public native a(Ljava/lang/String;)V
.end method

.method protected native a(Z)V
.end method

.method protected native a(I)Z
.end method

.method public native b()V
.end method

.method protected native b(I)V
.end method

.method protected native b(Ljava/lang/String;)Z
.end method

.method public native c()Z
.end method

.method protected native c(I)Z
.end method

.method protected native d(I)V
.end method

.method protected native d()Z
.end method

.method protected native e(I)I
.end method

.method protected native e()V
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method protected native f()Lcom/xunlei/download/proguard/d$b;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lcom/xunlei/download/proguard/q;
        }
    .end annotation
.end method

.method protected native g()Ljava/lang/String;
.end method

.method protected native h()Ljava/lang/String;
.end method

.method native i()V
.end method

.method public native j()J
.end method

.method public native run()V
.end method
