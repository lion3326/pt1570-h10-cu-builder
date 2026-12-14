#!/usr/bin/env bash
# 通用重试执行器：命令失败时按次数自动重试，带递增退避。
#
# 用法: build-with-retry.sh <标签> <最大尝试次数> <命令> [参数...]

set -uo pipefail

label="${1:?用法: build-with-retry.sh <标签> <最大尝试次数> <命令...>}"
max="${2:?缺少最大尝试次数}"
shift 2

attempt=1
while (( attempt <= max )); do
  echo "===== [$label] 第 $attempt/$max 次尝试 ($(date '+%Y-%m-%d %H:%M:%S')) ====="
  if "$@"; then
    echo "===== [$label] 成功（第 $attempt 次）====="
    exit 0
  else
    rc=$?
    echo "===== [$label] 第 $attempt 次失败（退出码 $rc）=====" >&2
  fi
  if (( attempt < max )); then
    delay=$(( 10 * attempt ))
    echo "等待 ${delay}s 后重试..."
    sleep "$delay"
  fi
  (( attempt++ ))
done

echo "[$label] 已尝试 $max 次仍失败，放弃本步骤。" >&2
exit 1
