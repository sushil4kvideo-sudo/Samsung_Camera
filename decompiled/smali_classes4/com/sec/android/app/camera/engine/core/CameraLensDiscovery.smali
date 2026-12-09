.class public final Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;
.super Ljava/lang/Object;

.field private static final TAG:Ljava/lang/String; = "CameraLensDiscovery"
.field private static sCachedUltraWideCameraId:I = -0x1
.field private static sProbeComplete:Z

.method public static findUltraWideCameraId(I)I
    .locals 15

    sget-boolean v0, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->sProbeComplete:Z
    if-eqz v0, :start_probe
    sget v0, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->sCachedUltraWideCameraId:I
    return v0

    :start_probe
    const/4 v0, -0x1
    :try_start_0
    invoke-static {}, LO1/h;->a()Landroid/content/Context;
    move-result-object v1
    if-eqz v1, :return_uncached

    const-string v3, "camera"
    invoke-virtual {v1, v3}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/hardware/camera2/CameraManager;
    if-eqz v2, :return_uncached

    invoke-virtual {v2}, Landroid/hardware/camera2/CameraManager;->getCameraIdList()[Ljava/lang/String;
    move-result-object v3

    new-instance v4, Ljava/util/HashSet;
    invoke-direct {v4}, Ljava/util/HashSet;-><init>()V

    sget v6, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v7, 0x1c
    if-lt v6, v7, :physical_ids_done

    const/4 v6, 0x0
    array-length v7, v3
    :physical_ids_loop
    if-ge v6, v7, :physical_ids_done
    aget-object v8, v3, v6
    invoke-static {v2, v8}, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->getCharacteristics(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;
    move-result-object v9
    if-eqz v9, :physical_ids_next
    invoke-virtual {v9}, Landroid/hardware/camera2/CameraCharacteristics;->getPhysicalCameraIds()Ljava/util/Set;
    move-result-object v10
    if-eqz v10, :physical_ids_next
    invoke-interface {v4, v10}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z
    :physical_ids_next
    add-int/lit8 v6, v6, 0x1
    goto :physical_ids_loop

    :physical_ids_done
    # Prefer the logical parent when it exposes an actual sub-1x zoom range.
    # Physical child IDs cannot be passed to CameraManager.openCamera().
    invoke-static {v2, v3}, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->findLogicalCameraParentId(Landroid/hardware/camera2/CameraManager;[Ljava/lang/String;)I
    move-result v0

    new-instance v5, Ljava/util/ArrayList;
    invoke-direct {v5}, Ljava/util/ArrayList;-><init>()V
    array-length v7, v3
    const/4 v6, 0x0
    :public_ids_loop
    if-ge v6, v7, :public_ids_done
    aget-object v8, v3, v6
    invoke-interface {v5, v8}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    add-int/lit8 v6, v6, 0x1
    goto :public_ids_loop

    :public_ids_done
    const/4 v6, 0x0
    :probe_numeric_ids_loop
    const/4 v7, 0x6
    if-ge v6, v7, :probe_numeric_ids_done
    invoke-static {v6}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;
    move-result-object v8
    invoke-interface {v5, v8}, Ljava/util/List;->contains(Ljava/lang/Object;)Z
    move-result v9
    if-nez v9, :probe_numeric_ids_next
    invoke-interface {v5, v8}, Ljava/util/List;->add(Ljava/lang/Object;)Z
    :probe_numeric_ids_next
    add-int/lit8 v6, v6, 0x1
    goto :probe_numeric_ids_loop

    :probe_numeric_ids_done
    invoke-static {p0}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;
    move-result-object v8
    invoke-static {v2, v8}, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->getCharacteristics(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;
    move-result-object v9
    invoke-static {v9}, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->getEquivalentFocalLength(Landroid/hardware/camera2/CameraCharacteristics;)F
    move-result v10
    const/4 v11, 0x0
    cmpg-float v11, v10, v11
    if-lez v11, :cache_logical_parent

    const v12, 0x3f59999a    # 0.85f
    mul-float/2addr v12, v10
    const/high16 v13, 0x7f800000    # Float.POSITIVE_INFINITY
    const/4 v14, 0x0

    invoke-interface {v5}, Ljava/util/List;->iterator()Ljava/util/Iterator;
    move-result-object v6
    :candidate_loop
    invoke-interface {v6}, Ljava/util/Iterator;->hasNext()Z
    move-result v7
    if-eqz v7, :candidate_done
    invoke-interface {v6}, Ljava/util/Iterator;->next()Ljava/lang/Object;
    move-result-object v10
    check-cast v10, Ljava/lang/String;

    invoke-interface {v4, v10}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z
    move-result v7
    if-nez v7, :candidate_loop
    invoke-virtual {v10, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v7
    if-nez v7, :candidate_loop

    invoke-static {v2, v10}, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->getCharacteristics(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;
    move-result-object v9
    if-eqz v9, :candidate_loop

    sget-object v11, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;
    invoke-virtual {v9, v11}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    move-result-object v11
    check-cast v11, Ljava/lang/Integer;
    if-eqz v11, :candidate_loop
    invoke-virtual {v11}, Ljava/lang/Integer;->intValue()I
    move-result v11
    const/4 v7, 0x1
    if-ne v11, v7, :candidate_loop

    sget-object v11, Landroid/hardware/camera2/CameraCharacteristics;->REQUEST_AVAILABLE_CAPABILITIES:Landroid/hardware/camera2/CameraCharacteristics$Key;
    invoke-virtual {v9, v11}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    move-result-object v11
    check-cast v11, [I
    if-eqz v11, :candidate_loop
    const/4 v7, 0x0
    invoke-static {v11, v7}, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->containsCapability([II)Z
    move-result v7
    if-eqz v7, :candidate_loop

    move-object v11, v10
    invoke-static {v9}, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->getEquivalentFocalLength(Landroid/hardware/camera2/CameraCharacteristics;)F
    move-result v10
    cmpg-float v7, v10, v12
    if-ltz v7, :candidate_loop
    cmpg-float v7, v10, v13
    if-ltz v7, :candidate_loop
    move v13, v10
    move-object v14, v11
    goto :candidate_loop

    :candidate_done
    if-eqz v14, :cache_logical_parent
    invoke-static {v14}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I
    move-result v0
    const-string v1, "CameraLensDiscovery"
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    const-string v3, "Detected standalone ultra-wide camera ID="
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    const-string v3, " main="
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v2
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    goto :cache_result

    :cache_logical_parent
    const/4 v1, -0x1
    if-eq v0, v1, :cache_not_found
    const-string v1, "CameraLensDiscovery"
    const-string v2, "Using logical parent with Camera2 sub-1x zoom support"
    invoke-static {v1, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    :cache_result
    sput v0, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->sCachedUltraWideCameraId:I
    const/4 v1, 0x1
    sput-boolean v1, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->sProbeComplete:Z
    return v0

    :cache_not_found
    const/4 v0, -0x1
    goto :cache_result

    :return_uncached
    const/4 v0, -0x1
    return v0

    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_all

    :catch_all
    move-exception v1
    const-string v2, "CameraLensDiscovery"
    const-string v3, "Camera2 lens probing failed; leaving ultra-wide unavailable"
    invoke-static {v2, v3, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I
    const/4 v0, -0x1
    return v0
.end method

.method private static getCharacteristics(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;
    .locals 1
    :try_start_0
    invoke-virtual {p0, p1}, Landroid/hardware/camera2/CameraManager;->getCameraCharacteristics(Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;
    move-result-object v0
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0
    return-object v0
    :catch_0
    const/4 v0, 0x0
    return-object v0
.end method

.method private static getEquivalentFocalLength(Landroid/hardware/camera2/CameraCharacteristics;)F
    .locals 5
    if-eqz p0, :invalid
    sget-object v0, Landroid/hardware/camera2/CameraCharacteristics;->LENS_INFO_AVAILABLE_FOCAL_LENGTHS:Landroid/hardware/camera2/CameraCharacteristics$Key;
    invoke-virtual {p0, v0}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, [F
    if-eqz v0, :invalid
    array-length v1, v0
    if-lez v1, :invalid
    const/4 v1, 0x0
    aget v0, v0, v1

    sget-object v1, Landroid/hardware/camera2/CameraCharacteristics;->SENSOR_INFO_PHYSICAL_SIZE:Landroid/hardware/camera2/CameraCharacteristics$Key;
    invoke-virtual {p0, v1}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/util/SizeF;
    if-eqz v1, :invalid
    invoke-virtual {v1}, Landroid/util/SizeF;->getWidth()F
    move-result v2
    const/4 v3, 0x0
    cmpg-float v4, v2, v3
    if-lez v4, :invalid
    const/high16 v3, 0x42100000    # 36.0f
    mul-float/2addr v0, v3
    div-float/2addr v0, v2
    return v0

    :invalid
    const/4 v0, 0x0
    return v0
.end method

.method private static containsCapability([II)Z
    .locals 3
    if-eqz p0, :not_found
    const/4 v0, 0x0
    array-length v1, p0
    :loop
    if-ge v0, v1, :not_found
    aget v2, p0, v0
    if-ne v2, p1, :next
    const/4 v0, 0x1
    return v0
    :next
    add-int/lit8 v0, v0, 0x1
    goto :loop
    :not_found
    const/4 v0, 0x0
    return v0
.end method

.method private static findLogicalCameraParentId(Landroid/hardware/camera2/CameraManager;[Ljava/lang/String;)I
    .locals 10

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const/16 v1, 0x1e
    if-lt v0, v1, :logical_not_found

    const/4 v0, 0x0
    array-length v1, p1
    :logical_parent_loop
    if-ge v0, v1, :logical_not_found

    aget-object v2, p1, v0
    invoke-static {p0, v2}, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->getCharacteristics(Landroid/hardware/camera2/CameraManager;Ljava/lang/String;)Landroid/hardware/camera2/CameraCharacteristics;
    move-result-object v3
    if-eqz v3, :logical_parent_next

    sget-object v4, Landroid/hardware/camera2/CameraCharacteristics;->LENS_FACING:Landroid/hardware/camera2/CameraCharacteristics$Key;
    invoke-virtual {v3, v4}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    move-result-object v4
    check-cast v4, Ljava/lang/Integer;
    if-eqz v4, :logical_parent_next
    invoke-virtual {v4}, Ljava/lang/Integer;->intValue()I
    move-result v4
    const/4 v5, 0x1
    if-ne v4, v5, :logical_parent_next

    sget-object v4, Landroid/hardware/camera2/CameraCharacteristics;->REQUEST_AVAILABLE_CAPABILITIES:Landroid/hardware/camera2/CameraCharacteristics$Key;
    invoke-virtual {v3, v4}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    move-result-object v4
    check-cast v4, [I
    if-eqz v4, :logical_parent_next
    const/16 v5, 0xb
    invoke-static {v4, v5}, Lcom/sec/android/app/camera/engine/core/CameraLensDiscovery;->containsCapability([II)Z
    move-result v4
    if-eqz v4, :logical_parent_next

    invoke-virtual {v3}, Landroid/hardware/camera2/CameraCharacteristics;->getPhysicalCameraIds()Ljava/util/Set;
    move-result-object v4
    if-eqz v4, :logical_parent_next
    invoke-interface {v4}, Ljava/util/Set;->size()I
    move-result v4
    const/4 v5, 0x2
    if-lt v4, v5, :logical_parent_next

    sget-object v4, Landroid/hardware/camera2/CameraCharacteristics;->CONTROL_ZOOM_RATIO_RANGE:Landroid/hardware/camera2/CameraCharacteristics$Key;
    invoke-virtual {v3, v4}, Landroid/hardware/camera2/CameraCharacteristics;->get(Landroid/hardware/camera2/CameraCharacteristics$Key;)Ljava/lang/Object;
    move-result-object v4
    check-cast v4, Landroid/util/Range;
    if-eqz v4, :logical_parent_next
    invoke-virtual {v4}, Landroid/util/Range;->getLower()Ljava/lang/Comparable;
    move-result-object v4
    check-cast v4, Ljava/lang/Float;
    if-eqz v4, :logical_parent_next
    invoke-virtual {v4}, Ljava/lang/Float;->floatValue()F
    move-result v4
    const/high16 v5, 0x3f800000    # 1.0f
    cmpl-float v6, v4, v5
    if-gez v6, :logical_parent_next

    :try_start_parent_parse
    invoke-static {v2}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I
    move-result v0
    return v0
    :try_end_parent_parse
    .catch Ljava/lang/NumberFormatException; {:try_start_parent_parse .. :try_end_parent_parse} :catch_parent_parse

    :catch_parent_parse
    move-exception v5
    goto :logical_parent_next

    :logical_parent_next
    add-int/lit8 v0, v0, 0x1
    goto :logical_parent_loop

    :logical_not_found
    const/4 v0, -0x1
    return v0
.end method
