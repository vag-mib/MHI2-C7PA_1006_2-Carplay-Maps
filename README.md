# MHI2 C7PA_1006_2 Carplay Maps

C7PA_1006_2 分发包与包内现有脚本。GitHub 仓库：`vag-mib/MHI2-C7PA_1006_2-Carplay-Maps`。

## 版本要求

适配版本：**`MHI2_CN_AU57X_1006_2`**。低于此版本的车机，请先自行升级到上述适配版本，升级完成后再安装并使用投屏功能。

## 效果图

![效果图 1](docs/images/preview-01.png)

![效果图 2](docs/images/preview-02.png)

## 升级包下载

- [C7PA_1006_2.zip](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/C7PA_1006_2/C7PA_1006_2.zip)：仅包含升级文件，解压后直接得到原始升级目录。
- [SHA-256 校验文件](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/C7PA_1006_2/C7PA_1006_2.zip.sha256)

GitHub 的 **Source code** 下载项是仓库源码归档。

## 安装步骤

1. 解压缩升级包。
2. 进入工程模式执行升级。升级完成后进入绿屏模式，选择 **MIB**，再选择第一个 **INSTALL**。等待片刻后，根据提示，同时按下图示的主机三个按键重启主机。重启后，测试 CarPlay 是否在仪表上显示。

**工程模式按键参考**

![工程模式按键参考](docs/images/engineering-mode.png)

**绿屏模式按键参考**

![绿屏模式按键参考](docs/images/green-menu.png)

**进入绿屏模式后，选择 MIB**

![进入绿屏模式后选择 MIB](docs/images/green-menu-select-mib.png)

**进入 MIB 后，选择第一个 INSTALL**。等待片刻后，根据提示，同时按下图示的主机三个按键重启主机。重启后，测试 CarPlay 是否在仪表上显示。

![选择第一个 INSTALL](docs/images/green-menu-select-install.png)

**重启快捷键**

![重启快捷键](docs/images/restart-shortcut.png)

## 源码范围

`package/` 保留原始安装包，`third_party/` 收录四项上游的固定版本源码与许可说明。当前安装包使用的确切历史提交、本地适配修改及完整构建记录仍需补齐，具体见 [上游源码说明](docs/UPSTREAM_SOURCES.md) 与 [源码状态](docs/SOURCE_STATUS.md)。

## 开源来源与致谢

| 功能 | 原始项目 | 本地源码 |
| --- | --- | --- |
| 方向盘按键与长按事件处理 | [Skywalker / darth-j](https://github.com/darth-j/carplay-steering-wheel-controls) | [carplay-steering-wheel-controls](third_party/carplay-steering-wheel-controls) |
| HUD 与仪表导航箭头 | [ekuka86](https://github.com/ekuka86/audi-mhi2-carplay-hud) | [audi-mhi2-carplay-hud](third_party/audi-mhi2-carplay-hud) |
| CarPlay 仪表地图 | [MacsInSpace](https://github.com/MacsInSpace/mib-cluster-map) | [mib-cluster-map](third_party/mib-cluster-map) |
| 仪表媒体信息与专辑封面参考 | [xPaiiN](https://github.com/xPaiiN/mst2-carplay-vc) | [mst2-carplay-vc 原创部分](third_party/mst2-carplay-vc) |

感谢原作者与各项目的上游贡献者。HUD 上游面向 K3663；封面上游面向 MST2，并不直接适用于 MHI2。各项本地适配的来源关系、许可范围和构建依赖见 [源码整理说明](docs/UPSTREAM_SOURCES.md)。

## 包内版本

| 位置 | 原始版本内容 |
| --- | --- |
| `package/VERSION` | `V3.6.0 "QR Edition"` |
| `package/mod/altscreen_v41/VERSION` | `V4.4.7-LicenceRequired g231` |
| `package/mod/au57x_altscreen_v115/VERSION` | `AS_General Release_V3.3-Origin 20261117-V3.3-Origin APP=g106` |

这些是不同组件的原始版本标记，均予以保留。

## 文件结构

| 路径 | 内容 |
| --- | --- |
| `package/apps/` | 原有设备管理、备份、恢复等脚本与工具 |
| `package/config/` | 原有配置与菜单资源 |
| `package/esd/` | ESD 入口及设备脚本 |
| `package/Launcher/` | 启动与文件校验相关内容 |
| `package/mod/` | AltScreen、Java、诊断和其他组件 |
| `package/patches/` | 原包附带的补丁与镜像 |
| `third_party/` | 固定版本的上游源码与保留的许可证 |
| `UPSTREAM_LOCK.json` | 上游完整提交号与收录范围 |
| `docs/SOURCE_STATUS.md` | 现有源码覆盖范围及缺失材料 |
| `docs/THIRD_PARTY_NOTICES.md` | 原有许可证与说明文件索引 |
| `MANIFEST.sha256` | 原始 324 个文件的 SHA-256 清单 |

`package/` 内文件与原始压缩包逐一校验一致，原有文件名、内容和版权说明均保留。仓库文档位于 `package/` 之外。`package/` 是仓库中的整理层级；原始介质根目录对应它的内部内容。

## 运行环境

包内脚本使用 QNX 设备路径，部分程序为 ARM ELF 格式。补丁目录包含面向 `MHI2_CN_AU57x_K1006_MU1005` 的镜像。适配范围与恢复流程需要结合对应设备和固件核实。当前内容未建立可复现的源码构建流程，也不据此声明车辆端功能验证完成。

## 许可证与来源

根目录 [LICENSE](LICENSE) 原样保留原分发包中的 GNU GPL v2 文本。各组件分别保留其自身的 GPL、LGPL、版权说明及原有条款；根目录文本不将所有组件统一重新许可。详见 [第三方说明索引](docs/THIRD_PARTY_NOTICES.md)。

原有脚本中保留了 M.I.B. / More Incredible Bash 等上游信息。多份 NOTICE 指明对应源码另行提供，当前仓库未包含这些源码。目标设备派生组件的原有权利和限制也予以保留；本仓库不另行授予这些组件的权利。

## 原始文件校验

原始压缩包：`C7PA_1006_2.rar`

```text
SHA-256  f34d9455a030f230030f9928ab4e628d6390d4b63ae67a01b713af44fbfc54c2
```

压缩包内有 324 个文件，展开后的文件内容共 38,812,351 字节。`MANIFEST.sha256` 中的路径相对于仓库根目录。

## English

### Firmware requirement

Supported firmware: **`MHI2_CN_AU57X_1006_2`**. If your unit is running an older firmware version, update it to the supported version above before installing and using screen mirroring.

### Download

- [C7PA_1006_2.zip](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/C7PA_1006_2/C7PA_1006_2.zip): Upgrade files only; extract to obtain the original upgrade layout.
- [SHA-256 checksum](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/C7PA_1006_2/C7PA_1006_2.zip.sha256)

GitHub's **Source code** downloads are repository source archives.

### Installation

1. Extract the upgrade package.
2. Run the update from engineering mode. After the update, open the green engineering menu, select **MIB**, then the first **INSTALL** option. Wait briefly, then follow the on-screen prompt and press the three head-unit buttons shown in the restart diagram simultaneously to restart the MMI. After the restart, check whether CarPlay is displayed on the instrument cluster.

### Button references

- [Engineering mode buttons](docs/images/engineering-mode.png)
- [Green menu buttons](docs/images/green-menu.png)
- [Select MIB in the green menu](docs/images/green-menu-select-mib.png)
- [Select the first INSTALL option](docs/images/green-menu-select-install.png)
- [Restart shortcut](docs/images/restart-shortcut.png)
