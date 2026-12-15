.class public final Lv2/d;
.super Ljava/lang/Object;
.source ""


# static fields
.field public static final a:Lg1/a;


# direct methods
.method public static constructor <clinit>()V
    .registers 1

    new-instance v0, Lg1/a;

    invoke-direct {v0}, Lg1/a;-><init>()V

    sput-object v0, Lv2/d;->a:Lg1/a;

    return-void
.end method

.method public static a([B[B)Ljava/lang/String;
    .registers 3

    sget-object v0, Lv2/d;->a:Lg1/a;

    invoke-virtual {v0, p0, p1}, Lg1/a;->a([B[B)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method
