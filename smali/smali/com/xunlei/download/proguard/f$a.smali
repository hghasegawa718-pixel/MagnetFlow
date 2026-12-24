.class public Lcom/xunlei/download/proguard/f$a;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/f;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "a"
.end annotation


# instance fields
.field private a:Landroid/content/Context;

.field private b:J

.field private c:I

.field private d:I

.field private e:I

.field private f:Landroid/app/PendingIntent;

.field private g:Landroid/widget/RemoteViews;

.field private h:Landroid/app/PendingIntent;

.field private i:Ljava/lang/CharSequence;

.field private j:I

.field private k:[J

.field private l:I

.field private m:I

.field private n:I

.field private o:I

.field private p:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x73

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/download/proguard/f$a;->a:Landroid/content/Context;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    iput-wide v0, p0, Lcom/xunlei/download/proguard/f$a;->b:J

    const/4 p1, -0x1

    iput p1, p0, Lcom/xunlei/download/proguard/f$a;->j:I

    return-void
.end method

.method private native a(IZ)V
.end method


# virtual methods
.method public native a()Landroid/app/Notification;
.end method

.method public native a(I)Lcom/xunlei/download/proguard/f$a;
.end method

.method public native a(II)Lcom/xunlei/download/proguard/f$a;
.end method

.method public native a(J)Lcom/xunlei/download/proguard/f$a;
.end method

.method public native a(Landroid/app/PendingIntent;)Lcom/xunlei/download/proguard/f$a;
.end method

.method public native a(Landroid/widget/RemoteViews;)Lcom/xunlei/download/proguard/f$a;
.end method

.method public native a(Z)Lcom/xunlei/download/proguard/f$a;
.end method

.method public native b(Landroid/app/PendingIntent;)Lcom/xunlei/download/proguard/f$a;
.end method

.method public native b(Z)Lcom/xunlei/download/proguard/f$a;
.end method
