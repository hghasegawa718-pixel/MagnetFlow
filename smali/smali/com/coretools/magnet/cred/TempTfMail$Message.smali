.class public Lcom/coretools/magnet/cred/TempTfMail$Message;
.super Ljava/lang/Object;
.source "TempTfMail.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/coretools/magnet/cred/TempTfMail;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "Message"
.end annotation


# instance fields
.field public body:Ljava/lang/String;

.field public bodyContentType:Ljava/lang/String;

.field public from:Ljava/lang/String;

.field public subject:Ljava/lang/String;


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 35
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method
