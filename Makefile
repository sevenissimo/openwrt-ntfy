# OpenWrt package Makefile for ntfy-sh
include $(TOPDIR)/rules.mk

PKG_NAME:=ntfy-sh
PKG_VERSION:=1.0.0
PKG_RELEASE:=1

PKG_MAINTAINER:=Your Name <you@example.com>
PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=LICENSE

include $(INCLUDE_DIR)/package.mk

define Package/ntfy-sh
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Lightweight ntfy notification helper (ash/curl)
  DEPENDS:=+curl
  URL:=https://github.com/youruser/openwrt-ntfy
endef

define Package/ntfy-sh/description
  Send push notifications to an ntfy server from OpenWrt.
  Configuration is stored in /etc/ntfy.conf (curl -K format).
endef

define Package/ntfy-sh/conffiles
/etc/ntfy.conf
endef

define Build/Prepare
endef

define Build/Compile
endef

define Package/ntfy-sh/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) ./files/ntfy.sh $(1)/usr/bin/ntfy
	$(INSTALL_DIR) $(1)/etc
	$(INSTALL_CONF) ./files/ntfy.conf $(1)/etc/ntfy.conf
endef

$(eval $(call BuildPackage,ntfy-sh))
