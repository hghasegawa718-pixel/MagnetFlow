.class public final Lcom/coretools/magnet/engine/Bencode;
.super Ljava/lang/Object;
.source "Bencode.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/coretools/magnet/engine/Bencode$Cursor;
    }
.end annotation


# static fields
.field private static final KEY_INFO:[B

.field private static final UTF8:Ljava/nio/charset/Charset;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    const-string v0, "UTF-8"

    .line 31
    invoke-static {v0}, Ljava/nio/charset/Charset;->forName(Ljava/lang/String;)Ljava/nio/charset/Charset;

    move-result-object v0

    sput-object v0, Lcom/coretools/magnet/engine/Bencode;->UTF8:Ljava/nio/charset/Charset;

    const/4 v0, 0x6

    new-array v0, v0, [B

    .line 34
    fill-array-data v0, :array_0

    sput-object v0, Lcom/coretools/magnet/engine/Bencode;->KEY_INFO:[B

    return-void

    nop

    :array_0
    .array-data 1
        0x34t
        0x3at
        0x69t
        0x6et
        0x66t
        0x6ft
    .end array-data
.end method

.method private constructor <init>()V
    .locals 0

    .line 36
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static asList(Ljava/lang/Object;)Ljava/util/List;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/Object;",
            ")",
            "Ljava/util/List<",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation

    .line 184
    instance-of v0, p0, Ljava/util/List;

    if-eqz v0, :cond_0

    check-cast p0, Ljava/util/List;

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return-object p0
.end method

.method public static asLong(Ljava/lang/Object;)Ljava/lang/Long;
    .locals 1

    .line 200
    instance-of v0, p0, Ljava/lang/Long;

    if-eqz v0, :cond_0

    check-cast p0, Ljava/lang/Long;

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return-object p0
.end method

.method public static asMap(Ljava/lang/Object;)Ljava/util/Map;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/Object;",
            ")",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation

    .line 179
    instance-of v0, p0, Ljava/util/Map;

    if-eqz v0, :cond_0

    check-cast p0, Ljava/util/Map;

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return-object p0
.end method

.method public static asString(Ljava/lang/Object;)Ljava/lang/String;
    .locals 2

    .line 189
    instance-of v0, p0, [B

    if-eqz v0, :cond_0

    .line 190
    new-instance v0, Ljava/lang/String;

    check-cast p0, [B

    sget-object v1, Lcom/coretools/magnet/engine/Bencode;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {v0, p0, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    return-object v0

    .line 192
    :cond_0
    instance-of v0, p0, Ljava/lang/String;

    if-eqz v0, :cond_1

    .line 193
    check-cast p0, Ljava/lang/String;

    return-object p0

    :cond_1
    const/4 p0, 0x0

    return-object p0
.end method

.method public static hex([B)Ljava/lang/String;
    .locals 6

    if-nez p0, :cond_0

    const/4 p0, 0x0

    return-object p0

    :cond_0
    const-string v0, "0123456789abcdef"

    .line 135
    invoke-virtual {v0}, Ljava/lang/String;->toCharArray()[C

    move-result-object v0

    .line 136
    array-length v1, p0

    mul-int/lit8 v1, v1, 0x2

    new-array v1, v1, [C

    const/4 v2, 0x0

    .line 137
    :goto_0
    array-length v3, p0

    if-ge v2, v3, :cond_1

    .line 138
    aget-byte v3, p0, v2

    and-int/lit16 v3, v3, 0xff

    mul-int/lit8 v4, v2, 0x2

    ushr-int/lit8 v5, v3, 0x4

    .line 139
    aget-char v5, v0, v5

    aput-char v5, v1, v4

    add-int/lit8 v4, v4, 0x1

    and-int/lit8 v3, v3, 0xf

    .line 140
    aget-char v3, v0, v3

    aput-char v3, v1, v4

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 142
    :cond_1
    new-instance p0, Ljava/lang/String;

    invoke-direct {p0, v1}, Ljava/lang/String;-><init>([C)V

    return-object p0
.end method

.method private static indexOf([B[BI)I
    .locals 5

    const/4 v0, -0x1

    if-eqz p0, :cond_3

    if-eqz p1, :cond_3

    .line 321
    array-length v1, p1

    if-nez v1, :cond_0

    goto :goto_2

    :cond_0
    const/4 v1, 0x0

    .line 325
    invoke-static {v1, p2}, Ljava/lang/Math;->max(II)I

    move-result p2

    :goto_0
    array-length v2, p0

    array-length v3, p1

    sub-int/2addr v2, v3

    if-gt p2, v2, :cond_3

    move v2, v1

    .line 326
    :goto_1
    array-length v3, p1

    if-ge v2, v3, :cond_2

    add-int v3, p2, v2

    .line 327
    aget-byte v3, p0, v3

    aget-byte v4, p1, v2

    if-eq v3, v4, :cond_1

    add-int/lit8 p2, p2, 0x1

    goto :goto_0

    :cond_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_1

    :cond_2
    return p2

    :cond_3
    :goto_2
    return v0
.end method

.method public static infoBytes([B)[B
    .locals 6

    const/4 v0, 0x0

    if-eqz p0, :cond_6

    .line 74
    array-length v1, p0

    if-nez v1, :cond_0

    goto :goto_0

    .line 78
    :cond_0
    :try_start_0
    new-instance v1, Lcom/coretools/magnet/engine/Bencode$Cursor;

    array-length v2, p0

    const/4 v3, 0x0

    invoke-direct {v1, p0, v3, v2}, Lcom/coretools/magnet/engine/Bencode$Cursor;-><init>([BII)V

    .line 79
    invoke-virtual {v1}, Lcom/coretools/magnet/engine/Bencode$Cursor;->skipWs()V

    .line 80
    invoke-virtual {v1}, Lcom/coretools/magnet/engine/Bencode$Cursor;->peek()I

    move-result p0

    const/16 v2, 0x64

    if-eq p0, v2, :cond_1

    return-object v0

    .line 83
    :cond_1
    iget p0, v1, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    add-int/lit8 p0, p0, 0x1

    iput p0, v1, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    .line 85
    :cond_2
    invoke-virtual {v1}, Lcom/coretools/magnet/engine/Bencode$Cursor;->skipWs()V

    .line 86
    invoke-virtual {v1}, Lcom/coretools/magnet/engine/Bencode$Cursor;->peek()I

    move-result p0

    if-gez p0, :cond_3

    return-object v0

    :cond_3
    const/16 v2, 0x65

    if-ne p0, v2, :cond_4

    return-object v0

    :cond_4
    const/16 v2, 0x30

    if-lt p0, v2, :cond_6

    const/16 v2, 0x39

    if-le p0, v2, :cond_5

    goto :goto_0

    .line 96
    :cond_5
    new-instance p0, Ljava/lang/String;

    invoke-static {v1}, Lcom/coretools/magnet/engine/Bencode;->readBytes(Lcom/coretools/magnet/engine/Bencode$Cursor;)[B

    move-result-object v2

    sget-object v4, Lcom/coretools/magnet/engine/Bencode;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {p0, v2, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    .line 97
    iget v2, v1, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    .line 98
    invoke-static {v1}, Lcom/coretools/magnet/engine/Bencode;->parseValue(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/lang/Object;

    .line 99
    iget v4, v1, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    const-string v5, "info"

    .line 100
    invoke-virtual {v5, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_2

    sub-int/2addr v4, v2

    .line 101
    new-array p0, v4, [B

    .line 102
    iget-object v1, v1, Lcom/coretools/magnet/engine/Bencode$Cursor;->b:[B

    invoke-static {v1, v2, p0, v3, v4}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    :cond_6
    :goto_0
    return-object v0
.end method

.method public static infoHashHex([B)Ljava/lang/String;
    .locals 0

    .line 113
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->infoBytes([B)[B

    move-result-object p0

    if-nez p0, :cond_0

    const/4 p0, 0x0

    goto :goto_0

    .line 114
    :cond_0
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->sha1Hex([B)Ljava/lang/String;

    move-result-object p0

    :goto_0
    return-object p0
.end method

.method public static infoMap([B)Ljava/util/Map;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([B)",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation

    .line 171
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->parseTorrent([B)Ljava/util/Map;

    move-result-object p0

    if-nez p0, :cond_0

    const/4 p0, 0x0

    goto :goto_0

    :cond_0
    const-string v0, "info"

    .line 172
    invoke-interface {p0, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->asMap(Ljava/lang/Object;)Ljava/util/Map;

    move-result-object p0

    :goto_0
    return-object p0
.end method

.method public static isTorrent([B)Z
    .locals 6

    const/4 v0, 0x0

    if-eqz p0, :cond_4

    .line 147
    array-length v1, p0

    const/16 v2, 0x8

    if-ge v1, v2, :cond_0

    goto :goto_2

    :cond_0
    move v1, v0

    .line 151
    :goto_0
    array-length v2, p0

    if-ge v1, v2, :cond_1

    aget-byte v2, p0, v1

    invoke-static {v2}, Lcom/coretools/magnet/engine/Bencode;->isWs(B)Z

    move-result v2

    if-eqz v2, :cond_1

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 154
    :cond_1
    array-length v2, p0

    const/4 v3, 0x1

    sub-int/2addr v2, v3

    :goto_1
    if-le v2, v1, :cond_2

    .line 155
    aget-byte v4, p0, v2

    invoke-static {v4}, Lcom/coretools/magnet/engine/Bencode;->isWs(B)Z

    move-result v4

    if-eqz v4, :cond_2

    add-int/lit8 v2, v2, -0x1

    goto :goto_1

    .line 158
    :cond_2
    aget-byte v4, p0, v1

    const/16 v5, 0x64

    if-ne v4, v5, :cond_4

    aget-byte v2, p0, v2

    const/16 v4, 0x65

    if-eq v2, v4, :cond_3

    goto :goto_2

    .line 161
    :cond_3
    sget-object v2, Lcom/coretools/magnet/engine/Bencode;->KEY_INFO:[B

    invoke-static {p0, v2, v1}, Lcom/coretools/magnet/engine/Bencode;->indexOf([B[BI)I

    move-result p0

    if-ltz p0, :cond_4

    move v0, v3

    :cond_4
    :goto_2
    return v0
.end method

.method private static isWs(B)Z
    .locals 1

    const/16 v0, 0x20

    if-eq p0, v0, :cond_1

    const/16 v0, 0xa

    if-eq p0, v0, :cond_1

    const/16 v0, 0xd

    if-eq p0, v0, :cond_1

    const/16 v0, 0x9

    if-ne p0, v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p0, 0x1

    :goto_1
    return p0
.end method

.method public static lower(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    if-nez p0, :cond_0

    const/4 p0, 0x0

    goto :goto_0

    .line 205
    :cond_0
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    :goto_0
    return-object p0
.end method

.method public static parse([B)Ljava/lang/Object;
    .locals 4

    const/4 v0, 0x0

    if-eqz p0, :cond_1

    .line 50
    array-length v1, p0

    if-nez v1, :cond_0

    goto :goto_0

    .line 54
    :cond_0
    :try_start_0
    new-instance v1, Lcom/coretools/magnet/engine/Bencode$Cursor;

    array-length v2, p0

    const/4 v3, 0x0

    invoke-direct {v1, p0, v3, v2}, Lcom/coretools/magnet/engine/Bencode$Cursor;-><init>([BII)V

    .line 55
    invoke-virtual {v1}, Lcom/coretools/magnet/engine/Bencode$Cursor;->skipWs()V

    .line 56
    invoke-static {v1}, Lcom/coretools/magnet/engine/Bencode;->parseValue(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/lang/Object;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    :cond_1
    :goto_0
    return-object v0
.end method

.method private static parseDict(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/util/Map;
    .locals 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/coretools/magnet/engine/Bencode$Cursor;",
            ")",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation

    .line 265
    iget v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    .line 266
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    .line 268
    :goto_0
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/Bencode$Cursor;->skipWs()V

    .line 269
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/Bencode$Cursor;->peek()I

    move-result v1

    if-ltz v1, :cond_2

    const/16 v2, 0x65

    if-ne v1, v2, :cond_0

    .line 274
    iget v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    add-int/lit8 v1, v1, 0x1

    iput v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    return-object v0

    :cond_0
    const/16 v2, 0x30

    if-lt v1, v2, :cond_1

    const/16 v2, 0x39

    if-gt v1, v2, :cond_1

    .line 280
    new-instance v1, Ljava/lang/String;

    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->readBytes(Lcom/coretools/magnet/engine/Bencode$Cursor;)[B

    move-result-object v2

    sget-object v3, Lcom/coretools/magnet/engine/Bencode;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {v1, v2, v3}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    .line 281
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->parseValue(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/lang/Object;

    move-result-object v2

    invoke-interface {v0, v1, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    goto :goto_0

    .line 278
    :cond_1
    new-instance v0, Ljava/lang/IllegalStateException;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "dict key \u5fc5\u987b\u662f string\uff0c\u5b9e\u9645 \'"

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    int-to-char v1, v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    const-string v1, "\' @"

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget p0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 271
    :cond_2
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "dict \u672a\u95ed\u5408"

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static parseInteger(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/lang/Long;
    .locals 6

    .line 234
    iget v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    .line 235
    iget v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    const/16 v1, 0x65

    invoke-virtual {p0, v0, v1}, Lcom/coretools/magnet/engine/Bencode$Cursor;->findFrom(II)I

    move-result v0

    if-ltz v0, :cond_1

    .line 239
    new-instance v1, Ljava/lang/String;

    iget-object v2, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->b:[B

    iget v3, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    iget v4, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    sub-int v4, v0, v4

    sget-object v5, Lcom/coretools/magnet/engine/Bencode;->UTF8:Ljava/nio/charset/Charset;

    invoke-direct {v1, v2, v3, v4, v5}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    .line 240
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    if-eqz v2, :cond_0

    add-int/lit8 v0, v0, 0x1

    .line 243
    iput v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    .line 244
    invoke-static {v1}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v0

    invoke-static {v0, v1}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object p0

    return-object p0

    .line 241
    :cond_0
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "\u7a7a\u6574\u6570"

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 237
    :cond_1
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "\u6574\u6570\u7f3a\u5c11\u7ed3\u5c3e \'e\'"

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static parseList(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/util/List;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/coretools/magnet/engine/Bencode$Cursor;",
            ")",
            "Ljava/util/List<",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation

    .line 248
    iget v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    .line 249
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    .line 251
    :goto_0
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/Bencode$Cursor;->skipWs()V

    .line 252
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/Bencode$Cursor;->peek()I

    move-result v1

    if-ltz v1, :cond_1

    const/16 v2, 0x65

    if-ne v1, v2, :cond_0

    .line 257
    iget v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    add-int/lit8 v1, v1, 0x1

    iput v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    return-object v0

    .line 260
    :cond_0
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->parseValue(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/lang/Object;

    move-result-object v1

    invoke-interface {v0, v1}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    goto :goto_0

    .line 254
    :cond_1
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "list \u672a\u95ed\u5408"

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method public static parseTorrent([B)Ljava/util/Map;
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "([B)",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation

    .line 166
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->parse([B)Ljava/lang/Object;

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->asMap(Ljava/lang/Object;)Ljava/util/Map;

    move-result-object p0

    return-object p0
.end method

.method private static parseValue(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/lang/Object;
    .locals 4

    .line 213
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/Bencode$Cursor;->skipWs()V

    .line 214
    invoke-virtual {p0}, Lcom/coretools/magnet/engine/Bencode$Cursor;->peek()I

    move-result v0

    if-ltz v0, :cond_4

    const/16 v1, 0x69

    if-ne v0, v1, :cond_0

    .line 219
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->parseInteger(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/lang/Long;

    move-result-object p0

    return-object p0

    :cond_0
    const/16 v1, 0x6c

    if-ne v0, v1, :cond_1

    .line 222
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->parseList(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/util/List;

    move-result-object p0

    return-object p0

    :cond_1
    const/16 v1, 0x64

    if-ne v0, v1, :cond_2

    .line 225
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->parseDict(Lcom/coretools/magnet/engine/Bencode$Cursor;)Ljava/util/Map;

    move-result-object p0

    return-object p0

    :cond_2
    const/16 v1, 0x30

    if-lt v0, v1, :cond_3

    const/16 v1, 0x39

    if-gt v0, v1, :cond_3

    .line 228
    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->readBytes(Lcom/coretools/magnet/engine/Bencode$Cursor;)[B

    move-result-object p0

    return-object p0

    .line 230
    :cond_3
    new-instance v1, Ljava/lang/IllegalStateException;

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "\u975e\u6cd5 bencode \u6807\u8bb0 \'"

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    int-to-char v0, v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    const-string v0, "\' @"

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget p0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v1, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v1

    .line 216
    :cond_4
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "bencode \u63d0\u524d\u7ed3\u675f"

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static readBytes(Lcom/coretools/magnet/engine/Bencode$Cursor;)[B
    .locals 7

    .line 287
    iget v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    const/16 v1, 0x3a

    invoke-virtual {p0, v0, v1}, Lcom/coretools/magnet/engine/Bencode$Cursor;->findFrom(II)I

    move-result v0

    if-ltz v0, :cond_4

    .line 292
    iget v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    const-wide/16 v2, 0x0

    :goto_0
    if-ge v1, v0, :cond_2

    .line 293
    iget-object v4, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->b:[B

    aget-byte v4, v4, v1

    add-int/lit8 v4, v4, -0x30

    if-ltz v4, :cond_1

    const/16 v5, 0x9

    if-gt v4, v5, :cond_1

    const-wide/16 v5, 0xa

    mul-long/2addr v2, v5

    int-to-long v4, v4

    add-long/2addr v2, v4

    const-wide/32 v4, 0x7fffffff

    cmp-long v4, v2, v4

    if-gtz v4, :cond_0

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 299
    :cond_0
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "string \u957f\u5ea6\u6ea2\u51fa"

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 295
    :cond_1
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "string \u957f\u5ea6\u542b\u975e\u6570\u5b57\u5b57\u7b26"

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0

    :cond_2
    add-int/lit8 v0, v0, 0x1

    .line 303
    iget v1, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->end:I

    sub-int/2addr v1, v0

    int-to-long v4, v1

    cmp-long v1, v2, v4

    if-gtz v1, :cond_3

    long-to-int v1, v2

    .line 306
    new-array v2, v1, [B

    .line 307
    iget-object v3, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->b:[B

    const/4 v4, 0x0

    invoke-static {v3, v0, v2, v4, v1}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    add-int/2addr v0, v1

    .line 308
    iput v0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->pos:I

    return-object v2

    .line 304
    :cond_3
    new-instance v1, Ljava/lang/IllegalStateException;

    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "string \u8d8a\u754c: \u58f0\u660e "

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    const-string v2, "B\uff0c\u5269\u4f59 "

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget p0, p0, Lcom/coretools/magnet/engine/Bencode$Cursor;->end:I

    sub-int/2addr p0, v0

    invoke-virtual {v4, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string p0, "B"

    invoke-virtual {v4, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v1, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v1

    .line 289
    :cond_4
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v0, "string \u7f3a\u5c11 \':\'"

    invoke-direct {p0, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method public static sha1Hex([B)Ljava/lang/String;
    .locals 2

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return-object v0

    :cond_0
    :try_start_0
    const-string v1, "SHA-1"

    .line 123
    invoke-static {v1}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v1

    .line 124
    invoke-virtual {v1, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    invoke-static {p0}, Lcom/coretools/magnet/engine/Bencode;->hex([B)Ljava/lang/String;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    return-object p0

    :catchall_0
    return-object v0
.end method
