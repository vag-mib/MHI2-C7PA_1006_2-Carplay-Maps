# CarPlay arrows on the Audi factory HUD and cluster (MMI MHI2 High, K3663)

While Apple Maps or Google Maps guides you in CarPlay, this shows the **turn arrow, distance and
street name on the factory head-up display and instrument cluster**, the way the car's own
navigation does. Normally the cluster just shows a compass while CarPlay navigates.

Built for and tested on a **2016 Audi A6 C7.5** with **MMI MHI2 High, train `MHI2_ER_AU57x_K3663`,
`MU1425`** (Harman, QNX 6.5). It is a port of
[edzenis/mib2high-carplay-altscreen-rgi](https://github.com/edzenis/mib2high-carplay-altscreen-rgi)
(made for the Q7 4M, train K2161). See [NOTICE.md](NOTICE.md) for credits.

> [!WARNING]
> **Unofficial, experimental, at your own risk.** This modifies files on your head unit. It works on
> **one** car over an Apple USB cable and has been lightly road-tested. It is not tested on any other
> unit. A mistake can leave the MMI without its menus or the cluster without its nav screen until you
> roll back. It may affect your warranty. Do every write step **parked with the engine running** (a
> voltage drop during a write is the main bricking risk), keep M.I.B. on an SD card as a rescue
> path, and read [GUIDE.md](GUIDE.md) once before you start. No warranty of any kind (GPL-3.0).

## How it works

```mermaid
flowchart LR
    P["iPhone<br/>CarPlay (Apple/Google Maps)"] -- "USB cable<br/>iAP2 route guidance" --> H
    subgraph MMI["MMI head unit (QNX)"]
      H["native hook in mm-ipod<br/>(libk3663-rgi.so)"] --> J["Java RouteGuidance"]
      J --> B["BAPBridge"]
      B --> C["ClusterService"]
    end
    C --> HUD["Factory HUD"]
    C --> CL["Instrument cluster"]
```

1. The phone sends each upcoming maneuver over Apple's iAP2 protocol.
2. A small native hook inside `mm-ipod` catches the route-guidance messages.
3. `BAPBridge` turns each maneuver into the RGI arrow array the factory cluster already understands.
   K3663 has no `CombiBAPServiceNavi` (unlike K2161), so it drives the factory navigation's own
   `ClusterService` path instead.
4. `ClusterService` draws it on the cluster and HUD.

### The compass fix (HMI model 1141)

The arrow used to flash for half a second, then the compass took over. The firmware has a flag,
**choice model 1141** ("terminal-mode route guidance"), that is set to 1 whenever the phone's maps app
is navigating, and a rule: *flag 1141 = 1 → the cluster shows the compass*. `BAPBridge` holds the flag
at 0 while it supplies the arrows and restores it afterwards, so the arrows stay. VW
(mib2-toolbox `NavActiveIgnore`) and Porsche/Audi MH2p (`NaviCompassIgnore`) have the same kind of fix.

## Does it apply to your car?

| Check | Must be |
|---|---|
| Train (MMI version info) | `MHI2_ER_AU57x_K3663` |
| MU | `MU1425` |
| `wc -c /mnt/app/armle/lib/dll/ipod-drvr-iap2.so` | `739925` |
| CarPlay | working (FEC `00060800`) |
| HUD / cluster | factory HUD showing factory nav arrows |

Other MHI2 trains need their own offsets: see [GUIDE.md section 9](GUIDE.md#9-other-trains--cars).
MHI2Q, MIB2+ and MIB3 are different platforms and this does not apply.

## Install

You build it yourself against **your own unit's files**. Nothing from Audi/Harman/QNX is shipped here.
The full walk-through is in [GUIDE.md](GUIDE.md). In short:

1. **SSH into the MMI** over its Wi-Fi hotspot: [SETUP-SSH.md](SETUP-SSH.md).
2. **Back up**, then copy `libc.so.3`, `libsocket.so.3`, `lsd.jxe` and `ipod-drvr-iap2.so` off your unit
   into `unit/` (GUIDE sections 2 and 3).
3. **Build** (needs `arm-none-eabi-gcc`, Python 3, JDK 8):
   ```bash
   git clone https://github.com/edzenis/mib2high-carplay-altscreen-rgi upstream
   git -C upstream checkout bfea868
   git clone https://github.com/luka-dev/jxe2jar
   python3 jxe2jar/src/jxe2jar.py unit/lsd.jxe unit/lsd-compile.jar     # luka-dev/jxe2jar
   sh native-build/build.sh upstream unit/libc.so.3                     # -> native-build/out/libk3663-rgi.so
   sh java-k3663/build.sh upstream unit/lsd-compile.jar "$JAVA8_HOME"   # -> java-k3663/out/k3663-rgi.jar
   ```
4. **Install** (prints `DONE - PLEASE RESTART`):
   ```bash
   sh install.sh
   ```
5. **Restart the MMI** (hold the volume knob and the upper-right soft key for about 10 s), plug the
   iPhone in **by cable**, start a route in Apple Maps or Google Maps, and switch the cluster to its
   Navigation tab.
6. **Turn SSH off** when you are done (GUIDE section 10).

The installer checks every stock file first and refuses to run if one looks different. It keeps a
byte-identical backup on the unit. CarPlay keeps working whether the mod is on or off.

## Roll back

```bash
sh install.sh rollback     # then restart the MMI
```

## Limits

- **Cable only.** Wireless CarPlay adapters tested so far forward "navigating" but not the turn
  stream. Native wireless CarPlay does not exist on MHI2.
- **Waze** sends no route guidance to cars.
- Arrows are encoded from a factory-navigation capture on one car. If a maneuver draws wrong on yours,
  GUIDE section 7b shows how to override it, and an issue with the capture helps everyone.

## Layout

| Path | What |
|---|---|
| `java-k3663/BAPBridge.java` | CarPlay → cluster/HUD bridge, arrow encoder, compass fix |
| `native-build/` | SDK-free QNX build of the `mm-ipod` hook (`libk3663-rgi.so`) |
| `patches/` | K3663 changes applied to upstream at build time |
| `install/` | On-unit installer with backup and rollback, SD-card route, SSH off |
| `install.sh` | One command from your computer: copy + install / rollback |
| `tools/` | ELF symbol check, RGI capture decoder |

## License

GPL-3.0-or-later, see [LICENSE](LICENSE). Credits and what the license covers: [NOTICE.md](NOTICE.md).
Reverse-engineering of firmware you own, for interoperability with your own car.
