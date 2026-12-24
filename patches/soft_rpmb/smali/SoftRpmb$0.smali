.class public final synthetic Lcom/oplus/settings/privacy/sdk/SoftRpmb$0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/function/Predicate;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lcom/oplus/settings/privacy/sdk/SoftRpmb;"
    method = "lambda$processCmdV2$0"
    proto = "(Ljava/lang/String;Ljava/lang/Object;)Z"
.end annotation


# instance fields
.field public final synthetic f$0:Ljava/lang/String;


# direct methods
.method public synthetic constructor <init>(Ljava/lang/String;)V
    .registers 2

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/oplus/settings/privacy/sdk/SoftRpmb$0;->f$0:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method public final test(Ljava/lang/Object;)Z
    .registers 3

    .line 0
    iget-object v0, p0, Lcom/oplus/settings/privacy/sdk/SoftRpmb$0;->f$0:Ljava/lang/String;

    invoke-static {v0, p1}, Lcom/oplus/settings/privacy/sdk/SoftRpmb;->lambda$processCmdV2$0(Ljava/lang/String;Ljava/lang/Object;)Z

    move-result p1

    return p1
.end method
