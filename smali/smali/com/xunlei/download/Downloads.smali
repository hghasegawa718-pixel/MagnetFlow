.class public final Lcom/xunlei/download/Downloads;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/xunlei/download/Downloads$Impl;,
        Lcom/xunlei/download/Downloads$Impl$RequestHeaders;
    }
.end annotation


# static fields
.field private static final a:Ljava/lang/String; = "notificationpackage=? AND notificationclass=?"


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xe6

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static final native removeAllDownloadsByPackage(Landroid/content/Context;Landroid/net/Uri;Ljava/lang/String;Ljava/lang/String;)V
.end method

.method public static final native removeAllDownloadsByPackage(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V
.end method
