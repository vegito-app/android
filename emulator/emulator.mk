LOCAL_ANDROID_ADB ?= $(LOCAL_ANDROID_CONTAINER_EXEC) adb

LOCAL_ANDROID_EMULATOR_SCREENSHOT_PATH ?= $(LOCAL_ANDROID_MOBILE_DIR)/release-$(VERSION)-screenshot.png

vegito-android-emulator-screenshot:
	@echo "Capturing screenshot from Android Emulator..."
	@$(LOCAL_ANDROID_ADB) exec-out screencap -p > $(LOCAL_ANDROID_EMULATOR_SCREENSHOT_PATH)
	@echo "✅ Screenshot saved to $(LOCAL_ANDROID_EMULATOR_SCREENSHOT_PATH)"
.PHONY: vegito-android-emulator-screenshot

vegito-android-emulator-wait-for-boot:
	@echo "ORIGIN LOCAL_ANDROID_CONTAINER_NAME = $(origin LOCAL_ANDROID_CONTAINER_NAME)"
	@echo "FLAVOR LOCAL_ANDROID_CONTAINER_NAME = $(flavor LOCAL_ANDROID_CONTAINER_NAME)"
	@echo "VALUE  LOCAL_ANDROID_CONTAINER_NAME = '$(LOCAL_ANDROID_CONTAINER_NAME)'"
	@echo "ORIGIN LOCAL_ANDROID_CONTAINER_EXEC = $(origin LOCAL_ANDROID_CONTAINER_EXEC)"
	@echo "VALUE  LOCAL_ANDROID_CONTAINER_EXEC = '$(LOCAL_ANDROID_CONTAINER_EXEC)'"
	@echo "ORIGIN LOCAL_ANDROID_ADB = $(origin LOCAL_ANDROID_ADB)"
	@echo "VALUE  LOCAL_ANDROID_ADB = '$(LOCAL_ANDROID_ADB)'"
	@echo "------------------------------------"
	@$(LOCAL_ANDROID_ADB) wait-for-device
	@$(LOCAL_ANDROID_ADB) shell getprop sys.boot_completed | grep -m 1 '1'
.PHONY: vegito-android-emulator-wait-for-boot

vegito-android-emulator-logs:
	@echo "Fetching last 10 lines of Android Emulator logs..."
	@$(LOCAL_ANDROID_ADB) logcat -T 10
.PHONY: vegito-android-emulator-logs

vegito-android-emulator-app-logs:
	@echo "Fetching Android Emulator application logs only..."
	PID=`$(LOCAL_ANDROID_ADB) shell pidof $(LOCAL_ANDROID_PACKAGE_NAME) 2>/dev/null` && \
	if [ -z "$$PID" ]; then \
	  echo "❌ Application $(LOCAL_ANDROID_PACKAGE_NAME) is not running"; \
	  exit 1; \
	fi && \
	echo "📌 Using PID=$$PID" && \
	$(LOCAL_ANDROID_ADB) logcat --pid=$$PID -v brief
.PHONY: vegito-android-emulator-app-logs

vegito-android-emulator-adb-devices-list:
	@echo "Listing connected Android Emulator devices..."
	@$(LOCAL_ANDROID_ADB) devices -l
.PHONY: vegito-android-emulator-adb-devices-list

vegito-android-emulator-app-uninstall:
	@echo "Uninstalling the app from the emulator"
	@$(LOCAL_ANDROID_ADB) uninstall $(LOCAL_ANDROID_PACKAGE_NAME) || true
.PHONY: vegito-android-emulator-app-uninstall

vegito-android-emulator-avd-start:
	@$(LOCAL_ANDROID_CONTAINER_EXEC) android-emulator-avd-start.sh
.PHONY: vegito-android-emulator-avd-start

vegito-android-emulator-avd-restart:
	@echo "Restarting android-studio emulator..."
	@$(LOCAL_ANDROID_CONTAINER_EXEC) bash -c ' \
	  android-emulator-avd-start.sh ; \
	'
.PHONY: vegito-android-emulator-avd-restart

vegito-android-emulator-kernel:
	@echo "Showing emulator kernel..."
	@$(LOCAL_ANDROID_CONTAINER_EXEC) bash -c ' \
	  echo "[*] Showing emulator kernel..." ; \
	  emulator -avd $$LOCAL_ANDROID_EMULATOR_AVD_NAME -no-snapshot-save -wipe-data -show-kernel ; \
	  echo "[*] Emulator kernel shown." ; \
	'
.PHONY: vegito-android-emulator-kernel

vegito-android-emulator-dump: 
	@$(LOCAL_ANDROID_CONTAINER_EXEC) bash -c ' \
	  set -e ; \
	  output_dir=$(LOCAL_ANDROID_STUDIO_DIR)/_emulator_dump ; \
	  mkdir -p $$output_dir ; \
	  cd $$output_dir ; \
	  echo Capture android-studio mobile, outputs folder : $$(pwd) ; \
	  adb shell uiautomator dump --compressed ; \
	  adb pull /sdcard/window_dump.xml ; \
	  adb shell rm /sdcard/window_dump.xml ; \
	  adb shell screencap -p /sdcard/popup.png ; \
	  adb pull /sdcard/popup.png ; \
	  adb shell rm /sdcard/popup.png ; \
	  adb shell uiautomator dump /sdcard/dump.xml ; \
	  adb pull /sdcard/dump.xml ./dump.xml ; \
	  adb shell rm /sdcard/dump.xml ; \
	  sudo chmod o+rw -R $$(pwd) ; \
	  echo "Capture android-studio mobile done, outputs folder : $$(pwd)" ; \
	'
.PHONY: vegito-android-emulator-dump

vegito-android-emulator-data-load:
	@$(LOCAL_ANDROID_CONTAINER_EXEC) \
	make -C ../.. vegito-android-emulator-data-load-mobile-images
	@echo "Data loaded to android-studio emulator"
.PHONY: vegito-android-emulator-data-load

vegito-android-emulator-data-load-mobile-images:
	@bash -c ' \
	set -e ; \
	echo "Load android-studio emulator data, inputs folder : $$(pwd)" ; \
	$(LOCAL_ANDROID_STUDIO_DIR)/emulator-data-load.sh \
		$(VEGITO_EXAMPLE_APPLICATION_DIR)/tests/mobile_images ; \
	'
.PHONY: vegito-android-emulator-data-load-mobile-images

vegito-android-emulator-app-sha1-debug-fingerprint:
	@echo "Android Studio Emulator SHA1 fingerprint:" 
	@$(LOCAL_ANDROID_CONTAINER_EXEC) \
	  keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
.PHONY: vegito-android-emulator-app-sha1-debug-fingerprint

vegito-android-emulator-app-sha1:
	@echo "Fetching SHA1 of installed APK..."
	@$(LOCAL_ANDROID_CONTAINER_EXEC) sh -c '\
	  set -e; \
	  APK_PATH=$$(adb shell pm path $(LOCAL_ANDROID_PACKAGE_NAME) | sed "s/package://"); \
	  echo "📦 APK path: $$APK_PATH"; \
	  adb pull $$APK_PATH /tmp/app.apk > /dev/null; \
	  apksigner verify --print-certs /tmp/app.apk; \
	'
.PHONY: vegito-android-emulator-app-sha1

vegito-android-emulator-crash:
	@echo "Fetching Android Emulator crash logs..."
	@$(LOCAL_ANDROID_ADB) logcat -v brief AndroidRuntime:E *:S
.PHONY: vegito-android-emulator-crash
