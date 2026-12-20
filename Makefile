GIT_HEAD_VERSION ?= $(shell git describe --tags --abbrev=7 --match "v*" 2>/dev/null)

export VERSION ?= $(GIT_HEAD_VERSION)

ifeq ($(strip $(VERSION)),)
export VERSION ?= latest
endif

VEGITO_DOCKER_BUILDX_BAKE ?= docker buildx bake --progress=plain \
  -f $(VEGITO_ANDROID_DIR)/docker-bake.ci.hcl \
  -f $(VEGITO_ANDROID_DIR)/docker-bake.hcl \
  -f $(VEGITO_ANDROID_DIR)/appium/docker-bake.hcl \
  -f $(VEGITO_ANDROID_DIR)/emulator/docker-bake.hcl \
  -f $(VEGITO_ANDROID_DIR)/studio/docker-bake.hcl
export VEGITO_DOCKER_BUILDX_BAKE

docker-buildx-setup: vegito-docker-buildx-setup
.PHONY: vegito-docker-buildx-setup docker-buildx-setup

docker-login:
	@if command -v docker-registry-login >/dev/null 2>&1; then docker-registry-login; else echo "ℹ️ Docker registry credentials are expected from the runner"; fi

include android.mk
include docker.mk

.PHONY: images-ci
images-ci: vegito-docker-images-ci

.PHONY: docker-tags-md-ci
docker-tags-md-ci: vegito-docker-buildx-tags-list-ci-md
