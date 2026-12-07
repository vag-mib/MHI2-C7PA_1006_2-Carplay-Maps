# C7PA_1006_2 / V1.1 源码状态

基线 `d332ee9` 的原始分发包包含可读脚本与配置，但未随附核心预编译组件的完整开发源码。基线另行收录了四项上游快照，具体范围见 [上游源码说明](UPSTREAM_SOURCES.md)。这些快照尚不能替代当前二进制的实际历史版本与本地修改记录。对原始 `package/` 逐文件检查未发现 `.c`、`.cpp`、`.h`、`.java` 或 `.kt` 文件；对 8 个 ZIP 或 JAR 容器的条目检查也未发现这些源码文件。包内共识别到 85 个 ELF 程序或共享库。

## 需要补齐的组件材料

| 组件 | 现有内容举例 | 仍需提供的材料 |
| --- | --- | --- |
| 当前 AltScreen | `mod/altscreen_v41/runtime/AltScreenV41.jar`、`libcarplay_cluster.so`、`libfusion_rgi.so`、`as41-setup` | 与分发二进制对应的源码、上游修订版本、本地修改及构建说明 |
| 旧版 AltScreen 与恢复工具 | `mod/au57x_altscreen_v115/bin/AltScreenControls.jar`、`libas_dio.so`、`libas_g0.so` | 对应 C/C++ 和 Java 源码及构建材料 |
| VIN 与授权验证工具 | `mod/vin_export/as_vin_auth`、`pc` | 对应源码、依赖版本及构建说明；私有签名材料应独立保管 |
| USB 诊断工具 | `mod/au57x_usb_diag_v01/as_usb_snapshot` | NOTICE 提到另行提供的对应源码 |
| FFmpeg 相关组件 | 原包 NOTICE 标记版本为 6.1.5 | 分发版本对应的源码、修改、配置及构建配方 |
| M.I.B. 与其他工具 | `apps/sbin/`、`mod/gem/GEM412`、`mod/java/` | 对应上游来源、版本、修改及未随包提供的源码 |
| 设备派生镜像与资源 | `patches/` 中的 IFS 镜像、相关资源 | 准确来源及适用的原有分发条款 |

表中组件路径均相对于 `package/`。具体源码声明以各组件随附的原文为准，索引见 [第三方说明](THIRD_PARTY_NOTICES.md)。

## 当前可供阅读的内容

包内带解释器入口的脚本共有 147 个，另有 63 个文本文件，其中包括配置、版本、说明和许可证。原始内容可在基线提交 `d332ee9` 查看；其历史清单保留为 [原始文件清单](original-file-inventory.json)。[当前文件清单](file-inventory.json) 对应 V1.1。

## 分发材料的范围

这是对现有分发材料的整理，尚未构成完整且可复现构建的源码项目。仓库保留了原包中的预编译程序与设备派生内容。补齐源码时应将其准确关联到当前分发版本。

## V1.1 已提供的新增源码

`src/cockpit-overlay/` 包含新 Java 数据读取、限速解析、GLES 绘制、文件哈希工具、安装/恢复脚本、构建配方和测试。`third_party/toprr-cockpit-overlay/` 是未改动的固定上游完整快照。
新增三个产物可用指定的私有编译输入和工具链重建；对应验证见 `docs/validation/v1.1/`。这不表示原包所有历史二进制已经具备完整对应源码。私有 JXE、编译 JAR、SDK 和设备凭据未收录。

V1.1 的 `package/` 是当前分发包，包含对 5 个基线文件的明确修改和新叠加模块，不再声称与原 RAR 全部相同。变化记录见 `docs/validation/v1.1/change-manifest.json`。
