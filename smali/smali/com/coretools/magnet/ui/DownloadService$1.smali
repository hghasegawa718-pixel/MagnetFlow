.class Lcom/coretools/magnet/ui/DownloadService$1;
.super Ljava/lang/Object;
.source "DownloadService.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/ui/DownloadService;->startDownload(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/ui/DownloadService;

.field final synthetic val$line:Ljava/lang/String;

.field final synthetic val$magnet:Ljava/lang/String;

.field final synthetic val$name:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 109
    iput-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    iput-object p2, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$magnet:Ljava/lang/String;

    iput-object p3, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$line:Ljava/lang/String;

    iput-object p4, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$name:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 12

    # 新任务先清掉上一轮残留的取消/暂停标志（否则取消一次后就再也下不动）
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->resetForNewTask()V

    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;
    iget-object v1, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$magnet:Ljava/lang/String;
    iget-object v2, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$name:Ljava/lang/String;
    invoke-static {v0, v1, v2}, Lcom/coretools/magnet/RetryWatch;->start(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V

    # 记住本线程属于哪一代
    invoke-static {}, Lcom/coretools/magnet/RetryPlan;->attemptId()I

    move-result v10

    const/4 v0, 0x1

    const/4 v1, 0x0

    .line 112
    # 取失败基线（doDownload 之前），只有之后出现新失败才换线
    invoke-static {}, Lcom/coretools/magnet/RetryPlan;->failStamp()J

    move-result-wide v8

    :try_start_0
    iget-object v2, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    iget-object v3, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$magnet:Ljava/lang/String;

    iget-object v4, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$line:Ljava/lang/String;

    iget-object v5, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$name:Ljava/lang/String;

    invoke-static {v4}, Lcom/coretools/magnet/RetryPlan;->setCurrent(Ljava/lang/String;)V

    invoke-static {v4}, Lcom/coretools/magnet/RetryPlan;->logInitialLine(Ljava/lang/String;)V
    invoke-static {v2, v3, v4, v5}, Lcom/coretools/magnet/ui/DownloadService;->access$000(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    # 换线：doDownload 已返回，看 RetryPlan 有没有下一条；同一线程串行，无并发
    # v6=String / v7=boolean 类型明确，不会像 doDownload 里那样触发 VerifyError
    # 取消不是失败：不检查的话 failedSince 会把取消算成失败，直接换线下回来
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->cancelled()Z

    move-result v7

    if-nez v7, :no_pending

    invoke-static {v8, v9}, Lcom/coretools/magnet/RetryPlan;->failedSince(J)Z

    move-result v7

    if-eqz v7, :no_switch

    # 先确认自己还是当前代：旧线程不许再开下一条（否则 switch 后 stale 检查太晚）
    invoke-static {}, Lcom/coretools/magnet/RetryPlan;->attemptId()I

    move-result v7

    if-ne v10, v7, :no_switch

    invoke-static {v4}, Lcom/coretools/magnet/RetryPlan;->next(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-static {v6}, Lcom/coretools/magnet/RetryPlan;->isEmpty(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :switch_ok

    # 服务自己走到头了：直接发终态（不能等看门狗，它可能还在 sleep）
    iget-object v6, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    iget-object v7, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$magnet:Ljava/lang/String;

    invoke-static {v6, v7}, Lcom/coretools/magnet/RetryPlan;->noteExhausted(Landroid/content/Context;Ljava/lang/String;)V

    goto :no_switch

    :switch_ok

    # 告诉看门狗"服务已经换到 v6 这条线了"，否则它的 running/idx/lineStart 都停在首线
    invoke-static {v6}, Lcom/coretools/magnet/RetryPlan;->setCurrent(Ljava/lang/String;)V

    iget-object v2, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    iget-object v3, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$magnet:Ljava/lang/String;

    iget-object v5, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$name:Ljava/lang/String;

    invoke-static {v6}, Lcom/coretools/magnet/RetryPlan;->logInitialLine(Ljava/lang/String;)V
    invoke-static {v2, v3, v6, v5}, Lcom/coretools/magnet/ui/DownloadService;->access$000(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    # 注意：这里不能再重取基线——第二次换线失败会被抹成"无失败"，
    # 导致 stopForeground(true) 把"下载失败"通知也清掉（红队审计指出）
    :no_switch
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->cancelled()Z
    move-result v7
    if-nez v7, :no_pending
    invoke-static {}, Lcom/coretools/magnet/RetryPlan;->attemptId()I
    move-result v7
    if-ne v10, v7, :no_pending
    # 这一轮结束后，如果 onStartCommand 排了新的线路（running 期间被挡下的换线），接着跑
    iget-object v6, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$magnet:Ljava/lang/String;

    invoke-static {v6}, Lcom/coretools/magnet/RetryPlan;->takePendingFor(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-static {v6}, Lcom/coretools/magnet/RetryPlan;->isEmpty(Ljava/lang/String;)Z

    move-result v7

    if-nez v7, :no_pending

    iget-object v2, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    iget-object v3, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$magnet:Ljava/lang/String;

    iget-object v5, p0, Lcom/coretools/magnet/ui/DownloadService$1;->val$name:Ljava/lang/String;

    invoke-static {v6}, Lcom/coretools/magnet/RetryPlan;->setCurrent(Ljava/lang/String;)V

    invoke-static {v6}, Lcom/coretools/magnet/RetryPlan;->logInitialLine(Ljava/lang/String;)V
    invoke-static {v2, v3, v6, v5}, Lcom/coretools/magnet/ui/DownloadService;->access$000(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    :no_pending
    # 代际检查：已经有更新的线程接手了 → 本线程作废，不许回滚 running/锁/通知，也不许 stopSelf
    invoke-static {}, Lcom/coretools/magnet/RetryPlan;->attemptId()I

    move-result v11

    if-eq v10, v11, :finish_current

    const-string v11, "stale thread, skip rollback"

    invoke-static {v11}, Lcom/coretools/magnet/RetryPlan;->logStale(Ljava/lang/String;)V

    return-void

    :finish_current
    .line 114
    iget-object v2, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-static {v2, v1}, Lcom/coretools/magnet/ui/DownloadService;->access$102(Lcom/coretools/magnet/ui/DownloadService;Z)Z

    .line 115
    iget-object v1, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-static {v1}, Lcom/coretools/magnet/ui/DownloadService;->access$200(Lcom/coretools/magnet/ui/DownloadService;)V

    .line 116
    # 失败时保留通知（stopForeground(false)），否则用户看到的是"成功"的假象
    invoke-static {v8, v9}, Lcom/coretools/magnet/RetryPlan;->failedSince(J)Z

    move-result v7

    if-eqz v7, :noti_clear

    # 有失败：保留通知（stopForeground(false)），让用户看到失败
    const/4 v0, 0x0

    goto :do_fore

    :noti_clear
    # 无失败：清掉通知
    const/4 v0, 0x1

    :do_fore
    iget-object v1, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-virtual {v1, v0}, Lcom/coretools/magnet/ui/DownloadService;->stopForeground(Z)V

    .line 117
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-virtual {v0}, Lcom/coretools/magnet/ui/DownloadService;->stopSelf()V

    return-void

    :catchall_0
    move-exception v2

    # 异常路径必须保留通知（v0 在 run 入口是 1，直接传会主动抹掉"下载失败"）
    const/4 v0, 0x0

    .line 114
    iget-object v3, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-static {v3, v1}, Lcom/coretools/magnet/ui/DownloadService;->access$102(Lcom/coretools/magnet/ui/DownloadService;Z)Z

    .line 115
    iget-object v1, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-static {v1}, Lcom/coretools/magnet/ui/DownloadService;->access$200(Lcom/coretools/magnet/ui/DownloadService;)V

    .line 116
    iget-object v1, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-virtual {v1, v0}, Lcom/coretools/magnet/ui/DownloadService;->stopForeground(Z)V

    .line 117
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService$1;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-virtual {v0}, Lcom/coretools/magnet/ui/DownloadService;->stopSelf()V

    .line 118
    throw v2
.end method
