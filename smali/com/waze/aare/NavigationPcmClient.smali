.class public final Lcom/waze/aare/NavigationPcmClient;
.super Ljava/lang/Object;
.source "NavigationPcmClient.java"


# static fields
.field private static final ACTION:Ljava/lang/String; = "net.prototux.aare.audio.INavigationPcm"

.field private static final CLASS:Ljava/lang/String; = "net.prototux.aare.audio.NavigationPcmService"

.field private static final PACKAGE:Ljava/lang/String; = "net.prototux.aare"

.field private static final TAG:Ljava/lang/String; = "AareWazePcm"

.field private static final TOKEN:Ljava/lang/String; = "aare-waze-guidance-2026"

.field private static final TRANSACTION_FEED:I = 0x2

.field private static final TRANSACTION_PROMPT_DONE:I = 0x3

.field private static final TRANSACTION_START:I = 0x1

.field private static volatile binder:Landroid/os/IBinder;

.field private static final connection:Landroid/content/ServiceConnection;

.field private static final lock:Ljava/lang/Object;

.field private static volatile loggedNoBinder:Z

.field private static final pending:Ljava/util/ArrayList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayList<",
            "[B>;"
        }
    .end annotation
.end field

.field private static sourceChannels:I

.field private static sourceRate:I

.field private static volatile startSent:Z


# direct methods
.method static constructor <clinit>()V
    .registers 1

    .line 32
    const v0, 0xbb80

    sput v0, Lcom/waze/aare/NavigationPcmClient;->sourceRate:I

    .line 33
    const/4 v0, 0x2

    sput v0, Lcom/waze/aare/NavigationPcmClient;->sourceChannels:I

    .line 37
    new-instance v0, Ljava/lang/Object;

    invoke-direct {v0}, Ljava/lang/Object;-><init>()V

    sput-object v0, Lcom/waze/aare/NavigationPcmClient;->lock:Ljava/lang/Object;

    .line 38
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    sput-object v0, Lcom/waze/aare/NavigationPcmClient;->pending:Ljava/util/ArrayList;

    .line 40
    new-instance v0, Lcom/waze/aare/NavigationPcmClient$1;

    invoke-direct {v0}, Lcom/waze/aare/NavigationPcmClient$1;-><init>()V

    sput-object v0, Lcom/waze/aare/NavigationPcmClient;->connection:Landroid/content/ServiceConnection;

    return-void
.end method

.method private constructor <init>()V
    .registers 1

    .line 58
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 59
    return-void
.end method

.method static synthetic access$002(Landroid/os/IBinder;)Landroid/os/IBinder;
    .registers 1

    .line 20
    sput-object p0, Lcom/waze/aare/NavigationPcmClient;->binder:Landroid/os/IBinder;

    return-object p0
.end method

.method static synthetic access$102(Z)Z
    .registers 1

    .line 20
    sput-boolean p0, Lcom/waze/aare/NavigationPcmClient;->startSent:Z

    return p0
.end method

.method static synthetic access$200()V
    .registers 0

    .line 20
    invoke-static {}, Lcom/waze/aare/NavigationPcmClient;->sendStart()V

    return-void
.end method

.method static synthetic access$300()V
    .registers 0

    .line 20
    invoke-static {}, Lcom/waze/aare/NavigationPcmClient;->flush()V

    return-void
.end method

.method public static configure(II)V
    .registers 3

    .line 80
    if-lez p0, :cond_4

    sput p0, Lcom/waze/aare/NavigationPcmClient;->sourceRate:I

    .line 81
    :cond_4
    if-lez p1, :cond_8

    sput p1, Lcom/waze/aare/NavigationPcmClient;->sourceChannels:I

    .line 82
    :cond_8
    const/4 p0, 0x0

    sput-boolean p0, Lcom/waze/aare/NavigationPcmClient;->startSent:Z

    .line 83
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "configure "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    sget v0, Lcom/waze/aare/NavigationPcmClient;->sourceRate:I

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " Hz / "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    sget v0, Lcom/waze/aare/NavigationPcmClient;->sourceChannels:I

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " ch, binder="

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    sget-object v0, Lcom/waze/aare/NavigationPcmClient;->binder:Landroid/os/IBinder;

    if-eqz v0, :cond_33

    const/4 p0, 0x1

    :cond_33
    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const-string p1, "AareWazePcm"

    invoke-static {p1, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 84
    invoke-static {}, Lcom/waze/aare/NavigationPcmClient;->sendStart()V

    .line 85
    return-void
.end method

.method public static done()V
    .registers 2

    .line 107
    const/4 v0, 0x3

    const/4 v1, 0x0

    invoke-static {v0, v1}, Lcom/waze/aare/NavigationPcmClient;->transact(ILandroid/os/Parcel;)V

    .line 108
    return-void
.end method

.method public static feed([B)V
    .registers 5

    .line 89
    if-eqz p0, :cond_51

    array-length v0, p0

    if-nez v0, :cond_6

    goto :goto_51

    .line 90
    :cond_6
    sget-object v0, Lcom/waze/aare/NavigationPcmClient;->binder:Landroid/os/IBinder;

    if-nez v0, :cond_30

    sget-boolean v0, Lcom/waze/aare/NavigationPcmClient;->loggedNoBinder:Z

    if-nez v0, :cond_30

    .line 91
    const/4 v0, 0x1

    sput-boolean v0, Lcom/waze/aare/NavigationPcmClient;->loggedNoBinder:Z

    .line 92
    const-string v0, "AareWazePcm"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "PCM arrived before binder; queuing "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    array-length v2, p0

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " bytes"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 94
    :cond_30
    sget-object v0, Lcom/waze/aare/NavigationPcmClient;->binder:Landroid/os/IBinder;

    if-nez v0, :cond_4d

    .line 95
    sget-object v0, Lcom/waze/aare/NavigationPcmClient;->lock:Ljava/lang/Object;

    monitor-enter v0

    .line 97
    :try_start_37
    sget-object v1, Lcom/waze/aare/NavigationPcmClient;->pending:Ljava/util/ArrayList;

    invoke-virtual {v1}, Ljava/util/ArrayList;->size()I

    move-result v2

    const/16 v3, 0xc8

    if-le v2, v3, :cond_45

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Ljava/util/ArrayList;->remove(I)Ljava/lang/Object;

    .line 98
    :cond_45
    invoke-virtual {v1, p0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 99
    monitor-exit v0

    .line 100
    return-void

    .line 99
    :catchall_4a
    move-exception p0

    monitor-exit v0
    :try_end_4c
    .catchall {:try_start_37 .. :try_end_4c} :catchall_4a

    throw p0

    .line 102
    :cond_4d
    invoke-static {p0}, Lcom/waze/aare/NavigationPcmClient;->sendFeed([B)V

    .line 103
    return-void

    .line 89
    :cond_51
    :goto_51
    return-void
.end method

.method private static flush()V
    .registers 3

    .line 112
    sget-object v0, Lcom/waze/aare/NavigationPcmClient;->lock:Ljava/lang/Object;

    monitor-enter v0

    .line 113
    :try_start_3
    sget-object v1, Lcom/waze/aare/NavigationPcmClient;->pending:Ljava/util/ArrayList;

    invoke-virtual {v1}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_d

    monitor-exit v0

    return-void

    .line 114
    :cond_d
    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2, v1}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 115
    invoke-virtual {v1}, Ljava/util/ArrayList;->clear()V

    .line 116
    monitor-exit v0
    :try_end_16
    .catchall {:try_start_3 .. :try_end_16} :catchall_2b

    .line 117
    invoke-virtual {v2}, Ljava/util/ArrayList;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_1a
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_2a

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [B

    invoke-static {v1}, Lcom/waze/aare/NavigationPcmClient;->sendFeed([B)V

    goto :goto_1a

    .line 118
    :cond_2a
    return-void

    .line 116
    :catchall_2b
    move-exception v1

    :try_start_2c
    monitor-exit v0
    :try_end_2d
    .catchall {:try_start_2c .. :try_end_2d} :catchall_2b

    goto :goto_2f

    :goto_2e
    throw v1

    :goto_2f
    goto :goto_2e
.end method

.method public static init(Landroid/content/Context;)V
    .registers 6

    .line 63
    const-string v0, "AareWazePcm"

    if-nez p0, :cond_a

    .line 64
    const-string p0, "init called with null context"

    invoke-static {v0, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 65
    return-void

    .line 68
    :cond_a
    :try_start_a
    invoke-virtual {p0}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object p0

    .line 69
    new-instance v1, Landroid/content/Intent;

    const-string v2, "net.prototux.aare.audio.INavigationPcm"

    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 70
    new-instance v2, Landroid/content/ComponentName;

    const-string v3, "net.prototux.aare"

    const-string v4, "net.prototux.aare.audio.NavigationPcmService"

    invoke-direct {v2, v3, v4}, Landroid/content/ComponentName;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/content/Intent;->setComponent(Landroid/content/ComponentName;)Landroid/content/Intent;

    .line 71
    sget-object v2, Lcom/waze/aare/NavigationPcmClient;->connection:Landroid/content/ServiceConnection;

    const/4 v3, 0x1

    invoke-virtual {p0, v1, v2, v3}, Landroid/content/Context;->bindService(Landroid/content/Intent;Landroid/content/ServiceConnection;I)Z

    move-result p0

    .line 72
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "init called; bindService returned "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_3e
    .catchall {:try_start_a .. :try_end_3e} :catchall_3f

    .line 75
    goto :goto_56

    .line 73
    :catchall_3f
    move-exception p0

    .line 74
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "AARE guidance bridge not available: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {v0, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 76
    :goto_56
    return-void
.end method

.method private static sendFeed([B)V
    .registers 3

    .line 135
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object v0

    .line 137
    :try_start_4
    const-string v1, "net.prototux.aare.audio.INavigationPcm"

    invoke-virtual {v0, v1}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V

    .line 138
    invoke-virtual {v0, p0}, Landroid/os/Parcel;->writeByteArray([B)V

    .line 139
    const/4 p0, 0x2

    invoke-static {p0, v0}, Lcom/waze/aare/NavigationPcmClient;->transact(ILandroid/os/Parcel;)V
    :try_end_10
    .catchall {:try_start_4 .. :try_end_10} :catchall_15

    .line 141
    invoke-virtual {v0}, Landroid/os/Parcel;->recycle()V

    .line 142
    nop

    .line 143
    return-void

    .line 141
    :catchall_15
    move-exception p0

    invoke-virtual {v0}, Landroid/os/Parcel;->recycle()V

    .line 142
    throw p0
.end method

.method private static sendStart()V
    .registers 2

    .line 121
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object v0

    .line 123
    :try_start_4
    const-string v1, "net.prototux.aare.audio.INavigationPcm"

    invoke-virtual {v0, v1}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V

    .line 124
    const-string v1, "aare-waze-guidance-2026"

    invoke-virtual {v0, v1}, Landroid/os/Parcel;->writeString(Ljava/lang/String;)V

    .line 125
    sget v1, Lcom/waze/aare/NavigationPcmClient;->sourceRate:I

    invoke-virtual {v0, v1}, Landroid/os/Parcel;->writeInt(I)V

    .line 126
    sget v1, Lcom/waze/aare/NavigationPcmClient;->sourceChannels:I

    invoke-virtual {v0, v1}, Landroid/os/Parcel;->writeInt(I)V

    .line 127
    const/4 v1, 0x1

    invoke-static {v1, v0}, Lcom/waze/aare/NavigationPcmClient;->transact(ILandroid/os/Parcel;)V

    .line 128
    sput-boolean v1, Lcom/waze/aare/NavigationPcmClient;->startSent:Z
    :try_end_1e
    .catchall {:try_start_4 .. :try_end_1e} :catchall_23

    .line 130
    invoke-virtual {v0}, Landroid/os/Parcel;->recycle()V

    .line 131
    nop

    .line 132
    return-void

    .line 130
    :catchall_23
    move-exception v1

    invoke-virtual {v0}, Landroid/os/Parcel;->recycle()V

    .line 131
    throw v1
.end method

.method private static transact(ILandroid/os/Parcel;)V
    .registers 6

    .line 146
    sget-object v0, Lcom/waze/aare/NavigationPcmClient;->binder:Landroid/os/IBinder;

    .line 147
    if-nez v0, :cond_5

    return-void

    .line 148
    :cond_5
    nop

    .line 149
    if-nez p1, :cond_13

    .line 150
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object p1

    .line 151
    const-string v1, "net.prototux.aare.audio.INavigationPcm"

    invoke-virtual {p1, v1}, Landroid/os/Parcel;->writeInterfaceToken(Ljava/lang/String;)V

    .line 152
    move-object v1, p1

    goto :goto_14

    .line 149
    :cond_13
    const/4 v1, 0x0

    .line 154
    :goto_14
    invoke-static {}, Landroid/os/Parcel;->obtain()Landroid/os/Parcel;

    move-result-object v2

    .line 156
    const/4 v3, 0x0

    :try_start_19
    invoke-interface {v0, p0, p1, v2, v3}, Landroid/os/IBinder;->transact(ILandroid/os/Parcel;Landroid/os/Parcel;I)Z

    .line 157
    invoke-virtual {v2}, Landroid/os/Parcel;->readException()V
    :try_end_1f
    .catch Landroid/os/RemoteException; {:try_start_19 .. :try_end_1f} :catch_2c
    .catch Ljava/lang/RuntimeException; {:try_start_19 .. :try_end_1f} :catch_2a
    .catchall {:try_start_19 .. :try_end_1f} :catchall_28

    .line 161
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V

    .line 162
    if-eqz v1, :cond_4b

    :goto_24
    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V

    goto :goto_4b

    .line 161
    :catchall_28
    move-exception p0

    goto :goto_4c

    .line 158
    :catch_2a
    move-exception p0

    goto :goto_2d

    :catch_2c
    move-exception p0

    .line 159
    :goto_2d
    :try_start_2d
    const-string p1, "AareWazePcm"

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "AARE guidance bridge call failed: "

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p1, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_45
    .catchall {:try_start_2d .. :try_end_45} :catchall_28

    .line 161
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V

    .line 162
    if-eqz v1, :cond_4b

    goto :goto_24

    .line 164
    :cond_4b
    :goto_4b
    return-void

    .line 161
    :goto_4c
    invoke-virtual {v2}, Landroid/os/Parcel;->recycle()V

    .line 162
    if-eqz v1, :cond_54

    invoke-virtual {v1}, Landroid/os/Parcel;->recycle()V

    .line 163
    :cond_54
    goto :goto_56

    :goto_55
    throw p0

    :goto_56
    goto :goto_55
.end method
