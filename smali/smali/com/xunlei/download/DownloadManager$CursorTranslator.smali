.class public Lcom/xunlei/download/DownloadManager$CursorTranslator;
.super Landroid/database/CursorWrapper;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/DownloadManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "CursorTranslator"
.end annotation


# instance fields
.field private a:Landroid/net/Uri;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x91

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Landroid/database/Cursor;Landroid/net/Uri;)V
    .locals 0

    invoke-direct {p0, p1}, Landroid/database/CursorWrapper;-><init>(Landroid/database/Cursor;)V

    iput-object p2, p0, Lcom/xunlei/download/DownloadManager$CursorTranslator;->a:Landroid/net/Uri;

    return-void
.end method

.method private native a()Ljava/lang/String;
.end method


# virtual methods
.method public native getInt(I)I
.end method

.method public native getLong(I)J
.end method

.method public native getString(I)Ljava/lang/String;
.end method
