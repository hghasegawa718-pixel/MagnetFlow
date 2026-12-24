.class Lcom/xunlei/download/proguard/e$a;
.super Ljava/lang/Object;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/download/proguard/e;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x8
    name = "a"
.end annotation


# static fields
.field public static a:Ljava/lang/String; = "upload_config:total_upload_bytes"

.field public static b:Ljava/lang/String; = "upload_config:total_upload_time_cost"

.field public static c:Ljava/lang/String; = "upload_config:total_upload_timestamp"


# instance fields
.field public d:J

.field public e:J

.field public f:J


# direct methods
.method static constructor <clinit>()V
    .locals 0

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/xunlei/download/proguard/e$1;)V
    .locals 0

    invoke-direct {p0}, Lcom/xunlei/download/proguard/e$a;-><init>()V

    return-void
.end method
