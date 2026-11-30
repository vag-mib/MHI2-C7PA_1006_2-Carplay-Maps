# Notice and credits

Copyright (C) 2026 ekuka86.

The code and documentation written for this repository are free software: you can redistribute
them and/or modify them under the terms of the GNU General Public License as published by the
Free Software Foundation, either version 3 of the License, or (at your option) any later version
([LICENSE](LICENSE)). They come WITHOUT ANY WARRANTY.

## Built on

This project would not exist without:

| Project | What it gives this port | Terms |
|---|---|---|
| [edzenis/mib2high-carplay-altscreen-rgi](https://github.com/edzenis/mib2high-carplay-altscreen-rgi) by edzenis | The whole MIB2 High CarPlay route-guidance stack for K2161 (Q7 4M): the native iAP2 hooks in `mm-ipod`, the message-table activation, the Java route-guidance bundle and its BAP/HUD integration. This repo is a port of it to K3663. | Owned by its authors. Its LICENSE grants no blanket license. **It is not included here**: the build clones it from GitHub (commit `bfea868`), and `patches/` only carries our changes to it. |
| [luka-dev/mib2q-carplay-rgi](https://github.com/luka-dev/mib2q-carplay-rgi) by LuKa (@LuKa_dev) | The generic CarPlay/iAP2 route-guidance parser, bus framework and maneuver mapping (`com.luka.carplay.*`) that edzenis adapted and that our `BAPBridge` plugs into. | GPL-3.0-or-later |
| [luka-dev/jxe2jar](https://github.com/luka-dev/jxe2jar) | Turns your unit's `lsd.jxe` into a jar to compile against. Used at build time, not included. | see its repository |
| [jilleb/mib2-toolbox](https://github.com/jilleb/mib2-toolbox) and M.I.B. | SSH access and the recovery path. Not included. | see their repositories |

Our own work in this repository: the K3663 `BAPBridge` (cluster/HUD path over `ClusterService`, the
RGI arrow encoder, and the model-1141 compass fix), the K3663 offsets and changes in `patches/`, the
SDK-free native build (`native-build/`), the installer with byte-identical rollback (`install/`), the
tools and the guides.

## Not included, on purpose

No Audi, Harman, QNX or Volkswagen code, firmware, jar, library or font is in this repository or
its history. You build against **your own** unit's files, which stay on your computer (`.gitignore`
keeps them out of commits). Do not upload or share them.

Audi, MMI, Apple, CarPlay, Apple Maps, iPhone, Google Maps and other names are trademarks of their
owners. This project is not affiliated with or endorsed by any of them.
