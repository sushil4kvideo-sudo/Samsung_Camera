.class public Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;
.super Landroid/app/Activity;
.implements Landroid/view/View$OnClickListener;

.field private mLogView:Landroid/widget/TextView;

.method public constructor <init>()V
    .locals 0
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V
    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 0
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V
    invoke-direct {p0}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->initUi()V
    return-void
.end method

.method private initUi()V
    .locals 8

    invoke-virtual {p0}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;
    move-result-object v0

    new-instance v0, Landroid/widget/LinearLayout;
    invoke-direct {v0, p0}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V
    const/4 v1, 0x1
    invoke-virtual {v0, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V
    const/16 v1, 0x18
    invoke-virtual {v0, v1, v1, v1, v1}, Landroid/view/View;->setPadding(IIII)V

    new-instance v1, Landroid/widget/TextView;
    invoke-direct {v1, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V
    const-string v2, "Camera Diagnostics"
    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V
    const/high16 v2, 0x41a00000
    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setTextSize(F)V
    invoke-virtual {v0, v1}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v1, Landroid/widget/TextView;
    invoke-direct {v1, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V
    const-string v2, "Crash reports and camera errors are stored privately on this phone."
    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V
    const/high16 v2, 0x41600000
    invoke-virtual {v1, v2}, Landroid/widget/TextView;->setTextSize(F)V
    invoke-virtual {v0, v1}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v1, Landroid/widget/ScrollView;
    invoke-direct {v1, p0}, Landroid/widget/ScrollView;-><init>(Landroid/content/Context;)V
    new-instance v2, Landroid/widget/TextView;
    invoke-direct {v2, p0}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V
    const/high16 v3, 0x41400000
    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V
    const/4 v3, 0x1
    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextIsSelectable(Z)V
    iput-object v2, p0, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->mLogView:Landroid/widget/TextView;
    invoke-virtual {v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V
    const/4 v2, 0x1
    invoke-virtual {v1, v2}, Landroid/widget/ScrollView;->setFillViewport(Z)V
    const/4 v2, -0x1
    const/4 v3, 0x0
    const/high16 v4, 0x3f800000
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;
    invoke-direct {v5, v2, v3, v4}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V
    invoke-virtual {v0, v1, v5}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const-string v1, "Copy logs"
    const/4 v2, 0x0
    invoke-direct {p0, v0, v1, v2}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->addAction(Landroid/widget/LinearLayout;Ljava/lang/String;I)V
    const-string v1, "Save / Export .txt"
    const/4 v2, 0x1
    invoke-direct {p0, v0, v1, v2}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->addAction(Landroid/widget/LinearLayout;Ljava/lang/String;I)V
    const-string v1, "Refresh"
    const/4 v2, 0x2
    invoke-direct {p0, v0, v1, v2}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->addAction(Landroid/widget/LinearLayout;Ljava/lang/String;I)V

    invoke-virtual {p0, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V
    invoke-direct {p0}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->refreshLogText()V
    return-void
.end method

.method private addAction(Landroid/widget/LinearLayout;Ljava/lang/String;I)V
    .locals 2
    new-instance v0, Landroid/widget/Button;
    invoke-direct {v0, p0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V
    invoke-virtual {v0, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V
    invoke-static {p3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;
    move-result-object v1
    invoke-virtual {v0, v1}, Landroid/view/View;->setTag(Ljava/lang/Object;)V
    invoke-virtual {v0, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V
    invoke-virtual {p1, v0}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V
    return-void
.end method

.method private refreshLogText()V
    .locals 1
    invoke-virtual {p0}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;
    move-result-object v0
    invoke-static {v0}, Lcom/sec/android/app/camera/logging/CrashDiagnostics;->getLogText(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v0
    iget-object p0, p0, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->mLogView:Landroid/widget/TextView;
    invoke-virtual {p0, v0}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V
    return-void
.end method

.method private showMessage(Ljava/lang/String;)V
    .locals 1
    const/4 v0, 0x0
    invoke-static {p0, p1, v0}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;
    move-result-object v0
    invoke-virtual {v0}, Landroid/widget/Toast;->show()V
    return-void
.end method

.method public onClick(Landroid/view/View;)V
    .locals 4

    invoke-virtual {p1}, Landroid/view/View;->getTag()Ljava/lang/Object;
    move-result-object v0
    instance-of v1, v0, Ljava/lang/Integer;
    if-eqz v1, :click_done
    check-cast v0, Ljava/lang/Integer;
    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I
    move-result v0
    packed-switch v0, :click_switch

    :click_done
    return-void

    :copy_logs
    invoke-virtual {p0}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;
    move-result-object v0
    invoke-static {v0}, Lcom/sec/android/app/camera/logging/CrashDiagnostics;->getLogText(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v1
    const-string v2, "clipboard"
    invoke-virtual {p0, v2}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/content/ClipboardManager;
    const-string v3, "Camera diagnostics"
    invoke-static {v3, v1}, Landroid/content/ClipData;->newPlainText(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;
    move-result-object v1
    invoke-virtual {v2, v1}, Landroid/content/ClipboardManager;->setPrimaryClip(Landroid/content/ClipData;)V
    const-string v1, "Diagnostic logs copied"
    invoke-direct {p0, v1}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->showMessage(Ljava/lang/String;)V
    goto :click_done

    :save_logs
    new-instance v0, Landroid/content/Intent;
    const-string v1, "android.intent.action.CREATE_DOCUMENT"
    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v1, "android.intent.category.OPENABLE"
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;
    const-string v1, "text/plain"
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;
    const-string v1, "android.intent.extra.TITLE"
    const-string v2, "Camera_Diagnostics.txt"
    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    const/16 v1, 0x2a0
    invoke-virtual {p0, v0, v1}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V
    goto :click_done

    :refresh_logs
    invoke-direct {p0}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->refreshLogText()V
    goto :click_done

    :click_switch
    .packed-switch 0x0
        :copy_logs
        :save_logs
        :refresh_logs
    .end packed-switch
.end method

.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 6
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V

    const/16 v0, 0x2a0
    if-ne p1, v0, :save_result_done
    const/4 v0, -0x1
    if-ne p2, v0, :save_result_done
    if-eqz p3, :save_result_done

    :try_start_save
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;
    move-result-object v0
    if-eqz v0, :save_result_done
    invoke-virtual {p0}, Landroid/app/Activity;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v1
    invoke-virtual {v1, v0}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;)Ljava/io/OutputStream;
    move-result-object v2
    if-eqz v2, :save_result_done
    invoke-virtual {p0}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;
    move-result-object v3
    invoke-static {v3}, Lcom/sec/android/app/camera/logging/CrashDiagnostics;->getLogText(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v3
    const-string v4, "UTF-8"
    invoke-virtual {v3, v4}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B
    move-result-object v3
    invoke-virtual {v2, v3}, Ljava/io/OutputStream;->write([B)V
    invoke-virtual {v2}, Ljava/io/OutputStream;->flush()V
    invoke-virtual {v2}, Ljava/io/OutputStream;->close()V
    :try_end_save
    const-string v0, "Diagnostic log saved"
    invoke-direct {p0, v0}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->showMessage(Ljava/lang/String;)V
    goto :save_result_done

    :catch_save
    move-exception v0
    invoke-virtual {p0}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;
    move-result-object v1
    const-string v2, "Saving diagnostic log failed"
    invoke-static {v1, v2, v0}, Lcom/sec/android/app/camera/logging/CrashDiagnostics;->recordThrowable(Landroid/content/Context;Ljava/lang/String;Ljava/lang/Throwable;)V
    const-string v0, "Could not save diagnostic log"
    invoke-direct {p0, v0}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->showMessage(Ljava/lang/String;)V

    :save_result_done
    return-void

    .catch Ljava/lang/Throwable; {:try_start_save .. :try_end_save} :catch_save
.end method

.method protected onResume()V
    .locals 0
    invoke-super {p0}, Landroid/app/Activity;->onResume()V
    invoke-direct {p0}, Lcom/sec/android/app/camera/setting/CrashDiagnosticsActivity;->refreshLogText()V
    return-void
.end method