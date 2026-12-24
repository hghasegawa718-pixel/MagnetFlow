.class public Lcom/xunlei/download/proguard/ak;
.super Ljava/lang/Object;


# static fields
.field public static final a:I = 0xa

.field public static final b:I = 0xb

.field public static final c:I = 0xc

.field public static final d:I = 0xe

.field public static final e:I = 0xf


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x123

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native a(I)Z
.end method
