.class public final Lcom/xunlei/downloadlib/proguard/a;
.super Ljava/lang/Object;


# instance fields
.field final a:Ljava/lang/String;

.field final b:Ljava/lang/String;

.field final c:Lcom/xunlei/downloadlib/proguard/b;

.field final d:J

.field private final e:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0xcc

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;)V
    .locals 6

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    invoke-direct {p0, p1}, Lcom/xunlei/downloadlib/proguard/a;->a(Ljava/lang/String;)Ljava/util/Map;

    move-result-object p1

    const-string v0, "LOG_FILE_SIZE"

    const-string v1, "0"

    invoke-direct {p0, p1, v0, v1}, Lcom/xunlei/downloadlib/proguard/a;->a(Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v2

    const-wide/16 v4, 0x0

    cmp-long v0, v2, v4

    if-nez v0, :cond_0

    const-wide/32 v2, 0x1400000

    :cond_0
    iput-wide v2, p0, Lcom/xunlei/downloadlib/proguard/a;->d:J

    const-string v0, "LOG_LEVEL"

    const-string v2, ""

    invoke-direct {p0, p1, v0, v2}, Lcom/xunlei/downloadlib/proguard/a;->a(Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/xunlei/downloadlib/proguard/b;->a(Ljava/lang/String;)Lcom/xunlei/downloadlib/proguard/b;

    move-result-object v0

    iput-object v0, p0, Lcom/xunlei/downloadlib/proguard/a;->c:Lcom/xunlei/downloadlib/proguard/b;

    const-string v0, "LOG_FILE"

    invoke-direct {p0, p1, v0, v2}, Lcom/xunlei/downloadlib/proguard/a;->a(Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/xunlei/downloadlib/proguard/a;->b:Ljava/lang/String;

    const-string v3, "LOG_DIR"

    invoke-direct {p0, p1, v3, v2}, Lcom/xunlei/downloadlib/proguard/a;->a(Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    iput-object v2, p0, Lcom/xunlei/downloadlib/proguard/a;->a:Ljava/lang/String;

    invoke-static {v0}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v0

    if-nez v0, :cond_3

    invoke-static {v2}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_1

    goto :goto_1

    :cond_1
    const-string v0, "LOG_DESTINATION_TYPE"

    invoke-direct {p0, p1, v0, v1}, Lcom/xunlei/downloadlib/proguard/a;->a(Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p1

    if-lez p1, :cond_2

    iput p1, p0, Lcom/xunlei/downloadlib/proguard/a;->e:I

    return-void

    :cond_2
    const/4 p1, 0x3

    :goto_0
    iput p1, p0, Lcom/xunlei/downloadlib/proguard/a;->e:I

    return-void

    :cond_3
    :goto_1
    const/4 p1, 0x0

    goto :goto_0
.end method

.method private native a(Ljava/util/Map;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ")",
            "Ljava/lang/String;"
        }
    .end annotation
.end method

.method private native a(Ljava/lang/String;)Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            ")",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end method


# virtual methods
.method public final native canLogToFile()Z
.end method

.method public final native canLogToLogCat()Z
.end method
