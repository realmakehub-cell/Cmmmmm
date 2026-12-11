export ARCHS = arm64 arm64e
export TARGET = iphone:clang:latest:14.0
INSTALL_TARGET_PROCESSES = Roblox

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = VexHUD
VexHUD_FILES = HUD.xm
VexHUD_CFLAGS = -fobjc-arc
VexHUD_FRAMEWORKS = UIKit Foundation QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk
