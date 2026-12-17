LOCAL_ANDROID_APPIUM_DIR ?= $(VEGITO_ANDROID_DIR)/appium

vegito-android-appium-container-up: vegito-android-appium-container-rm
	@$(LOCAL_ANDROID_APPIUM_DIR)/container-up.sh
.PHONY: vegito-android-appium-container-up