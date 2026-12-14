.class Lcom/waze/aare/NavigationPcmClient$1;
.super Ljava/lang/Object;
.source "NavigationPcmClient.java"

# interfaces
.implements Landroid/content/ServiceConnection;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/waze/aare/NavigationPcmClient;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .registers 1

    .line 40
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onServiceConnected(Landroid/content/ComponentName;Landroid/os/IBinder;)V
    .registers 3

    .line 43
    # setter for: Lcom/waze/aare/NavigationPcmClient;->binder:Landroid/os/IBinder;
    invoke-static {p2}, Lcom/waze/aare/NavigationPcmClient;->access$002(Landroid/os/IBinder;)Landroid/os/IBinder;

    .line 44
    const-string p1, "AareWazePcm"

    const-string p2, "AARE guidance bridge connected"

    invoke-static {p1, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 45
    const/4 p1, 0x0

    # setter for: Lcom/waze/aare/NavigationPcmClient;->startSent:Z
    invoke-static {p1}, Lcom/waze/aare/NavigationPcmClient;->access$102(Z)Z

    .line 46
    # invokes: Lcom/waze/aare/NavigationPcmClient;->sendStart()V
    invoke-static {}, Lcom/waze/aare/NavigationPcmClient;->access$200()V

    .line 47
    # invokes: Lcom/waze/aare/NavigationPcmClient;->flush()V
    invoke-static {}, Lcom/waze/aare/NavigationPcmClient;->access$300()V

    .line 48
    return-void
.end method

.method public onServiceDisconnected(Landroid/content/ComponentName;)V
    .registers 3

    .line 52
    const/4 p1, 0x0

    # setter for: Lcom/waze/aare/NavigationPcmClient;->binder:Landroid/os/IBinder;
    invoke-static {p1}, Lcom/waze/aare/NavigationPcmClient;->access$002(Landroid/os/IBinder;)Landroid/os/IBinder;

    .line 53
    const/4 p1, 0x0

    # setter for: Lcom/waze/aare/NavigationPcmClient;->startSent:Z
    invoke-static {p1}, Lcom/waze/aare/NavigationPcmClient;->access$102(Z)Z

    .line 54
    const-string p1, "AareWazePcm"

    const-string v0, "AARE guidance bridge disconnected"

    invoke-static {p1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 55
    return-void
.end method
