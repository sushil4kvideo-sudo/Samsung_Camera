# Simple Camera

Native Android Studio project using only standard Android Camera2 and MediaRecorder APIs.

- Photo: Camera2 JPEG capture. The resolution selector is populated from the active camera's actual JPEG output sizes.
- Video: Camera2 preview/recording session with MediaRecorder. Video sizes come from the active camera HAL.
- Other visible modes (Night, Portrait, Pro, Pro Video, Food, Slow Motion, Hyperlapse, Panorama) show **Coming Soon** and do not pretend to capture.
- Reconstructed native camera UI with animated mode selection and shutter feedback.
- No manufacturer SDK, private permission, vendor class, or proprietary service.

## Build

Use JDK 17, Gradle 9.6.0 and Android SDK Platform 36. Open the repository root in Android Studio, sync Gradle and run the app. GitHub Actions builds a debug APK on pushes to main.

## Notes

Camera capabilities depend on the device Camera2 HAL. Only reported image/video sizes are offered. Photos and videos are saved under DCIM/SimpleCamera. Camera permission is required; microphone permission is requested only when starting video recording.
