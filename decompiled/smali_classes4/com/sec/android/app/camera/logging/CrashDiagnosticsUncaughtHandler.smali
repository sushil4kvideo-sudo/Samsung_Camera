.class public final Lcom/sec/android/app/camera/logging/CrashDiagnosticsUncaughtHandler;
.super Ljava/lang/Object;
.implements Ljava/lang/Thread$UncaughtExceptionHandler;

.field private final previous:Ljava/lang/Thread$UncaughtExceptionHandler;

.method public constructor <init>(Ljava/lang/Thread$UncaughtExceptionHandler;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/sec/android/app/camera/logging/CrashDiagnosticsUncaughtHandler;->previous:Ljava/lang/Thread$UncaughtExceptionHandler;
    return-void
.end method

.method public uncaughtException(Ljava/lang/Thread;Ljava/lang/Throwable;)V
    .locals 2

    :try_start_crash
    invoke-static {p1, p2}, Lcom/sec/android/app/camera/logging/CrashDiagnostics;->recordCrash(Ljava/lang/Thread;Ljava/lang/Throwable;)V
    invoke-static {}, Lcom/sec/android/app/camera/logging/CrashDiagnostics;->launchCrashScreen()V
    :try_end_crash
    goto :delegate_previous

    :catch_record
    move-exception v1

    :delegate_previous
    iget-object v0, p0, Lcom/sec/android/app/camera/logging/CrashDiagnosticsUncaughtHandler;->previous:Ljava/lang/Thread$UncaughtExceptionHandler;
    if-eqz v0, :fallback_terminate
    invoke-interface {v0, p1, p2}, Ljava/lang/Thread$UncaughtExceptionHandler;->uncaughtException(Ljava/lang/Thread;Ljava/lang/Throwable;)V
    return-void

    :fallback_terminate
    invoke-static {}, Landroid/os/Process;->myPid()I
    move-result v0
    invoke-static {v0}, Landroid/os/Process;->killProcess(I)V
    const/16 v0, 0xa
    invoke-static {v0}, Ljava/lang/System;->exit(I)V
    return-void

    .catch Ljava/lang/Throwable; {:try_start_crash .. :try_end_crash} :catch_record
.end method