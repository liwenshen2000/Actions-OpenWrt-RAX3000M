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

# 1) 直接使用上游 24.10 分支自带的 MT7981 默认配置：defconfig/mt7981-ax3000.config
#    其中的 MTK/conninfra/WARP 开关都是作者验证过的组合，不再手写任何 MTK 选项
test -f defconfig/mt7981-ax3000.config
cp defconfig/mt7981-ax3000.config .config

# 2) 该默认配置默认勾选了 20 个 mt7981 设备（MULTI_PROFILE），这里只保留 CMCC RAX3000M
sed -i -E '/^CONFIG_TARGET_DEVICE_mediatek_filogic_DEVICE_[^=]+=y$/d' .config
sed -i -E '/^CONFIG_TARGET_DEVICE_PACKAGES_mediatek_filogic_DEVICE_[^=]+=""$/d' .config
cat >> .config <<'EOF'
CONFIG_TARGET_DEVICE_mediatek_filogic_DEVICE_cmcc_rax3000m=y
# 设备默认包列表清空，避免把 mt76 系列拉进来（与 mtwifi 互斥）
CONFIG_TARGET_DEVICE_PACKAGES_mediatek_filogic_DEVICE_cmcc_rax3000m=""
EOF

# 3) 默认配置不含 luci 元包（只有几个 luci-app），补上 Web 界面
cat >> .config <<'EOF'
CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-i18n-base-zh-cn=y
EOF

make defconfig

# 4) 校验关键项，避免把错误配置带进一小时的编译
grep -q '^CONFIG_TARGET_DEVICE_mediatek_filogic_DEVICE_cmcc_rax3000m=y' .config || { echo "target device not selected"; exit 1; }
grep -q '^CONFIG_PACKAGE_kmod-mt_wifi=y' .config || { echo "kmod-mt_wifi not enabled"; exit 1; }
grep -q '^CONFIG_PACKAGE_kmod-warp=y' .config || { echo "kmod-warp not enabled"; exit 1; }
grep -q '^CONFIG_MTK_CHIP_MT7981=y' .config || { echo "mt7981 chip not selected"; exit 1; }
grep -q '^CONFIG_PACKAGE_luci=y' .config || { echo "luci not enabled"; exit 1; }

# mtwifi 与 mt76 互斥，若被设备依赖重新拉起来就强制关掉
MT76_RE='^CONFIG_PACKAGE_(kmod-mt76[0-9a-zA-Z_-]*|kmod-mt7915e|kmod-mt7916[0-9a-zA-Z_-]*|kmod-mt7981-firmware|kmod-mt7986-firmware|mt7981-wo-firmware|mt7986-wo-firmware)=y$'
if grep -qE "$MT76_RE" .config; then
	echo "mt76 packages conflict with mtwifi, disabling:"
	grep -E "$MT76_RE" .config
	sed -i -E 's/^(CONFIG_PACKAGE_(kmod-mt76[0-9a-zA-Z_-]*|kmod-mt7915e|kmod-mt7916[0-9a-zA-Z_-]*|kmod-mt7981-firmware|kmod-mt7986-firmware|mt7981-wo-firmware|mt7986-wo-firmware))=y$/# \1 is not set/' .config
	make defconfig
	if grep -qE "$MT76_RE" .config; then
		echo "mt76 packages still enabled"
		exit 1
	fi
fi

echo "--- resolved config ---"
grep -E '^CONFIG_TARGET_(BOARD|SUBTARGET|ARCH_PACKAGES|DEVICE_mediatek)' .config
grep -E '^CONFIG_(MTK_CHIP_MT7981|MTK_WHNAT_SUPPORT|PACKAGE_kmod-mt_wifi|PACKAGE_kmod-warp|WARP_VERSION)=' .config
grep -E '^CONFIG_PACKAGE_luci(-i18n-base-zh-cn|-app-mtwifi-cfg|-app-turboacc-mtk)?=' .config
