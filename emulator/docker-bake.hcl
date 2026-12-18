# -------------------------------------------------------------------
# ###################################################################
# LOCAL ANDROID EMULATOR
# ###################################################################
variable "LOCAL_ANDROID_EMULATOR_VERSION" {
  default = "${VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME}:${VEGITO_ANDROID_TAG_PREFIX}emulator-${VERSION}"
}

variable "LOCAL_ANDROID_EMULATOR_IMAGE_REGISTRY_CACHE" {
  default = "${VEGITO_ANDROID_CACHE_IMAGES_BASE_NAME}/vegito-android-emulator"
}

variable "LOCAL_ANDROID_EMULATOR_DIR" {
  default = "${VEGITO_ANDROID_DIR}/emulator"
}

variable "LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_VERSION" {
  default = "${VEGITO_ANDROID_BUILDX_LOCAL_CACHE_DIR}/android-emulator-version"
}

variable "LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_LATEST" {
  default = "${VEGITO_ANDROID_BUILDX_LOCAL_CACHE_DIR}/android-emulator-latest"
}

variable "LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_CACHE_WRITE_VERSION" {
  description = "local write cache for vegito-android-emulator version image build"
  default     = "type=local,mode=max,dest=${LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_VERSION}"
}

variable "LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_CACHE_WRITE_LATEST" {
  description = "local write cache for vegito-android-emulator latest image build"
  default     = "type=local,mode=max,dest=${LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_LATEST}"
}

variable "LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_VERSION" {
  description = "local read cache for vegito-android-emulator version image build (cannot be used before first write)"
  default     = "type=local,src=${LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_VERSION}"
}

variable "LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_LATEST" {
  description = "local read cache for vegito-android-emulator latest image build (cannot be used before first write)"
  default     = "type=local,src=${LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_LATEST}"
}

variable "LOCAL_ANDROID_EMULATOR_IMAGE_LATEST" {
  default = "${VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME}:${VEGITO_ANDROID_TAG_PREFIX}emulator-latest"
}

variable "LOCAL_ANDROID_EMULATOR_IMAGE_VERSION" {
  default = "${VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME}:${VEGITO_ANDROID_TAG_PREFIX}emulator-${VERSION}"
}

group "vegito-android-emulator-ci" {
  description = "Build and push Android Emmulator images"
  targets = [
    "vegito-android-emulator-version-ci",
    "vegito-android-emulator-latest-ci",
  ]
}

target "vegito-android-emulator-base" {
  context = LOCAL_ANDROID_EMULATOR_DIR
}

target "vegito-android-emulator-version-ci" {
  inherits = ["vegito-android-emulator-base"]
  contexts = {
    debian = VEGITO_DOCKER_DEBIAN_DESKTOP_X_CONTEXT
  }
  tags = [
    LOCAL_ANDROID_EMULATOR_IMAGE_VERSION,
  ]
  cache-from = concat(
    USE_REGISTRY_CACHE ? [
      "type=registry,ref=${LOCAL_ANDROID_EMULATOR_IMAGE_REGISTRY_CACHE}",
    ] : [],
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_VERSION
    ] : [],
    [
      VEGITO_DOCKER_DEBIAN_DESKTOP_X_CONTEXT
    ]
  )
  cache-to = concat(
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_CACHE_WRITE_VERSION
    ] : []
  )
  platforms = platforms
}

target "vegito-android-emulator-latest-ci" {
  inherits = ["vegito-android-emulator-base"]
  contexts = {
    debian = VEGITO_DOCKER_DEBIAN_DESKTOP_X_CONTEXT
  }
  tags = [
    LOCAL_ANDROID_EMULATOR_IMAGE_LATEST,
  ]
  cache-from = concat(
    USE_REGISTRY_CACHE ? [
      "type=registry,ref=${LOCAL_ANDROID_EMULATOR_IMAGE_REGISTRY_CACHE}",
    ] : [],
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_LATEST
    ] : [],
    [
      LOCAL_ANDROID_EMULATOR_IMAGE_LATEST,
      VEGITO_DOCKER_DEBIAN_DESKTOP_X_CONTEXT
    ]
  )
  cache-to = concat(
    USE_REGISTRY_CACHE ? [
      "type=registry,ref=${LOCAL_ANDROID_EMULATOR_IMAGE_REGISTRY_CACHE},mode=max"
    ] : [],
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_CACHE_WRITE_LATEST
    ] : [],
    [
      "type=inline"
    ]
  )
  platforms = platforms
}

target "vegito-android-emulator" {
  inherits = ["vegito-android-emulator-base"]
  contexts = {
    debian = VEGITO_DOCKER_DEBIAN_DESKTOP_X_CONTEXT
  }
  tags = [
    LOCAL_ANDROID_EMULATOR_IMAGE_LATEST,
    LOCAL_ANDROID_EMULATOR_IMAGE_VERSION,
  ]
  cache-from = concat(
    USE_REGISTRY_CACHE ? [
      "type=registry,ref=${LOCAL_ANDROID_EMULATOR_IMAGE_REGISTRY_CACHE}",
    ] : [],
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_LATEST
    ] : [],
    [
      LOCAL_ANDROID_EMULATOR_IMAGE_LATEST,
      VEGITO_DOCKER_DEBIAN_DESKTOP_X_CONTEXT
    ]
  )
  cache-to = concat(
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_IMAGE_DOCKER_BUILDX_CACHE_WRITE_LATEST
    ] : []
  )
}
# -------------------------------------------------------------------
# ###################################################################
# LOCAL ANDROID EMULATOR FLUTTER
# ###################################################################
variable "LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_REGISTRY_CACHE" {
  default = "${VEGITO_ANDROID_CACHE_IMAGES_BASE_NAME}/android-emulator-flutter"
}

variable "LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_VERSION" {
  default = "${VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME}:${VEGITO_ANDROID_TAG_PREFIX}flutter-${VERSION}"
}

variable "LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_LATEST" {
  default = "${VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME}:${VEGITO_ANDROID_TAG_PREFIX}flutter-latest"
}

variable "LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_VERSION" {
  default = "${VEGITO_ANDROID_BUILDX_LOCAL_CACHE_DIR}/android-flutter-version"
}

variable "LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_LATEST" {
  default = "${VEGITO_ANDROID_BUILDX_LOCAL_CACHE_DIR}/android-flutter-latest"
}

variable "LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_CACHE_WRITE_VERSION" {
  description = "local write cache (version) for local-flutter image build"
  default     = "type=local,mode=max,dest=${LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_VERSION}"
}

variable "LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_CACHE_WRITE_LATEST" {
  description = "local write cache (latest) for local-flutter image build"
  default     = "type=local,mode=max,dest=${LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_LATEST}"
}

variable "LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_VERSION" {
  description = "local read cache (version)"
  default     = "type=local,src=${LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_VERSION}"
}

variable "LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_LATEST" {
  description = "local read cache (latest)"
  default     = "type=local,src=${LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_LATEST}"
}

target "vegito-android-emulator-flutter-latest-ci" {
  inherits = ["vegito-android-emulator-base"]
  contexts = {
    debian = VEGITO_DOCKER_DEBIAN_FLUTTER_DESKTOP_X_CONTEXT
  }
  tags = [
    LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_LATEST,
  ]
  cache-from = concat(
    USE_REGISTRY_CACHE ? [
      "type=registry,ref=${LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_REGISTRY_CACHE}",
    ] : [],
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_LATEST
    ] : [],
    [
      LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_LATEST,
    ]
  )
  cache-to = concat(
    USE_REGISTRY_CACHE ? [
      "type=registry,ref=${LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_REGISTRY_CACHE},mode=max"
    ] : [],
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_CACHE_WRITE_LATEST
    ] : [],
    [
      "type=inline"
    ]
  )
  platforms = platforms
}

target "vegito-android-emulator-flutter-version-ci" {
  inherits = ["vegito-android-emulator-base"]
  contexts = {
    debian = VEGITO_DOCKER_DEBIAN_FLUTTER_DESKTOP_X_CONTEXT
  }
  tags = [
    LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_VERSION,
  ]
  cache-from = concat(
    USE_REGISTRY_CACHE ? [
      "type=registry,ref=${LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_REGISTRY_CACHE}",
    ] : [],
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_VERSION
    ] : [],
    [
      LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_LATEST,
    ]
  )
  cache-to = concat(
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_CACHE_WRITE_VERSION
    ] : []
  )
  platforms = platforms
}

target "vegito-android-emulator-flutter" {
  inherits = ["vegito-android-emulator-base"]
  contexts = {
    debian = VEGITO_DOCKER_DEBIAN_FLUTTER_DESKTOP_X_CONTEXT
  }
  tags = [
    LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_LATEST,
    LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_VERSION,
  ]
  cache-from = concat(
    USE_REGISTRY_CACHE ? [
      "type=registry,ref=${LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_REGISTRY_CACHE}",
    ] : [],
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_LOCAL_CACHE_READ_LATEST
    ] : [],
    [
      LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_LATEST,
    ]
  )
  cache-to = concat(
    ENABLE_LOCAL_CACHE ? [
      LOCAL_ANDROID_EMULATOR_FLUTTER_IMAGE_DOCKER_BUILDX_CACHE_WRITE_LATEST
    ] : []
  )
}
