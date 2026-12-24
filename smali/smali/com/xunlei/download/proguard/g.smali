.class public Lcom/xunlei/download/proguard/g;
.super Ljava/lang/Object;

# interfaces
.implements Landroid/media/MediaScannerConnection$MediaScannerConnectionClient;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/proguard/g$a;
    }
.end annotation


# static fields
.field private static final a:J = 0xea60L


# instance fields
.field private final b:Landroid/content/Context;

.field private final c:Landroid/media/MediaScannerConnection;

.field private d:Ljava/util/HashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Lcom/xunlei/download/proguard/g$a;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x9c

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/xunlei/download/proguard/g;->d:Ljava/util/HashMap;

    iput-object p1, p0, Lcom/xunlei/download/proguard/g;->b:Landroid/content/Context;

    new-instance v0, Landroid/media/MediaScannerConnection;

    invoke-direct {v0, p1, p0}, Landroid/media/MediaScannerConnection;-><init>(Landroid/content/Context;Landroid/media/MediaScannerConnection$MediaScannerConnectionClient;)V

    iput-object v0, p0, Lcom/xunlei/download/proguard/g;->c:Landroid/media/MediaScannerConnection;

    return-void
.end method


# virtual methods
.method public native a(Lcom/xunlei/download/proguard/d;)V
.end method

.method public native a()Z
.end method

.method public native b()V
.end method

.method public native onMediaScannerConnected()V
.end method

.method public native onScanCompleted(Ljava/lang/String;Landroid/net/Uri;)V
.end method
