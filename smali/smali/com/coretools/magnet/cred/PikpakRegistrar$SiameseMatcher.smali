.class final Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "SiameseMatcher"
.end annotation


# static fields
.field private static final SZ:I = 0x78


# instance fields
.field private final env:Lai/onnxruntime/OrtEnvironment;

.field private final session:Lai/onnxruntime/OrtSession;


# direct methods
.method constructor <init>(Ljava/lang/String;)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 739
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 740
    invoke-static {}, Lai/onnxruntime/OrtEnvironment;->getEnvironment()Lai/onnxruntime/OrtEnvironment;

    move-result-object v0

    iput-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;->env:Lai/onnxruntime/OrtEnvironment;

    .line 741
    new-instance v1, Lai/onnxruntime/OrtSession$SessionOptions;

    invoke-direct {v1}, Lai/onnxruntime/OrtSession$SessionOptions;-><init>()V

    .line 742
    invoke-virtual {v0, p1, v1}, Lai/onnxruntime/OrtEnvironment;->createSession(Ljava/lang/String;Lai/onnxruntime/OrtSession$SessionOptions;)Lai/onnxruntime/OrtSession;

    move-result-object p1

    iput-object p1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;->session:Lai/onnxruntime/OrtSession;

    return-void
.end method


# virtual methods
.method close()V
    .locals 1

    .line 767
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;->session:Lai/onnxruntime/OrtSession;

    invoke-virtual {v0}, Lai/onnxruntime/OrtSession;->close()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    return-void
.end method

.method compare(Landroid/graphics/Bitmap;Landroid/graphics/Bitmap;)F
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/16 v0, 0x78

    const/4 v1, 0x1

    .line 746
    invoke-static {p1, v0, v0, v1}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;

    move-result-object p1

    .line 747
    invoke-static {p2, v0, v0, v1}, Landroid/graphics/Bitmap;->createScaledBitmap(Landroid/graphics/Bitmap;IIZ)Landroid/graphics/Bitmap;

    move-result-object p2

    .line 748
    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;->env:Lai/onnxruntime/OrtEnvironment;

    invoke-static {p1, v0, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->access$300(Landroid/graphics/Bitmap;II)[F

    move-result-object p1

    invoke-static {p1}, Ljava/nio/FloatBuffer;->wrap([F)Ljava/nio/FloatBuffer;

    move-result-object p1

    const/4 v2, 0x4

    new-array v3, v2, [J

    fill-array-data v3, :array_0

    invoke-static {v1, p1, v3}, Lai/onnxruntime/OnnxTensor;->createTensor(Lai/onnxruntime/OrtEnvironment;Ljava/nio/FloatBuffer;[J)Lai/onnxruntime/OnnxTensor;

    move-result-object p1

    .line 749
    iget-object v1, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;->env:Lai/onnxruntime/OrtEnvironment;

    invoke-static {p2, v0, v0}, Lcom/coretools/magnet/cred/PikpakRegistrar;->access$300(Landroid/graphics/Bitmap;II)[F

    move-result-object p2

    invoke-static {p2}, Ljava/nio/FloatBuffer;->wrap([F)Ljava/nio/FloatBuffer;

    move-result-object p2

    new-array v0, v2, [J

    fill-array-data v0, :array_1

    invoke-static {v1, p2, v0}, Lai/onnxruntime/OnnxTensor;->createTensor(Lai/onnxruntime/OrtEnvironment;Ljava/nio/FloatBuffer;[J)Lai/onnxruntime/OnnxTensor;

    move-result-object p2

    .line 750
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    const-string v1, "X"

    .line 751
    invoke-interface {v0, v1, p1}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const-string v1, "Y"

    .line 752
    invoke-interface {v0, v1, p2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    const/4 v1, 0x0

    .line 755
    :try_start_0
    iget-object v2, p0, Lcom/coretools/magnet/cred/PikpakRegistrar$SiameseMatcher;->session:Lai/onnxruntime/OrtSession;

    invoke-virtual {v2, v0}, Lai/onnxruntime/OrtSession;->run(Ljava/util/Map;)Lai/onnxruntime/OrtSession$Result;

    move-result-object v1

    const/4 v0, 0x0

    .line 756
    invoke-virtual {v1, v0}, Lai/onnxruntime/OrtSession$Result;->get(I)Lai/onnxruntime/OnnxValue;

    move-result-object v2

    check-cast v2, Lai/onnxruntime/OnnxTensor;

    .line 757
    invoke-virtual {v2}, Lai/onnxruntime/OnnxTensor;->getFloatBuffer()Ljava/nio/FloatBuffer;

    move-result-object v2

    .line 758
    invoke-virtual {v2, v0}, Ljava/nio/FloatBuffer;->get(I)F

    move-result v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_3

    if-eqz v1, :cond_0

    .line 760
    :try_start_1
    invoke-virtual {v1}, Lai/onnxruntime/OrtSession$Result;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 761
    :catchall_0
    :cond_0
    :try_start_2
    invoke-virtual {p1}, Lai/onnxruntime/OnnxTensor;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    .line 762
    :catchall_1
    :try_start_3
    invoke-virtual {p2}, Lai/onnxruntime/OnnxTensor;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    :catchall_2
    return v0

    :catchall_3
    move-exception v0

    if-eqz v1, :cond_1

    .line 760
    :try_start_4
    invoke-virtual {v1}, Lai/onnxruntime/OrtSession$Result;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_4

    .line 761
    :catchall_4
    :cond_1
    :try_start_5
    invoke-virtual {p1}, Lai/onnxruntime/OnnxTensor;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_5

    .line 762
    :catchall_5
    :try_start_6
    invoke-virtual {p2}, Lai/onnxruntime/OnnxTensor;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_6

    .line 763
    :catchall_6
    throw v0

    :array_0
    .array-data 8
        0x1
        0x3
        0x78
        0x78
    .end array-data

    :array_1
    .array-data 8
        0x1
        0x3
        0x78
        0x78
    .end array-data
.end method
