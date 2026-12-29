# Proposal

## Why

このリポジトリのNixOS構成はNixOS-WSL専用で、NixOS-WSLモジュールと `wsl.enable = true` がすべてのNixOSホストに常に読み込まれる。Windowsとデュアルブートしている実機のNixOS（GNOME）を同じリポジトリと共通設定（fish、nvim、gitなど）で再現できるよう、実機用のホストを追加する。WSLではデスクトップアプリをWindows側でインストールするが、実機ではNixで管理できるため、その差分も扱う。

## What Changes

- 新しいNixOSホスト `nixosConfigurations.desktop`（x86_64-linux、ユーザー `user`）を追加する。`sudo nixos-rebuild switch --flake .#desktop` で適用できる。
- 実機ホストは、systemd-boot（UEFI）、GNOME（GDM）、NetworkManager、PipeWire、日本語入力（ibus-mozc）、日本語フォント（Noto CJK、Bizin Gothic NF）、Docker（サービス）を有効にする。
- 実機ホストに、デスクトップアプリ（Firefox、Google Chrome、Brave、Slack、Zoom、KeePassXC、Obsidian、Burp Suite、ZAP、HTTPie Desktop）をインストールする。
- 実機ホストのhome-managerに、Linux共通設定とデスクトップ用プロファイル（ghostty、kitty、wezterm）を適用する。
- NixOSのモジュールを「共通」「WSL専用」「実機デスクトップ専用」に分け、NixOS-WSLモジュールはWSLホストでだけ読み込む。既存の `.#wsl` の構成は変えない。
- Bizin Gothic NFのフォント定義をmacOSと実機で共有する。macOSの構成は変えない。
- 実機で生成した `hardware-configuration.nix` をリポジトリに置く。
- `just check` とCIで実機ホストを評価する（ビルドはしない）。READMEに実機NixOSの手順を追記する。

### スコープ外

- systemd-bootのメニューへのWindows項目の追加（Windowsは起動時にUEFIのブートメニューで選ぶ）
- NVIDIAなどの専用GPUドライバーの設定（実機に専用GPUはない）
- ChatGPTデスクトップアプリ（Linux版の公式アプリがない）と、macOS専用ツール（Raycast、Rectangle、AltTab、Hidden Bar、Karabiner-Elements）の代わりになるアプリ
- ディスクのパーティション分割、NixOSのインストール作業
- WSLホストとmacOSホストの機能変更
- 実機ホストのCIでのビルド
- 既存の管理者ユーザー（`user` 以外）の削除（あれば残す）
- 端末（ghostty、kitty、wezterm）の設定のLinux向けの調整（今回は実機での動作を確認するだけ）

## Capabilities

### New Capabilities

- `nixos-desktop-host`: デュアルブートしている実機のNixOSデスクトップホスト（`desktop`）の構成。起動、デスクトップ環境、日本語環境、アプリ、home-manager、評価・検証の入口を扱う。
- `nixos-wsl-host`: NixOS-WSLホスト（`wsl`）の構成。WSL専用の設定がWSLホストにだけ適用され、ほかのNixOSホストと分離されていることを扱う。

### Modified Capabilities

なし（既存のメイン仕様はない）

## Impact

- `libx/nixosSystem.nix`: NixOS-WSLモジュールを常に読み込まないように変更する
- `modules/nixos/`: `common/`、`wsl/`、`desktop/` に分ける。`modules/nixos/default.nix` と `modules/nixos/wsl.nix` を移動・削除する
- `outputs/x86_64-linux/`: `src/desktop.nix` を追加し、`src/wsl.nix` のモジュール一覧を更新する。eval testsを追加する
- `hosts/desktop/`: 実機の `hardware-configuration.nix` とホスト固有の値を置く（新規）
- `home/hosts/desktop/user.nix`: 新規
- `modules/darwin/fonts.nix`: フォント定義を共有の定義に置き換える（構成の結果は変わらない）。`outputs/aarch64-darwin/tests/` にフォントのテストを追加する
- `Justfile`、`README.md`（CIの定義 `.github/workflows/ci.yaml` は `just ci-nixos` 経由で実機ホストを評価するので、ファイル自体は変更しない）
- `pkgs/bizin-gothic-nf.nix`: 共有のフォント定義（新規）
- 実機の初回適用に必要なもの: ユーザーが実機の `/etc/nixos/hardware-configuration.nix`、既存の `/etc/nixos/configuration.nix` の全文（認証情報の値は伏せ字にしたもの）、`lsblk -o PATH,PARTTYPE,PARTUUID,UUID,FSTYPE,MOUNTPOINTS`・`sudo efibootmgr -v`・`ls <ESPのマウント先>/EFI` の出力（NixOS用ESPの特定）を提供すること。既存の設定のうち、この仕様が値を決めているものは置き換え、起動やディスクの利用に関わるものは引き継ぎ、それ以外はユーザーが引き継ぐかを決める
