.class public final Lcom/xunlei/download/proguard/aj;
.super Ljava/lang/Object;


# static fields
.field public static final a:I = 0x133

.field public static final b:I = 0x134

.field public static final c:I = 0x64


# instance fields
.field public final d:Lcom/xunlei/download/proguard/ag;

.field public final e:I

.field public final f:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x124

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Lcom/xunlei/download/proguard/ag;ILjava/lang/String;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/xunlei/download/proguard/aj;->d:Lcom/xunlei/download/proguard/ag;

    iput p2, p0, Lcom/xunlei/download/proguard/aj;->e:I

    iput-object p3, p0, Lcom/xunlei/download/proguard/aj;->f:Ljava/lang/String;

    return-void
.end method

.method public static native a(Ljava/lang/String;)Lcom/xunlei/download/proguard/aj;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation
.end method


# virtual methods
.method public final native toString()Ljava/lang/String;
.end method
