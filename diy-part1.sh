#!/usr/bin/env bash
# ================================================
# diy-part1.sh —— 拉取 PassWall 插件源码到 package/custom
# 运行目录：上游源码根目录；时机：feeds install 之后、加载 .config 之前
#
# 本仓库只拉取一个插件：
#   luci-app-passwall —— LuCI 界面（Xray 内核由 common 的 INCLUDE_Xray=y 带入，
#                        xray-core 来自上游 packages feed，无需在此拉取）
#
# 已按需求移除：openclash、ddns-go、adguardhome、ddnsto(ddns.to)
# ================================================

set -euo pipefail

PKG_DIR="package/custom"
mkdir -p "$PKG_DIR"

NAME="luci-app-passwall"
URL="https://github.com/Openwrt-Passwall/openwrt-passwall"
BR="main"
SUB="luci-app-passwall"

if find package -maxdepth 5 -type d -name "$NAME" 2>/dev/null | grep -q .; then
  echo "跳过 $NAME：源码树已存在同名包"
  exit 0
fi

tmp="$(mktemp -d)/src"
if ! git clone --depth 1 -b "$BR" "$URL" "$tmp"; then
  echo "::error::$NAME 拉取失败，无法继续" >&2
  exit 1
fi

src=""
if [ -n "$SUB" ] && [ -f "$tmp/$SUB/Makefile" ]; then
  src="$tmp/$SUB"
elif [ -f "$tmp/$NAME/Makefile" ]; then
  src="$tmp/$NAME"
elif [ -f "$tmp/Makefile" ]; then
  src="$tmp"
fi

if [ -z "$src" ]; then
  echo "::error::$NAME 未找到 Makefile" >&2
  exit 1
fi

rm -rf "$PKG_DIR/$NAME"
cp -r "$src" "$PKG_DIR/$NAME"
echo "[diy-part1] $NAME -> $PKG_DIR/$NAME 完成"
