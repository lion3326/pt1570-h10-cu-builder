#!/usr/bin/env bash
set -euo pipefail

# 在 `./scripts/feeds install -a` 且 .config 就位之后运行。
# 注意：PassWall 由 diy-part1.sh 直接放到 package/custom/，OpenWrt 会自动
#       扫描 package/*/ 下的 Makefile，无需 feeds install，这里只做存在性校验。

echo "[diy-part2] 开始应用定制补丁"

# ---------- 确认 PassWall 源码就位 ----------
if [ -f "package/custom/luci-app-passwall/Makefile" ]; then
  echo "[diy-part2] PassWall 源码已就位（package/custom/luci-app-passwall）"
else
  echo "::error::未找到 package/custom/luci-app-passwall/Makefile，PassWall 将不进固件" >&2
  exit 1
fi

# ---------- 让 autocore 在 RTL9617C 平台也安装 /sbin/tempinfo ----------
# 上游 autocore Makefile 仅对 ipq%/mediatek%/qualcommax% 安装 tempinfo，
# RTL9617C 虽有 realtek,taurus-thermal 驱动并导出 thermal_zone0，却被条件排除，
# 导致 LuCI 概述页 Temperature 字段读不到 /sbin/tempinfo 而空白。
AUTOCORE_MK="package/emortal/autocore/Makefile"
if [ -f "$AUTOCORE_MK" ]; then
  if grep -q 'qualcommax%' "$AUTOCORE_MK" && ! grep -q 'qualcommax% rtl9617c' "$AUTOCORE_MK"; then
    sed -i 's/ipq% mediatek% qualcommax%/ipq% mediatek% qualcommax% rtl9617c/' "$AUTOCORE_MK"
  fi
  if grep -q 'rtl9617c' "$AUTOCORE_MK"; then
    echo "[diy-part2] autocore 已打补丁：RTL9617C 安装 /sbin/tempinfo（概述页温度）"
  else
    echo "::warning::autocore tempinfo 补丁未匹配，概述页温度可能不显示" >&2
  fi
else
  echo "::warning::未找到 $AUTOCORE_MK，无法打温度补丁" >&2
fi

# ---------- 将 Argon 设为 LuCI 默认主题 ----------
LUCI_CONF="feeds/luci/modules/luci-base/root/etc/config/luci"
if [ -f "$LUCI_CONF" ]; then
  sed -i "s|option mediaurlbase '/luci-static/bootstrap'|option mediaurlbase '/luci-static/argon'|" "$LUCI_CONF"
  if grep -q "/luci-static/argon" "$LUCI_CONF"; then
    echo "[diy-part2] 默认主题已设为 Argon"
  else
    echo "::warning::未匹配到默认 bootstrap 行，Argon 已装但可能非默认主题" >&2
  fi
else
  echo "::warning::未找到 $LUCI_CONF，Argon 仍可在 LuCI 中手动切换" >&2
fi

# ---------- 写入动态固件版本号 ----------
BUILD_STAMP="Build_$(TZ=Asia/Shanghai date '+%Y%m%d_%H%M')_BJT"
sed -i '/^CONFIG_VERSION_CODE=/d' .config
printf 'CONFIG_VERSION_CODE="%s"\n' "$BUILD_STAMP" >> .config
echo "[diy-part2] 固件版本号已设为: $BUILD_STAMP"

echo "[diy-part2] 全部补丁应用完成"
