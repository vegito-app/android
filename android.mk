export VEGITO_ANDROID_DIR ?= $(CURDIR)

LOCAL_ANDROID_APK_RUNNER_EMULATOR_IMAGE ?= ${VEGITO_ANDROID_PUBLIC_IMAGES_BASE_NAME}:${VEGITO_ANDROID_TAG_PREFIX}emulator-$(VERSION)

-include $(VEGITO_ANDROID_DIR)/appium/appium.mk
-include $(VEGITO_ANDROID_DIR)/emulator/emulator.mk
-include $(VEGITO_ANDROID_DIR)/studio/studio.mk

VEGITO_ANDROID_DOCKER_BUILDX_BAKE_GROUPS ?= \
  runners \
  builders

vegito-android-docker-images: 
	@$(MAKE) -j $(VEGITO_ANDROID_DOCKER_BUILDX_BAKE_GROUPS:%=vegito-android-%-group)
.PHONY: vegito-android-docker-images

$(VEGITO_ANDROID_DOCKER_BUILDX_BAKE_GROUPS:%=vegito-android-%-group): vegito-docker-buildx-setup
	@echo Showing docker images build configuration for buildx bake group $(@:%-group=%)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(@:%-group=%)
	@echo Building and pushing the docker images for buildx bake group $(@:%-group=%)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --load $(@:%-group=%)
.PHONY: $(VEGITO_ANDROID_DOCKER_BUILDX_BAKE_GROUPS:%=vegito-android-%-group)

vegito-android-docker-images-ci: $(VEGITO_ANDROID_DOCKER_BUILDX_BAKE_GROUPS:%=vegito-android-%-group-ci)
.PHONY: vegito-android-docker-images-ci

$(VEGITO_ANDROID_DOCKER_BUILDX_BAKE_GROUPS:%=vegito-android-%-group-ci): vegito-docker-buildx-setup
	@echo Showing CI docker images build configuration for buildx bake group $(@:%-group-ci=%-ci)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(@:%-group-ci=%-ci)
	@echo Building and pushing the docker images for buildx bake group $(@:%-group-ci=%-ci)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --push $(@:%-group-ci=%-ci)
.PHONY: $(VEGITO_ANDROID_DOCKER_BUILDX_BAKE_GROUPS:%=vegito-android-%-group-ci)

VEGITO_DOCKER_BUILDX_BAKE_TARGETS_BUILD_GROUPS ?= vegito-android
VEGITO_DOCKER_BAKE_RELEASE_MD ?= docker-bake-release-md
VEGITO_DOCKER_BAKE_GRAPHS_DIR ?= docker-graphs

vegito-docker-buildx-tags-list-ci-md:
	@echo "### 🐳 Docker Release Image Tags (excluding latest):"
	@echo ""
	@set -eu; \
	tmpdir=$$(mktemp -d); \
	trap 'rm -rf -- "$$tmpdir"' EXIT; \
	for group in $(VEGITO_DOCKER_BUILDX_BAKE_TARGETS_BUILD_GROUPS); do \
		json="$$tmpdir/bake.json"; \
		$(VEGITO_DOCKER_BUILDX_BAKE) --print "$$group-ci" > "$$json"; \
		VERSION="$(VERSION)" \
			$(VEGITO_DOCKER_BAKE_RELEASE_MD) \
				"$$group" \
				"$$json" \
				"$(VEGITO_DOCKER_BAKE_GRAPHS_DIR)"; \
	done
.PHONY: vegito-docker-buildx-tags-list-ci-md

LOCAL_ANDROID_DOCKER_BUILDX_BAKE_IMAGES ?= \
  appium \
  emulator \
  studio

$(LOCAL_ANDROID_DOCKER_BUILDX_BAKE_IMAGES:%=vegito-android-%-image): vegito-docker-buildx-setup
	@echo Showing docker images build configuration for buildx bake target $(@:%-image=%)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(@:%-image=%)
	@echo Building and loading the docker image for buildx bake target $(@:%-image=%)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --load $(@:%-image=%)
.PHONY: $(LOCAL_ANDROID_DOCKER_BUILDX_BAKE_IMAGES:%=vegito-android-%-image)

$(LOCAL_ANDROID_DOCKER_BUILDX_BAKE_IMAGES:%=vegito-android-%-image-ci): vegito-docker-buildx-setup
	@echo Showing CI build configuration for docker bake target $(@:%-image-ci=%-ci)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(@:%-image-ci=%-ci)
	@echo Building and pushing the docker image for buildx bake target $(@:%-image-ci=%-ci)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --push $(@:%-image-ci=%-ci)
.PHONY: $(LOCAL_ANDROID_DOCKER_BUILDX_BAKE_IMAGES:%=vegito-android-%-image-ci)

LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES ?= \
  studio

$(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=android-%): 
	@echo "Starting container for android service $(@:android-%=local-%-container-up)"
	@$(MAKE) $(@:%=local-%-container-up)
.PHONY: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=android-%)

$(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-rm): 
	@echo "Removing container for $(@:local-%-container-rm=%)"
	@$(MAKE) $(@:%-rm=%-stop)
	@$(VEGITO_DOCKER_COMPOSE) rm -f $(@:local-%-container-rm=%)
.PHONY: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-rm)

$(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-start):
	@echo "Starting container for $(@:local-%-container-start=%)"
	@-$(VEGITO_DOCKER_COMPOSE) start $(@:local-%-container-start=%) 2>/dev/null
.PHONY: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-start)

$(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-stop):
	@echo "Stopping container for $(@:local-%-container-stop=%)"
	@-$(VEGITO_DOCKER_COMPOSE) stop $(@:local-%-container-stop=%) 2>/dev/null
.PHONY: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-stop)

$(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-logs):
	@echo "Viewing container logs for $(@:local-%-container-logs=%)"
	@$(VEGITO_DOCKER_COMPOSE) logs $(@:local-%-container-logs=%)
.PHONY: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-logs)

$(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-logs-f):
	@echo "Following container logs for $(@:local-%-container-logs-f=%)"
	@$(VEGITO_DOCKER_COMPOSE) logs --follow $(@:local-%-container-logs-f=%)
.PHONY: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-logs-f)

$(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-sh):
	@echo "Opening container shell for $(@:local-%-container-sh=%)"
	@$(VEGITO_DOCKER_COMPOSE) exec -it $(@:local-%-container-sh=%) bash
.PHONY: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-sh)

$(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-image-pull):
	@echo Pulling the container image for $(@:local-%-image-pull=%)
	@$(VEGITO_DOCKER_COMPOSE) pull $(@:local-%-image-pull=%)
.PHONY: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-image-pull)

vegito-android-containers-up: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=android-%)
.PHONY: vegito-android-containers-up

vegito-android-containers-rm: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-container-rm)
.PHONY: vegito-android-containers-rm

vegito-android-docker-images-pull: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-image-pull)
.PHONY: vegito-android-docker-images-pull

vegito-android-docker-images-pull-parallel: 
	@echo Pulling all android images in parallel...
	@$(MAKE) -j vegito-android-docker-images-pull
.PHONY: vegito-android-docker-images-pull-parallel

$(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-image-push):
	@echo Pushing the image for $(@:local-%-image-push=%)
	@$(VEGITO_DOCKER_COMPOSE) push $(@:local-%-image-push=%)
.PHONY: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-image-push)

vegito-android-docker-images-push: $(LOCAL_ANDROID_DOCKER_COMPOSE_SERVICES:%=vegito-android-%-image-push)
.PHONY: vegito-android-docker-images-push

vegito-android-docker-images-push-parallel: 
	@echo Pushing all android images in parallel...
	@$(MAKE) -j vegito-android-docker-images-push
.PHONY: vegito-android-docker-images-push-parallel

LOCAL_ANDROID_CONTAINER_NAME ?= android-studio

LOCAL_ANDROID_CONTAINER_EXEC = $(VEGITO_DOCKER_COMPOSE) exec $(LOCAL_ANDROID_CONTAINER_NAME)

vegito-android-app-sha1-fingerprint:
	@echo "Android Emulator SHA1 fingerprint:" 
	@$(LOCAL_ANDROID_CONTAINER_EXEC) \
	  keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
.PHONY: vegito-android-app-sha1-fingerprint

################################################################################
## 🔐 ANDROID RELEASE KEYSTORE
################################################################################
INFRA_ENV ?= dev

LOCAL_ANDROID_PACKAGE_NAME ?= $(INFRA_ENV).vegito.app.android
LOCAL_ANDROID_RELEASE_KEYSTORE_ALIAS_NAME ?= vegito-local-release
LOCAL_ANDROID_RELEASE_KEYSTORE_DNAME ?= CN=Vegito, OU=Dev, O=Vegito, L=Paris, S=IDF, C=FR

LOCAL_ANDROID_RELEASE_KEYSTORE_PATH ?= $(VEGITO_ANDROID_DIR)/$(LOCAL_ANDROID_PACKAGE_NAME)-release-key.keystore
LOCAL_ANDROID_RELEASE_KEYSTORE_BASE64_PATH = $(LOCAL_ANDROID_RELEASE_KEYSTORE_PATH).base64
LOCAL_ANDROID_RELEASE_KEYSTORE_STORE_PASS_BASE64_PATH = $(LOCAL_ANDROID_RELEASE_KEYSTORE_PATH).storepass.base64

LOCAL_ANDROID_FACEBOOK_APP_ID ?= vegito-local-facebook-app-id
LOCAL_ANDROID_FACEBOOK_CLIENT_TOKEN ?= vegito-local-facebook-client-token

vegito-android-release-keystore: 
	@$(MAKE) $(LOCAL_ANDROID_RELEASE_KEYSTORE_PATH)
.PHONY: vegito-android-release-keystore

$(LOCAL_ANDROID_RELEASE_KEYSTORE_PATH):
	@echo "🔐 Generating release keystore at: $(LOCAL_ANDROID_RELEASE_KEYSTORE_PATH)";
	@$(LOCAL_ANDROID_CONTAINER_EXEC) bash -c ' \
	  set -euo pipefail; \
	  storepass=$$(openssl rand -base64 32); \
	  echo "  - Store Password: $$storepass"; \
	  echo "  - Alias Name: $(LOCAL_ANDROID_RELEASE_KEYSTORE_ALIAS_NAME)"; \
	  echo "  - DName: $(LOCAL_ANDROID_RELEASE_KEYSTORE_DNAME)"; \
	  keytool -genkey -v \
	    -keystore $(LOCAL_ANDROID_RELEASE_KEYSTORE_PATH) \
	    -alias $(LOCAL_ANDROID_RELEASE_KEYSTORE_ALIAS_NAME) \
	    -keyalg RSA \
	    -keysize 2048 \
	    -validity 10000 \
	    -storepass $$storepass \
	    -dname "$(LOCAL_ANDROID_RELEASE_KEYSTORE_DNAME)" ; \
	  base64 $(LOCAL_ANDROID_RELEASE_KEYSTORE_PATH) > $(LOCAL_ANDROID_RELEASE_KEYSTORE_BASE64_PATH); \
	  printf "%s" "$$storepass" | base64 > $(LOCAL_ANDROID_RELEASE_KEYSTORE_STORE_PASS_BASE64_PATH) \
	'

################################################################################
# ANDROID MOBILE IMAGE EXTRACTION
################################################################################
LOCAL_ANDROID_MOBILE_DIR ?= $(VEGITO_ANDROID_DIR)
LOCAL_ANDROID_MOBILE_IMAGE_APK_RELEASE_EXTRACT_PATH ?= ${LOCAL_ANDROID_MOBILE_DIR}/app-release-$(VERSION)-extract.apk
LOCAL_ANDROID_MOBILE_IMAGE ?= ${VEGITO_DOCKER_PUBLIC_IMAGES_BASE_NAME}:application-mobile-${VERSION}

vegito-android-mobile-image-tag-apk-extract:
	@echo "Creating temp container from image $(LOCAL_ANDROID_MOBILE_IMAGE)"
	container_id=$$(docker create $(LOCAL_ANDROID_MOBILE_IMAGE)) && \
	  echo "Copying APK from container $$container_id..." && \
	  docker cp $$container_id:/build/output/app-release-$(VERSION).apk $(LOCAL_ANDROID_MOBILE_IMAGE_APK_RELEASE_EXTRACT_PATH) && \
	  docker rm $$container_id > /dev/null && \
	  echo "✅ APK extracted to $(LOCAL_ANDROID_MOBILE_IMAGE_APK_RELEASE_EXTRACT_PATH)"
.PHONY: vegito-android-mobile-image-tag-apk-extract

LOCAL_ANDROID_MOBILE_IMAGE_AAB_RELEASE_EXTRACT_PATH ?= ${LOCAL_ANDROID_MOBILE_DIR}/app-release-$(VERSION)-extract.aab

vegito-android-mobile-image-tag-aab-extract:
	@echo "Creating temp container from image $(LOCAL_ANDROID_MOBILE_IMAGE)"
	@container_id=$$(docker create $(LOCAL_ANDROID_MOBILE_IMAGE)) && \
	  echo "Copying AAB from container $$container_id..." && \
	  docker cp $$container_id:/build/output/app-release-$(VERSION).aab $(LOCAL_ANDROID_MOBILE_IMAGE_AAB_RELEASE_EXTRACT_PATH) && \
	  docker rm $$container_id > /dev/null && \
	  echo "✅ AAB extracted to $(LOCAL_ANDROID_MOBILE_IMAGE_AAB_RELEASE_EXTRACT_PATH)"
.PHONY: vegito-android-mobile-image-tag-aab-extract

LOCAL_ANDROID_MOBILE_KEYSTORE_SHA1_EXTRACT_PATH ?= ${LOCAL_ANDROID_MOBILE_DIR}/release-${VERSION}-key.keystore.sha1

vegito-android-mobile-image-tag-keystore-sha1-extract:
	@echo "Creating temp container from image $(LOCAL_ANDROID_MOBILE_IMAGE)"
	container_id=$$(docker create $(LOCAL_ANDROID_MOBILE_IMAGE)) && \
	  echo "Copying keystore SHA1 from container $$container_id..." && \
	  docker cp $$container_id:/build/output/app-release-${VERSION}-key.keystore.sha1 $(LOCAL_ANDROID_MOBILE_KEYSTORE_SHA1_EXTRACT_PATH) && \
	  docker rm $$container_id > /dev/null && \
	  echo "✅ Keystore SHA1 extracted to $(LOCAL_ANDROID_MOBILE_KEYSTORE_SHA1_EXTRACT_PATH)"
.PHONY: vegito-android-mobile-image-tag-keystore-sha1-extract

vegito-android-mobile-image-tag-release-extract: \
vegito-android-mobile-image-tag-aab-extract \
vegito-android-mobile-image-tag-apk-extract \
vegito-android-mobile-image-tag-keystore-sha1-extract
.PHONY: vegito-android-mobile-image-tag-release-extract
