# Prerequisite: Wi-Fi + SSH into the MMI

Everything in this project talks to the head unit over **SSH on the MMI's own Wi-Fi hotspot**.
Getting that access is the part that varies most between cars and firmware, and it is **not**
specific to this project - it is the standard MIB2 "install SSHD" path. This page is an overview,
not a universal recipe; follow the linked community docs for your exact unit.

> This is reversible and this project's last step turns SSH back off (`install/ssh-off.sh`).
> We do **not** publish Audi security-access login codes here.

## What you need

- Your unit on a **MIB2 High / MHI2** Harman platform (this port targets `MHI2_ER_AU57x_K3663, MU1425`).
- **M.I.B.** already available in the green engineering menu (GEM). If GEM shows a `=>M.I.B.<=` entry,
  you already have the recovery path and the SSHD installer. If not, installing it (and enabling
  developer mode on the 5F module) is a prerequisite handled by the tools below - not by this repo.
- An SD card, and a Mac/Linux computer.

## Steps (overview)

1. **Your SSH key.** On the computer: `ssh-keygen -t rsa -b 2048 -f ~/.ssh/mib_audi` (RSA, because the
   unit's old SSH only speaks legacy algorithms). Copy the **public** key to the SD card as the path
   the toolbox expects (e.g. `/Custom/id_rsa.pub`).

2. **Install SSHD from the green menu.** Using [jilleb/mib2-toolbox](https://github.com/jilleb/mib2-toolbox)
   (`install SSHD`, see its [SSH-Login wiki](https://github.com/jilleb/mib2-toolbox/wiki/SSH-Login)):
   SD card in, GEM → the toolbox → install SSHD. It authorizes **your key** (no password) and starts
   `dropbear`. Reboot.

3. **Join the MMI hotspot.** The unit broadcasts its own Wi-Fi AP (named like `Audi_MMI_xxxx`; the unit is usually at
   `10.173.189.1`). Connect the computer to it. (On some units the hotspot/WLAN client has to be enabled
   by coding first - this depends on your firmware and is outside this guide.)

4. **SSH config for the legacy algorithms.** In `~/.ssh/config`:

   ```
   Host mib
     HostName 10.173.189.1
     User root
     IdentityFile ~/.ssh/mib_audi
     IdentitiesOnly yes
     HostKeyAlgorithms +ssh-rsa
     PubkeyAcceptedAlgorithms +ssh-rsa
   ```

5. **Test.** `ssh mib true` should return with no error. You're ready - go back to the README and run
   the installer.

## When you're finished

Turn SSH back off so the car isn't left reachable:

```bash
sh install/ssh-off.sh      # expect SSH_OFF=PASS; afterwards `ssh mib` -> Connection refused
```

## If something goes wrong

M.I.B. stays on the SD card as a rescue path, and this project's installer keeps a byte-identical
backup on the unit (`GUIDE.md` section 8 for rollback). Always do write steps **parked with the
engine running** - a voltage dip during a write is the real risk.
