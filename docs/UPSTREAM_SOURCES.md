# 上游源码与功能来源

本项目按维护者提供的来源整理原有四项上游材料及 V1.1 新收录的 Toprr 上游材料。源码快照固定于下表提交，所收录的上游文件内容未改动。当前快照反映整理时的上游版本；安装包实际使用的历史提交、本地适配修改及精确构建记录仍需关联。

| 功能来源 | 作者与原始仓库 | 固定提交 | 本地源码 |
| --- | --- | --- | --- |
| 方向盘按键控制与长按事件处理 | [Skywalker (darth-j)](https://github.com/darth-j/carplay-steering-wheel-controls) | `c4b496e75ae8` | [carplay-steering-wheel-controls](../third_party/carplay-steering-wheel-controls) |
| HUD 与仪表逐向导航箭头 | [ekuka86](https://github.com/ekuka86/audi-mhi2-carplay-hud) | `8c0b2e78ef17` | [audi-mhi2-carplay-hud](../third_party/audi-mhi2-carplay-hud) |
| CarPlay 仪表地图画面 | [MacsInSpace 与上游贡献者](https://github.com/MacsInSpace/mib-cluster-map) | `831236d867a1` | [mib-cluster-map](../third_party/mib-cluster-map) |
| 仪表媒体信息与专辑封面参考 | [xPaiiN](https://github.com/xPaiiN/mst2-carplay-vc) | `5c104d183bf0` | [mst2-carplay-vc](../third_party/mst2-carplay-vc) |

完整提交号、收录范围与排除文件见 [UPSTREAM_LOCK.json](../UPSTREAM_LOCK.json)，逐文件 SHA-256 见 [源码文件清单](upstream-file-inventory.json)。各上游的 README、LICENSE、NOTICE 与二级贡献者信息均按收录范围保留。

## 方向盘按键控制

`carplay-steering-wheel-controls` 的入口是 `SteeringWheelControls.java` 和 `PlaybackPolicy.java`，包括按下、释放、长按与双击事件处理。适配器与固件指纹说明位于 `adapter/`。当前上游原创部分采用 GPL-3.0-only，署名 Skywalker (darth-j)；早期 MIT 版本的授权说明仍保留在其 NOTICE 中。

上游参考适配平台为 `MHI2_CN_AU57x_K1006_2 / MU1005`，但对应安装器与当前分发包的安装流程分别以各自文档为准。便携逻辑库的构建入口为 `build.sh`，需要 JDK 17 或更高版本；目标设备适配入口为 `adapter/build_gem.py`，需要匹配的本地原始依赖、CFR 0.152、ECJ 4.6.1 和兼容 Java 运行时依赖。完整参数见 [上游适配器说明](../third_party/carplay-steering-wheel-controls/adapter/GEM-INSTALL.md)。

## HUD 导航箭头

`audi-mhi2-carplay-hud` 的 `java-k3663/BAPBridge.java` 负责导航信息与仪表/HUD 路径的桥接，`native-build/` 与 `patches/` 提供该上游的 K3663 构建与补丁。上游原创部分采用 GPL-3.0-or-later，署名 ekuka86。

其参考平台是 `MHI2_ER_AU57x_K3663 / MU1425`。当前安装包面向的 K1006 需要自己的适配与构建记录；这里保留来源与实现参考。上游构建需要 `arm-none-eabi-gcc`、Python 3、JDK 8 与操作者自己提供的设备依赖。其外部 RGI 依赖固定到 `bfea868`，许可范围与二级来源详见 [上游 NOTICE](../third_party/audi-mhi2-carplay-hud/NOTICE.md)。本整理未额外收录该外部依赖。构建入口为 `native-build/build.sh`、`java-k3663/build.sh`，详见 [上游 GUIDE](../third_party/audi-mhi2-carplay-hud/GUIDE.md)。

## CarPlay 仪表地图

`mib-cluster-map` 的 `carplay/`、`src/`、`player/`、`dmdt_flush/` 与相关 Java 目录提供 CarPlay 地图流、显示与控制参考。主项目采用 GPL-3.0；其 `thirdparty/` 中的各项独立许可和 README 中的原始贡献者名单均予以保留，包括 harman-f、aberbic、chopinwong01、Mr-MIBonk 及其他贡献者。

构建入口为 `build_local.sh`，上游文档使用 Docker 与 `qnx65-armv7-toolchain:8.5`，并在构建播放器时获取 FFmpeg 6.1.5。详见 [上游开发文档](../third_party/mib-cluster-map/docs/Development.md)。使用本地快照构建时应显式设置 `RELEASE_VERSION` 为锁定版本标识，以免读取外层整理仓库的版本。当前包内的 `libcarplay_cluster.so`、`libdmdt_flush.so`、`stream-player` 等文件需要补充其实际来源提交和本地修改后，才能建立精确构建对应关系。

## 仪表媒体信息与专辑封面

`mst2-carplay-vc` 的原创桥接逻辑与封面处理代码分别位于 `src/java/com/mst2/` 与 `src/cover/cpvc-cover-elf.c`。原创部分采用 MIT，署名 xPaiiN。上游明确说明 MIT 不覆盖 `de.vw.*` 原厂派生类。本整理仅收录其许可范围内的原创实现、脚本和说明；`src/java/de/vw/` 与 `custom/java/` 预编译产物未复制，排除清单记录在锁定文件中。因此该快照中的上游安装脚本不能独立组成完整安装包。

当前上游适配 MST2 TechniSat ZR/PQ，并明确不支持 MHI2 Harman。用于本项目时作为功能来源和移植参考，不能据此声明当前 MHI2 安装包已完成相同适配。源码说明中的 Java 构建模式使用 JDK 8、目标 1.4 与兼容 bootclasspath；MHI2 的接口、封面服务与构建方案需要提供本项目自己的修改。详见 [上游兼容性与来源说明](../third_party/mst2-carplay-vc/README.md)。

## 原始安装包与源码对应

原始 324 文件可在基线提交 `d332ee9` 查看。V1.1 修改其中 5 个文件并增加叠加模块；安装流程仍保留工程升级、绿屏 MIB → INSTALL 和三键重启。`third_party/` 用于开发与来源追溯。四项上游快照并不包含本包全部私有适配、授权工具、恢复程序或设备派生内容的对应源码，剩余材料见 [源码状态](SOURCE_STATUS.md)。

## V1.1 车辆数据、绘制与限速扩展

新增 [Toprr 快照](../third_party/toprr-cockpit-overlay)，固定 `9585ea88907411958a58ebb01e89b3c452abc73c`，共 102 个原始文件，字节未改动。车辆数据、油量估算、位图与字体代码分别见其 `tools/vehlog/`、`tools/speedoverlay/`。许可为 GPL-3.0，字体另保留 DejaVu 文本。
本地 CN1006 扩展在 [src/cockpit-overlay](../src/cockpit-overlay)：不直接安装欧版 JAR/播放器；对照私有 CN1006 API 编译监听器，并在保留原播放器的前提下用 GLES 预加载层绘制。新增限速圆标读取原车当前限速/有效交通标志，参考了 [amjad-alarori / chrzanowy 的原车限速字段研究](https://github.com/chrzanowy/mhi2-aid-carplay/tree/7fbf8f317ca10d1cab721b199b4a5786e645c8e2/speedlimit)。该参考项目不作为本机兼容性或实车验证证明，未复制其 VW 补丁二进制。
用户提供的参考效果图与 Toprr `docs/images/cockpit_final_1.jpg` 解码像素一致；保留原图并注明来源及其 K3663 实测平台。
