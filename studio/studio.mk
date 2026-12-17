export LOCAL_ANDROID_STUDIO_DIR ?= $(VEGITO_ANDROID_DIR)/studio

vegito-android-studio-container-up: vegito-android-studio-container-rm
	@$(LOCAL_ANDROID_STUDIO_DIR)/docker-compose-up.sh &
	@$(VEGITO_DOCKER_COMPOSE) logs android-studio
	@echo
	@echo Started Androïd studio display: 
	@echo Run "'make $(@:%-up=%-logs)'" to retrieve more logs
.PHONY: vegito-android-studio-container-up

# high quality
vegito-android-studio-lan:
	@echo "⚠️  Starting Android Studio with LAN-optimized settings..."
	@echo "📌 Note: This mode is best suited for low-latency,
	@$(MAKE) vegito-android-studio-container-up \
	  XPRA_ARGS="\
	    --quality=90 \
	    --speed=40 \
	    --encoding=h264 \
	  "
.PHONY: vegito-android-studio-lan

# high efficiency
vegito-android-studio-wan:
	@echo "⚠️  Starting Android Studio with WAN-optimized settings..."
	@echo "📌 Note: This mode prioritizes smooth streaming and low bandwidth usage over
	@$(MAKE) vegito-android-studio-container-up \
	  XPRA_ARGS="\
	    --quality=40 \
	    --speed=90 \
	    --encoding=webp \
	  "
.PHONY: vegito-android-studio-wan

# lossless
vegito-android-studio-ide:
	@echo "⚠️  Starting Android Studio with lossless settings..."
	@echo "📌 Note: This mode provides the best visual quality, but may require a high-bandwidth connection for smooth performance."
	@$(MAKE) vegito-android-studio-container-up \
	  XPRA_ARGS="\
	    --quality=100 \
	    --speed=0 \
	    --encoding=rgb \
	  "
.PHONY: vegito-android-studio-ide

# Smooth streaming
vegito-android-studio-video:
	@echo "⚠️  Starting Android Studio with video streaming settings..."
	@echo "📌 Note: This mode prioritizes smooth streaming over visual quality. It's recommended for low-bandwidth connections."
	@$(MAKE) vegito-android-studio-container-up \
	  XPRA_ARGS="\
	    --quality=60 \
	    --speed=80 \
	    --encoding=h264 \
	  "
.PHONY: vegito-android-studio-video
