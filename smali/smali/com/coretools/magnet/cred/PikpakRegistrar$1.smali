.class Lcom/coretools/magnet/cred/PikpakRegistrar$1;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"

# interfaces
.implements Ljava/util/Comparator;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;->nmsKeep(Ljava/util/List;)Ljava/util/List;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Ljava/util/Comparator<",
        "Lcom/coretools/magnet/cred/PikpakRegistrar$Box;",
        ">;"
    }
.end annotation


# direct methods
.method constructor <init>()V
    .locals 0

    .line 783
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public compare(Lcom/coretools/magnet/cred/PikpakRegistrar$Box;Lcom/coretools/magnet/cred/PikpakRegistrar$Box;)I
    .locals 0

    .line 786
    iget p2, p2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->conf:F

    iget p1, p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->conf:F

    invoke-static {p2, p1}, Ljava/lang/Float;->compare(FF)I

    move-result p1

    return p1
.end method

.method public bridge synthetic compare(Ljava/lang/Object;Ljava/lang/Object;)I
    .locals 0

    .line 783
    check-cast p1, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;

    check-cast p2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;

    invoke-virtual {p0, p1, p2}, Lcom/coretools/magnet/cred/PikpakRegistrar$1;->compare(Lcom/coretools/magnet/cred/PikpakRegistrar$Box;Lcom/coretools/magnet/cred/PikpakRegistrar$Box;)I

    move-result p1

    return p1
.end method
