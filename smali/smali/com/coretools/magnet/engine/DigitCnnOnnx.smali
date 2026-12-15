.class public final Lcom/coretools/magnet/engine/DigitCnnOnnx;
.super Ljava/lang/Object;
.source "DigitCnnOnnx.java"

# interfaces
.implements Ljava/lang/AutoCloseable;


# static fields
.field private static final ASSET:Ljava/lang/String; = "cnn_pikpak.onnx"

.field private static final N_FRAMES:I = 0xf9

.field private static final N_MELS:I = 0x28


# instance fields
.field private final env:Lai/onnxruntime/OrtEnvironment;

.field private final inputName:Ljava/lang/String;

.field private final session:Lai/onnxruntime/OrtSession;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 28
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 29
    new-instance v0, Ljava/io/File;

    invoke-virtual {p1}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v1

    const-string v2, "cnn_pikpak.onnx"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 32
    invoke-virtual {p1}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v1

    invoke-virtual {v1, v2}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v1

    const/16 v3, 0x2000

    :try_start_0
    new-array v4, v3, [B

    const-wide/16 v5, 0x0

    .line 36
    :goto_0
    invoke-virtual {v1, v4}, Ljava/io/InputStream;->read([B)I

    move-result v7
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    if-lez v7, :cond_0

    int-to-long v7, v7

    add-long/2addr v5, v7

    goto :goto_0

    :cond_0
    if-eqz v1, :cond_1

    .line 37
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 38
    :cond_1
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-eqz v1, :cond_2

    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v7

    cmp-long v1, v7, v5

    if-eqz v1, :cond_4

    .line 39
    :cond_2
    invoke-virtual {p1}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;

    move-result-object p1

    invoke-virtual {p1, v2}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object p1

    .line 40
    :try_start_1
    new-instance v1, Ljava/io/FileOutputStream;

    invoke-direct {v1, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    :try_start_2
    new-array v2, v3, [B

    .line 43
    :goto_1
    invoke-virtual {p1, v2}, Ljava/io/InputStream;->read([B)I

    move-result v3

    if-lez v3, :cond_3

    const/4 v4, 0x0

    invoke-virtual {v1, v2, v4, v3}, Ljava/io/FileOutputStream;->write([BII)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    .line 44
    :cond_3
    :try_start_3
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    if-eqz p1, :cond_4

    invoke-virtual {p1}, Ljava/io/InputStream;->close()V

    .line 46
    :cond_4
    invoke-static {}, Lai/onnxruntime/OrtEnvironment;->getEnvironment()Lai/onnxruntime/OrtEnvironment;

    move-result-object p1

    iput-object p1, p0, Lcom/coretools/magnet/engine/DigitCnnOnnx;->env:Lai/onnxruntime/OrtEnvironment;

    .line 47
    new-instance v1, Lai/onnxruntime/OrtSession$SessionOptions;

    invoke-direct {v1}, Lai/onnxruntime/OrtSession$SessionOptions;-><init>()V

    const/4 v2, 0x2

    .line 48
    invoke-virtual {v1, v2}, Lai/onnxruntime/OrtSession$SessionOptions;->setIntraOpNumThreads(I)V

    .line 49
    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0, v1}, Lai/onnxruntime/OrtEnvironment;->createSession(Ljava/lang/String;Lai/onnxruntime/OrtSession$SessionOptions;)Lai/onnxruntime/OrtSession;

    move-result-object p1

    iput-object p1, p0, Lcom/coretools/magnet/engine/DigitCnnOnnx;->session:Lai/onnxruntime/OrtSession;

    .line 50
    invoke-virtual {p1}, Lai/onnxruntime/OrtSession;->getInputNames()Ljava/util/Set;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    iput-object p1, p0, Lcom/coretools/magnet/engine/DigitCnnOnnx;->inputName:Ljava/lang/String;

    return-void

    :catchall_0
    move-exception v0

    .line 39
    :try_start_4
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception v1

    :try_start_5
    invoke-virtual {v0, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw v0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    :catchall_2
    move-exception v0

    if-eqz p1, :cond_5

    :try_start_6
    invoke-virtual {p1}, Ljava/io/InputStream;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    goto :goto_3

    :catchall_3
    move-exception p1

    invoke-virtual {v0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_5
    :goto_3
    throw v0

    :catchall_4
    move-exception p1

    if-eqz v1, :cond_6

    .line 32
    :try_start_7
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_5

    goto :goto_4

    :catchall_5
    move-exception v0

    invoke-virtual {p1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_6
    :goto_4
    throw p1
.end method


# virtual methods
.method public close()V
    .locals 1

    .line 84
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/engine/DigitCnnOnnx;->session:Lai/onnxruntime/OrtSession;

    invoke-virtual {v0}, Lai/onnxruntime/OrtSession;->close()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method

.method public infer([[[F)[F
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    const/16 v0, 0x74b8

    new-array v0, v0, [F

    const/4 v1, 0x0

    move v2, v1

    move v3, v2

    :goto_0
    const/4 v4, 0x3

    if-ge v2, v4, :cond_2

    move v4, v1

    :goto_1
    const/16 v5, 0x28

    if-ge v4, v5, :cond_1

    move v5, v1

    :goto_2
    const/16 v6, 0xf9

    if-ge v5, v6, :cond_0

    add-int/lit8 v6, v3, 0x1

    .line 60
    aget-object v7, p1, v2

    aget-object v7, v7, v4

    aget v7, v7, v5

    aput v7, v0, v3

    add-int/lit8 v5, v5, 0x1

    move v3, v6

    goto :goto_2

    :cond_0
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    :cond_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    :cond_2
    const/4 p1, 0x4

    new-array p1, p1, [J

    .line 62
    fill-array-data p1, :array_0

    .line 63
    iget-object v2, p0, Lcom/coretools/magnet/engine/DigitCnnOnnx;->env:Lai/onnxruntime/OrtEnvironment;

    invoke-static {v0}, Ljava/nio/FloatBuffer;->wrap([F)Ljava/nio/FloatBuffer;

    move-result-object v0

    invoke-static {v2, v0, p1}, Lai/onnxruntime/OnnxTensor;->createTensor(Lai/onnxruntime/OrtEnvironment;Ljava/nio/FloatBuffer;[J)Lai/onnxruntime/OnnxTensor;

    move-result-object p1

    .line 64
    :try_start_0
    iget-object v0, p0, Lcom/coretools/magnet/engine/DigitCnnOnnx;->session:Lai/onnxruntime/OrtSession;

    iget-object v2, p0, Lcom/coretools/magnet/engine/DigitCnnOnnx;->inputName:Ljava/lang/String;

    invoke-static {v2, p1}, Ljava/util/Collections;->singletonMap(Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Map;

    move-result-object v2

    invoke-virtual {v0, v2}, Lai/onnxruntime/OrtSession;->run(Ljava/util/Map;)Lai/onnxruntime/OrtSession$Result;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 65
    :try_start_1
    invoke-virtual {v0, v1}, Lai/onnxruntime/OrtSession$Result;->get(I)Lai/onnxruntime/OnnxValue;

    move-result-object v2

    invoke-interface {v2}, Lai/onnxruntime/OnnxValue;->getValue()Ljava/lang/Object;

    move-result-object v2

    .line 66
    instance-of v3, v2, [[F

    if-eqz v3, :cond_5

    .line 67
    check-cast v2, [[F

    aget-object v1, v2, v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz v0, :cond_3

    .line 70
    :try_start_2
    invoke-virtual {v0}, Lai/onnxruntime/OrtSession$Result;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    :cond_3
    if-eqz p1, :cond_4

    invoke-virtual {p1}, Lai/onnxruntime/OnnxTensor;->close()V

    :cond_4
    return-object v1

    .line 69
    :cond_5
    :try_start_3
    new-instance v1, Ljava/lang/IllegalStateException;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "unexpected output type: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    :catchall_0
    move-exception v1

    if-eqz v0, :cond_6

    .line 63
    :try_start_4
    invoke-virtual {v0}, Lai/onnxruntime/OrtSession$Result;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_3

    :catchall_1
    move-exception v0

    :try_start_5
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_6
    :goto_3
    throw v1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    :catchall_2
    move-exception v0

    if-eqz p1, :cond_7

    :try_start_6
    invoke-virtual {p1}, Lai/onnxruntime/OnnxTensor;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    goto :goto_4

    :catchall_3
    move-exception p1

    invoke-virtual {v0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_7
    :goto_4
    throw v0

    :array_0
    .array-data 8
        0x1
        0x3
        0x28
        0xf9
    .end array-data
.end method

.method public predictDigit([[[F)[I
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 75
    invoke-virtual {p0, p1}, Lcom/coretools/magnet/engine/DigitCnnOnnx;->infer([[[F)[F

    move-result-object p1

    const/4 v0, 0x0

    const/4 v1, 0x1

    .line 77
    :goto_0
    array-length v2, p1

    if-ge v1, v2, :cond_1

    aget v2, p1, v1

    aget v3, p1, v0

    cmpl-float v2, v2, v3

    if-lez v2, :cond_0

    move v0, v1

    :cond_0
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 78
    :cond_1
    filled-new-array {v0}, [I

    move-result-object p1

    return-object p1
.end method
