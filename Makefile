VERSION ?= latest
export PATH := $(CURDIR)/bin:$(PATH)
VEGITO_DOCKER_PUBLIC_REPOSITORY ?= registry-public.vegito.app/vegito-app
VEGITO_DOCKER_CACHE_REPOSITORY ?= registry-cache.vegito.app/vegito-app
VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME ?= $(VEGITO_DOCKER_PUBLIC_REPOSITORY)/vegito-docker
LOCAL_DIR ?= $(CURDIR)
LOCAL_ANDROID_DIR ?= $(LOCAL_DIR)
LOCAL_DOCKER_PUBLIC_REPOSITORY ?= $(VEGITO_DOCKER_PUBLIC_REPOSITORY)
LOCAL_DOCKER_CACHE_REPOSITORY ?= $(VEGITO_DOCKER_CACHE_REPOSITORY)
LOCAL_DOCKER_PUBLIC_IMAGES_BASE_NAME ?= $(LOCAL_DOCKER_PUBLIC_REPOSITORY)/vegito-android
LOCAL_DOCKER_CACHE_IMAGES_BASE_NAME ?= $(LOCAL_DOCKER_CACHE_REPOSITORY)/vegito-android
LOCAL_DOCKER_BUILDX_LOCAL_CACHE_DIR ?= $(LOCAL_DIR)/.containers/buildx-cache
LOCAL_ANDROID_DOCKER_BAKE_GROUPS ?= runners builders

export VERSION LOCAL_DIR LOCAL_ANDROID_DIR
export LOCAL_DOCKER_PUBLIC_REPOSITORY LOCAL_DOCKER_CACHE_REPOSITORY
export LOCAL_DOCKER_PUBLIC_IMAGES_BASE_NAME LOCAL_DOCKER_CACHE_IMAGES_BASE_NAME
export LOCAL_DOCKER_BUILDX_LOCAL_CACHE_DIR VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME
export USE_REGISTRY_CACHE ?= false
export ENABLE_LOCAL_CACHE ?= false

LOCAL_DOCKER_BUILDX_BAKE ?= docker buildx bake --progress=plain \
  -f $(LOCAL_DIR)/docker-bake.ci.hcl \
  -f $(LOCAL_DIR)/docker-bake.hcl \
  -f $(LOCAL_DIR)/appium/docker-bake.hcl \
  -f $(LOCAL_DIR)/emulator/docker-bake.hcl \
  -f $(LOCAL_DIR)/studio/docker-bake.hcl
export LOCAL_DOCKER_BUILDX_BAKE

.PHONY: vegito-docker-buildx-setup docker-buildx-setup
vegito-docker-buildx-setup:
	@builder="${VEGITO_DOCKER_BUILDX_NAME:-vegito-project-builder}"; \
	docker buildx inspect "$$builder" >/dev/null 2>&1 || { echo "Buildx builder '$$builder' is unavailable" >&2; exit 1; }
docker-buildx-setup: vegito-docker-buildx-setup

.PHONY: docker-login
docker-login:
	@if command -v docker-registry-login >/dev/null 2>&1; then docker-registry-login; else echo "ℹ️ Docker registry credentials are expected from the runner"; fi

include $(LOCAL_ANDROID_DIR)/android.mk

.PHONY: images-ci
images-ci: local-android-docker-images-ci

VEGITO_DOCKER_BAKE_RELEASE_MD ?= docker-bake-release-md
VEGITO_DOCKER_BAKE_GRAPHS_DIR ?= docker-graphs
VEGITO_ANDROID_BAKE_GROUPS ?= local-android-runners local-android-builders

.PHONY: docker-tags-md-ci
docker-tags-md-ci:
	@set -eu; \
	tmpdir=$$(mktemp -d); trap 'rm -rf -- "$$tmpdir"' EXIT; \
	echo "### 🐳 Docker Release Image Tags (excluding latest):"; echo ""; \
	for group in $(VEGITO_ANDROID_BAKE_GROUPS); do \
	  $(LOCAL_DOCKER_BUILDX_BAKE) --print "$$group-ci" > "$$tmpdir/plan.json"; \
	  jq -e -f docker-release-graph.jq "$$tmpdir/plan.json" > "$$tmpdir/docs.json"; \
	  VERSION="$(VERSION)" $(VEGITO_DOCKER_BAKE_RELEASE_MD) "$$group" "$$tmpdir/docs.json" "$(VEGITO_DOCKER_BAKE_GRAPHS_DIR)"; \
	done
