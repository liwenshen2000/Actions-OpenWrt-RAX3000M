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

# 1) 使用上游 24.10 分支自带的 MT7981 默认配置：defconfig/mt7981-ax3000.config
#    其中的 MTK/conninfra/WARP 开关都是作者验证过的组合
cp defconfig/mt7981-ax3000.config .config

# 2) 该默认配置勾选了 20 个 mt7981 设备（MULTI_PROFILE），只保留 CMCC RAX3000M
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
