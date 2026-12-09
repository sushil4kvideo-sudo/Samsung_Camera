.class public Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;
.super Ljava/lang/Object;
.source "r8-map-id-aa6f1b291c3c61cfcd6789b6e7a5a9eb2a9a1dbb0191cdf7809940f7831e7f21"

# interfaces
.implements Lcom/sec/android/app/camera/engine/interfaces/CameraDeviceStateListener;


# instance fields
.field private final mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;


# direct methods
.method public constructor <init>(Lcom/sec/android/app/camera/engine/CommonEngine;)V
    .locals 0

    .line 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 2
    .line 3
    .line 4
    iput-object p1, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;

    .line 5
    .line 6
    return-void
.end method


# virtual methods
.method public onClosed()V
    .locals 2

    .line 1
    const-string v0, "CloseCameraRequest"

    .line 2
    .line 3
    const/4 v1, 0x0

    .line 4
    invoke-static {v0, v1}, Lcom/sec/android/app/TraceWrapper;->asyncTraceEnd(Ljava/lang/String;I)V

    .line 5
    .line 6
    .line 7
    const-string v0, "Device - CloseCameraRequest"

    .line 8
    .line 9
    invoke-static {v0, v1}, Lcom/sec/android/app/camera/util/PerformanceLog;->log(Ljava/lang/String;Z)V

    .line 10
    .line 11
    .line 12
    iget-object p0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;

    .line 13
    .line 14
    sget-object v0, Lcom/sec/android/app/camera/engine/interfaces/RequestId;->CLOSE_CAMERA:Lcom/sec/android/app/camera/engine/interfaces/RequestId;

    .line 15
    .line 16
    invoke-virtual {p0, v0}, Lcom/sec/android/app/camera/engine/CommonEngine;->notifyRequest(Lcom/sec/android/app/camera/engine/interfaces/RequestId;)V

    .line 17
    .line 18
    .line 19
    return-void
.end method

.method public onDisconnected()V
    .locals 1

    .line 1
    iget-object v0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;

    .line 2
    .line 3
    invoke-virtual {v0}, Lcom/sec/android/app/camera/engine/CommonEngine;->interruptCaptureRequest()V

    .line 4
    .line 5
    .line 6
    iget-object p0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;

    .line 7
    .line 8
    const/4 v0, -0x7

    .line 9
    invoke-virtual {p0, v0}, Lcom/sec/android/app/camera/engine/CommonEngine;->handleCameraError(I)V

    .line 10
    .line 11
    .line 12
    return-void
.end method

.method public onError(I)V
    .locals 2

    # Persist the raw HAL callback before engine state is modified.
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "CameraDeviceStateEventListener.onError callbackCode="
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    invoke-static {v0}, Lcom/sec/android/app/camera/logging/CrashDiagnostics;->recordEvent(Ljava/lang/String;)V
    invoke-static {}, Lcom/sec/android/app/camera/logging/CrashDiagnostics;->launchCrashScreen()V

    iget-object v0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;
    invoke-virtual {v0}, Lcom/sec/android/app/camera/engine/CommonEngine;->interruptCaptureRequest()V

    iget-object v0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;
    sget-object v1, Lcom/sec/android/app/camera/engine/interfaces/RequestId;->OPEN_CAMERA:Lcom/sec/android/app/camera/engine/interfaces/RequestId;
    invoke-virtual {v0, v1}, Lcom/sec/android/app/camera/engine/CommonEngine;->interruptRequest(Lcom/sec/android/app/camera/engine/interfaces/RequestId;)V

    iget-object v0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;
    invoke-virtual {v0, v1}, Lcom/sec/android/app/camera/engine/CommonEngine;->notifyRequest(Lcom/sec/android/app/camera/engine/interfaces/RequestId;)V

    const/4 v0, 0x1
    if-eq p1, v0, :error_in_use
    const/4 v0, 0x2
    if-eq p1, v0, :error_in_use
    const/4 v0, 0x3
    if-eq p1, v0, :error_disabled
    const/4 v0, 0x4
    if-eq p1, v0, :error_device
    const/4 v0, 0x5
    if-eq p1, v0, :error_service
    const/16 v0, 0x7d0
    if-eq p1, v0, :error_esd

    # Unknown vendor/HAL values (including -20) must not be silently ignored.
    iget-object p0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;
    const/4 p1, -0x5
    invoke-virtual {p0, p1}, Lcom/sec/android/app/camera/engine/CommonEngine;->handleCameraError(I)V
    return-void

    :error_esd
    iget-object p0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;
    invoke-virtual {p0}, Lcom/sec/android/app/camera/engine/CommonEngine;->handleEsdError()V
    return-void

    :error_service
    iget-object p0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;
    const/4 p1, -0x6
    invoke-virtual {p0, p1}, Lcom/sec/android/app/camera/engine/CommonEngine;->handleCameraError(I)V
    return-void

    :error_device
    iget-object p0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;
    const/4 p1, -0x5
    invoke-virtual {p0, p1}, Lcom/sec/android/app/camera/engine/CommonEngine;->handleCameraError(I)V
    return-void

    :error_disabled
    iget-object p0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;
    const/4 p1, -0x4
    invoke-virtual {p0, p1}, Lcom/sec/android/app/camera/engine/CommonEngine;->handleCameraError(I)V
    return-void

    :error_in_use
    iget-object p0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;
    const/4 p1, -0x3
    invoke-virtual {p0, p1}, Lcom/sec/android/app/camera/engine/CommonEngine;->handleCameraError(I)V
    return-void
.end method

.method public onOpened()V
    .locals 2

    .line 1
    const-string v0, "OpenCameraRequest"

    .line 2
    .line 3
    const/4 v1, 0x0

    .line 4
    invoke-static {v0, v1}, Lcom/sec/android/app/TraceWrapper;->asyncTraceEnd(Ljava/lang/String;I)V

    .line 5
    .line 6
    .line 7
    const-string v0, "Device - OpenCameraRequest"

    .line 8
    .line 9
    invoke-static {v0, v1}, Lcom/sec/android/app/camera/util/PerformanceLog;->log(Ljava/lang/String;Z)V

    .line 10
    .line 11
    .line 12
    iget-object p0, p0, Lcom/sec/android/app/camera/engine/CameraDeviceStateEventListener;->mEngine:Lcom/sec/android/app/camera/engine/CommonEngine;

    .line 13
    .line 14
    sget-object v0, Lcom/sec/android/app/camera/engine/interfaces/RequestId;->OPEN_CAMERA:Lcom/sec/android/app/camera/engine/interfaces/RequestId;

    .line 15
    .line 16
    invoke-virtual {p0, v0}, Lcom/sec/android/app/camera/engine/CommonEngine;->notifyRequest(Lcom/sec/android/app/camera/engine/interfaces/RequestId;)V

    .line 17
    .line 18
    .line 19
    return-void
.end method
