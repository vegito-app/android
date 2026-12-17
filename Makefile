VERSION ?= latest
export PATH := $(CURDIR)/bin:$(PATH)
VEGITO_DOCKER_PUBLIC_REPOSITORY ?= registry-public.vegito.app/vegito-app
VEGITO_DOCKER_CACHE_REPOSITORY ?= registry-cache.vegito.app/vegito-app
VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME ?= $(VEGITO_DOCKER_PUBLIC_REPOSITORY)/vegito-docker
VEGITO_ANDROID_DIR ?= $(CURDIR)
VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME ?= $(VEGITO_DOCKER_PUBLIC_REPOSITORY)/vegito-android
VEGITO_ANDROID_CACHE_IMAGES_BASE_NAME ?= $(VEGITO_DOCKER_CACHE_REPOSITORY)/vegito-android
VEGITO_ANDROID_BUILDX_LOCAL_CACHE_DIR ?= $(VEGITO_ANDROID_DIR)/.containers/buildx-cache

export VERSION  VEGITO_ANDROID_DIR
export VEGITO_DOCKER_PUBLIC_REPOSITORY VEGITO_DOCKER_CACHE_REPOSITORY
export VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME VEGITO_ANDROID_CACHE_IMAGES_BASE_NAME
export VEGITO_ANDROID_BUILDX_LOCAL_CACHE_DIR VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME
export USE_REGISTRY_CACHE ?= false
export ENABLE_LOCAL_CACHE ?= false

VEGITO_DOCKER_BUILDX_BAKE ?= docker buildx bake --progress=plain \
  -f $(VEGITO_ANDROID_DIR)/docker-bake.ci.hcl \
  -f $(VEGITO_ANDROID_DIR)/docker-bake.hcl \
  -f $(VEGITO_ANDROID_DIR)/appium/docker-bake.hcl \
  -f $(VEGITO_ANDROID_DIR)/emulator/docker-bake.hcl \
  -f $(VEGITO_ANDROID_DIR)/studio/docker-bake.hcl
export VEGITO_DOCKER_BUILDX_BAKE

.PHONY: vegito-docker-buildx-setup docker-buildx-setup
vegito-docker-buildx-setup:
	@builder="${VEGITO_DOCKER_BUILDX_NAME:-vegito-project-builder}"; \
	docker buildx inspect "$$builder" >/dev/null 2>&1 || { echo "Buildx builder '$$builder' is unavailable" >&2; exit 1; }
docker-buildx-setup: vegito-docker-buildx-setup

.PHONY: docker-login
docker-login:
	@if command -v docker-registry-login >/dev/null 2>&1; then docker-registry-login; else echo "ℹ️ Docker registry credentials are expected from the runner"; fi

include $(VEGITO_ANDROID_DIR)/android.mk

.PHONY: images-ci
images-ci: vegito-android-docker-images-ci

.PHONY: docker-tags-md-ci
docker-tags-md-ci: vegito-android-docker-buildx-tags-list-ci-md
