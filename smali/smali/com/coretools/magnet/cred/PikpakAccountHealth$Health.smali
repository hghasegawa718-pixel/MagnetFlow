.class public final Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;
.super Ljava/lang/Object;
.source "PikpakAccountHealth.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakAccountHealth;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Health"
.end annotation


# instance fields
.field public error:Ljava/lang/String;

.field public errorCode:Ljava/lang/String;

.field public ok:Z

.field public quotaExpires:Ljava/lang/String;

.field public quotaKind:Ljava/lang/String;

.field public quotaLimit:J

.field public quotaUsage:J

.field public quotaUsageInTrash:J

.field public quotaUsageTorrent:J

.field public vipExpire:Ljava/lang/String;

.field public vipExpireDays:I

.field public vipIsVip:I

.field public vipIsYear:I

.field public vipLevel:I

.field public vipUserId:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 56
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public freeBytes()J
    .locals 4

    .line 79
    iget-wide v0, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->quotaLimit:J

    iget-wide v2, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->quotaUsage:J

    sub-long/2addr v0, v2

    const-wide/16 v2, 0x0

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v0

    return-wide v0
.end method

.method public freeGb()D
    .locals 4

    .line 84
    invoke-virtual {p0}, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->freeBytes()J

    move-result-wide v0

    long-to-double v0, v0

    const-wide/high16 v2, 0x41d0000000000000L    # 1.073741824E9

    div-double/2addr v0, v2

    return-wide v0
.end method

.method public isVip()Z
    .locals 2

    .line 89
    iget v0, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->vipIsVip:I

    const/4 v1, 0x1

    if-ne v0, v1, :cond_0

    iget v0, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->vipExpireDays:I

    if-lez v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    :goto_0
    return v1
.end method

.method public toString()Ljava/lang/String;
    .locals 3

    .line 94
    iget-boolean v0, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->ok:Z

    if-nez v0, :cond_0

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "Health{FAIL "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->errorCode:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, " "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->error:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "}"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0

    :cond_0
    const/4 v0, 0x7

    new-array v0, v0, [Ljava/lang/Object;

    .line 95
    iget-wide v1, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->quotaUsage:J

    .line 97
    invoke-static {v1, v2}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v1

    const/4 v2, 0x0

    aput-object v1, v0, v2

    iget-wide v1, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->quotaLimit:J

    invoke-static {v1, v2}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v1

    const/4 v2, 0x1

    aput-object v1, v0, v2

    invoke-virtual {p0}, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->freeGb()D

    move-result-wide v1

    invoke-static {v1, v2}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object v1

    const/4 v2, 0x2

    aput-object v1, v0, v2

    .line 98
    invoke-virtual {p0}, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->isVip()Z

    move-result v1

    if-eqz v1, :cond_1

    const-string v1, "YES"

    goto :goto_0

    :cond_1
    const-string v1, "NO"

    :goto_0
    const/4 v2, 0x3

    aput-object v1, v0, v2

    iget v1, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->vipLevel:I

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    const/4 v2, 0x4

    aput-object v1, v0, v2

    iget v1, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->vipExpireDays:I

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    const/4 v2, 0x5

    aput-object v1, v0, v2

    const/4 v1, 0x6

    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakAccountHealth$Health;->quotaKind:Ljava/lang/String;

    aput-object v2, v0, v1

    const-string v1, "Health{quota=%d/%d (free %.2f GB), vip=%s(level=%d, %d days), kind=%s}"

    .line 95
    invoke-static {v1, v0}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
