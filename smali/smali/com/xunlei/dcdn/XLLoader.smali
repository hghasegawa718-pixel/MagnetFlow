.class public Lcom/xunlei/dcdn/XLLoader;
.super Ljava/lang/Object;


# static fields
.field public static final XLLOADER_ERRCODE_CONNECTION_FAILED:I = -0x2

.field public static final XLLOADER_ERRCODE_CONNECTION_TIMEOUT:I = -0x6

.field public static final XLLOADER_ERRCODE_FAILED:I = -0x1

.field public static final XLLOADER_ERRCODE_HTTP_HEADE_REFUSE:I = -0x4

.field public static final XLLOADER_ERRCODE_INSERT_RESOUCE_REPEAT:I = -0x5

.field public static final XLLOADER_ERRCODE_PARSE_HTTP_HEADER_FAILED:I = -0x3

.field public static final XLLOADER_ERRCODE_READDATA_NO_SAME_RANGE:I = -0xa

.field public static final XLLOADER_ERRCODE_READDATA_OUTOFRANGE:I = -0xc

.field public static final XLLOADER_ERRCODE_READDATA_POS_ERROR:I = -0xb

.field public static final XLLOADER_ERRCODE_READDATA_RANGEDELETE:I = -0xd

.field public static final XLLOADER_ERRCODE_READDATA_TIMEOUT:I = -0x9

.field public static final XLLOADER_ERRCODE_RECVDATA_NOBUFFER:I = -0x8

.field public static final XLLOADER_ERRCODE_RECVDATA_TIMEOUT:I = -0x7

.field public static final XLLOADER_ERRCODE_RECV_FAILED:I = -0xf

.field public static final XLLOADER_ERRCODE_RESOUCE_ABANDONED:I = -0xe

.field public static final XLLOADER_ERRCODE_SUCCESS:I


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const-string v0, "dcdn_vod"

    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native XLEasyDownloadCreateTask(Ljava/lang/String;Ljava/lang/String;Lcom/xunlei/dcdn/TaskIdObj;)I
.end method

.method public static native XLEasyDownloadRead(J[BJJJ)I
.end method

.method public static native XLEasyDownloadStopTask(J)I
.end method
