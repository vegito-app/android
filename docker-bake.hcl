variable "VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME" {
  default = "${VEGITO_DOCKER_PUBLIC_REPOSITORY}/vegito-android"
}

variable "VEGITO_ANDROID_TAG_PREFIX" {
  default = ""
}

variable "LOCAL_ANDROID_APK_RUNNER_EMULATOR_IMAGE" {
  default = "${VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME}:${VEGITO_ANDROID_TAG_PREFIX}emulator-${VERSION}"
}
variable "LOCAL_ANDROID_APK_RUNNER_EMULATOR_IMAGE_LATEST" {
  default = "${VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME}:${VEGITO_ANDROID_TAG_PREFIX}emulator-latest"
}

group "vegito-release-ci" {
  targets = [
    "vegito-android-runners-ci",
    "vegito-android-builders-ci",
  ]
}

group "vegito-release" {
  targets = [
    "vegito-android-runners",
    "vegito-android-builders",
  ]
}

group "vegito-android-runners" {
  description = "Build and push Android Studio images"
  targets = [
    "vegito-android-emulator",
    "vegito-android-appium",
  ]
}

group "vegito-android-runners-ci" {
  description = "Build and push Android Studio images"
  targets = [
    "vegito-android-emulator-ci",
    "vegito-android-appium-ci",
  ]
}

group "vegito-android-builders" {
  description = "Build and push Android Studio images"
  targets = [
    "vegito-android-studio",
  ]
}

group "vegito-android-builders-ci" {
  description = "Build and push Android Studio images"
  targets = [
    "vegito-android-studio-ci",
  ]
}

group "vegito-android" {
  targets = [
    "vegito-android-builders",
    "vegito-android-runners",
  ]
}

group "vegito-android-ci" {
  targets = [
    "vegito-android-builders-ci",
    "vegito-android-runners-ci",
    "vegito-android-emulator-flutter-version-ci",
    "vegito-android-emulator-flutter-latest-ci",
    "vegito-android-appium-flutter-version-ci",
    "vegito-android-appium-flutter-latest-ci",
  ]
}
