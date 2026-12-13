# 编译指南

本仓库用于按设备配置自动拉取 OpenWrt / ImmortalWrt / LiBwrt 源码、应用自定义补丁与软件包配置，并输出固件到 `firmware/` 目录。

## 1. 环境准备

推荐使用 Ubuntu LTS 或其他主流 Linux 发行版。OpenWrt 编译对磁盘空间、内存和文件系统大小写敏感性有要求，建议预留充足磁盘空间并在原生 Linux 文件系统中编译。

## 2. 安装编译依赖

```bash
sudo apt -y update
sudo apt -y full-upgrade
sudo apt install -y dos2unix libfuse-dev
sudo bash -c 'bash <(curl -sL https://build-scripts.immortalwrt.org/init_build_environment.sh)'
```

容器构建还需要已安装并可正常运行的 Docker。

## 3. 获取源码

```bash
git clone https://github.com/ZqinKing/wrt_release.git
cd wrt_release
```

## 4. 编译用法

### 交互式选择

直接运行脚本会列出当前 `wrt_core/compilecfg/*.ini` 与 `wrt_core/deconfig/*.config` 同时存在的设备配置，并提示选择构建模式：

```bash
./build.sh
```

### 直接指定设备

```bash
./build.sh <设备配置名> [debug|container|container_debug|config_preview]
```

构建模式说明：

| 模式 | 命令示例 | 说明 |
| --- | --- | --- |
| 默认 | `./build.sh x64_immwrt` | 拉取源码、应用配置、下载依赖并完整编译固件。 |
| `debug` | `./build.sh x64_immwrt debug` | 执行到 `make defconfig` 后停止，用于检查配置，不产出固件。 |
| `container` | `./build.sh x64_immwrt container` | 使用 Docker 容器执行完整构建，减少本机环境差异。 |
| `container_debug` | `./build.sh x64_immwrt container_debug` | 在 Docker 容器中执行 debug 流程并进入交互 shell。 |
| `config_preview` | `./build.sh x64_immwrt config_preview` | 只预览配置片段组合，不拉取源码、不写构建目录。 |

可通过环境变量临时追加或移除配置片段：

```bash
ADD_CONFIG_FRAGMENTS=docker_deps ./build.sh gemtek_w1701k_immwrt config_preview
REMOVE_CONFIG_FRAGMENTS=proxy ./build.sh x64_immwrt config_preview
```

GitHub Actions 的手动构建也提供 `add_fragments` 与 `remove_fragments` 输入项，语义与上述环境变量一致。

编译完成后，脚本会从 `<BUILD_DIR>/bin/targets/` 收集固件文件到仓库根目录的 `firmware/`。每次完整构建前会清理旧的目标固件文件，`firmware/Packages.manifest` 会被移除。

## 5. 支持设备

设备配置名来自 `wrt_core/compilecfg/` 和 `wrt_core/deconfig/` 中同名文件。当前支持：

| 厂商 / 平台 | 设备 | 配置名 |
| --- | --- | --- |
| 京东云 | 雅典娜(02)、亚瑟(01)、太乙(07)、AX5(JDC版) | `jdcloud_ipq60xx_immwrt` |
| 京东云 | 雅典娜(02)、亚瑟(01)、太乙(07)、AX5(JDC版) - LiBwrt | `jdcloud_ipq60xx_libwrt` |
| 京东云 | 百里 / AX6000 | `jdcloud_ax6000_immwrt` |
| 阿里云 | AP8220 | `aliyun_ap8220_immwrt` |
| 阿里云 | AP8220 - LiBwrt | `aliyun_ap8220_libwrt` |
| Linksys | MX4200v1、MX4200v2、MX4300 | `linksys_mx4x00_libwrt` |
| Link | NN6000v2 | `link_nn6000v2_immwrt` |
| 奇虎 | 360v6 | `qihoo_360v6_immwrt` |
| 红米 | AX5 | `redmi_ax5_immwrt` |
| 红米 | AX6 | `redmi_ax6_immwrt` |
| 红米 | AX6 - LiBwrt | `redmi_ax6_libwrt` |
| CMCC（中国移动） | RAX3000M | `cmcc_rax3000m_immwrt` |
| Cudy | TR3000 | `cudy_tr3000_immwrt` |
| 斐讯 | N1 | `n1_immwrt` |
| 兆能 | M2 | `zn_m2_immwrt` |
| 兆能 | M2 - LiBwrt | `zn_m2_libwrt` |
| Gemtek | W1701K | `gemtek_w1701k_immwrt` |
| SuperGateway | S20M | `supergateway_s20m_immwrt` |
| Nokia | XG-040G-MD UBI | `nokia_040g_immwrt` |
| Newland | NL-WR8103（MT7981B） | `newland_nl-wr8103_immwrt` |
| x86 | X64 | `x64_immwrt` |

示例：

```bash
./build.sh jdcloud_ipq60xx_immwrt
./build.sh aliyun_ap8220_libwrt
./build.sh redmi_ax6_libwrt container
```

## 6. 配置来源

每个设备由两类文件共同定义：

- `wrt_core/compilecfg/<设备配置名>.ini`：定义源码仓库、分支、构建目录、默认配置片段、可选提交哈希和容器 SDK 镜像。
- `wrt_core/deconfig/<设备配置名>.config`：定义 OpenWrt 目标平台、设备和软件包配置。

不同设备会使用不同上游源码，例如 `VIKINGYFY/immortalwrt`、`immortalwrt/immortalwrt`、`LiBwrt/openwrt-6.x`、`padavanonly/immortalwrt-mt798x` 或本仓库维护的特定分支。`BUILD_TARGET_SDK` 未配置时，容器构建默认使用 `immortalwrt/sdk:openwrt-25.12`。

构建时会按顺序组合配置：

1. 设备专用 `.config`
2. `wrt_core/deconfig/common/compile_base.config`
3. `wrt_core/deconfig/fragments/<name>.config` 中的有效配置片段

默认片段由 `compilecfg/*.ini` 的 `CONFIG_FRAGMENTS` 指定：

- 所有设备默认包含 `proxy`。
- IPQ60xx / IPQ807x 设备默认额外包含 `nss`。
- 只有已显式选择 Dockerman 或明确适合运行 Docker 的设备默认包含 `docker_deps`，用于预置手动安装 Docker 所需的运行依赖，避免 NAND 空间紧张或无 USB 设备被默认加入 Docker 依赖。

`ADD_CONFIG_FRAGMENTS` 会在默认片段后追加，`REMOVE_CONFIG_FRAGMENTS` 会从最终片段中移除对应配置片段。移除只表示“不追加这个 fragment”，不会反向修改设备 `.config` 或 `compile_base.config` 中已经写明的配置。

## 7. 三方插件

三方插件主要通过 feeds 机制加入，其中 small-package 源自：

```text
https://github.com/kenzok8/small-package.git
```

HomeProxy、AdGuardHome LuCI 和 TCPing 直接从各自指定仓库同步，不再先取 small-package 再覆盖。HomeProxy 和 AdGuardHome 保留浅克隆 Git 元数据，供 LuCI 生成版本；CUPS 依赖修正在最终 feeds 索引更新前完成。

相关增删和同步逻辑位于 `wrt_core/update.sh` 编排的 `wrt_core/modules/` 静态阶段。配置片段只选择 Kconfig，不负责 clone 仓库、修改 feeds 或安装 feeds。

## 8. 项目结构说明

- `build.sh`：主编译入口，负责设备选择、模式选择、配置组合、容器构建和固件收集。
- `firmware/`：完整构建后的固件输出目录，由脚本自动创建和刷新。
- `wrt_core/build_container.sh`：容器内构建入口。
- `wrt_core/update.sh`：源码更新、feeds 调整、软件包同步和补丁应用主流程。
- `wrt_core/ci/`：GitHub Actions 环境初始化与预克隆入口。
- `wrt_core/compilecfg/`：设备构建元信息 `.ini`。
- `wrt_core/deconfig/`：设备配置；`common/` 保存共享基础配置。
- `wrt_core/deconfig/fragments/`：可组合配置片段。
- `wrt_core/modules/`：按源码同步、目标平台、feed 包、LuCI、服务和 Netfilter 分类的函数模块；`lib/` 提供共享辅助函数。`update.sh` 保持显式阶段顺序，配置钩子分别在 `make defconfig` 前后执行。
- `wrt_core/patches/`：应用到上游源码的补丁文件。
- `wrt_core/files/`：运行时文件，分为 `uci-defaults/`、`init.d/`、`sbin/`、`pbr/` 和 `misc/`。
- `wrt_core/assets/`：保留离线可用性的 Lucky 二进制归档。

`x64_immwrt` 使用 `imm-x64/`，`zn_m2_libwrt` 使用 `libwrt/`。已有旧构建目录不会自动迁移或删除；启用新目录后会重新准备源码。

## 9. OAF（应用过滤）功能使用说明

当前固件默认禁用 OAF（应用过滤）功能，目的是规避 OAF 驱动可能对网络栈产生的影响。需要使用 OAF 的用户，请确认能够接受启用后的潜在影响。

新版本更新后，首次启用 OAF 需要进入命令行模式（SSH 或串口）执行：

```sh
cd /etc/init.d/
./appfilter start
uci set fwx.record.enable=1
uci commit fwx
./appfilter start
```

命令执行完成后，OAF 即完成首次初始化并启动。

## 10. GitHub Actions 编译 Newland NL-WR8103

1. 将本次改动提交到本仓库的 `main` 分支。
2. 打开仓库的 **Actions → Build WRT → Run workflow**。
3. 分支选择 `main`，设备选择 `newland_nl-wr8103_immwrt`。
4. 首次构建建议将 `add_fragments` 留空，在 `remove_fragments` 填入 `proxy`，先验证基础固件；需要默认代理软件组合时再将 `remove_fragments` 留空。
5. 点击 **Run workflow**，在运行记录的 **Build Firmware** 步骤查看日志。
6. 成功后在该次运行页面底部的 **Artifacts** 下载名称包含 `newland_nl-wr8103_immwrt` 的固件压缩包。

此设备拉取 `Yuzhii0718/immortalwrt-mt798x-6.6-padavanonly` 的 `openwrt-24.10-6.6` 分支，随后自动应用 `wrt_core/patches/002-mediatek-add-newland-nl-wr8103.patch`。不要求事先将设备移植推送到固件源码仓库。补丁在源码复位后、feeds 更新前应用；若与当前源码冲突，会停止构建并提示错误。

设备配置使用 `mediatek/filogic` 平台和 MTK 无线驱动，输出设备名包含 `newland_nl-wr8103` 的 `factory.bin`、`sysupgrade.bin` 等文件。当前沿用公共基础软件包配置，移除 `proxy` 只会排除代理片段，不是最小化固件。

`Build WRT` 上传构建产物；`Release WRT` 会按已有工作流发布 Release，首次验证建议使用前者。无需额外创建个人访问令牌即可运行构建工作流。

本次接入尚未完成 GitHub Actions 全量编译和实机测试。`factory.bin` 是 UBI 镜像，不代表原厂 Web 升级包；刷写方式须与设备当前 Bootloader 和分区布局匹配。

## 11. 上游更新自动编译 WR8103

`Auto Build WR8103` 工作流会定时检查 WR8103 的上游源码是否出现新提交，检测到变化后自动调用 `Build WRT` 完成编译，固件产物上传到该次运行的 Artifacts。

- **检查频率**：默认每 6 小时一次（UTC 00:00 / 06:00 / 12:00 / 18:00）。也可在 **Actions → Auto Build WR8103 → Run workflow** 手动触发，勾选 `force` 可跳过变化检查直接编译。
- **上游来源**：默认从 `wrt_core/compilecfg/newland_nl-wr8103_immwrt.ini` 读取 `REPO_URL` 和 `REPO_BRANCH`（当前为 `Yuzhii0718/immortalwrt-mt798x-6.6-padavanonly` 的 `openwrt-24.10-6.6`）。如需换源，可在仓库 **Settings → Secrets and variables → Actions → Variables** 中配置 `WR8103_UPSTREAM_REPO`（格式 `owner/repo`）和/或 `WR8103_UPSTREAM_BRANCH` 覆盖。
- **去重状态**：最近一次成功编译对应的 `仓库|分支|提交` 保存在 `.github/state/wr8103-upstream.sha`。仓库、分支或提交任一发生变化（或手动 `force`）即触发编译；编译失败不会写入状态，下一次检查会自动重试。
- **首次运行**：状态文件中的提交部分初始为全零占位符，因此首次检查会触发一次完整编译。
- **凭据**：定时任务使用仓库自带的 `GITHUB_TOKEN`，无需额外 PAT；只有写入状态文件的 `record` 作业拥有 `contents: write` 权限。

如需在上游更新时直接发布 Release，可将 `auto_build_wr8103.yml` 中 `build` 作业的 `uses` 改为 `./.github/workflows/release_wrt.yml`，并把该作业的 `permissions` 设为 `contents: write`。调整检查频率可修改该工作流顶部的 `cron` 表达式。

