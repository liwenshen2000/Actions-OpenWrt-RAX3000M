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

# 1) 不沿用仓库自带的 21.02 .config：从设备 defconfig 默认配置起步
cat > .config <<'EOF'
CONFIG_TARGET_mediatek=y
CONFIG_TARGET_mediatek_filogic=y
CONFIG_TARGET_MULTI_PROFILE=y
CONFIG_TARGET_DEVICE_mediatek_filogic_DEVICE_cmcc_rax3000m=y
# 设备默认带 mt76（kmod-mt7915e 等），与 mtwifi 冲突，这里按 "-包名" 语法剔除
CONFIG_TARGET_DEVICE_PACKAGES_mediatek_filogic_DEVICE_cmcc_rax3000m="-kmod-mt7915e -kmod-mt7981-firmware -mt7981-wo-firmware"
EOF

make defconfig
grep -q '^CONFIG_TARGET_mediatek_filogic=y' .config
grep -q '^CONFIG_TARGET_DEVICE_mediatek_filogic_DEVICE_cmcc_rax3000m=y' .config

# 2) 补齐 MTK 无线/conninfra/HNAT：这些 vendor 开关默认全为 n，
#    缺少 conninfra 相关项会直接导致 conninfra.ko 链接失败（apconninfra_of_ids 未定义）
cat >> .config <<'EOF'
CONFIG_PACKAGE_kmod-conninfra=y
CONFIG_PACKAGE_kmod-mt_wifi=y
CONFIG_PACKAGE_kmod-warp=y
CONFIG_CONNINFRA_AUTO_UP=y
CONFIG_CONNINFRA_EMI_SUPPORT=y
CONFIG_MTK_CHIP_MT7981=y
CONFIG_MTK_CONNINFRA_APSOC=y
CONFIG_MTK_CONNINFRA_APSOC_MT7981=y
CONFIG_MTK_DBDC_MODE=y
CONFIG_MTK_FIRST_IF_EEPROM_FLASH=y
CONFIG_MTK_FIRST_IF_IPAILNA=y
CONFIG_MTK_FIRST_IF_MT7981=y
CONFIG_MTK_SECOND_IF_NONE=y
CONFIG_MTK_THIRD_IF_NONE=y
CONFIG_WARP_VERSION=2
CONFIG_MTK_WHNAT_SUPPORT=m
CONFIG_WED_HW_RRO_SUPPORT=y
CONFIG_MTK_WIFI_BASIC_FUNC=y
CONFIG_MTK_WIFI_DRIVER=y
CONFIG_MTK_WIFI_FW_BIN_LOAD=y
CONFIG_MTK_WIFI_MODE_AP=m
CONFIG_MTK_WIFI_MT_MAC=y
CONFIG_MTK_MT_WIFI=m
CONFIG_MTK_MT_WIFI_PATH="mt_wifi"
CONFIG_MTK_MT_MAC=y
CONFIG_MTK_MT_AP_SUPPORT=m
CONFIG_MTK_SUPPORT_OPENWRT=y
CONFIG_MTK_CAL_BIN_FILE_SUPPORT=y
CONFIG_MTK_APCLI_SUPPORT=y
CONFIG_MTK_MBSS_SUPPORT=y
CONFIG_MTK_MBSS_DTIM_SUPPORT=y
CONFIG_MTK_WDS_SUPPORT=y
CONFIG_MTK_VLAN_SUPPORT=y
CONFIG_MTK_IGMP_SNOOP_SUPPORT=y
CONFIG_MTK_MUMIMO_SUPPORT=y
CONFIG_MTK_MU_RA_SUPPORT=y
CONFIG_MTK_TXBF_SUPPORT=y
CONFIG_MTK_MLME_MULTI_QUEUE_SUPPORT=y
CONFIG_MTK_DOT11_N_SUPPORT=y
CONFIG_MTK_DOT11_VHT_AC=y
CONFIG_MTK_DOT11_HE_AX=y
CONFIG_MTK_DOT11K_RRM_SUPPORT=y
CONFIG_MTK_DOT11R_FT_SUPPORT=y
CONFIG_MTK_DOT11W_PMF_SUPPORT=y
CONFIG_MTK_WPA3_SUPPORT=y
CONFIG_MTK_OWE_SUPPORT=y
CONFIG_MTK_WSC_INCLUDED=y
CONFIG_MTK_WSC_V2_SUPPORT=y
CONFIG_MTK_CON_WPS_SUPPORT=y
CONFIG_MTK_MT_DFS_SUPPORT=y
CONFIG_MTK_FAST_NAT_SUPPORT=y
CONFIG_MTK_HDR_TRANS_RX_SUPPORT=y
CONFIG_MTK_HDR_TRANS_TX_SUPPORT=y
CONFIG_MTK_WLAN_HOOK=y
CONFIG_MTK_WLAN_SERVICE=y
CONFIG_MTK_SCS_FW_OFFLOAD=y
CONFIG_MTK_MEMORY_SHRINK=y
CONFIG_MTK_MEMORY_SHRINK_AGGRESS=y
CONFIG_MTK_BACKGROUND_SCAN_SUPPORT=y
CONFIG_MTK_OFFCHANNEL_SCAN_FEATURE=y
CONFIG_MTK_AIR_MONITOR=y
CONFIG_MTK_SPECTRUM_SUPPORT=y
CONFIG_MTK_ICAP_SUPPORT=y
CONFIG_MTK_TPC_SUPPORT=y
CONFIG_MTK_MGMT_TXPWR_CTRL=y
CONFIG_MTK_ANTENNA_CONTROL_SUPPORT=y
CONFIG_MTK_SMART_CARRIER_SENSE_SUPPORT=y
CONFIG_MTK_ACK_CTS_TIMEOUT_SUPPORT=y
CONFIG_MTK_AMPDU_CONF_SUPPORT=y
CONFIG_MTK_G_BAND_256QAM_SUPPORT=y
CONFIG_MTK_RA_PHY_RATE_SUPPORT=y
CONFIG_MTK_MCAST_RATE_SPECIFIC=y
CONFIG_MTK_RED_SUPPORT=y
CONFIG_MTK_QOS_R1_SUPPORT=y
CONFIG_MTK_UAPSD=y
CONFIG_MTK_WNM_SUPPORT=y
CONFIG_MTK_INTERWORKING=y
CONFIG_MTK_MAP_SUPPORT=y
CONFIG_MTK_MAP_R2_VER_SUPPORT=y
CONFIG_MTK_MAP_R3_VER_SUPPORT=y
CONFIG_MTK_WIFI_TWT_SUPPORT=y
CONFIG_MTK_WIFI_EAP_FEATURE=y
CONFIG_MTK_GREENAP_SUPPORT=y
CONFIG_MTK_RTMP_FLASH_SUPPORT=y
CONFIG_MTK_CFG_SUPPORT_FALCON_MURU=y
CONFIG_MTK_CFG_SUPPORT_FALCON_PP=y
CONFIG_MTK_CFG_SUPPORT_FALCON_SR=y
CONFIG_MTK_CFG_SUPPORT_FALCON_TXCMD_DBG=y
EOF

# 2.1) 25.12 分支的 mt_wifi 源码(7.6.6.1)和 config.in 默认值对不上：
#      ATE/PRE_CAL 默认 y，但源码里没有 DCOC_IMAGE_SIZE、PRE_CAL_SIZE_ONE_CARD
#      这些宏，打开后 eeprom.c / ee_flash.c / mt_testmode.c 直接编译失败，
#      这里按能编过的状态显式关掉（ATE 只是产测功能）
cat >> .config <<'EOF'
# CONFIG_MTK_ATE_SUPPORT is not set
# CONFIG_MTK_PRE_CAL_TRX_SET1_SUPPORT is not set
# CONFIG_MTK_PRE_CAL_TRX_SET2_SUPPORT is not set
EOF

# 2.2) 7.6.6.1 的 vendor 代码在 GCC 14 下会被 -Werror=implicit-function-declaration
#      等默认严格项卡住（24.10 用的 GCC 13 只当 warning），例如 ap_cfg.c 里的
#      wtbl_update_pwr_offset 只在 mt_fmac.h 中声明。这里把这类“老代码”告警降级，
#      函数本身在 mac/mt_fmac.c 里有实现（MT7981 编译块带 -DMT_FMAC）
#      注意：kbuild 实际编译的是 mt_wifi_ap/Makefile，os/linux 下那份不会被引用
SOFT_CFLAGS='-Wno-error=implicit-function-declaration -Wno-error=int-conversion -Wno-error=incompatible-pointer-types -Wno-error=return-mismatch -Wno-error=declaration-missing-parameter-type'
for MK in \
	package/mtk/drivers/mt_wifi/src/mt_wifi_ap/Makefile \
	package/mtk/drivers/mt_wifi/src/mt_wifi/os/linux/Makefile.mt_wifi_ap
do
	[ -f "$MK" ] || continue
	grep -q 'Wno-error=implicit-function-declaration' "$MK" && continue
	printf '\nEXTRA_CFLAGS += %s\n' "$SOFT_CFLAGS" >> "$MK"
	grep -q 'Wno-error=implicit-function-declaration' "$MK" || { echo "failed to patch $MK"; exit 1; }
done

# 2.3) 更直接的一处修复：ap_cfg.c / cmm_cfg.c 调用了 wtbl_update_pwr_offset，
#      但只有 mt_fmac.h 里声明它，而这两个文件没 include 那个头。这里补上原型，
#      实现位于 mac/mt_fmac.c（MT7981 编译块带 -DMT_FMAC）
for SRC in \
	package/mtk/drivers/mt_wifi/src/mt_wifi/embedded/ap/ap_cfg.c \
	package/mtk/drivers/mt_wifi/src/mt_wifi/embedded/common/cmm_cfg.c
do
	[ -f "$SRC" ] || continue
	grep -q 'INT wtbl_update_pwr_offset' "$SRC" && continue
	sed -i '0,/^#include "rt_config.h"/s//#include "rt_config.h"\n\n#ifdef MGMT_TXPWR_CTRL\nINT wtbl_update_pwr_offset(struct _RTMP_ADAPTER *pAd, struct wifi_dev *wdev);\n#endif/' "$SRC"
	grep -q 'INT wtbl_update_pwr_offset' "$SRC" || { echo "failed to add prototype to $SRC"; exit 1; }
done

# 2.4) 同类问题：这些文件用到 mt_fmac.h 里的枚举/函数（ENUM_AHDBUG_*、mtf_*），
#      但都没有 include 那个头，GCC 下直接报 undeclared，这里统一补上
for SRC in \
	package/mtk/drivers/mt_wifi/src/mt_wifi/embedded/sta/sta.c \
	package/mtk/drivers/mt_wifi/src/mt_wifi/embedded/common/cmm_data.c \
	package/mtk/drivers/mt_wifi/src/mt_wifi/embedded/mcu/andes_core.c \
	package/mtk/drivers/mt_wifi/src/mt_wifi/embedded/mcu/wifi_md_coex.c \
	package/mtk/drivers/mt_wifi/src/mt_wifi/chips/mt7981_dbg.c \
	package/mtk/drivers/mt_wifi/src/mt_wifi/chips/mt7986_dbg.c
do
	[ -f "$SRC" ] || continue
	grep -q 'mt_fmac\.h' "$SRC" && continue
	sed -i '0,/^#include "rt_config.h"/s//&\n#include "mac\/mac_mt\/fmac\/mt_fmac.h"/' "$SRC"
	grep -q 'mt_fmac\.h' "$SRC" || { echo "failed to add mt_fmac.h include to $SRC"; exit 1; }
done

# 3) 设备默认配置不含 LuCI，补齐管理界面
cat >> .config <<'EOF'
CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-i18n-base-zh-cn=y
CONFIG_PACKAGE_luci-app-mtwifi-cfg=y
CONFIG_PACKAGE_luci-app-turboacc-mtk=y
EOF

make defconfig

# 4) 关键项校验，避免把错误配置带进一小时后的编译
grep -q '^CONFIG_PACKAGE_kmod-mt_wifi=y' .config || { echo "kmod-mt_wifi not enabled"; exit 1; }
grep -q '^CONFIG_MTK_CONNINFRA_APSOC_MT7981=y' .config || { echo "conninfra apsoc not enabled"; exit 1; }
if grep -qE '^CONFIG_MTK_(ATE_SUPPORT|PRE_CAL_TRX_SET[12]_SUPPORT)=y' .config; then
	echo "broken ate/pre-cal options still enabled (7.6.6.1 source lacks required macros):"
	grep -E '^CONFIG_MTK_(ATE_SUPPORT|PRE_CAL_TRX_SET[12]_SUPPORT)=y' .config
	exit 1
fi
grep -q '^CONFIG_MTK_MGMT_TXPWR_CTRL=y' .config || { echo "MGMT_TXPWR_CTRL disabled, 011 patch needs its struct members"; exit 1; }

# mt76 与 mtwifi 互斥：直接关闭 .config 里的 mt76/mt79xx 系列（kmod-mt7981-firmware 也在 mt76 包里）
sed -i -E 's/^CONFIG_(PACKAGE_kmod-mt(76|79)[0-9a-zA-Z_-]*)=y$/# CONFIG_\1 is not set/' .config
make defconfig
if grep -qE '^CONFIG_PACKAGE_kmod-mt(76|79)[0-9a-zA-Z_-]*=y' .config; then
	echo "mt76 packages still enabled (conflicts with mtwifi):"
	grep -E '^CONFIG_PACKAGE_kmod-mt(76|79)[0-9a-zA-Z_-]*=y' .config
	exit 1
fi

echo "--- resolved config ---"
grep -E '^CONFIG_TARGET_(BOARD|SUBTARGET|ARCH_PACKAGES|DEVICE_mediatek)' .config
grep -E '^CONFIG_PACKAGE_luci(-app-mtwifi-cfg|-app-turboacc-mtk|-i18n-base-zh-cn)?=' .config
grep -E '^CONFIG_(MTK_CHIP_MT7981|MTK_CONNINFRA_APSOC|PACKAGE_kmod-mt_wifi|PACKAGE_kmod-warp)=' .config
