# MHI2 C7PA_1006_2 Carplay Maps · V1.1

适配 **MHI2_CN_AU57x_K1006_2 / MU1005**（`MHI2_CN_AU57X_1006_2`）。较低版本需先自行升级到适配版本。

## V1.1 新增功能

CarPlay 地图投到仪表后，有有效原车数据时自动显示，无需新增快捷键：

| 位置 | 信息 |
| --- | --- |
| 地图上方左侧 | 红圈限速标：优先读原车有效的交通标志主标，回退到原车导航当前限速 |
| 地图下方左侧 | 车速，km/h |
| 地图下方右侧上行 | 长期平均油耗，l/100km |
| 地图下方右侧下行 | **≈ 估算剩余油量**，L |

限速来自原车导航/交通标志接口。没有有效数据、解除限速、单位或条件不受支持时隐藏；本版不激活车辆原本没有的交通标志识别功能。
剩余油量由原车续航和油耗估算，不是油箱传感器直接读数。原有投屏、方向盘按键、HUD/导航适配和播放器保留。

**当前为测试版：桌面数据、真实 GLES 绘制、安装和回退测试已完成，国行 K1006 的实际数据、位置和表现仍待实车确认。**

## 效果图

### 叠加效果参考

![车速、油耗、油量和限速标参考图](docs/images/overlay-reference-v1.1.png)

上图为用户提供的 [Toprr 原图](https://github.com/Toprr/audi-a6-a7-c7-mib2-high-diy-info-database-carplay-cockpit-overlay-vehicle-data-3d-car-model-kzb-mods/blob/9585ea88907411958a58ebb01e89b3c452abc73c/docs/13-cockpit-overlay.md)，原项目实测平台是欧版 K3663；用来说明效果，不代表本次国行移植已实车通过。V1.1 的新增限速圆标由本地绘制层显示。

### V1.1 桌面绘制

![V1.1 真实 GLES 桌面绘制示意，非实车画面](docs/images/overlay-desktop-v1.1.png)

### 原版效果图

![效果图 1](docs/images/preview-01.png)

![效果图 2](docs/images/preview-02.png)

## V1.1 下载

- [**升级包 ZIP：C7PA_1006_2-V1.1.zip**](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/v1.1/C7PA_1006_2-V1.1.zip)：解压后直接得到升级目录，不含整个源码仓库。
- [升级包 SHA-256](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/v1.1/C7PA_1006_2-V1.1.zip.sha256)
- [新增组件源码 ZIP](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/v1.1/C7PA_1006_2-V1.1-overlay-source.zip) · [源码 SHA-256](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/v1.1/C7PA_1006_2-V1.1-overlay-source.zip.sha256)
- [V1.1 发布页](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/tag/v1.1) · [完整安装、撤销与数据说明](docs/V1.1.md)

GitHub 自动生成的 **Source code** 是整个仓库归档；刷入使用上面的升级包 ZIP。

## 安装步骤

1. 解压 V1.1 升级包，将内部文件复制到 SD1 根目录，保留目录结构。
2. 进入工程模式执行升级。
3. 升级完成后进绿屏，选择 **MIB → 第一个 INSTALL**。同一次 INSTALL 会在原安装成功后接着安装叠加模块。
4. 等待最后显示 **`AS_V41=FINISHED phase=install code=0`**，然后按原三键组合重启。
5. 主机保持运行 **2 分钟** 后连接 CarPlay，按原来的方式把地图切到仪表。限速和底部信息自动随有效数据出现。

已安装正常工作的原版或上一版叠加测试包，也可在车机 MMX 终端运行 `sh /fs/sda0/install-overlay.sh` 单独更新叠加模块；结束标志为 `C7PA_OVERLAY_RESULT action=install code=0`，之后重启并等待两分钟。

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


## 源码与验证

- [新增组件源码与构建说明](src/cockpit-overlay/BUILD.md)：Java 车辆数据、原车限速解析、GLES 绘制、安装入口和校验记录更新工具。
- [构建输入及上游固定提交](src/cockpit-overlay/source-lock.json) · [V1.1 验证记录](docs/validation/v1.1/summary.json)
- [源码覆盖范围](docs/SOURCE_STATUS.md) · [上游来源](docs/UPSTREAM_SOURCES.md)

新叠加模块提供对应源码；原包中部分核心预编译组件的历史源码和完整构建材料仍需补齐。原厂 JXE、私有编译依赖和 SDK 不在仓库中。

## 开源来源与致谢

| 功能 | 原始项目 | 本地源码 |
| --- | --- | --- |
| 方向盘按键与长按 | [Skywalker / darth-j](https://github.com/darth-j/carplay-steering-wheel-controls) | [快照](third_party/carplay-steering-wheel-controls) |
| HUD 与仪表导航箭头 | [ekuka86](https://github.com/ekuka86/audi-mhi2-carplay-hud) | [快照](third_party/audi-mhi2-carplay-hud) |
| CarPlay 仪表地图 | [MacsInSpace](https://github.com/MacsInSpace/mib-cluster-map) | [快照](third_party/mib-cluster-map) |
| 仪表媒体/封面参考 | [xPaiiN](https://github.com/xPaiiN/mst2-carplay-vc) | [原创部分](third_party/mst2-carplay-vc) |
| 车辆数据、车速/油耗/估算油量与绘制参考 | [Toprr](https://github.com/Toprr/audi-a6-a7-c7-mib2-high-diy-info-database-carplay-cockpit-overlay-vehicle-data-3d-car-model-kzb-mods) | [原始快照](third_party/toprr-cockpit-overlay) · [CN1006 扩展](src/cockpit-overlay) |

限速数据字段和通知处理亦参考 [amjad-alarori / chrzanowy 的原车限速研究](https://github.com/chrzanowy/mhi2-aid-carplay/tree/7fbf8f317ca10d1cab721b199b4a5786e645c8e2/speedlimit)，本版对照 CN1006 接口编译，未安装 VW 补丁或二进制。

## 版本与许可

发行版本 **V1.1**，新增叠加组件版本 **0.2.0-test**；M.I.B. 与原 AltScreen 各自的版本文件继续保留。[C7PA_RELEASE](package/C7PA_RELEASE) 记录发行信息。
根目录保留原 GPL v2 文本；新模块和各上游按自己的 GPL、LGPL、MIT、字体许可及原有条款分别适用，见 [第三方说明](docs/THIRD_PARTY_NOTICES.md)。
`MANIFEST.sha256` 对应当前 `package/`。原始 324 文件的历史清单另存于 `docs/ORIGINAL_MANIFEST.sha256` 与 `docs/original-file-inventory.json`。

## English

### V1.1 features and status

Target: **MHI2_CN_AU57x_K1006_2 / MU1005**. Older firmware must be updated to the supported version first.
V1.1 automatically overlays vehicle speed, long-term average consumption, **estimated** remaining fuel (≈), and a red speed-limit circle on the CarPlay cluster map.
The limit comes from a valid effective native primary sign or the native navigation's current-road limit. Missing, invalid, conditional, advisory or unsupported-unit data is hidden; an end-of-limit event clears the old value. This does not add a traffic-recognition capability the car does not have.
There is no new shortcut. Existing player, steering controls and navigation/HUD integration are retained.
**Pre-release: desktop API, rendering, installer and rollback checks passed; this CN1006 port still needs vehicle validation.** The first overlay photo is an attributed Toprr K3663 reference, not a vehicle confirmation for V1.1.

### Download

- [Upgrade ZIP](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/v1.1/C7PA_1006_2-V1.1.zip) · [SHA-256](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/v1.1/C7PA_1006_2-V1.1.zip.sha256)
- [New component source ZIP](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/v1.1/C7PA_1006_2-V1.1-overlay-source.zip) · [SHA-256](https://github.com/vag-mib/MHI2-C7PA_1006_2-Carplay-Maps/releases/download/v1.1/C7PA_1006_2-V1.1-overlay-source.zip.sha256)

### Installation

Extract the upgrade files to the SD1 root, run the engineering-mode update, then open the green menu and select **MIB → the first INSTALL**. The same INSTALL also installs the new overlays.
Wait for the final `AS_V41=FINISHED phase=install code=0`, restart using the original three-button combination, and keep the MMI running for two minutes before connecting CarPlay.
For an already working base or the preceding overlay test, `sh /fs/sda0/install-overlay.sh` updates just the overlay on MMX; wait for its final result code 0 and restart.
Remove the extension with `sh /fs/sda0/remove-overlay.sh`, then restart. [Details and logs](docs/V1.1.md).

### Source coverage

[New component source/build instructions](src/cockpit-overlay/BUILD.md) and fixed upstream snapshots are included. Historical source gaps in the base prebuilt components remain documented in [SOURCE_STATUS](docs/SOURCE_STATUS.md). Private firmware/JAR/SDK inputs are excluded. Component licenses remain separate.
