# bambu-switch

**English** | [한국어](README.ko.md)

Switch between multiple Bambu Lab accounts in Bambu Studio on macOS **without logging in again**.
If you have one account for work and another for home, you no longer have to log out, log back in and go through 2FA every time you change accounts.

> Unofficial tool. Not affiliated with Bambu Lab.

## How it works

Bambu Studio keeps all of its data, including the login session, in one fixed place: `~/Library/Application Support/BambuStudio/`. There is no supported way to change that location. So `bambu-switch` turns this folder into a **symlink** and, when you switch, only changes where the link points.

```
~/Library/Application Support/
  BambuStudio  ->  BambuStudio-work    (only the target changes when you switch)
  BambuStudio-work/                    work account: login session + settings
  BambuStudio-home/                    home account
  BambuStudio.shared/                  plugins, hms, log (used by every profile)
                                       backup-*/ (settings backup made by init)
```

- The login session is stored in `BambuNetworkEngine.conf` (an encrypted file), so you log in once per profile and stay logged in.
- The large `plugins`, `hms` and `log` folders (several hundred MB together) are kept once, in the shared folder.
- A new profile starts as a copy of your current app settings (language, layout, preset choices and so on), minus the login, printer LAN access codes and per-account presets. You don't have to download the network plugin again or go through the setup wizard.
- Your recent projects list follows you when you switch.

## Install

Install the latest release:

```bash
curl -fsSL https://github.com/hulryung/bambu-studio-switch/releases/latest/download/install.sh | bash
```

The installer downloads `bambu-switch` from the [latest release](https://github.com/hulryung/bambu-studio-switch/releases/latest) and checks its SHA-256 checksum before installing. Run the same command again to update. Launcher apps you already created are refreshed automatically.

To install a specific version:

```bash
curl -fsSL https://github.com/hulryung/bambu-studio-switch/releases/latest/download/install.sh | BAMBU_SWITCH_VERSION=1.0.0 bash
```

Or from a clone (installs the copy in the clone):

```bash
git clone https://github.com/hulryung/bambu-studio-switch.git
cd bambu-studio-switch
./install.sh
```

It installs to `~/.local/bin/bambu-switch`. To install somewhere else, run e.g. `BIN_DIR=/usr/local/bin ./install.sh`.

## First-time setup

Assuming Bambu Studio is currently logged in to your work account:

```bash
bambu-switch init work      # move the current data into a 'work' profile (quits Bambu Studio if running)
bambu-switch add home       # add a 'home' profile
bambu-switch home           # switch to 'home' -> log in with your home account once when Bambu Studio opens
bambu-switch app            # create launcher apps you can double-click
```

From then on, no more logging in.

## The easy way to switch

**1. Launcher apps (recommended)**

`bambu-switch app` creates `~/Applications/Bambu Studio - <name>.app` for each profile, with the Bambu Studio icon.

- Type `bambu` in Spotlight (⌘Space) or a launcher such as Raycast or Alfred and pick one, or
- drag them to the Dock and click.

The app quits Bambu Studio, switches to that account and opens Bambu Studio again.

<img src="docs/launcher-search.png" alt="Searching for bambu in a launcher shows Bambu Studio - home and Bambu Studio - work next to Bambu Studio" width="600">

The first time you run one, macOS may ask whether it may control Bambu Studio. Allow it: that is how it quits Bambu Studio cleanly.

**2. Pick from a menu**

Run `bambu-switch` with no arguments to choose a profile by number:

```
$ bambu-switch
Bambu Studio 프로필 (현재: work)
  1) home
  2) work (사용 중)
번호 선택 (Enter=취소): 1
```

(The tool's messages are in Korean for now.)

**3. Switch directly**

```bash
bambu-switch home
bambu-switch work
```

## Commands

| Command | What it does |
|---|---|
| `bambu-switch` | Pick a profile by number and switch |
| `bambu-switch <name>` | Switch to that profile (quits and reopens Bambu Studio) |
| `bambu-switch init <name>` | Move the current data into a profile and start managing it |
| `bambu-switch add <name>` | Add a profile (copies current settings without the login) |
| `bambu-switch app [name]` | Create a launcher app (all profiles if no name is given) |
| `bambu-switch list` | List profiles and whether each has a saved login |
| `bambu-switch status` | Show the current profile and whether Bambu Studio is running |
| `bambu-switch delete <name>` | Delete a profile (not the one in use) |
| `bambu-switch restore` | Go back to the original layout (a regular folder) |

Options
- `--no-launch`: don't open Bambu Studio after switching
- `--force`: force-quit Bambu Studio if it hasn't quit within 30 seconds

## Things to know

- **Bambu Studio must be closed while switching.** `bambu-switch` asks it to quit and waits. If you have an unsaved project, Bambu Studio asks whether to save it, so answer that dialog. If it hasn't quit within 30 seconds, `bambu-switch` stops rather than force-quitting it.
- You can't run two accounts **at the same time**.
- If Bambu's servers expire a login session, log in again once in that profile.
- If a Bambu Studio update replaces a shared link such as `plugins` with a regular folder, `bambu-switch` only warns you when switching and leaves the data alone.
- Bambu Studio Beta (the `BambuStudioBeta` folder) is not affected.
- Launcher apps remember the absolute path of the script. If you move it, run `bambu-switch app` again.

## Uninstall

```bash
bambu-switch restore          # turn the current profile back into a regular BambuStudio folder
rm ~/.local/bin/bambu-switch
```

The other profile folders (`BambuStudio-*`) and `BambuStudio.shared` (which holds the backups) are left in place. Delete them yourself if you don't need them.

## Credits

The idea comes from these two projects:
- [c0ryd/bamboo-switch](https://github.com/c0ryd/bamboo-switch)
- [shotaroymk/bambu-account-switcher](https://github.com/shotaroymk/bambu-account-switcher)

On top of their approach, this tool adds the shared folder, copying settings without account data, waiting for a clean quit, and launcher apps.

## License

MIT
