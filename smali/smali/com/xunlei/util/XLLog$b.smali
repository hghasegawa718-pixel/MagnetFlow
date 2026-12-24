.class public final enum Lcom/xunlei/util/XLLog$b;
.super Ljava/lang/Enum;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/util/XLLog;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "b"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/util/XLLog$b;",
        ">;"
    }
.end annotation


# static fields
.field public static final enum a:Lcom/xunlei/util/XLLog$b;

.field public static final enum b:Lcom/xunlei/util/XLLog$b;

.field public static final enum c:Lcom/xunlei/util/XLLog$b;

.field public static final enum d:Lcom/xunlei/util/XLLog$b;

.field public static final enum e:Lcom/xunlei/util/XLLog$b;

.field private static final g:[Lcom/xunlei/util/XLLog$b;


# instance fields
.field private f:I


# direct methods
.method static constructor <clinit>()V
    .locals 12

    const/16 v0, 0x5c

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/util/XLLog$b;

    const-string v1, "LOG_LEVEL_DEBUG"

    const/4 v2, 0x0

    const/4 v3, 0x1

    invoke-direct {v0, v1, v2, v3}, Lcom/xunlei/util/XLLog$b;-><init>(Ljava/lang/String;II)V

    sput-object v0, Lcom/xunlei/util/XLLog$b;->a:Lcom/xunlei/util/XLLog$b;

    new-instance v1, Lcom/xunlei/util/XLLog$b;

    const-string v4, "LOG_LEVEL_INFO"

    const/4 v5, 0x2

    invoke-direct {v1, v4, v3, v5}, Lcom/xunlei/util/XLLog$b;-><init>(Ljava/lang/String;II)V

    sput-object v1, Lcom/xunlei/util/XLLog$b;->b:Lcom/xunlei/util/XLLog$b;

    new-instance v4, Lcom/xunlei/util/XLLog$b;

    const-string v6, "LOG_LEVEL_WARN"

    const/4 v7, 0x3

    invoke-direct {v4, v6, v5, v7}, Lcom/xunlei/util/XLLog$b;-><init>(Ljava/lang/String;II)V

    sput-object v4, Lcom/xunlei/util/XLLog$b;->c:Lcom/xunlei/util/XLLog$b;

    new-instance v6, Lcom/xunlei/util/XLLog$b;

    const-string v8, "LOG_LEVEL_ERROR"

    const/4 v9, 0x4

    invoke-direct {v6, v8, v7, v9}, Lcom/xunlei/util/XLLog$b;-><init>(Ljava/lang/String;II)V

    sput-object v6, Lcom/xunlei/util/XLLog$b;->d:Lcom/xunlei/util/XLLog$b;

    new-instance v8, Lcom/xunlei/util/XLLog$b;

    const-string v10, "LOG_LEVEL_OFF"

    const/4 v11, 0x5

    invoke-direct {v8, v10, v9, v11}, Lcom/xunlei/util/XLLog$b;-><init>(Ljava/lang/String;II)V

    sput-object v8, Lcom/xunlei/util/XLLog$b;->e:Lcom/xunlei/util/XLLog$b;

    new-array v10, v11, [Lcom/xunlei/util/XLLog$b;

    aput-object v0, v10, v2

    aput-object v1, v10, v3

    aput-object v4, v10, v5

    aput-object v6, v10, v7

    aput-object v8, v10, v9

    sput-object v10, Lcom/xunlei/util/XLLog$b;->g:[Lcom/xunlei/util/XLLog$b;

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

    iput p3, p0, Lcom/xunlei/util/XLLog$b;->f:I

    return-void
.end method

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/util/XLLog$b;
.end method

.method public static native values()[Lcom/xunlei/util/XLLog$b;
.end method


# virtual methods
.method public final native a()I
.end method

.method public final native a(Z)Ljava/lang/String;
.end method

.method public final native a(Ljava/lang/String;)V
.end method

.method public final native toString()Ljava/lang/String;
.end method
