.class public Lcom/xunlei/download/proguard/d$c;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/d;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "c"
.end annotation


# instance fields
.field private a:Landroid/content/ContentResolver;

.field private b:Landroid/database/Cursor;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x22

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/ContentResolver;Landroid/database/Cursor;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/download/proguard/d$c;->a:Landroid/content/ContentResolver;

    iput-object p2, p0, Lcom/xunlei/download/proguard/d$c;->b:Landroid/database/Cursor;

    return-void
.end method

.method private native a(Ljava/lang/String;)Ljava/lang/String;
.end method

.method private native a(Lcom/xunlei/download/proguard/d;Ljava/lang/String;Ljava/lang/String;)V
.end method

.method private native b(Ljava/lang/String;)Ljava/lang/Integer;
.end method

.method private native b(Lcom/xunlei/download/proguard/d;)V
.end method

.method private native c(Ljava/lang/String;)Ljava/lang/Long;
.end method


# virtual methods
.method public native a(Landroid/content/Context;Lcom/xunlei/download/proguard/s;Lcom/xunlei/download/proguard/r;Lcom/xunlei/download/proguard/f;)Lcom/xunlei/download/proguard/d;
.end method

.method public native a(Lcom/xunlei/download/proguard/d;)V
.end method
