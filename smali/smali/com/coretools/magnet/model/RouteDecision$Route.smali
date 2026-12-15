.class public final enum Lcom/coretools/magnet/model/RouteDecision$Route;
.super Ljava/lang/Enum;
.source "RouteDecision.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/model/RouteDecision;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Route"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/coretools/magnet/model/RouteDecision$Route;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lcom/coretools/magnet/model/RouteDecision$Route;

.field public static final enum METADATA_ONLY:Lcom/coretools/magnet/model/RouteDecision$Route;

.field public static final enum NONE:Lcom/coretools/magnet/model/RouteDecision$Route;

.field public static final enum P2SP:Lcom/coretools/magnet/model/RouteDecision$Route;

.field public static final enum WEBSEED:Lcom/coretools/magnet/model/RouteDecision$Route;


# direct methods
.method private static synthetic $values()[Lcom/coretools/magnet/model/RouteDecision$Route;
    .locals 5

    .line 9
    sget-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->WEBSEED:Lcom/coretools/magnet/model/RouteDecision$Route;

    sget-object v1, Lcom/coretools/magnet/model/RouteDecision$Route;->P2SP:Lcom/coretools/magnet/model/RouteDecision$Route;

    sget-object v2, Lcom/coretools/magnet/model/RouteDecision$Route;->METADATA_ONLY:Lcom/coretools/magnet/model/RouteDecision$Route;

    sget-object v3, Lcom/coretools/magnet/model/RouteDecision$Route;->NONE:Lcom/coretools/magnet/model/RouteDecision$Route;

    filled-new-array {v0, v1, v2, v3}, [Lcom/coretools/magnet/model/RouteDecision$Route;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .locals 3

    .line 10
    new-instance v0, Lcom/coretools/magnet/model/RouteDecision$Route;

    const-string v1, "WEBSEED"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/coretools/magnet/model/RouteDecision$Route;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->WEBSEED:Lcom/coretools/magnet/model/RouteDecision$Route;

    .line 11
    new-instance v0, Lcom/coretools/magnet/model/RouteDecision$Route;

    const-string v1, "P2SP"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lcom/coretools/magnet/model/RouteDecision$Route;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->P2SP:Lcom/coretools/magnet/model/RouteDecision$Route;

    .line 13
    new-instance v0, Lcom/coretools/magnet/model/RouteDecision$Route;

    const-string v1, "METADATA_ONLY"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lcom/coretools/magnet/model/RouteDecision$Route;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->METADATA_ONLY:Lcom/coretools/magnet/model/RouteDecision$Route;

    .line 14
    new-instance v0, Lcom/coretools/magnet/model/RouteDecision$Route;

    const-string v1, "NONE"

    const/4 v2, 0x3

    invoke-direct {v0, v1, v2}, Lcom/coretools/magnet/model/RouteDecision$Route;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->NONE:Lcom/coretools/magnet/model/RouteDecision$Route;

    .line 9
    invoke-static {}, Lcom/coretools/magnet/model/RouteDecision$Route;->$values()[Lcom/coretools/magnet/model/RouteDecision$Route;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->$VALUES:[Lcom/coretools/magnet/model/RouteDecision$Route;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 9
    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static valueOf(Ljava/lang/String;)Lcom/coretools/magnet/model/RouteDecision$Route;
    .locals 1

    .line 9
    const-class v0, Lcom/coretools/magnet/model/RouteDecision$Route;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lcom/coretools/magnet/model/RouteDecision$Route;

    return-object p0
.end method

.method public static values()[Lcom/coretools/magnet/model/RouteDecision$Route;
    .locals 1

    .line 9
    sget-object v0, Lcom/coretools/magnet/model/RouteDecision$Route;->$VALUES:[Lcom/coretools/magnet/model/RouteDecision$Route;

    invoke-virtual {v0}, [Lcom/coretools/magnet/model/RouteDecision$Route;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lcom/coretools/magnet/model/RouteDecision$Route;

    return-object v0
.end method
