variable "VEGITO_ANDROID_DIR" {
  default = "."
}

variable "VERSION" {
  default = "latest"
}

variable "USE_REGISTRY_CACHE" {
  default = false
  type = bool
}

variable "ENABLE_LOCAL_CACHE" {
  default = false
  type = bool
}

variable "VEGITO_ANDROID_BUILDX_LOCAL_CACHE_DIR" {
  default = "${VEGITO_ANDROID_DIR}/.containers/buildx-cache"
}

variable "VEGITO_DOCKER_PUBLIC_REGISTRY" {
  default = "registry-public.vegito.app"
}

variable "VEGITO_DOCKER_PUBLIC_REPOSITORY" {
  default = "${VEGITO_DOCKER_PUBLIC_REGISTRY}/vegito-app"
}

variable "VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME" {
  default = "${VEGITO_DOCKER_PUBLIC_REPOSITORY}/vegito-android"
}

variable "VEGITO_DOCKER_CACHE_REGISTRY" {
  default = "registry-cache.vegito.app"
}

variable "VEGITO_DOCKER_CACHE_REPOSITORY" {
  default = "${VEGITO_DOCKER_CACHE_REGISTRY}/vegito-app"
}

variable "VEGITO_ANDROID_CACHE_IMAGES_BASE_NAME" {
  default = "${VEGITO_DOCKER_CACHE_REPOSITORY}/vegito-android"
}

variable "VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME" {
  default = "${VEGITO_DOCKER_PUBLIC_REPOSITORY}/vegito-docker"
}

variable "VEGITO_DOCKER_VERSION" {
  default = "latest"
}

variable "VEGITO_DOCKER_DEBIAN_FLUTTER_DESKTOP_X_CONTEXT" {
  default = "docker-image://${VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME}:trixie-debian-flutter-desktop-x-${VEGITO_DOCKER_VERSION}"
}

variable "VEGITO_DOCKER_DEBIAN_DESKTOP_X_CONTEXT" {
  default = "docker-image://${VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME}:trixie-debian-desktop-x-${VEGITO_DOCKER_VERSION}"
}

variable "platforms" {
  default = ["linux/amd64", "linux/arm64"]
}
