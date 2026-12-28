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

# Modify default IP
#sed -i 's/192.168.1.1/192.168.50.5/g' package/base-files/files/bin/config_generate

# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate

# ---------------------------------------------------------------------------
# Fix: Rust 1.96.1 "failed to download llvm from ci" (curl 404 -> exit code 2)
# ---------------------------------------------------------------------------
RUST_MK="feeds/packages/lang/rust/Makefile"
if [ -f "$RUST_MK" ]; then
    if ! grep -q -- '--set=llvm.download-ci-llvm=false' "$RUST_MK"; then
        sed -i 's|--build-dir $(HOST_BUILD_DIR)/build \\|--set=llvm.download-ci-llvm=false \\\n\t\t--build-dir $(HOST_BUILD_DIR)/build \\|' "$RUST_MK"
    fi
    echo "Patched: $RUST_MK (download-ci-llvm=false, build LLVM locally)"
else
    echo "WARN: $RUST_MK not found, skip rust fix"
fi

# ---------------------------------------------------------------------------
# Fix: rtl9617c-wfo PE 固件校验失败
# 报错：ValueError: unvalidated PE instruction(s): 0xbfc01484: 0x00200008 (jr $at)
# ---------------------------------------------------------------------------
WFO_FW_MK="feeds/rtl9617c/rtl9617c-wfo/firmware/Makefile"
if [ -f "$WFO_FW_MK" ]; then
    if ! grep -q -- '-fno-jump-tables' "$WFO_FW_MK"; then
        sed -i 's|-fno-unroll-loops \\|-fno-unroll-loops -fno-jump-tables \\|' "$WFO_FW_MK"
    fi
    echo "Patched: $WFO_FW_MK (-fno-jump-tables for clang>=19)"
else
    echo "WARN: $WFO_FW_MK not found, skip PE ISA fix"
fi
