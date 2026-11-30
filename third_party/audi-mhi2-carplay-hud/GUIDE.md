# CarPlay turn-by-turn on the factory HUD: Audi MIB2 High (MHI2) K3663

What you get: while Apple Maps or Google Maps is guiding in CarPlay, the turn arrow, the distance to the next turn and the street name appear on the car's **factory head-up display and instrument cluster**, the same way factory navigation shows them.

This is a port of [edzenis/mib2high-carplay-altscreen-rgi](https://github.com/edzenis/mib2high-carplay-altscreen-rgi) (built and car-tested on a Q7 4M, train K2161) to **MHI2_ER_AU57x_K3663, MU1425** (A6/A7 4G C7.5). It is unofficial. A mistake while installing can leave the MMI without its menus until you roll back. Read the whole guide once before starting.

> Status: works on **one** car (2016 A6 C7.5, K3663 MU1425) over an Apple USB cable: arrows, distance and street on the HUD and cluster. Not tested on other units, and only lightly on the road. Wireless CarPlay adapters do not pass the turn data (section 7). Check the repository for updates before you start.

---

## 0. Does this apply to you?

Check in the green engineering menu (or the MMI's version screen):

| Requirement | How to check | Must be |
|---|---|---|
| Train | Version info: `MHI2_ER_AU57x_K3663` | exactly this (see section 9 for others) |
| MU | Version info | `MU1425` |
| iAP2 driver | over SSH: `wc -c /mnt/app/armle/lib/dll/ipod-drvr-iap2.so` | `739925` |
| CarPlay works | phone or wireless adapter shows CarPlay | yes (FEC 00060800 active) |
| HUD | your car has a factory HUD showing factory nav arrows | yes |
| M.I.B. | GEM shows `=>M.I.B.<=` | installed (gives you a recovery path) |

If the driver size differs, **stop**: your build has different offsets. The launcher would refuse anyway and fall back to stock, but nothing would work.

## 1. What you need

- A Mac or Linux PC with: `arm-none-eabi-gcc` + binutils (Homebrew/apt), Python 3, `git`, `patch`, and a **JDK 8** (e.g. Eclipse Temurin 8, checksum-verified from adoptium.net).
- **SSH root access to your MMI** over its Wi-Fi hotspot (e.g. via the jilleb mib2-toolbox "install SSHD" option in GEM). The steps below use `ssh mib` as the host alias. Legacy algorithms are needed: in `~/.ssh/config` set `HostKeyAlgorithms +ssh-rsa` and `PubkeyAcceptedAlgorithms +ssh-rsa` for that host.
- The car parked, **engine running** for every write step (a voltage drop during a write is the main bricking risk), and about one hour.
- An SD card with M.I.B. in the car, as a fallback.

No QNX SDK is needed. No Audi file is distributed here: you build the Java compile jar from **your own** unit.

## 2. Back up first

```sh
ssh mib 'mkdir -p /tmp/bk && cp /mnt/app/eso/hmi/lsd/lsd.sh /mnt/app/eso/hmi/lsd/bundles.properties /mnt/system/etc/usblauncher_otg.lua /tmp/bk/'
scp -O -r mib:/tmp/bk ./mmi-backup-$(date +%F)
```
Also run M.I.B.'s own backup from GEM once (it writes to the SD card), and keep both safe. The installer makes its own on-unit backup in `/mnt/app/root/k3663-rgi-backup/` too.

## 3. Copy the files you need from your unit

```sh
mkdir -p unit && cd unit
scp -O mib:/proc/boot/libc.so.3 mib:/lib/libsocket.so.3 mib:/ifs/lsd.jxe .
scp -O mib:/mnt/app/armle/lib/dll/ipod-drvr-iap2.so .
shasum -a 256 ipod-drvr-iap2.so      # expect af8d2ab3ecefed7951547ff3c858c1d03bf22512384b897d10883710bca365a7
cd ..
```
These files are Audi/Harman/QNX property. Keep them private. Do not upload or share them.

## 4. Build

```sh
git clone https://github.com/edzenis/mib2high-carplay-altscreen-rgi upstream
git -C upstream checkout bfea868
```

**Native preload** (QNX 6.5 ARM .so, built without the QNX SDK):
```sh
sh native-build/build.sh upstream unit/libc.so.3
python3 tools/qnxsyms.py --check native-build/out/libk3663-rgi.so unit/libc.so.3 unit/libsocket.so.3
```
Expect `0 unresolved` and `exports: memcpy MsgError dlopen MsgReplyv MsgReply`, and the library's SHA-256 `ca741486…` (identical to the build that runs on the test car, if your firmware matches).

**Java bundle:**
1. Turn `lsd.jxe` into a compile jar with [luka-dev/jxe2jar](https://github.com/luka-dev/jxe2jar) (run its Python source only): `python3 src/jxe2jar.py unit/lsd.jxe unit/lsd-compile.jar`. Expect `Summary: 16558 classes written`.
2. Build with JDK 8 (upstream Java + `patches/java-k3663-activator.patch` + our `java-k3663/BAPBridge.java`, compiled against your unit's own classes):
```sh
sh java-k3663/build.sh upstream unit/lsd-compile.jar "$JAVA8_HOME"
$JAVA8_HOME/bin/java -cp java-k3663/out/cls:unit/lsd-compile.jar com.luka.carplay.routeguidance.TestTable
```
Expect `classes: 20` and `TestTable PASS`. Output: `java-k3663/out/k3663-rgi.jar`.

Why K3663 differs from upstream: on this train the HMI has **no** `CombiBAPServiceNavi` (the C7 cluster and HUD are fed over MOST "KOMO/DDP2", not Java BAP). Our BAPBridge drives the factory path instead: `ClusterService.updateRgActive`, `DSIKOMONavInfo.setDistanceToNextManeuver/setTurnToStreet`, and `ClusterService.updateRGIString(short[])` for the arrow. The arrow's `short[]` encoding comes from the native navigation and is not in the HMI; it was decoded from a capture of the factory navigation and is built in (`BAPBridge.encode`). An optional `/mnt/app/root/hooks/rgi-table.txt` overrides it per maneuver type (section 7b). The other K3663 change is the compass fix: see the README.

## 5. Test on the unit without installing (RAM only, nothing on flash)

```sh
scp -O native-build/out/libk3663-rgi.so mib:/tmp/t.so
ssh mib 'DL_DEBUG=libs LD_PRELOAD=/tmp/t.so /bin/ls /tmp >/dev/null; echo rc=$?; cat /dev/shmem/k2161-rgi-rx.log'
```
Expect `rc=0`, then `observer_loaded` and `base_symbols_missing` (correct: `ls` has no iAP2 driver). Anything else: stop here.

## 6. Install

```sh
ssh mib 'mkdir -p /fs/tmpfs/rgi'
scp -O native-build/out/libk3663-rgi.so java-k3663/out/k3663-rgi.jar install/mm-ipod-rgi.sh install/k3663-rgi.sh mib:/fs/tmpfs/rgi/
ssh mib 'sh /fs/tmpfs/rgi/k3663-rgi.sh install /fs/tmpfs/rgi'
```
Expect `INSTALL=PASS`. Any `ERROR` means nothing was changed, or that the installer already restored the originals (`AUTO_ROLLBACK=PASS`).

What it changes (seven paths, eight with the optional table; originals saved first):
- new `/mnt/app/root/hooks/libk3663-rgi.so` and `mm-ipod-rgi.sh` (the launcher: preloads the library into `mm-ipod` only, and falls back to stock if the library is missing, `/mnt/app/root/hooks/DISABLE` exists, or the driver is not the K3663 one);
- new `/mnt/app/eso/hmi/lsd/jars/k3663-rgi.jar` and `bundles_rgi.properties` (stock bundle list + `K3663RGI`);
- optional `/mnt/app/root/hooks/rgi-table.txt` (if you put one in the payload folder);
- `/mnt/app/eso/hmi/lsd/lsd.sh`: adds the jar and `-Dlsd.bundles=…` only if both files exist and `k3663-rgi.disable` does not (if that file is unreadable, the HMI falls back to its built-in list);
- `/mnt/system/etc/usblauncher_otg.lua`: starts `mm-ipod` through the launcher, same arguments;
- `/mnt/system/etc/mm/iap2.cfg`: adds an `[ident]` section declaring the route-guidance messages (left as is if already there).

Without SSH: copy `install/custom.sh` to the SD card as `/mod/custom.sh`, and create `/mod/k3663-rgi/` holding `k3663-rgi.sh`, `mm-ipod-rgi.sh`, `libk3663-rgi.so`, `k3663-rgi.jar` (and `rgi-table.txt` if you have one). Then use GEM → M.I.B. → Run custom script. An empty `/mod/ROLLBACK` file switches it to rollback.

**Reboot the MMI** (hold the volume knob and the upper-right soft key for about 10 s).

## 7. Verify

Connect CarPlay, start a route in Apple Maps or Google Maps.
```sh
ssh mib 'pidin -p mm-ipod -f aenA | grep LD_PRELOAD; cat /dev/shmem/k2161-rgi-rx.log; tail -20 /dev/shmem/mib2high-carplay-rgi-native.log'
```
Expect `LD_PRELOAD=/mnt/app/root/hooks/libk3663-rgi.so`, `driver_base_ready`, `callsite_ready`, and 5201/5202 counts rising. Java side: `ssh mib 'cat /net/rcc/dev/shmem/mib2high-carplay-rgi.log'` shows `BAPBridge Initialized (K3663 KOMO/DDP2)` and `took cluster/HUD guidance`. Switch the cluster to its Navigation tab. On the HUD and cluster: the CarPlay arrow, distance and street.
Use an Apple USB cable. Wireless CarPlay adapters tested so far (AUTOBOX) re-originate CarPlay and drop the route-guidance stream, so 5201/5202 never arrive. Native wireless CarPlay does not exist on MHI2.
Waze sends no route guidance to cars (upstream finding). That is not a fault.

## 7b. Optional: override arrows with your own capture

Arrows are built in. If one maneuver type draws wrong on your unit, you can override it from a capture of the factory navigation. With the bundle installed, run a **factory** navigation route (real drive, or the nav demo/simulation if your unit has it) through a few different maneuvers: left, right, keep left/right, roundabout exits 1 to 3, motorway exit, U-turn, arrival. The bundle logs every distinct factory arrow array:
```sh
ssh mib 'grep RGI_CAPTURE /net/rcc/dev/shmem/mib2high-carplay-rgi.log' > rgi-capture.txt
```
Copy this before rebooting: `/net/rcc/dev/shmem` is RAM. Note which maneuver each line belongs to. Then write `rgi-table.txt`, one line per CarPlay maneuver type (numbers from `ManeuverMapper.java`, e.g. `MT_RIGHT_TURN` = 2), followed by the captured shorts:
```
# <CarPlay maneuver type> <rgi shorts as captured>
2 <shorts of a captured right turn>
```
Install it and reboot:
```sh
scp -O rgi-table.txt mib:/tmp/ && ssh mib 'mount -uw /mnt/app && cp /tmp/rgi-table.txt /mnt/app/root/hooks/ && sync'
```

## 8. Roll back (any time)

```sh
ssh mib 'sh /mnt/app/root/k3663-rgi-backup/k3663-rgi.sh rollback'
```
Expect `ROLLBACK=PASS`, then reboot. The stock files come back byte-identical.
Quick off-switches without a rollback, followed by a reboot: `touch /mnt/app/root/hooks/DISABLE` (native side) and `touch /eso/hmi/lsd/k3663-rgi.disable` (Java side).
If the HMI does not start after the reboot, SSH still works: run the rollback or the Java off-switch, then reboot.

## 9. Other trains / cars

- **Other MHI2 trains:** the 25 native constants in `patches/native-k3663.patch` are specific to this `ipod-drvr-iap2.so`. The driver is not stripped, so redo them from symbols (`arm-none-eabi-nm`): `iap2_ctrl_msg_table`, `ident_info_funcs`, `ident_info_gpscomp`, `packet_addparam_*`, `packet_sendlist_*`, `link_send_message`, `iap2_msg`, `iap2_ocb_close`, `ipod_module`, plus the rx memcpy return address inside `link_get_transport_data` (the copy of the whole framed packet). Change the launcher's size check to match.
- **Java:** compile against your own jar. The installer's three text edits fail closed if `lsd.sh`, `bundles.properties` or `usblauncher_otg.lua` look different.
- **K2161 (Q7 4M):** use upstream directly.
- **MHI2Q (Qualcomm) / MIB2+ / MIB3:** different platform; this does not apply.
- **Cluster:** tested with the C7.5 cluster (DIS between the dials) and the factory HUD. Other cluster variants are untested.

## 10. Last step: turn SSH off

When everything works, close the door you opened:
```sh
scp -O install/ssh-off.sh mib:/tmp/
ssh mib 'sh /tmp/ssh-off.sh'
ssh mib      # expect: Connection refused
```
This removes the `ssh` line from `/etc/inetd.conf` (a copy stays as `/etc/inetd.conf.with-ssh`) and deletes root's `authorized_keys`. Reboot the MMI once more. If you need to roll back later, use the M.I.B. "Run custom script" route from section 6.
