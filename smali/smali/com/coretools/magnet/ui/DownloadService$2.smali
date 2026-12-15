.class Lcom/coretools/magnet/ui/DownloadService$2;
.super Ljava/lang/Object;
.source "DownloadService.java"

# interfaces
.implements Lcom/coretools/magnet/engine/DownloadListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/coretools/magnet/ui/DownloadService;->doDownload(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/coretools/magnet/ui/DownloadService;

.field final synthetic val$lastNotify:[J

.field final synthetic val$line:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;[J)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 190
    iput-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    iput-object p2, p0, Lcom/coretools/magnet/ui/DownloadService$2;->val$line:Ljava/lang/String;

    iput-object p3, p0, Lcom/coretools/magnet/ui/DownloadService$2;->val$lastNotify:[J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onDone(Ljava/io/File;J)V
    .locals 4

    move-object v3, p1

    # 下载成功 → 把这条线本次实测吞吐写进 routestats（规则④）
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;
    iget-object v1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->val$line:Ljava/lang/String;
    invoke-static {v0, v1, p2, p3}, Lcom/coretools/magnet/RouteStats;->noteDone(Landroid/content/Context;Ljava/lang/String;J)V

    .line 210
    iget-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    new-instance v0, Ljava/lang/StringBuilder;

    const-string v1, "\u5b8c\u6210 "

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-static {p2, p3}, Lcom/coretools/magnet/ui/DownloadService;->access$600(J)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2}, Lcom/coretools/magnet/ui/DownloadService;->access$302(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;)Ljava/lang/String;

    .line 211
    iget-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    const/16 p2, 0x64

    invoke-static {p1, p2}, Lcom/coretools/magnet/ui/DownloadService;->access$402(Lcom/coretools/magnet/ui/DownloadService;I)I

    .line 212
    iget-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-static {p1}, Lcom/coretools/magnet/ui/DownloadService;->access$500(Lcom/coretools/magnet/ui/DownloadService;)V

    # 下载完成 → 搬到公开目录 + 写入 tasks.jsonl（下载页「已完成」）
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    iget-object v1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->val$line:Ljava/lang/String;

    invoke-static {v0, v1, v3}, Lcom/coretools/magnet/TaskStore;->addFile(Landroid/content/Context;Ljava/lang/String;Ljava/io/File;)V

    invoke-static {v0}, Lcom/coretools/magnet/TaskStore;->sweep(Landroid/content/Context;)V

    invoke-static {}, Lcom/coretools/magnet/LiveTask;->finish()V

    return-void
.end method

.method public onError(Ljava/lang/String;)V
    .locals 3

    const-string v0, "DlErr"
    invoke-static {v0, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 216
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    new-instance v1, Ljava/lang/StringBuilder;

    const-string v2, "\u5931\u8d25: "

    invoke-direct {v1, v2}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Lcom/coretools/magnet/ui/DownloadService;->access$302(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;)Ljava/lang/String;

    .line 217
    iget-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-static {p1}, Lcom/coretools/magnet/ui/DownloadService;->access$500(Lcom/coretools/magnet/ui/DownloadService;)V

    invoke-static {p1}, Lcom/coretools/magnet/TaskStore;->sweep(Landroid/content/Context;)V

    # 换线/超时都会走 onError，但任务还在继续（RetryWatch 会拉新线路）。
    # 这里不能收尾，否则卡片消失、running=false，界面看不到任何进度。
    const-string p1, "重试中"

    invoke-static {p1}, Lcom/coretools/magnet/LiveTask;->stage(Ljava/lang/String;)V

    return-void
.end method

.method public onProgress(JJD)V
    .locals 9

    # 所有线路的统一闸门：取消抛异常中断传输，暂停原地阻塞
    invoke-static {}, Lcom/coretools/magnet/LiveTask;->gate()V

    # 云端线路也要把进度喂给界面（LiveTask）
    const/4 v0, 0x0

    move-wide v1, p1

    move-wide v3, p3

    double-to-long v5, p5

    invoke-static/range {v0 .. v6}, Lcom/coretools/magnet/LiveTask;->progress(Ljava/lang/String;JJJ)V

    # 进度到 100% 就地收尾：engine.download 有时不返回，不能只靠 onDone
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    const-wide/16 v7, 0x0

    cmp-long v8, p1, v7

    if-lez v8, :p_not_done

    const-wide/16 v7, 0x0

    cmp-long v8, p3, v7

    if-lez v8, :p_not_done

    # 总量必须 >= 8MB 才允许走「进度到 100% 就地收尾」这条捷径
    # 云端 status=5 阶段会把 done 临时报成等于 total，小值一律不算完成
    const-wide/32 v7, 0x800000

    cmp-long v8, p3, v7

    if-gez v8, :p_not_done

    cmp-long v8, p1, p3

    if-gez v8, :p_not_done

    const-wide/16 v1, 0x0

    cmp-long v1, p3, v1

    if-lez v1, :p_not_done

    sget-boolean v1, Lcom/coretools/magnet/LiveTask;->running:Z

    if-eqz v1, :p_not_done

    invoke-static {v0}, Lcom/coretools/magnet/TaskStore;->sweepDelayed(Landroid/content/Context;)V

    # 下完了就算成功：engine.download 不返回也要让 watchdog 停手
    invoke-static {}, Lcom/coretools/magnet/RetryPlan;->noteSuccess()V

    invoke-static {}, Lcom/coretools/magnet/LiveTask;->finish()V

    :p_not_done
    const-wide/16 v0, 0x0

    cmp-long v0, p3, v0

    if-lez v0, :cond_0

    .line 199
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    const-wide/16 v1, 0x64

    mul-long/2addr v1, p1

    div-long/2addr v1, p3

    long-to-int v1, v1

    invoke-static {v0, v1}, Lcom/coretools/magnet/ui/DownloadService;->access$402(Lcom/coretools/magnet/ui/DownloadService;I)I

    .line 201
    :cond_0
    iget-object v0, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-static {}, Lcom/coretools/magnet/LiveTask;->lineOrLast()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v2, "  "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p1, p2}, Lcom/coretools/magnet/ui/DownloadService;->access$600(J)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, " / "

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p3, p4}, Lcom/coretools/magnet/ui/DownloadService;->access$600(J)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p5, p6}, Lcom/coretools/magnet/ui/DownloadService;->access$700(D)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Lcom/coretools/magnet/ui/DownloadService;->access$302(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;)Ljava/lang/String;

    .line 202
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide p1

    .line 203
    iget-object p3, p0, Lcom/coretools/magnet/ui/DownloadService$2;->val$lastNotify:[J

    const/4 p4, 0x0

    aget-wide p5, p3, p4

    sub-long p5, p1, p5

    const-wide/16 v0, 0x3e8

    cmp-long p5, p5, v0

    if-ltz p5, :cond_1

    .line 204
    aput-wide p1, p3, p4

    .line 205
    iget-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-static {p1}, Lcom/coretools/magnet/ui/DownloadService;->access$500(Lcom/coretools/magnet/ui/DownloadService;)V

    :cond_1
    return-void
.end method

.method public onStart(Ljava/lang/String;Ljava/io/File;J)V
    .locals 0

    # onStart 的 size 参数原来被忽略 → total 恒 0 → done>=total 的收尾永远不成立
    invoke-static {p3, p4}, Lcom/coretools/magnet/LiveTask;->setTotal(J)V

    .line 192
    iget-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    new-instance p2, Ljava/lang/StringBuilder;

    const-string p3, "\u5f00\u59cb\u4e0b\u8f7d "

    invoke-direct {p2, p3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    iget-object p3, p0, Lcom/coretools/magnet/ui/DownloadService$2;->val$line:Ljava/lang/String;

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2}, Lcom/coretools/magnet/ui/DownloadService;->access$302(Lcom/coretools/magnet/ui/DownloadService;Ljava/lang/String;)Ljava/lang/String;

    .line 193
    iget-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    const/4 p2, 0x0

    invoke-static {p1, p2}, Lcom/coretools/magnet/ui/DownloadService;->access$402(Lcom/coretools/magnet/ui/DownloadService;I)I

    .line 194
    iget-object p1, p0, Lcom/coretools/magnet/ui/DownloadService$2;->this$0:Lcom/coretools/magnet/ui/DownloadService;

    invoke-static {p1}, Lcom/coretools/magnet/ui/DownloadService;->access$500(Lcom/coretools/magnet/ui/DownloadService;)V

    return-void
.end method
