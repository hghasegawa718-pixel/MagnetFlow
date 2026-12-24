.class public final enum Lcom/xunlei/downloadlib/proguard/b;
.super Ljava/lang/Enum;


# annotations
.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/downloadlib/proguard/b;",
        ">;"
    }
.end annotation


# static fields
.field public static final enum a:Lcom/xunlei/downloadlib/proguard/b;

.field public static final enum b:Lcom/xunlei/downloadlib/proguard/b;

.field public static final enum c:Lcom/xunlei/downloadlib/proguard/b;

.field public static final enum d:Lcom/xunlei/downloadlib/proguard/b;

.field public static final enum e:Lcom/xunlei/downloadlib/proguard/b;

.field private static final g:[Lcom/xunlei/downloadlib/proguard/b;


# instance fields
.field private final f:I


# direct methods
.method static constructor <clinit>()V
    .locals 13

    const/16 v0, 0xca

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/downloadlib/proguard/b;

    const-string v1, "LOG_LEVEL_VERBOSE"

    const/4 v2, 0x0

    const/4 v3, 0x2

    invoke-direct {v0, v1, v2, v3}, Lcom/xunlei/downloadlib/proguard/b;-><init>(Ljava/lang/String;II)V

    sput-object v0, Lcom/xunlei/downloadlib/proguard/b;->a:Lcom/xunlei/downloadlib/proguard/b;

    new-instance v1, Lcom/xunlei/downloadlib/proguard/b;

    const-string v4, "LOG_LEVEL_DEBUG"

    const/4 v5, 0x1

    const/4 v6, 0x3

    invoke-direct {v1, v4, v5, v6}, Lcom/xunlei/downloadlib/proguard/b;-><init>(Ljava/lang/String;II)V

    sput-object v1, Lcom/xunlei/downloadlib/proguard/b;->b:Lcom/xunlei/downloadlib/proguard/b;

    new-instance v4, Lcom/xunlei/downloadlib/proguard/b;

    const-string v7, "LOG_LEVEL_INFO"

    const/4 v8, 0x4

    invoke-direct {v4, v7, v3, v8}, Lcom/xunlei/downloadlib/proguard/b;-><init>(Ljava/lang/String;II)V

    sput-object v4, Lcom/xunlei/downloadlib/proguard/b;->c:Lcom/xunlei/downloadlib/proguard/b;

    new-instance v7, Lcom/xunlei/downloadlib/proguard/b;

    const-string v9, "LOG_LEVEL_WARN"

    const/4 v10, 0x5

    invoke-direct {v7, v9, v6, v10}, Lcom/xunlei/downloadlib/proguard/b;-><init>(Ljava/lang/String;II)V

    sput-object v7, Lcom/xunlei/downloadlib/proguard/b;->d:Lcom/xunlei/downloadlib/proguard/b;

    new-instance v9, Lcom/xunlei/downloadlib/proguard/b;

    const-string v11, "LOG_LEVEL_ERROR"

    const/4 v12, 0x6

    invoke-direct {v9, v11, v8, v12}, Lcom/xunlei/downloadlib/proguard/b;-><init>(Ljava/lang/String;II)V

    sput-object v9, Lcom/xunlei/downloadlib/proguard/b;->e:Lcom/xunlei/downloadlib/proguard/b;

    new-array v10, v10, [Lcom/xunlei/downloadlib/proguard/b;

    aput-object v0, v10, v2

    aput-object v1, v10, v5

    aput-object v4, v10, v3

    aput-object v7, v10, v6

    aput-object v9, v10, v8

    sput-object v10, Lcom/xunlei/downloadlib/proguard/b;->g:[Lcom/xunlei/downloadlib/proguard/b;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;II)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(I)V"
        }
    .end annotation

    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    iput p3, p0, Lcom/xunlei/downloadlib/proguard/b;->f:I

    return-void
.end method

.method static native a(Ljava/lang/String;)Lcom/xunlei/downloadlib/proguard/b;
.end method

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/proguard/b;
.end method

.method public static native values()[Lcom/xunlei/downloadlib/proguard/b;
.end method


# virtual methods
.method public final native getValue()I
.end method

.method public final native toString()Ljava/lang/String;
.end method

.method public final native toString(Z)Ljava/lang/String;
.end method
