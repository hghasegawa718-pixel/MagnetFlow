.class Lcom/coretools/magnet/cred/PikpakRegistrar$2;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"

# interfaces
.implements Ljava/util/Comparator;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;->matchIcons(Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;Landroid/graphics/Bitmap;Ljava/util/List;[Landroid/graphics/Bitmap;)[Lcom/coretools/magnet/cred/PikpakRegistrar$Pos;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Ljava/util/Comparator<",
        "Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;",
        ">;"
    }
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/cred/PikpakRegistrar;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/cred/PikpakRegistrar;)V
    .locals 0

    .line 874
    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$2;->this$0:Lcom/coretools/magnet/cred/PikpakRegistrar;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public compare(Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;)I
    .locals 0

    .line 877
    iget p2, p2, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->score:F

    iget p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;->score:F

    invoke-static {p2, p1}, Ljava/lang/Float;->compare(FF)I

    move-result p1

    return p1
.end method

.method public bridge synthetic compare(Ljava/lang/Object;Ljava/lang/Object;)I
    .locals 0

    .line 874
    check-cast p1, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;

    check-cast p2, Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;

    invoke-virtual {p0, p1, p2}, Lcom/coretools/magnet/cred/PikpakRegistrar$2;->compare(Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;Lcom/coretools/magnet/cred/PikpakRegistrar$ScoreEntry;)I

    move-result p1

    return p1
.end method
