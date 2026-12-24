.class public Lcom/xunlei/download/proguard/o;
.super Ljava/lang/Object;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xaa

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static native a(Landroid/content/Context;J)Landroid/content/Intent;
.end method

.method private static native a(Landroid/database/Cursor;Ljava/lang/String;)Ljava/lang/String;
.end method

.method public static native a(Landroid/content/Context;JI)Z
.end method

.method private static native b(Landroid/content/Context;J)Landroid/net/Uri;
.end method

.method private static native b(Landroid/database/Cursor;Ljava/lang/String;)Landroid/net/Uri;
.end method

.method private static native c(Landroid/database/Cursor;Ljava/lang/String;)Ljava/io/File;
.end method
