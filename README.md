# 高质量<免费>交流群

[IPQ技术讨论群](https://qm.qq.com/q/v7nMhzB4oU)

# 高质量<付费>中转站

[Krill-Code](https://www.krill-code.com/register?invite=959NHQCZGT)

# 本地编译器

https://github.com/VIKINGYFY/OWRT-Tools.git

# 自用修改版插件

https://github.com/VIKINGYFY/packages.git

# OpenWRT-CI

官方版：

https://github.com/immortalwrt/immortalwrt.git

自用版：

https://github.com/VIKINGYFY/immortalwrt.git

# U-BOOT

高通版-沉心：

https://github.com/chenxin527/uboot-qsdk12.5-build.git

高通版-小猪：

https://github.com/1980490718/u-boot-2016.git

联发科-全新版：

https://github.com/VIKINGYFY/UBOOT-CI/releases

联发科-官方版：

https://drive.wrt.moe/uboot/mediatek

# 固件简要说明

固件每天早上5点自动编译。

固件信息里的时间为编译开始的时间，方便核对上游源码提交时间。

MEDIATEK系列、QUALCOMMAX系列、ROCKCHIP系列、X86系列。

# 目录简要说明

workflows——自定义CI配置

Scripts——自定义脚本

Config——自定义配置

# 本仓库定制（tvliving fork）

- **包管理器统一为 ipk/opkg**：源码（owrt/25.12 系）`CONFIG_USE_APK` 默认 `y`，产出 `.apk`；
  `Scripts/Settings.sh` 显式写入 `# CONFIG_USE_APK is not set`，整棵构建按 ipk 打包，
  主题包 `luci-theme-*`、iStore 等全部是 `.ipk`。
- **iStore 软件中心**：`Scripts/Packages.sh` 从 `linkease/istore` 拉取
  `taskd` / `luci-lib-taskd` / `luci-lib-xterm` / `luci-app-store` 并提到 `./package/` 根下，
  `Settings.sh` 一并选入（依赖链完整，装完即用）。
- **中文**：`luci-i18n-base-zh-cn` + `files/etc/uci-defaults/99-zh-cn` 强制默认语言 `zh_cn`。
- **主题**：入口 yml 的 `WRT_THEME`（默认 `vantage`）→ 编译出 `luci-theme-vantage.ipk` 并设为默认主题。
- **设备注入**：`Scripts/Device.sh` 按 `WRT_CONFIG` 分发到 `Scripts/<机型>.sh`，
  在 `defconfig` 前补 DTS + `filogic.mk` 设备块（目前：HY3000、TR3000-512M）。
- **新增机型 Cudy TR3000 512MB 硬改版**：`MTK-TR3000-512M.yml` + `Config/TR3000-512M-WIFI-YES.txt`
  + `Scripts/TR3000-512M.sh`；定时与 `MTK-HY3000` 一致（每周一、周四 04:00）。
- **新增机型 Xiaomi BE6500 Pro（IPQ5332/AP-MI01.2，512MiB NAND）**：
  `QCB-XIAOMI-BE6500-PRO.yml` + `Config/IPQ53XX-BE6500-PRO.txt`（默认分区，rootfs 45MiB）
  + `Config/IPQ53XX-BE6500-PRO-MERGED.txt`（合并大分区，rootfs 490.75MiB）
  + `Scripts/Xiaomi-BE6500-Pro.sh`（真机 SSH 实测注入 DTS + `ipq53xx.mk` 设备块）。
  配套 U-Boot 见 `tvliving/uboot-qsdk12.5-build` 的
  `xiaomi_be6500-pro-stock` 与 `xiaomi_be6500-pro-merged`。
- **新增机型 Xiaomi BE3600 2.5G / RD15（IPQ5332/AP-MI04.1-C2，128MiB NAND，256MiB RAM）**：
  `QCB-XIAOMI-BE3600-2P5G.yml` + `Config/IPQ53XX-BE3600-2P5G.txt`（官方分区）
  + `Config/IPQ53XX-BE3600-2P5G-MERGED.txt`（合并大分区，rootfs 111.75MiB）
  + `Scripts/Xiaomi-BE3600-2P5G.sh`（注入真机验证的 YT9215S DSA、ath12k 低内存补丁与双分区 DTS）。
  每套均产出 `factory.ubi` 与 `sysupgrade.bin`，配套 U-Boot / MIBIB 见
  `tvliving/uboot-qsdk12.5-build` 的 `build-xiaomi-be3600-2p5g.yml`。


## Star History

<a href="https://www.star-history.com/?repos=vikingyfy%2Fopenwrt-ci&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=vikingyfy/openwrt-ci&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=vikingyfy/openwrt-ci&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=vikingyfy/openwrt-ci&type=date&legend=top-left" />
 </picture>
</a>

---

# 项目介绍 · VIKINGYFY/OpenWRT-CI

`VIKINGYFY/OpenWRT-CI` 是一套基于 [ImmortalWrt](https://github.com/immortalwrt/immortalwrt) 的**多平台自动化固件编译与发布流水线**，以自用版 [VIKINGYFY/immortalwrt](https://github.com/VIKINGYFY/immortalwrt) 为源码，按芯片平台拆分 workflow、矩阵并行编译，每天 **05:00** 自动构建并发布 Release。固件信息中标注的时间为编译开始时间，便于核对上游源码提交时间。

## 核心特性

| 项目 | 说明 |
|---|---|
| 上游源码 | 官方 `immortalwrt/immortalwrt` / 自用 `VIKINGYFY/immortalwrt`（`owrt` 分支） |
| 覆盖平台 | MediaTek filogic、Qualcomm Qualcommax（IPQ53XX / IPQ60XX / IPQ807X / IPQ95XX）、Airoha（AN7581 / AN7583）、Rockchip、x86 |
| 编译节奏 | 每日 05:00 自动触发，支持 `workflow_dispatch` 手动编译与自定义 `PACKAGE` 插件参数 |
| 构建加速 | 启用 `CONFIG_CCACHE=y`，配合 `Cache-Clean` / `Auto-Clean` 定期清理缓存与旧产物 |
| 设备粒度 | `CONFIG_TARGET_MULTI_PROFILE=y` + `CONFIG_TARGET_PER_DEVICE_ROOTFS=y`，按机型生成独立 rootfs |
| 界面语言 | 默认简体中文（`CONFIG_LUCI_LANG_zh_Hans=y`） |

## 默认固件配置

| 配置项 | 默认值 |
|---|---|
| 默认主题 | `vantage`（另内置 argon / aurora / fluent / footstrap / kucat / shadcn 可切换） |
| 主题配色 | 主色 `#31a1a1`、Bing 背景、背景透明度 `0.5`、常规字重 |
| 主机名 / Wi-Fi 名称 | `OWRT` / `OWRT`、`OWRT_5G` |
| 管理地址 | `192.168.10.1` |
| 登录密码 | 默认无密码（首次进入可自行设置） |
| Wi-Fi 密码 | `12345678`（WPA2-PSK / WPA3-SAE） |

## 默认增强插件

在 ImmortalWrt 基础上按 `Config/GENERAL.txt` 增补并调优：`luci-app-homeproxy`、`luci-app-autoreboot`、`luci-app-gecoosac`、`luci-app-diskmanager`、`luci-app-natmapt`、`luci-app-samba4`、`luci-app-upnp`、`luci-app-wolultra`，以及自用 `luci-app-router-tool`；同时移除 `luci-app-attendedsysupgrade` 与旧版 `luci-app-wol`，保留 nftables 全套、bonding、DSA、NVMe、FUSE/Btrfs 等内核模块。

## 工作流与目录

- `.github/workflows/`：`WRT-CORE.yml` 为公用编译核心，`MTK-ALL` / `QCA-ALL` / `QCB-ALL` / `OWRT-ALL` / `AIROHA-ALL` 按平台矩阵调用，`WRT-TEST` 仅输出配置，`Auto-Clean` / `Cache-Clean` 负责清理。
- `Config/`：按平台与无线配置拆分的 `.config` 片段（14 份）。
- `Scripts/`：`Settings.sh`（默认主题、IP、主机名、语言）、`Packages.sh`（主题与插件源）、`Handles.sh`（argon 主题字体与配色、菜单调整）。

## 界面预览

> 以下为按本仓库默认配置（vantage 主题、OWRT、192.168.10.1、简体中文）渲染的 LuCI 后台界面预览，用于展示默认首页与主要功能页面。

### 登录界面

![登录界面](screenshots/01-login.png)

### 🏠 后台首页（状态 → 概览）

系统信息、CPU / 内存 / 闪存、LAN/WAN 接口、双频无线与插件运行状态一览。

![后台首页概览](screenshots/02-overview.png)

### 📶 网络 → 无线

2.4 GHz / 5 GHz 双频配置与已连接客户端列表，默认 SSID `OWRT` / `OWRT_5G`。

![无线设置界面](screenshots/03-wireless.png)

### 📦 系统 → 软件包

默认集成的 HomeProxy、NATMap、磁盘管理、Samba4、路由器工具等 LuCI 应用。

![软件包管理界面](screenshots/04-packages.png)

### 🎨 系统 → 主题设置

默认 vantage 主题，支持 argon / aurora / fluent / footstrap / kucat / shadcn 一键切换。

![主题设置界面](screenshots/05-theme.png)

### 🛒 iStore 软件中心

本 fork 已内置 iStore（`taskd` / `luci-lib-taskd` / `luci-lib-xterm` / `luci-app-store`），统一 ipk/opkg 包管理，中文界面开箱即用。

![iStore 软件中心界面](screenshots/06-istore.png)

- **新增机型 Xiaomi BE3600 Pro / RN01（IPQ5332/AP-MI04.1-C2，128MiB NAND，256MiB RAM）**：
  `QCB-XIAOMI-BE3600-PRO-RN01.yml` + `Config/IPQ53XX-BE3600-PRO-RN01.txt`（官方分区）
  + `Config/IPQ53XX-BE3600-PRO-RN01-MERGED.txt`（合并大分区，rootfs 111.75MiB）
  + `Scripts/Xiaomi-BE3600-PRO-RN01.sh`（真机 YT9215S DSA、ath12k caldata、PWM LED、reset 按键）。
  配套 U-Boot / MIBIB 见 `tvliving/uboot-qsdk12.5-build` 的 `build-xiaomi-be3600-pro-rn01.yml`。

## Xiaomi BE3600 Pro (RN01) / BE6500 Pro 官方式刷机（不刷 U-Boot / MIBIB）

这两台机型的 XBL 开启 Secure Boot，原厂 APPSBL 带小米 OEM X.509 证书链，无法刷入自编译 U-Boot。
因此采用与 Xiaomi AX5400 / AX6000 相同的官方式双槽刷入：保留原厂 MIBIB、APPSBL/APPSBL_1 与 APPSBLENV，
先向**非活动** rootfs 槽写入仅含 `kernel` 卷的 `initramfs-factory.ubi`，切换启动槽后由 initramfs 启动，
再执行 `sysupgrade -n -v` 永久安装。两机型原厂分区均为 `mtd19 = rootfs`、`mtd20 = rootfs_1`。

1. 开启 SSH（XMIR Patch 或已开 SSH），上传 `*-initramfs-factory.ubi` 到 `/tmp/`。
2. 查看当前启动槽：`nvram get flag_boot_rootfs`（`0 = rootfs / mtd19`，`1 = rootfs_1 / mtd20`）。
3. 刷入非活动槽并切换标记：
   - 返回 `0`：`ubiformat /dev/mtd20 -y -f /tmp/<initramfs-factory.ubi> && nvram set flag_boot_rootfs=1 && nvram set flag_last_success=1 && nvram commit`
   - 返回 `1`：`ubiformat /dev/mtd19 -y -f /tmp/<initramfs-factory.ubi> && nvram set flag_boot_rootfs=0 && nvram set flag_last_success=0 && nvram commit`
4. `reboot` 进入 OpenWrt initramfs，上传 `*-squashfs-sysupgrade.bin` 到 `/tmp/`。
5. `sysupgrade -n -v /tmp/<sysupgrade.bin>` 永久写入并重启。

> 注意：`initramfs-factory.ubi` 只用于首次过渡，不能作为正式固件长期运行。
> 2026-12-31 补充：主仓库原厂 U-Boot 的 bootargs 指向 kernel + ubi_rootfs 卷，因此已为两台机型注入
> target/linux/qualcommbe/base-files/lib/upgrade/platform.sh，sysupgrade 会把 kernel / ubi_rootfs / rootfs_data
> 写入当前启动槽，而不是通用 nand.sh 默认的 rootfs 卷；同时按 45MiB/42MiB 原厂槽裁剪可选插件。
> Xiaomi BE3600 2.5G（RD15）未带 OEM 证书链，仍沿用自建 U-Boot + 合并分区 MIBIB 的 factory/sysupgrade 方式，不受影响。

## Xiaomi BE3600 标准版 (RD16) 刷机说明

IPQ5332/AP-MI04.1-C2，machid 0x8060007，128 MiB ESMT SPI-NAND；原厂 APPSBL 无 OEM 证书链，
可刷自编译 U-Boot。独立工作流 `QCB-XIAOMI-BE3600-RD16`，产出两套固件：

- `IPQ53XX-BE3600-RD16`：默认/官方分区（`rootfs` 42 MiB + `rootfs_1` 42 MiB），配套 `uboot-qsdk12.5-build` 的 `xiaomi_be3600-rd16-stock` U-Boot 与 `mibib-xiaomi_be3600-rd16-stock.bin`；
- `IPQ53XX-BE3600-RD16-MERGED`：合并大分区（`rootfs` 0x01040000..0x08000000，111.75 MiB），配套 `xiaomi_be3600-rd16-merged` U-Boot 与 `mibib-xiaomi_be3600-rd16-merged.bin`。

每套均产出 `factory.ubi` 与 `sysupgrade.bin`。先刷对应 U-Boot + MIBIB，再刷 `factory.ubi`；
进入 OpenWrt 后可用 `sysupgrade -n -v` 永久升级。RD16 真机原厂分区为 `mtd2=0:MIBIB`、
`mtd13=0:APPSBLENV`、`mtd14=0:APPSBL`、`mtd15=0:APPSBL_1`、`mtd17=0:ART`、
`mtd19=rootfs`、`mtd20=rootfs_1`、`mtd23=overlay`。刷机前请备份 ART 及原厂分区。
