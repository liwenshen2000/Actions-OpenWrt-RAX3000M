#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

set -e

# 不沿用仓库自带的 21.02 .config：从设备 defconfig 默认配置起步
cat > .config <<'EOF'
CONFIG_TARGET_mediatek=y
CONFIG_TARGET_mediatek_filogic=y
CONFIG_TARGET_MULTI_PROFILE=y
CONFIG_TARGET_DEVICE_mediatek_filogic_DEVICE_cmcc_rax3000m=y
CONFIG_TARGET_DEVICE_PACKAGES_mediatek_filogic_DEVICE_cmcc_rax3000m=""
EOF

make defconfig
grep -q '^CONFIG_TARGET_mediatek_filogic=y' .config
grep -q '^CONFIG_TARGET_DEVICE_mediatek_filogic_DEVICE_cmcc_rax3000m=y' .config

# 默认配置不含 LuCI，补齐管理界面与 MTK 无线/HNAT 应用
cat >> .config <<'EOF'
CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-i18n-base-zh-cn=y
CONFIG_PACKAGE_luci-app-mtwifi-cfg=y
CONFIG_PACKAGE_luci-app-turboacc-mtk=y
CONFIG_PACKAGE_kmod-mt_wifi=y
CONFIG_PACKAGE_kmod-mediatek_hnat=y
CONFIG_MTK_WHNAT_SUPPORT=m
CONFIG_WED_HW_RRO_SUPPORT=y
EOF

make defconfig

# 无线驱动与 HNAT 是编译必需项，缺失会直接失败，这里提前拦截
grep -q '^CONFIG_PACKAGE_kmod-mt_wifi=y' .config || { echo "kmod-mt_wifi not enabled"; exit 1; }
grep -q '^CONFIG_PACKAGE_kmod-mediatek_hnat=y' .config || { echo "kmod-mediatek_hnat not enabled"; exit 1; }

echo "--- resolved config ---"
grep -E '^CONFIG_TARGET_(BOARD|SUBTARGET|ARCH_PACKAGES|DEVICE_mediatek)' .config
grep -E '^CONFIG_PACKAGE_luci(-app-mtwifi-cfg|-app-turboacc-mtk|-i18n-base-zh-cn)?=' .config
