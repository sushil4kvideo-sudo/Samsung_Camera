# Simple Camera

Vendor-independent Android camera application built with standard Android Camera2 and MediaRecorder APIs.

## Features

- **Photo:** Camera2 JPEG capture. The resolution selector lists every JPEG output size reported by the active camera.
- **Video:** Camera2 preview/recording session with MediaRecorder. Available video sizes and frame-rate limits are queried from the active camera.
- **Coming Soon:** Night, Portrait, Pro, Pro Video, Food, Slow Motion, Hyperlapse, and Panorama remain visible in the shooting-mode strip and show **Coming Soon**.
- Reconstructed camera interface with animated mode selection and shutter feedback.
- Photos and videos save under `DCIM/SimpleCamera`.
- No manufacturer SDKs, vendor permissions, private services, or branded camera code.

## Get the project

Open the repository root in Android Studio, or download the **simple-camera-android-studio-project** artifact from the latest successful GitHub Actions run. The artifact includes the Gradle Wrapper and is ready to import.

## Get the APK

Open **Actions**, select the latest successful **Build Simple Camera APK** run, and download the `simple-camera-debug-apk` artifact.

## Build requirements

- JDK 17
- Gradle 9.6.0 (the project artifact includes the Gradle Wrapper)
- Android SDK Platform 36

## Device support notes

Camera2 only exposes streams and controls provided by the device's camera HAL. The app does not invent resolutions or frame rates that the camera does not report. Microphone permission is requested only when recording video with audio.

The original repository contained only a compiled vendor APK and decompiled proprietary code, not a maintainable Android Studio source project. This project is a clean native reconstruction; it preserves the shooting-mode concepts and provides its own animations, but it is not a pixel-for-pixel copy of proprietary UI assets.
