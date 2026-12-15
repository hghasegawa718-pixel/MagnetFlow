.class public final enum Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;
.super Ljava/lang/Enum;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/xunlei/downloadlib/android/XLUtil;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "GUID_TYPE"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

.field public static final enum ALL:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

.field public static final enum DEFAULT:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

.field public static final enum JUST_IMEI:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

.field public static final enum JUST_MAC:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

.field public static final enum UUID:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;


# direct methods
.method static constructor <clinit>()V
    .registers 11

    const/16 v0, 0x5b

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    .line 47
    new-instance v0, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    const-string v1, "ALL"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;->ALL:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    .line 48
    new-instance v1, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    const-string v3, "DEFAULT"

    const/4 v4, 0x1

    invoke-direct {v1, v3, v4}, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;-><init>(Ljava/lang/String;I)V

    sput-object v1, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;->DEFAULT:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    .line 49
    new-instance v3, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    const-string v5, "JUST_IMEI"

    const/4 v6, 0x2

    invoke-direct {v3, v5, v6}, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;-><init>(Ljava/lang/String;I)V

    sput-object v3, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;->JUST_IMEI:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    .line 50
    new-instance v5, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    const-string v7, "JUST_MAC"

    const/4 v8, 0x3

    invoke-direct {v5, v7, v8}, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;-><init>(Ljava/lang/String;I)V

    sput-object v5, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;->JUST_MAC:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    .line 51
    new-instance v7, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    const-string v9, "UUID"

    const/4 v10, 0x4

    invoke-direct {v7, v9, v10}, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;-><init>(Ljava/lang/String;I)V

    sput-object v7, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;->UUID:Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    const/4 v9, 0x5

    new-array v9, v9, [Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    aput-object v0, v9, v2

    aput-object v1, v9, v4

    aput-object v3, v9, v6

    aput-object v5, v9, v8

    aput-object v7, v9, v10

    .line 46
    sput-object v9, Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;->$VALUES:[Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 46
    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static native valueOf(Ljava/lang/String;)Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;
.end method

.method public static native values()[Lcom/xunlei/downloadlib/android/XLUtil$GUID_TYPE;
.end method
