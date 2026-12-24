.class Lcom/xunlei/download/proguard/l$a;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/l;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x8
    name = "a"
.end annotation


# static fields
.field public static final a:I = 0x0

.field public static final b:I = 0x1

.field public static final c:I = 0x2

.field public static final d:I = 0x3

.field public static final e:I = 0x4

.field public static final f:I = 0x5

.field public static final g:I = 0x6

.field public static final h:I = 0x7

.field public static final i:I = 0x8

.field public static final j:I = 0x9


# instance fields
.field private final k:Ljava/lang/String;

.field private final l:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private m:I

.field private n:I

.field private final o:[C


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x1b

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>(Ljava/lang/String;Ljava/util/Set;)V
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/String;",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    iput v0, p0, Lcom/xunlei/download/proguard/l$a;->m:I

    iput v0, p0, Lcom/xunlei/download/proguard/l$a;->n:I

    iput-object p1, p0, Lcom/xunlei/download/proguard/l$a;->k:Ljava/lang/String;

    iput-object p2, p0, Lcom/xunlei/download/proguard/l$a;->l:Ljava/util/Set;

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2

    new-array v1, p2, [C

    iput-object v1, p0, Lcom/xunlei/download/proguard/l$a;->o:[C

    invoke-virtual {p1, v0, p2, v1, v0}, Ljava/lang/String;->getChars(II[CI)V

    invoke-virtual {p0}, Lcom/xunlei/download/proguard/l$a;->b()V

    return-void
.end method

.method private static final native a(C)Z
.end method

.method private static final native b(C)Z
.end method


# virtual methods
.method public native a()I
.end method

.method public native b()V
.end method
