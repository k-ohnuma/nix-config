# nix-config

k-ohnuma's Nix configuration for macOS, NixOS-WSL, and a native (dual-boot) NixOS desktop.

## Supported Targets

- macOS via `nix-darwin`
- NixOS-WSL via `nixosConfigurations.wsl`
- Native NixOS desktop (dual-boot with Windows, GNOME) via `nixosConfigurations.desktop`

## Structure

- `flake.nix`: flake inputs and output entry point
- `outputs/`: platform-specific flake outputs
- `modules/base/`: shared system-level Nix settings
- `modules/darwin/`: nix-darwin system configuration
- `modules/nixos/common/`: NixOS system configuration shared by all NixOS hosts
- `modules/nixos/wsl/`: NixOS-WSL-specific system configuration
- `modules/nixos/desktop/`: native NixOS desktop configuration (systemd-boot, GNOME, Japanese input, fonts, apps, Docker)
- `hosts/desktop/`: machine-specific files for the native NixOS desktop (`hardware-configuration.nix`, settings carried over from the installer)
- `pkgs/`: local package definitions shared across platforms (e.g. Bizin Gothic NF)
- `home/base/`: shared Home Manager configuration
- `home/platforms/darwin/`: macOS-specific Home Manager configuration
- `home/platforms/linux/`: Linux-specific Home Manager configuration
- `home/platforms/wsl/`: WSL-specific Home Manager configuration
- `home/profiles/desktop/`: desktop app configuration used on graphical systems
- `windows/`: files intended to be placed on the Windows side manually
- `Justfile`: operational commands

## Initial Setup

### macOS

Install Nix:

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Clone this repository:

```bash
git clone https://github.com/k-ohnuma/nix-config ~/nix/nix-config
```

Apply the nix-darwin configuration:

```bash
cd ~/nix/nix-config
sudo nix run nix-darwin#darwin-rebuild -- switch --flake .#user
```

After the first switch, use:

```bash
just switch-darwin
```

### NixOS-WSL

This repository targets NixOS-WSL, not Ubuntu WSL with standalone Home Manager.

Clone this repository:

```bash
git clone https://github.com/k-ohnuma/nix-config ~/nix/nix-config
```

Apply the NixOS-WSL configuration:

```bash
cd ~/nix/nix-config
sudo nixos-rebuild switch --flake .#wsl
```

After the first switch, use:

```bash
just switch-nixos
```

### Native NixOS desktop (dual boot)

The `desktop` host is a native NixOS install on the same disk as Windows. NixOS and Windows use separate EFI system partitions (ESPs). systemd-boot is installed on the NixOS ESP only, so Windows does not appear in the systemd-boot menu: choose Windows from the UEFI firmware boot menu instead.

The host does not include the NixOS-WSL module.

1. Install NixOS from the USB installer as usual (GNOME, systemd-boot, UEFI).
2. Clone this repository (or use your existing working tree):

   ```bash
   git clone https://github.com/k-ohnuma/nix-config ~/nix/nix-config
   ```

3. `hosts/desktop/hardware-configuration.nix` holds the current machine's generated file. After reinstalling NixOS (or on a different machine), replace it in the working tree with the new `/etc/nixos/hardware-configuration.nix` (formatting with `nixfmt` is fine; do not change its meaning), update the ESP PARTUUIDs recorded in `hosts/desktop/default.nix`, and update the disk UUIDs expected by `outputs/x86_64-linux/tests/desktop-core/expected.nix`. Carry over any machine-specific settings from `/etc/nixos/configuration.nix` that this repository does not define into `hosts/desktop/default.nix`, including `system.stateVersion`. Never put passwords, password hashes, Wi-Fi keys, or tokens in this repository; set them on the machine instead.
4. Keep any existing administrator user other than `user` declared in the configuration. NixOS removes previously declared users that disappear from the configuration, and you need that account's `sudo` until `user` works. Removing it is out of scope here.
5. Right before the first switch, confirm that the ESP actually mounted at `/boot` is the NixOS ESP recorded in `hosts/desktop/default.nix`, not the Windows one. All of the following must hold; if any of them does not hold or cannot be confirmed, do not switch:
   - the PARTUUID of the partition mounted at `/boot` is the NixOS ESP PARTUUID recorded in `hosts/desktop/default.nix`;
   - it is not the partition of the `Windows Boot Manager` entry;
   - `/boot/EFI` does not contain `Microsoft`.

   ```bash
   findmnt --mountpoint /boot -o SOURCE,TARGET
   lsblk -o PATH,PARTUUID
   nix-shell -p efibootmgr --run 'sudo "$(command -v efibootmgr)" -v'
   sudo ls /boot/EFI
   ```

6. From the existing administrator's session, apply the configuration:

   ```bash
   cd ~/nix/nix-config
   sudo nixos-rebuild switch --flake .#desktop
   ```

7. Before rebooting, make sure `user` can log in and use `sudo`. If `user` is a new account, set its password with `sudo passwd user` first. Then log in as `user` on another TTY (or `su - user`) and run `sudo -v`. Reboot only after this works.
8. After rebooting and logging in to GNOME, open Settings > Keyboard > Input Sources and add `Japanese (Mozc)`. The input method engine is installed by this configuration, but the GNOME input source is added by hand.

After the first switch, use:

```bash
just switch-nixos desktop
```

To roll back, choose an older generation from the systemd-boot menu or run `sudo nixos-rebuild switch --rollback`.

## Variables

Machine/user-specific variables are provided by the `vars` input.

Default:

```nix
vars.url = "path:./vars";
```

For local private values, override the input:

```bash
just switch-darwin user ../nix-config-vars
just switch-nixos wsl ../nix-config-vars
```

Equivalent raw commands:

```bash
sudo nix run nix-darwin#darwin-rebuild -- switch --flake .#user --override-input vars path:../nix-config-vars
sudo nixos-rebuild switch --flake .#wsl --override-input vars path:../nix-config-vars
```

Related repository:

- https://github.com/k-ohnuma/nix-config-vars

## Just Commands

General:

- `just fmt`: format Nix files
- `just fmt-check`: check Nix formatting without modifying files
- `just test`: run eval tests
- `just check`: run `fmt-check`, `test`, `eval-darwin`, and `eval-nixos`
- `just push`: run `check`, then push the current branch
- `just update`: update all flake inputs
- `just update-input <input>`: update a specific flake input
- `just gc`: run Nix garbage collection
- `just doctor`: print basic tool paths and evaluate configured targets

macOS:

- `just eval-darwin [host]`
- `just build-darwin [host] [vars-path]`
- `just switch-darwin [host] [vars-path]`

NixOS (WSL and native desktop):

- `just eval-nixos [host]`
- `just build-nixos [host] [vars-path]`
- `just switch-nixos [host] [vars-path]`

Defaults:

- darwin host: `user`
- NixOS host: `wsl` (use `desktop` for the native NixOS desktop, e.g. `just switch-nixos desktop`)

## Windows and WezTerm

When using WSL on Windows, WezTerm runs as a Windows application.

The Windows-side WezTerm config should be a small loader that reads this repository through the WSL filesystem. The file intended for the Windows side is:

```text
windows/wezterm/wezterm.lua
```

Place it manually at one of the Windows WezTerm config locations, for example:

```text
%APPDATA%\wezterm\wezterm.lua
```

The loader points at the repository in WSL:

```lua
package.path = "\\\\wsl.localhost\\NixOS\\home\\user\\nix\\nix-config\\wezterm\\?.lua;" .. package.path

return require("windows")
```

The actual shared WezTerm configuration lives in:

```text
wezterm/common.lua
wezterm/windows.lua
wezterm/darwin.lua
```

Note: Windows-side WezTerm did not reliably follow the WSL-side Home Manager symlink, so the loader points to the repository path directly.

## Windows Key Remap

`Win+U` conflicts with Windows system shortcuts. The WezTerm binding uses:

```lua
SUPER|ALT+U
```

PowerToys is used on Windows to remap:

```text
Win+U -> Win+Alt+U
```

This keeps the user-facing shortcut as `Win+U` while avoiding the native Windows conflict.

## CI

GitHub Actions runs:

- `ci-nixos` on `ubuntu-latest`
- `ci-darwin` on `macos-latest`

The Ubuntu runner is only the CI execution environment. `ci-nixos` evaluates and builds `nixosConfigurations.wsl`, and evaluates (but does not build) `nixosConfigurations.desktop`.
