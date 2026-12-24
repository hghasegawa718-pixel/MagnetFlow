.class public final enum Lcom/xunlei/download/proguard/d$b;
.super Ljava/lang/Enum;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/d;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "b"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/download/proguard/d$b;",
        ">;"
    }
.end annotation


# static fields
.field public static final enum a:Lcom/xunlei/download/proguard/d$b;

.field public static final enum b:Lcom/xunlei/download/proguard/d$b;

.field public static final enum c:Lcom/xunlei/download/proguard/d$b;

.field public static final enum d:Lcom/xunlei/download/proguard/d$b;

.field public static final enum e:Lcom/xunlei/download/proguard/d$b;

.field public static final enum f:Lcom/xunlei/download/proguard/d$b;

.field public static final enum g:Lcom/xunlei/download/proguard/d$b;

.field private static final h:[Lcom/xunlei/download/proguard/d$b;


# direct methods
.method static constructor <clinit>()V
    .locals 15

    const/16 v0, 0x21

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    new-instance v0, Lcom/xunlei/download/proguard/d$b;

    const-string v1, "OK"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/xunlei/download/proguard/d$b;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/download/proguard/d$b;->a:Lcom/xunlei/download/proguard/d$b;

    new-instance v1, Lcom/xunlei/download/proguard/d$b;

    const-string v3, "NO_CONNECTION"

    const/4 v4, 0x1

    invoke-direct {v1, v3, v4}, Lcom/xunlei/download/proguard/d$b;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/download/proguard/d$b;->b:Lcom/xunlei/download/proguard/d$b;

    new-instance v3, Lcom/xunlei/download/proguard/d$b;

    const-string v5, "UNUSABLE_DUE_TO_SIZE"

    const/4 v6, 0x2

    invoke-direct {v3, v5, v6}, Lcom/xunlei/download/proguard/d$b;-><init>(Ljava/lang/String;I)V

    sput-object v3, Lcom/xunlei/download/proguard/d$b;->c:Lcom/xunlei/download/proguard/d$b;

    new-instance v5, Lcom/xunlei/download/proguard/d$b;

    const-string v7, "RECOMMENDED_UNUSABLE_DUE_TO_SIZE"

    const/4 v8, 0x3

    invoke-direct {v5, v7, v8}, Lcom/xunlei/download/proguard/d$b;-><init>(Ljava/lang/String;I)V

    sput-object v5, Lcom/xunlei/download/proguard/d$b;->d:Lcom/xunlei/download/proguard/d$b;

    new-instance v7, Lcom/xunlei/download/proguard/d$b;

    const-string v9, "CANNOT_USE_ROAMING"

    const/4 v10, 0x4

    invoke-direct {v7, v9, v10}, Lcom/xunlei/download/proguard/d$b;-><init>(Ljava/lang/String;I)V

    sput-object v7, Lcom/xunlei/download/proguard/d$b;->e:Lcom/xunlei/download/proguard/d$b;

    new-instance v9, Lcom/xunlei/download/proguard/d$b;

    const-string v11, "TYPE_DISALLOWED_BY_REQUESTOR"

    const/4 v12, 0x5

    invoke-direct {v9, v11, v12}, Lcom/xunlei/download/proguard/d$b;-><init>(Ljava/lang/String;I)V

    sput-object v9, Lcom/xunlei/download/proguard/d$b;->f:Lcom/xunlei/download/proguard/d$b;

    new-instance v11, Lcom/xunlei/download/proguard/d$b;

    const-string v13, "BLOCKED"

    const/4 v14, 0x6

    invoke-direct {v11, v13, v14}, Lcom/xunlei/download/proguard/d$b;-><init>(Ljava/lang/String;I)V

    sput-object v11, Lcom/xunlei/download/proguard/d$b;->g:Lcom/xunlei/download/proguard/d$b;

    const/4 v13, 0x7

    new-array v13, v13, [Lcom/xunlei/download/proguard/d$b;

    aput-object v0, v13, v2

    aput-object v1, v13, v4

    aput-object v3, v13, v6

    aput-object v5, v13, v8

    aput-object v7, v13, v10

    aput-object v9, v13, v12

    aput-object v11, v13, v14

    sput-object v13, Lcom/xunlei/download/proguard/d$b;->h:[Lcom/xunlei/download/proguard/d$b;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/download/proguard/d$b;
.end method

.method public static native values()[Lcom/xunlei/download/proguard/d$b;
.end method
