.class Lcom/coretools/magnet/ui/MainActivity$5;
.super Ljava/lang/Object;
.source "MainActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/ui/MainActivity;->start()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/ui/MainActivity;

.field final synthetic val$magnet:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 193
    iput-object p1, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    iput-object p2, p0, Lcom/coretools/magnet/ui/MainActivity$5;->val$magnet:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 9

    # 探测阶段也算「下载中」，否则用户点开这个 tab 只看到空白
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$5;->val$magnet:Ljava/lang/String;

    invoke-static {v0}, Lcom/coretools/magnet/LiveTask;->start(Ljava/lang/String;)V

    .line 196
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v0}, Lcom/coretools/magnet/ui/MainActivity;->access$800(Lcom/coretools/magnet/ui/MainActivity;)Lcom/coretools/magnet/engine/MagnetRouter;

    move-result-object v0

    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$5;->val$magnet:Ljava/lang/String;

    invoke-virtual {v0, v1}, Lcom/coretools/magnet/engine/MagnetRouter;->probeAll(Ljava/lang/String;)Ljava/util/List;

    move-result-object v0

    .line 198
    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :goto_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/coretools/magnet/model/LineProbe;

    .line 199
    iget-object v3, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    sget-object v4, Ljava/util/Locale;->US:Ljava/util/Locale;

    const-string v5, "  [%s] %s  %s"

    const/4 v6, 0x3

    new-array v6, v6, [Ljava/lang/Object;

    iget-object v7, v2, Lcom/coretools/magnet/model/LineProbe;->line:Ljava/lang/String;

    const/4 v8, 0x0

    aput-object v7, v6, v8

    iget-boolean v7, v2, Lcom/coretools/magnet/model/LineProbe;->hit:Z

    if-eqz v7, :cond_0

    const-string v7, "\u2713\u547d\u4e2d"

    goto :goto_1

    :cond_0
    const-string v7, "\u2717"

    :goto_1
    const/4 v8, 0x1

    aput-object v7, v6, v8

    iget-object v2, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    const/4 v7, 0x2

    aput-object v2, v6, v7

    invoke-static {v4, v5, v6}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    invoke-static {v3, v2}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    goto :goto_0

    .line 202
    :cond_1
    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :cond_2
    :goto_2
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_4

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/coretools/magnet/model/LineProbe;

    .line 203
    iget-object v3, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    if-eqz v3, :cond_2

    iget-object v3, v2, Lcom/coretools/magnet/model/LineProbe;->detail:Ljava/lang/String;

    const-string v4, "\u6c60\u5185\u6240\u6709\u8d26\u53f7\u5931\u6548"

    invoke-virtual {v3, v4}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v3

    if-eqz v3, :cond_2

    iget-object v3, v2, Lcom/coretools/magnet/model/LineProbe;->line:Ljava/lang/String;

    const-string v4, "terabox"

    .line 204
    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_3

    iget-object v3, v2, Lcom/coretools/magnet/model/LineProbe;->line:Ljava/lang/String;

    const-string v4, "torbox"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_3

    iget-object v3, v2, Lcom/coretools/magnet/model/LineProbe;->line:Ljava/lang/String;

    const-string v4, "seedr"

    .line 205
    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_3

    iget-object v3, v2, Lcom/coretools/magnet/model/LineProbe;->line:Ljava/lang/String;

    const-string v4, "pikpak"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_2

    .line 206
    :cond_3
    iget-object v3, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    iget-object v2, v2, Lcom/coretools/magnet/model/LineProbe;->line:Ljava/lang/String;

    invoke-static {v3, v2}, Lcom/coretools/magnet/ui/MainActivity;->access$900(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    goto :goto_2

    .line 209
    :cond_4
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-static {v1}, Lcom/coretools/magnet/ui/MainActivity;->access$800(Lcom/coretools/magnet/ui/MainActivity;)Lcom/coretools/magnet/engine/MagnetRouter;

    move-result-object v1

    # 换成新选路器：死种 → 容量 → 违规 → 最快（并行测速）
    # 内部异常会自己回退到 MagnetRouter.pickBest，所以这里不需要额外兜底
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    iget-object v2, p0, Lcom/coretools/magnet/ui/MainActivity$5;->val$magnet:Ljava/lang/String;

    invoke-static {v0, v1, v2}, Lcom/coretools/magnet/RouteSelector2;->pick(Ljava/util/List;Landroid/content/Context;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/coretools/magnet/model/LineProbe;

    if-nez v0, :cond_5

    .line 211
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v1, "\u2717 \u65e0\u7ebf\u8def\u547d\u4e2d\uff08\u53ef\u5c1d\u8bd5\u6362\u4ee3\u7406 / \u70ed\u95e8\u79cd\u5b50 / \u52a0\u8d26\u53f7\u6c60\uff09"

    invoke-static {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    .line 212
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v1, "\u65e0\u7ebf\u8def\u547d\u4e2d"

    invoke-static {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->access$1000(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    return-void

    .line 215
    :cond_5
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "\u2192 \u9009\u8def: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v3, v0, Lcom/coretools/magnet/model/LineProbe;->line:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, "  size="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-wide v3, v0, Lcom/coretools/magnet/model/LineProbe;->size:J

    invoke-static {v3, v4}, Lcom/coretools/magnet/ui/MainActivity;->access$1100(J)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    .line 217
    new-instance v1, Landroid/content/Intent;

    iget-object v2, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-class v3, Lcom/coretools/magnet/ui/DownloadService;

    invoke-direct {v1, v2, v3}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v2, "com.coretools.magnet.action.START_DOWNLOAD"

    .line 218
    invoke-virtual {v1, v2}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    const-string v2, "magnet"

    .line 219
    iget-object v3, p0, Lcom/coretools/magnet/ui/MainActivity$5;->val$magnet:Ljava/lang/String;

    invoke-virtual {v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v2, "line"

    .line 220
    iget-object v3, v0, Lcom/coretools/magnet/model/LineProbe;->line:Ljava/lang/String;

    # 记录真实起始线路：noteFailure / RetryPlan 归因要用
    invoke-static {v3}, Lcom/coretools/magnet/RetryPlan;->setCurrent(Ljava/lang/String;)V

    invoke-virtual {v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    # 候选线路顺序，服务端换线时用（必须按 magnet 取，传 line 会取不到）
    const-string v2, "lines"

    iget-object v3, p0, Lcom/coretools/magnet/ui/MainActivity$5;->val$magnet:Ljava/lang/String;

    invoke-static {v3}, Lcom/coretools/magnet/RouteSelector2;->fullCsvOf(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v1, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v2, "name"

    .line 221
    iget-object v0, v0, Lcom/coretools/magnet/model/LineProbe;->name:Ljava/lang/String;

    invoke-virtual {v1, v2, v0}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 222
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v2, 0x1a

    if-lt v0, v2, :cond_6

    .line 223
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-virtual {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;

    goto :goto_3

    .line 225
    :cond_6
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    invoke-virtual {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;

    .line 227
    :goto_3
    # 换线看门狗：读 RetryPlan.lastFailAt（由 DownloadService.notifyFailure 写入）
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    iget-object v2, p0, Lcom/coretools/magnet/ui/MainActivity$5;->val$magnet:Ljava/lang/String;

    const/4 v3, 0x0

    invoke-static {v0, v2, v3}, Lcom/coretools/magnet/RetryWatch;->start(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V

    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v1, "\u2192 \u5df2\u4ea4\u7ed9\u524d\u53f0\u670d\u52a1\u4e0b\u8f7d\uff08\u89c1\u901a\u77e5\uff0c\u9501\u5c4f/\u5207\u540e\u53f0\u4fdd\u6d3b\uff09"

    invoke-static {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    .line 228
    iget-object v0, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    const-string v1, "\u540e\u53f0\u4e0b\u8f7d\u4e2d"

    invoke-static {v0, v1}, Lcom/coretools/magnet/ui/MainActivity;->access$1000(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-void

    :catchall_0
    move-exception v0

    .line 231
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "\u5f02\u5e38: "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, " "

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Lcom/coretools/magnet/ui/MainActivity;->access$400(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    .line 232
    iget-object v1, p0, Lcom/coretools/magnet/ui/MainActivity$5;->this$0:Lcom/coretools/magnet/ui/MainActivity;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Lcom/coretools/magnet/ui/MainActivity;->access$1000(Lcom/coretools/magnet/ui/MainActivity;Ljava/lang/String;)V

    return-void
.end method
