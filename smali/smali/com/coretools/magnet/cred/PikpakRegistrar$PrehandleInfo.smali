.class final Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;
.super Ljava/lang/Object;
.source "PikpakRegistrar.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/PikpakRegistrar;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "PrehandleInfo"
.end annotation


# instance fields
.field bgH:I

.field bgUrl:Ljava/lang/String;

.field bgW:I

.field powCfg:Lorg/json/JSONObject;

.field sess:Ljava/lang/String;

.field sid:Ljava/lang/String;

.field spriteUrl:Ljava/lang/String;

.field subcapclass:Ljava/lang/String;

.field tdcPath:Ljava/lang/String;


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 1247
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/coretools/magnet/cred/PikpakRegistrar$1;)V
    .locals 0

    .line 1247
    invoke-direct {p0}, Lcom/coretools/magnet/cred/PikpakRegistrar$PrehandleInfo;-><init>()V

    return-void
.end method
