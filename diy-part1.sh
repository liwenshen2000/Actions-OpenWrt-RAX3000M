#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

set -e

# 25.12 分支没有携带 dl/ 里的 MTK 源码包，这里从 24.10 分支补齐
DL_BASE="https://raw.githubusercontent.com/padavanonly/immortalwrt-mt798x-mtwifi/openwrt-24.10-6.6/dl"
mkdir -p dl
for f in \
	datconf-6bb733f7.tar.bz2 \
	mt798x-7.6.6.1-src.tar.xz \
	warp_20221209-3e6ae1-src.tar.xz \
	mt7981-7.6.7.0-20221209-b9c02f-obj.tar.xz \
	mt7986-7.6.7.0-20221209-b9c02f-obj.tar.xz \
	mt7981_20220425-4c770b-obj.tar.xz \
	warp_20220425-d15d0a-obj.tar.xz
do
	echo "fetching $f"
	curl -fsSL -o "dl/$f" "$DL_BASE/$f"
done
ls -lh dl
