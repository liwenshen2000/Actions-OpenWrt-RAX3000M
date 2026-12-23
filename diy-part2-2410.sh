#!/bin/bash
#
# 24.10 (kernel 6.6) 迁移专用：在 defconfig 默认配置基础上做最小裁剪/补充
# 说明：
#   - 设备默认配置来自 target/linux/mediatek/image/filogic.mk 的 Device/cmcc_rax3000m
#   - 本脚本只做增量修改，不执行 make defconfig（由 workflow 统一收尾）
#   - 不使用仓库中为 21.02 准备的 .config

set -e

# 设备默认配置不含 LuCI，这里补齐管理界面与 MTK 无线/HNAT 相关应用
cat >> .config <<'EOF'
CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-i18n-base-zh-cn=y
CONFIG_PACKAGE_luci-app-mtwifi-cfg=y
CONFIG_PACKAGE_luci-app-turboacc-mtk=y
EOF
