GW_CTXSW_TEST_VERSION = 1.0
GW_CTXSW_TEST_SITE = $(BR2_EXTERNAL_GW_PATH)/package/gw-ctxsw-test/src
GW_CTXSW_TEST_SITE_METHOD = local

define GW_CTXSW_TEST_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) $(@D)/ctxsw_test.c -o $(@D)/ctxsw_test
endef

define GW_CTXSW_TEST_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/ctxsw_test $(TARGET_DIR)/usr/bin/ctxsw_test
endef

$(eval $(generic-package))
