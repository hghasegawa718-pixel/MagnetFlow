.class final Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "YoloDetector"
.end annotation


# static fields
.field private static final CONF_THRESH:F = 0.3f

.field private static final H:I = 0x1e0

.field private static final IOU_THRESH:F = 0.3f

.field private static final W:I = 0x2a0


# instance fields
.field private final env:Lai/onnxruntime/OrtEnvironment;

.field private final inputName:Ljava/lang/String;

.field private final session:Lai/onnxruntime/OrtSession;


# direct methods
.method constructor <init>(Ljava/lang/String;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 654
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 655
    invoke-static {}, Lai/onnxruntime/OrtEnvironment;->getEnvironment()Lai/onnxruntime/OrtEnvironment;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->env:Lai/onnxruntime/OrtEnvironment;

    .line 656
    new-instance v1, Lai/onnxruntime/OrtSession$SessionOptions;

    invoke-direct {v1}, Lai/onnxruntime/OrtSession$SessionOptions;-><init>()V

    .line 658
    :try_start_0
    invoke-virtual {v0, p1, v1}, Lai/onnxruntime/OrtEnvironment;->createSession(Ljava/lang/String;Lai/onnxruntime/OrtSession$SessionOptions;)Lai/onnxruntime/OrtSession;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->session:Lai/onnxruntime/OrtSession;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 662
    invoke-virtual {v0}, Lai/onnxruntime/OrtSession;->getInputNames()Ljava/util/Set;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p1

    .line 663
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    goto :goto_0

    :cond_0
    const-string p1, "images"

    :goto_0
    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->inputName:Ljava/lang/String;

    return-void

    :catch_0
    move-exception v0

    .line 660
    new-instance v1, Ljava/lang/Exception;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "YOLO \u6a21\u578b\u52a0\u8f7d\u5931\u8d25: "

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, " -> "

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v1, p1}, Ljava/lang/Exception;-><init>(Ljava/lang/String;)V

    throw v1
.end method

.method private postprocess([FII)Ljava/util/List;
    .locals 15
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([FII)",
            "Ljava/util/List<",
            "[I>;"
        }
    .end annotation

    move/from16 v0, p3

    .line 689
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    const/4 v2, 0x0

    move/from16 v3, p2

    move v4, v2

    :goto_0
    if-ge v4, v3, :cond_3

    mul-int v5, v4, v0

    add-int/lit8 v6, v5, 0x4

    .line 692
    aget v12, p1, v6

    const v6, 0x3e99999a    # 0.3f

    cmpg-float v6, v12, v6

    if-gtz v6, :cond_0

    goto :goto_2

    :cond_0
    const/4 v6, 0x5

    const v7, -0x800001

    move v13, v2

    :goto_1
    if-ge v6, v0, :cond_2

    add-int v8, v5, v6

    .line 697
    aget v8, p1, v8

    cmpl-float v9, v8, v7

    if-lez v9, :cond_1

    add-int/lit8 v13, v6, -0x5

    move v7, v8

    :cond_1
    add-int/lit8 v6, v6, 0x1

    goto :goto_1

    :cond_2
    add-int/lit8 v6, v5, 0x0

    .line 702
    aget v6, p1, v6

    add-int/lit8 v7, v5, 0x1

    .line 703
    aget v7, p1, v7

    add-int/lit8 v8, v5, 0x2

    .line 704
    aget v8, p1, v8

    add-int/lit8 v5, v5, 0x3

    .line 705
    aget v5, p1, v5

    .line 706
    new-instance v14, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;

    const/high16 v9, 0x40000000    # 2.0f

    div-float/2addr v8, v9

    sub-float v10, v6, v8

    div-float/2addr v5, v9

    sub-float v9, v7, v5

    add-float/2addr v6, v8

    add-float v11, v7, v5

    move-object v7, v14

    move v8, v10

    move v10, v6

    invoke-direct/range {v7 .. v13}, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;-><init>(FFFFFI)V

    invoke-interface {v1, v14}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    :goto_2
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 708
    :cond_3
    invoke-interface {v1}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_4

    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    return-object v0

    .line 711
    :cond_4
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    .line 712
    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :goto_3
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_6

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;

    .line 713
    iget v3, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->cls:I

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-interface {v0, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/util/List;

    if-nez v3, :cond_5

    .line 714
    new-instance v3, Ljava/util/ArrayList;

    invoke-direct {v3}, Ljava/util/ArrayList;-><init>()V

    iget v4, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->cls:I

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    invoke-interface {v0, v4, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 715
    :cond_5
    invoke-interface {v3, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_3

    .line 717
    :cond_6
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    .line 718
    invoke-interface {v0}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_4
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_7

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/util/List;

    invoke-static {v2}, Lcom/coretools/magnet/cred/PikpakRegistrar;->access$400(Ljava/util/List;)Ljava/util/List;

    move-result-object v2

    invoke-interface {v1, v2}, Ljava/util/List;->addAll(Ljava/util/Collection;)Z

    goto :goto_4

    .line 721
    :cond_7
    invoke-static {v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->access$400(Ljava/util/List;)Ljava/util/List;

    move-result-object v0

    .line 723
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    .line 724
    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_5
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_8

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;

    iget v3, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x1:F

    float-to-int v3, v3

    iget v4, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y1:F

    float-to-int v4, v4

    iget v5, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->x2:F

    float-to-int v5, v5

    iget v2, v2, Lcom/coretools/magnet/cred/PikpakRegistrar$Box;->y2:F

    float-to-int v2, v2

    filled-new-array {v3, v4, v5, v2}, [I

    move-result-object v2

    invoke-interface {v1, v2}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_5

    :cond_8
    return-object v1
.end method


# virtual methods
.method close()V
    .locals 1

    .line 729
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->session:Lai/onnxruntime/OrtSession;

    invoke-virtual {v0}, Lai/onnxruntime/OrtSession;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    return-void
.end method

.method detect(Landroid/graphics/Bitmap;)Ljava/util/List;
    .locals 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/graphics/Bitmap;",
            ")",
            "Ljava/util/List<",
            "[I>;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/16 v0, 0x2a0

    const/16 v1, 0x1e0

    const/4 v2, 0x1

    .line 667
    invoke-static {p1, v0, v1, v2}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;

    move-result-object p1

    .line 668
    invoke-static {p1, v0, v1}, Lcom/coretools/magnet/cred/PikpakRegistrar;->access$300(Landroid/graphics/Bitmap;II)[F

    move-result-object p1

    .line 669
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->env:Lai/onnxruntime/OrtEnvironment;

    invoke-static {p1}, Ljava/nio/FloatBuffer;->wrap([F)Ljava/nio/FloatBuffer;

    move-result-object p1

    const/4 v1, 0x4

    new-array v1, v1, [J

    fill-array-data v1, :array_0

    invoke-static {v0, p1, v1}, Lai/onnxruntime/OnnxTensor;->createTensor(Lai/onnxruntime/OrtEnvironment;Ljava/nio/FloatBuffer;[J)Lai/onnxruntime/OnnxTensor;

    move-result-object p1

    const/4 v0, 0x0

    .line 672
    :try_start_0
    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->session:Lai/onnxruntime/OrtSession;

    iget-object v3, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->inputName:Ljava/lang/String;

    invoke-static {v3, p1}, Ljava/util/Collections;->singletonMap(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map;

    move-result-object v3

    invoke-virtual {v1, v3}, Lai/onnxruntime/OrtSession;->run(Ljava/util/Map;)Lai/onnxruntime/OrtSession$Result;

    move-result-object v0

    const/4 v1, 0x0

    .line 673
    invoke-virtual {v0, v1}, Lai/onnxruntime/OrtSession$Result;->get(I)Lai/onnxruntime/OnnxValue;

    move-result-object v1

    check-cast v1, Lai/onnxruntime/OnnxTensor;

    .line 674
    invoke-virtual {v1}, Lai/onnxruntime/OnnxTensor;->getInfo()Lai/onnxruntime/TensorInfo;

    move-result-object v3

    .line 675
    invoke-virtual {v3}, Lai/onnxruntime/TensorInfo;->getShape()[J

    move-result-object v3

    .line 676
    aget-wide v4, v3, v2

    long-to-int v2, v4

    const/4 v4, 0x2

    .line 677
    aget-wide v4, v3, v4

    long-to-int v3, v4

    mul-int v4, v2, v3

    .line 678
    new-array v4, v4, [F

    .line 679
    invoke-virtual {v1}, Lai/onnxruntime/OnnxTensor;->getFloatBuffer()Ljava/nio/FloatBuffer;

    move-result-object v1

    .line 680
    invoke-virtual {v1, v4}, Ljava/nio/FloatBuffer;->get([F)Ljava/nio/FloatBuffer;

    .line 681
    invoke-direct {p0, v4, v2, v3}, Lcom/coretools/magnet/cred/PikpakRegistrar$YoloDetector;->postprocess([FII)Ljava/util/List;

    move-result-object v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    if-eqz v0, :cond_0

    .line 683
    :try_start_1
    invoke-virtual {v0}, Lai/onnxruntime/OrtSession$Result;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 684
    :catchall_0
    :cond_0
    :try_start_2
    invoke-virtual {p1}, Lai/onnxruntime/OnnxTensor;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    :catchall_1
    return-object v1

    :catchall_2
    move-exception v1

    if-eqz v0, :cond_1

    .line 683
    :try_start_3
    invoke-virtual {v0}, Lai/onnxruntime/OrtSession$Result;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_3

    .line 684
    :catchall_3
    :cond_1
    :try_start_4
    invoke-virtual {p1}, Lai/onnxruntime/OnnxTensor;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_4

    .line 685
    :catchall_4
    throw v1

    :array_0
    .array-data 8
        0x1
        0x3
        0x1e0
        0x2a0
    .end array-data
.end method
