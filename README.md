# PT1570-H10-CU · ImmortalWrt + PassWall 自动编译项目

用 GitHub Actions 在云端编译 **友华 PT1570-H10-CU 2.5G** 的 ImmortalWrt 固件。这台设备比 PT1500-H10 多 **USB 3.0 接口 + 双频 WiFi + 电话口**，因此独立成项目、单独定制驱动。

## 它做了什么

| 项目 | 内容 |
|------|------|
| 源码 | [`crysister/rtl9617c-immortalwrt`](https://github.com/crysister/rtl9617c-immortalwrt) `master`（RTL9617C / Taurus，ARM64 Cortex-A53，Linux 6.18） |
| 设备 | `youhua_pt1570_h10_cu_2p5g`（PT1570-H10-CU 2.5G） |
| 硬件驱动 | USB 3.0（xHCI + 存储 + ext4/f2fs/ntfs3）、双频 WiFi（rtw89 8852ce / 8192xbe + WFO 硬件卸载）、FXS 电话口、PON/PE/硬件 QoS |
| 代理插件 | **仅 PassWall + Xray 内核**；已移除 OpenClash / ddns-go / AdGuardHome / ddnsto |
| 温度修复 | autocore + `diy-part2.sh` 给 RTL9617C 补装 `/sbin/tempinfo`，修复概述页 CPU 温度不显示 |
| 界面 | LuCI 简体中文 + Argon 主题（默认） |
| 触发 | 每周一 08:00 北京时间、手动、配置文件推送；失败自动重跑最多 8 次 |
| 产物 | `*-squashfs-sysupgrade.itb` 刷机包 + recovery/manifest，上传 Artifact 与 Release |

## 为什么独立成项目

PT1570-H10-CU 的 `DEVICE_PACKAGES` 比 PT1500-H10 多一组 `RTL9617C_WIFI_PACKAGES`（`wpad-mbedtls`、`kmod-rtw89-8852ce`、`kmod-rtw89-8192xbe`、`kmod-rtl9617c-wfo`），DTS 中还有 `&usb3`、`&wifi5g`、`&wifi2g`。为避免与无 WiFi 的 H10 项目配置互相干扰，这里单独维护。

## 文件说明

- `.github/workflows/build.yml` — 编译主流程（拉源码 → 环境 → feeds → 配置 → 校验 → 下载 → 编译 → 发布）
- `build.env` — 源码地址/分支、设备 profile、配置文件名等参数（换设备改这里）
- `feeds.conf.default` — 上游原始 feeds（固定提交，保证与平台补丁匹配）
- `pt1570-h10-cu.config` — 精简种子配置（设备、USB3.0/WiFi/FXS 驱动、PassWall+Xray、温度修复、LuCI）
- `diy-part1.sh` — feeds 更新前拉取 PassWall 源码
- `diy-part2.sh` — 安装后打补丁（autocore 温度、Argon 默认主题、版本号）
- `build-with-retry.sh` — 下载/编译失败时的步骤内重试执行器

## 如何使用

1. **触发编译**：本仓库 `Actions` → `PT1570-H10-CU · ImmortalWrt + PassWall 自动编译` → `Run workflow`。
2. **下载固件**：运行页底部 `Artifacts`，或仓库 `Releases`。
3. **刷机**：
   - 先在设备上确认 `cat /tmp/sysinfo/board_name` 为 `youhua,pt1570-h10-cu-2p5g`（源码对不同板型做了 Board-ID 校验，刷错会变砖）。
   - 用 `*-squashfs-sysupgrade.itb` 通过 sysupgrade 升级；`*-initramfs-recovery.itb` 是 U-Boot TFTP 应急镜像。
   - PassWall 的代理内核已编入（Xray）；首次开机在 LuCI「服务 → PassWall」配置节点后启动。

## 自定义

- **增减插件**：在 `pt1570-h10-cu.config` 中加/删 `CONFIG_PACKAGE_xxx=y`。
- **换设备**：改 `build.env` 的 `DEVICE_PROFILE` / `DEVICE_CONFIG_KEY` / `DEVICE_MODEL`，并同步改 `.config` 里的 `CONFIG_TARGET_rtl9617c_generic_DEVICE_*` 行。
- **调整定时**：改 `build.yml` 顶部 `on.schedule.cron`。

## 注意事项

- 刷机有风险，请先备份原厂固件与分区。
- GitHub Actions 免费额度对公开仓库较宽松，定时+手动请勿过于频繁。
- 本项目仅提供自动化构建配置，固件可用性以真机为准。
