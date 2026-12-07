# V1.1 cockpit overlay source (component 0.2.0-test)

Target: MHI2_CN_AU57x_K1006_2 / MU1005. Base commit: `d332ee956d4e9d4f6b54ee6e7d9428d26fe2c01e`.
The existing stream-player and AltScreenV41.jar are preserved. New code reads native vehicle data and draws three overlays: speed, fuel/consumption, and a native-data speed-limit circle.

## Build Java

Supply your own exact CN1006 compile API privately; its SHA256 is in source-lock.json. JDK8 and ECJ 4.6.1:

```sh
python build_java.py --lsd-jar /private/lsd-compile.jar --jdk /path/to/jdk8 --ecj /path/to/ecj-4.6.1.jar
```

Generated, CN1006-specific listener bodies are included. Target class-file version: 46. CarViewOption's two fields and three ordinary methods are preserved; only its two constructors gain a guarded start call. No class overlaps the original AltScreenV41.jar.

## Build native

QNX 6.5 ARMv7 toolchain, GCC 8.5, armle-v7 target libraries:

```sh
sh build_native.sh
```

Set QNX_HOST/QNX_TARGET if different. Outputs: build/libc7pa_overlay.so and build/c7pa-filehash. Only eglSwapBuffers is exported by the overlay library. The existing player's modified GLES state is saved and restored around all added drawing.

## Native limit input

Read-only notifications: DSITrafficRegulation CURRENTTRAFFICSIGN (3); DSICarDriverAssistance TSDSYSTEMONOFF (36), TSDSIGN1 (38).
An effective primary sign from camera/database/fusion takes priority, then a conventional metric native current-road limit. Invalid, conditional, advisory, imperial and unknown values are hidden. An end-of-limit event clears the previous limit and waits for a new valid event.
The DSI initial notification bit 0x80 is normalized; remaining validity must be exactly 1. A native current attribute remains usable until replaced or invalidated; a writer heartbeat is separate from the native event age in diagnostics.

## Integration

Exact installed scripts are in integration/. update_pin_constants.py reproduces the two metadata-only ARM updates against the original base. After changing payload binaries, regenerate embedded payload hashes, the helper cksum trust value, payload.sha256 and both native pin tables. Original native executable instructions stay unchanged.
The internal installation directory c7pa-overlay-v010 is retained for compatibility with the preceding 0.1.0 test component. The package release is V1.1 and the new component is 0.2.0-test.

## Attribution and coverage

Vehicle speed/fuel and bitmap code derives from [Toprr](https://github.com/Toprr/audi-a6-a7-c7-mib2-high-diy-info-database-carplay-cockpit-overlay-vehicle-data-3d-car-model-kzb-mods), commit `9585ea88907411958a58ebb01e89b3c452abc73c`, GPL-3.0. The fixed upstream snapshot and license are in ../../third_party/toprr-cockpit-overlay. Fonts retain the DejaVu license in src/player/.
Native speed-limit field and notification handling was cross-checked with the exact CN1006 API and the public [native-map speed-limit research](https://github.com/chrzanowy/mhi2-aid-carplay/tree/7fbf8f317ca10d1cab721b199b4a5786e645c8e2/speedlimit). No VW class patch or binary is installed.

Private JXE, compile JARs, SDKs and device credentials are not included. This source directory covers the new components; the base package's historical source gaps remain documented in ../../docs/SOURCE_STATUS.md.

Tests: DataTest.java, SpeedLimitTest.java and gl_integration.cc. Reports are in ../../docs/validation/v1.1/. They establish desktop validation, not a vehicle test.
