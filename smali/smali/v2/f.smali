.class public Lv2/f;
.super Lv2/b$a;
.source ""


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Lv2/b$a;-><init>()V

    return-void
.end method


# virtual methods
.method public a(JLcom/yicu/yichujifa/pro/downplugin/param/UrlQuickInfo;)I
    .registers 4

    const/16 p1, 0xf

    new-array p1, p1, [B

    fill-array-data p1, :array_12

    const/4 p2, 0x2

    new-array p2, p2, [B

    fill-array-data p2, :array_1e

    invoke-static {p1, p2}, Lv2/d;->a([B[B)Ljava/lang/String;

    const/4 p1, 0x0

    return p1

    :array_12
    .array-data 1
        -0x73t
        0x4dt
        -0x62t
        0x7dt
        -0x68t
        0x44t
        -0x45t
        0x5dt
        -0x7dt
        0x4bt
        -0x7ft
        0x61t
        -0x7ct
        0x4et
        -0x7bt
    .end array-data

    :array_1e
    .array-data 1
        -0x16t
        0x28t
    .end array-data
.end method

.method public b()V
    .registers 3

    const/4 v0, 0x4

    new-array v0, v0, [B

    fill-array-data v0, :array_18

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_1e

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lcom/blankj/utilcode/util/g;->a()Landroid/app/Application;

    move-result-object v0

    invoke-static {v0}, Lr2/i;->m(Landroid/content/Context;)I

    return-void

    nop

    :array_18
    .array-data 1
        -0x71t
        0x44t
        -0x71t
        0x5et
    .end array-data

    :array_1e
    .array-data 1
        -0x1at
        0x2at
    .end array-data
.end method

.method public c(J)Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;
    .registers 5

    const/16 v0, 0xb

    new-array v0, v0, [B

    fill-array-data v0, :array_22

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_2c

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v0

    invoke-virtual {v0, p1, p2}, Lr2/i;->k(J)Lcom/xunlei/downloadlib/parameter/XLTaskInfo;

    move-result-object p1

    if-eqz p1, :cond_1f

    invoke-static {p1}, Lv2/c;->d(Lcom/xunlei/downloadlib/parameter/XLTaskInfo;)Lcom/yicu/yichujifa/pro/downplugin/param/XLTaskInfo;

    move-result-object p1

    return-object p1

    :cond_1f
    const/4 p1, 0x0

    return-object p1

    nop

    :array_22
    .array-data 1
        0x1dt
        0x10t
        0xet
        0x21t
        0x1bt
        0x6t
        0x11t
        0x3ct
        0x14t
        0x13t
        0x15t
    .end array-data

    :array_2c
    .array-data 1
        0x7at
        0x75t
    .end array-data
.end method

.method public d(Ljava/lang/String;)Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;
    .registers 4

    const/16 v0, 0xe

    new-array v0, v0, [B

    fill-array-data v0, :array_22

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_2e

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v0

    invoke-virtual {v0, p1}, Lr2/i;->l(Ljava/lang/String;)Lcom/xunlei/downloadlib/parameter/TorrentInfo;

    move-result-object p1

    if-eqz p1, :cond_1f

    invoke-static {p1}, Lv2/c;->c(Lcom/xunlei/downloadlib/parameter/TorrentInfo;)Lcom/yicu/yichujifa/pro/downplugin/param/TorrentInfo;

    move-result-object p1

    return-object p1

    :cond_1f
    const/4 p1, 0x0

    return-object p1

    nop

    :array_22
    .array-data 1
        -0x33t
        0x9t
        -0x22t
        0x38t
        -0x3bt
        0x1et
        -0x28t
        0x9t
        -0x3ct
        0x18t
        -0x1dt
        0x2t
        -0x34t
        0x3t
    .end array-data

    nop

    :array_2e
    .array-data 1
        -0x56t
        0x6ct
    .end array-data
.end method

.method public e(Ljava/lang/String;)Ljava/lang/String;
    .registers 4

    const/16 v0, 0x10

    new-array v0, v0, [B

    fill-array-data v0, :array_1a

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_26

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/h;->r()Lr2/h;

    move-result-object v0

    invoke-virtual {v0, p1}, Lr2/h;->G(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1

    nop

    :array_1a
    .array-data 1
        0x78t
        -0x7ct
        0x7at
        -0x6at
        0x6dt
        -0x69t
        0x5ct
        -0x73t
        0x7dt
        -0x75t
        0x6ct
        -0x80t
        0x7at
        -0x50t
        0x7at
        -0x77t
    .end array-data

    :array_26
    .array-data 1
        0x8t
        -0x1bt
    .end array-data
.end method

.method public f(Ljava/lang/String;)Ljava/lang/String;
    .registers 4

    const/16 v0, 0xb

    new-array v0, v0, [B

    fill-array-data v0, :array_1a

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_24

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v0

    invoke-virtual {v0, p1}, Lr2/i;->j(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1

    nop

    :array_1a
    .array-data 1
        -0x4dt
        0x10t
        -0x60t
        0x39t
        -0x45t
        0x16t
        -0x4bt
        0x19t
        -0x7ft
        0x7t
        -0x48t
    .end array-data

    :array_24
    .array-data 1
        -0x2ct
        0x75t
    .end array-data
.end method

.method public g(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J
    .registers 14

    const/16 v0, 0xe

    new-array v0, v0, [B

    fill-array-data v0, :array_26

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_32

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    :try_start_10
    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v2

    move-object v3, p1

    move-object v4, p2

    move-object v5, p3

    move-object v6, p4

    move v7, p5

    invoke-virtual/range {v2 .. v7}, Lr2/i;->b(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J

    move-result-wide p1
    :try_end_1d
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_1d} :catch_1e

    return-wide p1

    :catch_1e
    move-exception p1

    invoke-virtual {p1}, Ljava/lang/Exception;->printStackTrace()V

    const-wide/16 p1, -0x1

    return-wide p1

    nop

    :array_26
    .array-data 1
        0x6ft
        0x30t
        0x6at
        0x0t
        0x66t
        0x21t
        0x60t
        0x30t
        0x6bt
        0x26t
        0x5at
        0x35t
        0x7dt
        0x3ft
    .end array-data

    nop

    :array_32
    .array-data 1
        0xet
        0x54t
    .end array-data
.end method

.method public h(J)V
    .registers 5

    const/16 v0, 0x8

    new-array v0, v0, [B

    fill-array-data v0, :array_18

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_20

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v0

    invoke-virtual {v0, p1, p2}, Lr2/i;->n(J)V

    return-void

    :array_18
    .array-data 1
        0x36t
        -0x4et
        0x2at
        -0x4at
        0x11t
        -0x59t
        0x36t
        -0x53t
    .end array-data

    :array_20
    .array-data 1
        0x45t
        -0x3at
    .end array-data
.end method

.method public i(JI)Lcom/yicu/yichujifa/pro/downplugin/param/BtSubTaskDetail;
    .registers 6

    const/16 v0, 0x10

    new-array v0, v0, [B

    fill-array-data v0, :array_22

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_2e

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v0

    invoke-virtual {v0, p1, p2, p3}, Lr2/i;->f(JI)Lcom/xunlei/downloadlib/parameter/BtSubTaskDetail;

    move-result-object p1

    if-eqz p1, :cond_1f

    invoke-static {p1}, Lv2/c;->a(Lcom/xunlei/downloadlib/parameter/BtSubTaskDetail;)Lcom/yicu/yichujifa/pro/downplugin/param/BtSubTaskDetail;

    move-result-object p1

    return-object p1

    :cond_1f
    const/4 p1, 0x0

    return-object p1

    nop

    :array_22
    .array-data 1
        -0x4ft
        0x13t
        -0x5et
        0x34t
        -0x5et
        0x25t
        -0x5dt
        0x14t
        -0x7et
        0x17t
        -0x5bt
        0x1dt
        -0x61t
        0x18t
        -0x50t
        0x19t
    .end array-data

    :array_2e
    .array-data 1
        -0x2at
        0x76t
    .end array-data
.end method

.method public j(Ljava/lang/String;Ljava/lang/String;[I)J
    .registers 6

    const/16 v0, 0xe

    new-array v0, v0, [B

    fill-array-data v0, :array_1a

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_26

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v0

    invoke-virtual {v0, p1, p2, p3}, Lr2/i;->c(Ljava/lang/String;Ljava/lang/String;[I)J

    move-result-wide p1

    return-wide p1

    nop

    :array_1a
    .array-data 1
        -0x1t
        -0x31t
        -0x6t
        -0x1t
        -0xft
        -0x27t
        -0x14t
        -0x32t
        -0x10t
        -0x21t
        -0x36t
        -0x36t
        -0x13t
        -0x40t
    .end array-data

    nop

    :array_26
    .array-data 1
        -0x62t
        -0x55t
    .end array-data
.end method

.method public k(Ljava/lang/String;)Ljava/lang/String;
    .registers 4

    const/16 v0, 0xb

    new-array v0, v0, [B

    fill-array-data v0, :array_1a

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_24

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v0

    invoke-virtual {v0, p1}, Lr2/i;->h(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1

    nop

    :array_1a
    .array-data 1
        -0x45t
        0xct
        -0x58t
        0x2ft
        -0x4bt
        0x5t
        -0x47t
        0x27t
        -0x43t
        0x4t
        -0x47t
    .end array-data

    :array_24
    .array-data 1
        -0x24t
        0x69t
    .end array-data
.end method

.method public l(JLjava/lang/String;)V
    .registers 6

    const/16 v0, 0xa

    new-array v0, v0, [B

    fill-array-data v0, :array_18

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_22

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v0

    invoke-virtual {v0, p1, p2, p3}, Lr2/i;->e(JLjava/lang/String;)V

    return-void

    :array_18
    .array-data 1
        0x6bt
        0x6bt
        0x63t
        0x6bt
        0x7bt
        0x6bt
        0x5bt
        0x6ft
        0x7ct
        0x65t
    .end array-data

    nop

    :array_22
    .array-data 1
        0xft
        0xet
    .end array-data
.end method

.method public m(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J
    .registers 16

    const/16 v0, 0x10

    new-array v0, v0, [B

    fill-array-data v0, :array_20

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_2c

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v2

    move-object v3, p1

    move-object v4, p2

    move-object v5, p3

    move-object v6, p4

    move-object v7, p5

    move v8, p6

    invoke-virtual/range {v2 .. v8}, Lr2/i;->d(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J

    move-result-wide p1

    return-wide p1

    nop

    :array_20
    .array-data 1
        -0x7at
        0x29t
        -0x7dt
        0x1bt
        -0x78t
        0x29t
        -0x5ct
        0x22t
        -0x78t
        0x26t
        -0x72t
        0x28t
        -0x4dt
        0x2ct
        -0x6ct
        0x26t
    .end array-data

    :array_2c
    .array-data 1
        -0x19t
        0x4dt
    .end array-data
.end method

.method public n(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J
    .registers 9

    const/16 v0, 0x14

    new-array v0, v0, [B

    fill-array-data v0, :array_16

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_24

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    invoke-virtual/range {p0 .. p6}, Lv2/f;->n(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)J

    move-result-wide p1

    return-wide p1

    nop

    :array_16
    .array-data 1
        0x18t
        0x1dt
        0x1dt
        0x2dt
        0x11t
        0xct
        0x17t
        0x1dt
        0x1ct
        0xbt
        0x3at
        0x16t
        0x16t
        0x12t
        0x10t
        0x1ct
        0x2dt
        0x18t
        0xat
        0x12t
    .end array-data

    :array_24
    .array-data 1
        0x79t
        0x79t
    .end array-data
.end method

.method public o(Ljava/lang/String;I)V
    .registers 3

    invoke-static {p1}, Lr2/e;->c(Ljava/lang/String;)V

    invoke-static {p2}, Lr2/e;->d(I)V

    return-void
.end method

.method public p(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)J
    .registers 6

    const/16 v0, 0xd

    new-array v0, v0, [B

    fill-array-data v0, :array_20

    const/4 v1, 0x2

    new-array v1, v1, [B

    fill-array-data v1, :array_2c

    invoke-static {v0, v1}, Lv2/d;->a([B[B)Ljava/lang/String;

    :try_start_10
    invoke-static {}, Lr2/i;->i()Lr2/i;

    move-result-object v0

    invoke-virtual {v0, p1, p2, p3}, Lr2/i;->a(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)J

    move-result-wide p1
    :try_end_18
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_18} :catch_19

    return-wide p1

    :catch_19
    move-exception p1

    invoke-virtual {p1}, Ljava/lang/Exception;->printStackTrace()V

    const-wide/16 p1, -0x1

    return-wide p1

    :array_20
    .array-data 1
        0x6ct
        0x52t
        0x69t
        0x7bt
        0x6ct
        0x51t
        0x63t
        0x53t
        0x79t
        0x62t
        0x6ct
        0x45t
        0x66t
    .end array-data

    nop

    :array_2c
    .array-data 1
        0xdt
        0x36t
    .end array-data
.end method
