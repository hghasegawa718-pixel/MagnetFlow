.class public Lcom/xunlei/download/proguard/w;
.super Ljava/lang/Object;


# static fields
.field private static a:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x6a

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native a(Landroid/content/Context;Ljava/lang/String;)Landroid/graphics/Bitmap;
.end method

.method public static native a(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native a(Landroid/database/Cursor;)V
.end method

.method public static native a(Ljava/io/Closeable;)V
.end method

.method public static native a(Landroid/content/Context;)Z
.end method

.method public static native a(Lcom/xunlei/download/DownloadManager$TaskTypeExt;)Z
.end method

.method public static native a(Ljava/lang/String;)Z
.end method

.method public static native b(Landroid/content/Context;Ljava/lang/String;)Ljava/lang/String;
.end method
