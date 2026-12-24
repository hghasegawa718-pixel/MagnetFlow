.class public final Lcom/xunlei/downloadlib/PeerFetchStats;
.super Ljava/lang/Object;


# static fields
.field public static final RESULT_ANTI_DEBUG:I = 0x6

.field public static final RESULT_FETCH_FAILED:I = 0x3

.field public static final RESULT_INJECT_FAILED:I = 0x4

.field public static final RESULT_NO_PEERS:I = 0x1

.field public static final RESULT_OK:I = 0x0

.field public static final RESULT_PARSE_FAILED:I = 0x2

.field public static final RESULT_TASK_GONE:I = 0x5


# instance fields
.field public apiCode:I

.field public elapsedMs:I

.field public fileIndex:I

.field public freshCount:I

.field public infoHash:Ljava/lang/String;

.field public injectedCount:I

.field public knownCount:I

.field public rawCount:I

.field public result:I

.field public round:I

.field public taskId:J

.field public validCount:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const/16 v0, 0x93

    invoke-static {v0}, Lcom/nmmedit/protect/NativeUtil;->classes3Init0(I)V

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 24
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, -0x1

    .line 47
    iput v0, p0, Lcom/xunlei/downloadlib/PeerFetchStats;->fileIndex:I

    .line 53
    iput v0, p0, Lcom/xunlei/downloadlib/PeerFetchStats;->rawCount:I

    return-void
.end method


# virtual methods
.method public native isRetryable()Z
.end method

.method public native isSuccess()Z
.end method

.method public native toString()Ljava/lang/String;
.end method
