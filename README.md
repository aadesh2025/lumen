# Lumen

**39 animated login screens for Linux, switched with one button.**

[![Checks](https://github.com/aadesh2025/lumen/actions/workflows/check.yml/badge.svg)](https://github.com/aadesh2025/lumen/actions/workflows/check.yml)

Every letter you type changes the scene, a wrong password gets its own reaction, and the right one launches you into your desktop.

| | |
|---|---|
| ![Star Sword unlocking](recordings/star-success.gif)<br>**Star Sword**: right password | ![Koi Pond rejecting a password](recordings/koi-wrong.gif)<br>**Koi Pond**: wrong password |
| ![Rain Window unlocking](recordings/realglass-success.gif)<br>**Rain Window**: video design | ![Yuji unlocking](recordings/yuji-success.gif)<br>**Yuji**: drawn fan art (contains flashes) |

> **Project status: early.** Lumen has been installed and tested on a second physical laptop running a different Linux distribution, and the login flow passed that test. Broader hardware and distribution testing is still welcome. Take a system snapshot before switching to it.

## Install

```bash
git clone https://github.com/aadesh2025/lumen
cd lumen
./install.sh
```

These download Lumen, go into its folder and run the installer. It asks before installing, and asks **again** before changing your login program (the default is No). It needs `git` and `systemd`.

Then open **Lumen** from your app menu, pick a design and press **Set as login screen**.

## Commands

| Command | What it does |
|---|---|
| `lumen` | Opens the design picker |
| `lumen list` | Lists all 39 designs |
| `lumen test <id>` | Previews a design in a safe window (type `wrong` to see the error animation) |
| `lumen set <id>` | Chooses the design for your next login |
| `lumen undo` | Goes back to the previous design |
| `lumen update` | Downloads the newest version and keeps your chosen design |
| `lumen doctor` | Checks your setup without changing anything |
| `lumen uninstall` | Removes Lumen and offers to restore your old login program |

## Supported systems

Lumen needs **SDDM 0.21 or newer with Qt 6**.

| System | Install, choose a design, uninstall |
|---|---|
| Arch Linux | Passes |
| Debian 13 | Passes |
| Kali Rolling | Passes |
| Fedora 42 | Passes |
| openSUSE Tumbleweed | Passes |
| Ubuntu 24.04, Linux Mint 22 | **Not supported** (SDDM is too old; the installer stops) |

GitHub runs these tests in containers on every change (see the Checks badge above). Containers cannot show a real login screen or test switching your login program.

## Performance

Measured on one laptop (Intel i7-9850H, Intel graphics, 1920x1080), using the preview of the waiting screen with a desktop and live wallpaper also running:

| Designs | RAM | Graphics memory | CPU (whole laptop) | Graphics chip | Frames per second |
|---|---|---|---|---|---|
| Shader and drawn (5 tested) | about 70 MB | 65 to 75 MB | under 1% | 62 to 78% | 28 to 52 |
| Video (3 tested) | about 300 MB | 110 to 360 MB | about 1.5% | 51 to 65% | 40 to 60 |

Effects are drawn at about 720p and scaled up, which keeps them much smoother on integrated graphics. Heavier drawn designs such as Gojo are still below 30 frames per second on this laptop. The graphics chip works hard while the screen is showing, so expect extra battery use. Closing the preview leaves nothing running. Typing, the unlock animation and a real login have not been measured.

## Safety and rescue

- The installer backs up what it replaces to `/var/lib/lumen/backups/` and undoes its changes if a step fails.
- It never stops or restarts the login program you are using. A switch takes effect at the next boot.

**If the login screen does not appear:** press **Ctrl+Alt+F3**, log in, run these two commands with your old login program's name in place of `greetd`, then reboot.

```bash
sudo systemctl disable sddm.service          # stop SDDM starting at boot
sudo systemctl enable --force greetd.service # bring back the old one
```

## All 39 designs

Click a group to open it. Descriptions are in [THEMES.md](THEMES.md).

<details>
<summary>Original shader designs (18) — click to expand</summary>

| | | |
|---|---|---|
| [<img src="screenshots/star.png" width="240" alt="Star Sword">](screenshots/star.png)<br>**Star Sword** (`star`) | [<img src="screenshots/spaceorbit.png" width="240" alt="Orbit Sunrise">](screenshots/spaceorbit.png)<br>**Orbit Sunrise** (`spaceorbit`) | [<img src="screenshots/spacewarp.png" width="240" alt="Star Drive">](screenshots/spacewarp.png)<br>**Star Drive** (`spacewarp`) |
| [<img src="screenshots/brightsky.png" width="240" alt="Above the Clouds">](screenshots/brightsky.png)<br>**Above the Clouds** (`brightsky`) | [<img src="screenshots/brightsea.png" width="240" alt="Clear Shore">](screenshots/brightsea.png)<br>**Clear Shore** (`brightsea`) | [<img src="screenshots/bladetide.png" width="240" alt="Tide Blade">](screenshots/bladetide.png)<br>**Tide Blade** (`bladetide`) |
| [<img src="screenshots/bladeember.png" width="240" alt="Ember Blade">](screenshots/bladeember.png)<br>**Ember Blade** (`bladeember`) | [<img src="screenshots/bladestorm.png" width="240" alt="Storm Blade">](screenshots/bladestorm.png)<br>**Storm Blade** (`bladestorm`) | [<img src="screenshots/torii.png" width="240" alt="Moon Gate">](screenshots/torii.png)<br>**Moon Gate** (`torii`) |
| [<img src="screenshots/sakura.png" width="240" alt="Night Blossom">](screenshots/sakura.png)<br>**Night Blossom** (`sakura`) | [<img src="screenshots/train.png" width="240" alt="Night Train">](screenshots/train.png)<br>**Night Train** (`train`) | [<img src="screenshots/starfall.png" width="240" alt="Starfall">](screenshots/starfall.png)<br>**Starfall** (`starfall`) |
| [<img src="screenshots/neon.png" width="240" alt="Neon Rain">](screenshots/neon.png)<br>**Neon Rain** (`neon`) | [<img src="screenshots/koi.png" width="240" alt="Koi Pond">](screenshots/koi.png)<br>**Koi Pond** (`koi`) | [<img src="screenshots/ink.png" width="240" alt="Ink Circle">](screenshots/ink.png)<br>**Ink Circle** (`ink`) |
| [<img src="screenshots/city.png" width="240" alt="City Lights">](screenshots/city.png)<br>**City Lights** (`city`) | [<img src="screenshots/horizon.png" width="240" alt="Event Horizon">](screenshots/horizon.png)<br>**Event Horizon** (`horizon`) | [<img src="screenshots/mercury.png" width="240" alt="Mercury">](screenshots/mercury.png)<br>**Mercury** (`mercury`) |

</details>

<details>
<summary>Video-backed designs (10) — click to expand</summary>

| | | |
|---|---|---|
| [<img src="screenshots/realglass.png" width="240" alt="Rain Window">](screenshots/realglass.png)<br>**Rain Window** (`realglass`) | [<img src="screenshots/realgaze.png" width="240" alt="In the Dark">](screenshots/realgaze.png)<br>**In the Dark** (`realgaze`) | [<img src="screenshots/realsamurai.png" width="240" alt="Night Samurai">](screenshots/realsamurai.png)<br>**Night Samurai** (`realsamurai`) |
| [<img src="screenshots/realking.png" width="240" alt="Burning King">](screenshots/realking.png)<br>**Burning King** (`realking`) | [<img src="screenshots/realtorii.png" width="240" alt="Torii Mist">](screenshots/realtorii.png)<br>**Torii Mist** (`realtorii`) | [<img src="screenshots/realknight.png" width="240" alt="Last Knight">](screenshots/realknight.png)<br>**Last Knight** (`realknight`) |
| [<img src="screenshots/livecosmic.png" width="240" alt="Cosmic Energy">](screenshots/livecosmic.png)<br>**Cosmic Energy** (`livecosmic`) | [<img src="screenshots/livereach.png" width="240" alt="Reaching Hand">](screenshots/livereach.png)<br>**Reaching Hand** (`livereach`) | [<img src="screenshots/liveeyes.png" width="240" alt="Two Eyes">](screenshots/liveeyes.png)<br>**Two Eyes** (`liveeyes`) |
| [<img src="screenshots/liverivals.png" width="240" alt="Rivals">](screenshots/liverivals.png)<br>**Rivals** (`liverivals`) |  |  |

</details>

<details>
<summary>Hand-drawn fan art (11) — click to expand</summary>

| | | |
|---|---|---|
| [<img src="screenshots/gojofight.png" width="240" alt="Gojo Fight">](screenshots/gojofight.png)<br>**Gojo Fight** (`gojofight`) | [<img src="screenshots/sukunafight.png" width="240" alt="Sukuna Fight">](screenshots/sukunafight.png)<br>**Sukuna Fight** (`sukunafight`) | [<img src="screenshots/yujifight.png" width="240" alt="Yuji Fight">](screenshots/yujifight.png)<br>**Yuji Fight** (`yujifight`) |
| [<img src="screenshots/gojo.png" width="240" alt="Gojo">](screenshots/gojo.png)<br>**Gojo** (`gojo`) | [<img src="screenshots/sukuna.png" width="240" alt="Sukuna">](screenshots/sukuna.png)<br>**Sukuna** (`sukuna`) | [<img src="screenshots/yuji.png" width="240" alt="Yuji">](screenshots/yuji.png)<br>**Yuji** (`yuji`) |
| [<img src="screenshots/megumi.png" width="240" alt="Megumi">](screenshots/megumi.png)<br>**Megumi** (`megumi`) | [<img src="screenshots/nobara.png" width="240" alt="Nobara">](screenshots/nobara.png)<br>**Nobara** (`nobara`) | [<img src="screenshots/yuta.png" width="240" alt="Yuta">](screenshots/yuta.png)<br>**Yuta** (`yuta`) |
| [<img src="screenshots/jogo.png" width="240" alt="Jogo">](screenshots/jogo.png)<br>**Jogo** (`jogo`) | [<img src="screenshots/choso.png" width="240" alt="Choso">](screenshots/choso.png)<br>**Choso** (`choso`) |  |

</details>

## Credits and licences

- Lumen's code and the 18 original designs: **GPL-3.0-or-later** ([LICENSE](LICENSE)). Created by **M.S SREE AADESH**.
- The 10 video designs and 11 Jujutsu Kaisen fan-art designs: **free use only, no selling, no advertising** ([LICENSE-ARTWORK.md](LICENSE-ARTWORK.md)). Owners keep their rights. Owner names and links are not listed yet. Lumen is not affiliated with the Jujutsu Kaisen rights holders.
- Fonts: see [themes/fonts/licenses](themes/fonts/licenses).
- Details: [CREDITS.md](CREDITS.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to share your own design with a pull request. Changes are listed in [CHANGELOG.md](CHANGELOG.md).
