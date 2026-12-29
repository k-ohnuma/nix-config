# Design

## Context

目的は proposal.md の「Why」を参照。現状の構成で、この変更に関わる点は以下。

- `libx/nixosSystem.nix` は、すべてのNixOSホストで `nixos-wsl.nixosModules.default` を読み込む。
- `modules/nixos/default.nix` は `libx.scanPaths ./.` で配下のファイルとディレクトリをすべて読み込み、さらに `../base` を読み込む。配下の `wsl.nix` は `wsl.enable = true`、ユーザー、fish、`networking.hostName`、`system.stateVersion = "26.05"` を設定する。
- ホストは `outputs/<system>/src/<host>.nix` に定義し、haumeaで読み込む。各ホストは `nixos-modules` と `home-modules` のパス一覧を `libx.nixosSystem` に渡す。macOSも同じ形（`darwin-modules`）である。
- home-managerは `home/hosts/<platform>/<user>.nix` から `home/platforms/*` と `home/profiles/desktop` を組み合わせる。`home/profiles/desktop`（ghostty、kitty、wezterm）を使っているのは、今はmacOSだけである。
- macOSのデスクトップアプリは `modules/darwin/apps.nix`（Homebrewのcask）、フォントは `modules/darwin/fonts.nix`（Bizin Gothic NFのderivationを直接定義）で管理している。
- eval testsはmacOSにだけある（`outputs/aarch64-darwin/tests/`）。`outputs/x86_64-linux/default.nix` は `evalTests = { }` である。`outputs/default.nix` は、すべてのシステムの `evalTests` が `{ }` であることを確認する（haumeaの `loadEvalTests` は、成功したテストを空にする）。
- 変更前の基準値（比較基準 c6e01ac）:
  - `nixosConfigurations.wsl.config.system.build.toplevel.drvPath` = `/nix/store/5zk4ycs0m0pqzicwdp444ksipjlj7q45-nixos-system-wsl-26.11.20261115.1a08097.drv`
  - `darwinConfigurations.user.system.drvPath` = `/nix/store/lz93d3n8xcbhh18vd0jzg5hq1868b9kh-darwin-system-27.05.01dde22.drv`
  - `darwinConfigurations.ohnuma` は、非公開のvarsがないと評価できない（既存の挙動）。そのため基準値の対象外とする。
  - いずれも `flake.lock` を変えないことが前提である。

## Goals / Non-Goals

**Goals:**

- 「ホストごとにモジュールのパスを並べる」既存の組み立て方のまま、実機ホストを追加する。
- WSLホストとmacOSホストの構成（drvPath）を変えずに、モジュールを分ける。

**Non-Goals:**

- `home/base/home.nix` のセッション変数名（`NIX_DARWIN_HOST` など）の整理。
- `flake.lock` の更新。
- `isWsl` のようなフラグによる条件分岐の導入。

## Decisions

### D1. NixOSモジュールを common / wsl / desktop に分ける（案A）

新しいモジュール構成は以下のとおり。

```
modules/nixos/
  common/default.nix   # imports ../../base。ユーザー(user, wheel, fish)、programs.fish、networking.hostName
  wsl/default.nix      # wsl.enable, wsl.defaultUser, system.stateVersion = "26.05"
  desktop/
    default.nix        # imports libx.scanPaths ./.
    boot.nix           # systemd-boot, efi.canTouchEfiVariables
    gnome.nix          # GDM, GNOME, NetworkManager, PipeWire
    locale.nix         # Asia/Tokyo, en_US.UTF-8, ibus + mozc, キーボード配列（実機の既存設定を引き継ぐ）
    fonts.nix          # Noto CJK Sans/Serif, Bizin Gothic NF
    apps.nix           # デスクトップアプリ10個、virtualisation.docker、user を docker / networkmanager グループに追加
hosts/desktop/
  default.nix          # imports ./hardware-configuration.nix、system.stateVersion（実機の値）、必要なら efiSysMountPoint
  hardware-configuration.nix  # 実機で生成したものをそのまま置く
```

- `modules/nixos/default.nix` は削除する。`modules/nixos/wsl.nix` の内容は、共通部分を `common/` に、WSL専用部分を `wsl/` に移す。
- `scanPaths` はディレクトリも読み込む。そのため、`modules/nixos/default.nix` を残すと3つのモジュールすべてがすべてのホストに入ってしまう。各ホストは必要なディレクトリを明示的に指定する。
- `system.stateVersion` はホストごとに値が違う。WSLは `wsl/` に置き、値 `"26.05"` を維持する。実機は `hosts/desktop/default.nix` に置く。
- 代替案B（`isWsl` フラグで `mkIf` 分岐）は採用しない。WSLの設定と実機の設定が同じファイルに条件付きで混ざるためである。代替案C（実機専用のビルダー関数）も採用しない。home-managerの組み込み部分が重複するためである。

### D2. NixOS-WSLモジュールはWSLホストでだけ読み込む

`libx/nixosSystem.nix` から `nixos-wsl.nixosModules.default` を外す。`outputs/x86_64-linux/src/wsl.nix` で、`nixos-modules` の先頭に `inputs.nixos-wsl.nixosModules.default` を加える。

- NixOS-WSLモジュールは `allowUnfree` のモジュールの後ろに移るので、モジュールの順序は変わる。ただし、オプションの値は変わらない。そのため、WSLのdrvPathは変わらない想定である。一致することは、実装時の検証で確認する。
- 実機ホストではNixOS-WSLのオプション自体が存在しない。実機のテストでは、`options ? wsl` が `false` であることを確認する（`wsl.enable = false` だけでは合格としない）。
- 代替案として、NixOS-WSLモジュールを全ホストで読み込んだまま実機で `wsl.enable = false` にする方法がある。NixOS-WSLのオプションが実機に混ざり、分離の意図に反するので採用しない。

### D3. ホスト定義

- `outputs/x86_64-linux/src/desktop.nix`:
  - `hostName = "desktop"`、`userName = "user"`、`nixConfigRelativePath = "nix/nix-config"`
  - `nixos-modules = [ modules/nixos/common modules/nixos/desktop hosts/desktop ]`
  - `home-modules = [ home/hosts/desktop/user.nix ]`
- `outputs/x86_64-linux/src/wsl.nix`:
  - `nixos-modules = [ nixos-wsl.nixosModules.default modules/nixos/common modules/nixos/wsl ]`
- `home/hosts/desktop/user.nix`:
  - `imports = [ ../../platforms/linux ../../profiles/desktop ]`
  - `home/platforms/wsl` は読み込まない。

### D4. デスクトップアプリはシステム側に置く

アプリは `environment.systemPackages` に入れる。macOSのHomebrew cask一覧（`modules/darwin/apps.nix`）と同じ位置づけ（システムのモジュールで管理するアプリ）にするためである。ターミナル（ghostty、kitty、wezterm）は、今まで通りhome-managerの `home/profiles/desktop` で管理する。

パッケージ名は、固定しているnixpkgsで存在を確認済みである。

| アプリ | パッケージ |
|---|---|
| Firefox | `firefox` |
| Google Chrome | `google-chrome` |
| Brave | `brave` |
| Slack | `slack` |
| Zoom | `programs.zoom-us.enable = true` で入れる（パッケージは `zoom-us`、名前は `zoom`） |
| KeePassXC | `keepassxc` |
| Obsidian | `obsidian` |
| Burp Suite | `burpsuite` |
| ZAP | `zap` |
| HTTPie Desktop | `httpie-desktop` |

- Zoomだけは `environment.systemPackages` ではなく `programs.zoom-us.enable` で入れる。固定しているnixpkgsでは、このモジュールがGNOMEの有効状態に合わせて `gnomeXdgDesktopPortalSupport` を有効にする。パッケージを直接入れるとこれが `false` のままで、GNOME（Wayland）で画面共有が動かない可能性がある。モジュールはパッケージをシステムのパッケージに加えるので、テストでの照合方法（`lib.getName`）は変わらない。
- unfreeのアプリは、`libx/nixosSystem.nix` の既存の `nixpkgs.config.allowUnfree = true` で許可されている。
- Dockerは `virtualisation.docker.enable = true` で提供する。macOSのDocker Desktopの代わりである。

### D5. GNOMEと日本語環境

- GNOME:
  - `services.displayManager.gdm.enable` と `services.desktopManager.gnome.enable` を使う（固定しているnixpkgsでオプションの存在を確認済み）。
  - `networking.networkmanager.enable` を有効にする。
  - `services.pipewire.enable` を、`alsa.enable` と `pulse.enable` を付けて有効にする。
  - `services.pulseaudio.enable = false` にする。
- 入力メソッド: `i18n.inputMethod = { enable = true; type = "ibus"; ibus.engines = [ pkgs.ibus-engines.mozc ]; }`。
- 地域設定: `time.timeZone = "Asia/Tokyo"`、`i18n.defaultLocale = "en_US.UTF-8"`。
- キーボード配列: 実機の既存の `/etc/nixos/configuration.nix` にある `services.xserver.xkb.*` と `console.keyMap` の値を、そのまま `locale.nix` に移す。指定がなければ追加しない。
- GNOMEの入力ソースにMozcを追加するのは、GNOMEの設定画面での手動操作とし、READMEに手順を書く。dconfでの宣言的な設定は、ユーザーごとの好みに関わるので行わない。

### D6. Bizin Gothic NFの定義を共有する

`modules/darwin/fonts.nix` のderivationを `pkgs/bizin-gothic-nf.nix`（`{ stdenvNoCC, fetchzip }:` を引数に取る関数）に移す。macOSと実機の両方から `pkgs.callPackage (libx.relativeToRoot "pkgs/bizin-gothic-nf.nix") { }` で使う。

- derivationの中身（pname、version、src、hash、installPhase）は一字一句変えない。そうすれば、macOSのdrvPathは変わらない。
- WSLには入れない（WSLのdrvPathを変えないため）。
- macOSのeval testsに `fonts` を追加し、`darwinConfigurations.user` の `fonts.packages` に `bizin-gothic-nf-regular` が含まれることを確認する。
- 代替案として `modules/base` に入れる方法がある。WSLにもフォントが入って構成が変わるので採用しない。

### D7. eval testsとチェック

- `outputs/x86_64-linux/default.nix` を、macOSと同じ形にする。`haumea.lib.loadEvalTests { src = ./tests; inputs = args // { inherit outputs; }; }` を返す。
- `outputs/x86_64-linux/tests/` には、`expr.nix` と `expected.nix` の組で以下のテストを置く。
  - `hosts`: `builtins.attrNames outputs.nixosConfigurations` が `[ "desktop" "wsl" ]` である。
  - `desktop-core`: 実機ホストの以下の値を、1つのattrsetとして期待値と比較する。
    - `networking.hostName`、`pkgs.stdenv.hostPlatform.system`（`x86_64-linux`。`nixpkgs.hostPlatform` は `hardware-configuration.nix` によっては未定義で評価エラーになるため参照しない）
    - `users.mutableUsers` が `true`
    - systemd-bootと `canTouchEfiVariables`
    - `fileSystems."/"` の `device` と `fsType`（`ext4`）。期待値は受け取った `hardware-configuration.nix` から決める
    - `fileSystems.${efiSysMountPoint}.device` が、1.3で照合したNixOS用ESPと同じパーティションを指すこと
    - GNOMEとGDM
    - NetworkManagerとPipeWire
    - 入力メソッドの種類と、mozcが含まれること
    - タイムゾーンとロケール
    - Docker
    - `user` のグループ（wheel、docker、networkmanager と、1.3で残すと決めたグループ）とシェル（fish）
    - NixOS-WSLのオプションがないこと（`options ? wsl` が `false`）
    - アプリ10個がシステムのパッケージに含まれること（`lib.getName` で照合する。`pname` を持たないパッケージがあるため、`p.pname` を直接参照しない。Zoomの名前は `zoom`）
    - フォント（Noto CJK Sans、Bizin）
    - home-managerのghostty、kitty、weztermが有効で、`home.homeDirectory` が `/home/user` で、`NIX_CONFIG_PROFILE` がないこと
  - `wsl-core`: WSLホストの以下を確認する。
    - `wsl.enable` と `wsl.defaultUser`
    - デスクトップ設定（GNOME、systemd-boot、入力メソッド、Docker）が無効であること
    - 実機向けのアプリ10個の名前（`lib.getName`）が、システムのパッケージに1つも含まれないこと
    - ホスト名、`user` のグループとシェル、`system.stateVersion`（`26.05`）
    - `fonts.packages` に `bizin-gothic-nf-regular` が含まれないこと
- drvPathの一致（WSLとmacOSの `user`）は、今回の変更の完了条件である。仕様の要件やeval testsにはせず、実装時の検証コマンドで確認する（tasks.md の 2.2、3.1、6.1）。比較基準の値を固定すると、`flake.lock` を更新するたびに壊れるためである。
- `Justfile`:
  - `check` に `just eval-nixos desktop` を追加する。
  - `ci-nixos` に `just eval-nixos desktop` を追加する（ビルドはWSLのみ）。
  - `doctor` にも実機ホストの評価を追加する。
- CIの定義（`.github/workflows/ci.yaml`）は `just ci-nixos` を呼ぶだけなので、変更しない。ジョブ名の `NixOS-WSL` も変えない（ブランチ保護の必須チェック名に使われている可能性があるため）。

### D8. 既存の configuration.nix の扱い

実機の既存の `/etc/nixos/configuration.nix` の全文を受け取り、1項目ずつ、次の順に振り分ける。認証情報（`hashedPassword`、`initialPassword`、`password`、`hashedPasswordFile` の中身、Wi-Fiのパスワード、トークンなど）は、ユーザーが伏せ字にしてから渡す。記録には項目名と振り分けの結果だけを残し、値は記録せず、リポジトリにも置かない。認証情報はどの分類でも引き継ぎの対象にしない（伏せ字の値も、元の値も、構成に書かない）。必要なものは実機で設定し直す。ユーザーのパスワードは `users.mutableUsers = true` のもとで `passwd` で、Wi-FiはGNOMEの設定画面（NetworkManager）で設定する。最初に当てはまった分類を使う。振り分けの結果は、実装の報告に記録する。

1. 置き換える設定: この仕様が値を決めている、次に列挙した個別のオプションだけ。仕様どおりのモジュールで置き換え、既存の値は使わない。ここに列挙していないオプションは、同じ名前空間にあっても1に入れない。
   - `boot.loader.systemd-boot.enable`、`boot.loader.efi.canTouchEfiVariables`、`boot.loader.efi.efiSysMountPoint`（値は `hardware-configuration.nix` のESPに合わせる）
   - `services.xserver.enable`（このリポジトリでは設定しない。既存の `true` は削除する。キーボード配列はX serverを有効にしなくても反映される）、`services.displayManager.gdm.enable`、`services.desktopManager.gnome.enable`（旧名の `services.xserver.displayManager.gdm.enable`、`services.xserver.desktopManager.gnome.enable` を含む）
   - `networking.hostName`、`networking.networkmanager.enable`
   - `services.pipewire.enable`、`services.pipewire.alsa.enable`、`services.pipewire.pulse.enable`、`services.pulseaudio.enable`
   - `time.timeZone`、`i18n.defaultLocale`、`i18n.inputMethod.*`
   - `users.users.user` の `isNormalUser`、`shell`、`extraGroups` のうち仕様が必要とするもの（wheel、docker、networkmanager）。既存の `extraGroups` にあるそれ以外のグループ（`dialout` など）は3に回す
   - `nixpkgs.config.allowUnfree`、`virtualisation.docker.enable`
   - `users.mutableUsers`（`true` に固定する。既定値だが、意図を残すためにモジュールで明示する。既存の `false` は使わない）
   - `environment.systemPackages`、`programs.firefox.enable`、`programs.zoom-us.enable` のうち、仕様のアプリ10個に当たるもの
   - `system.stateVersion`: 既存の値を `hosts/desktop/default.nix` に移す
   - キーボード配列（`services.xserver.xkb.*`、`console.keyMap`）: 既存の値を `locale.nix` に移す
2. 引き継ぐ設定: 1以外で、起動やディスクの利用に関わる設定。`hosts/desktop/default.nix` にそのまま引き継ぐ。
   - 1に入らない `boot.loader.*`（`boot.loader.systemd-boot.xbootldrMountPoint` など）
   - `boot.initrd.*`（`boot.initrd.luks.devices` を含む）
   - `boot.kernel*`
   - `fileSystems.*`、`swapDevices`
   - `hardware.cpu.*`、`hardware.enableRedistributableFirmware`

   ただし、2の設定が1の設定と競合する場合（例: GRUBの有効化）は、引き継がずに止まり、ユーザーに確認する。
3. ユーザーが決める設定: 1と2のどちらにも当たらない設定。ただし、`user` 以外の管理者ユーザー（`wheel` に属するユーザー）は、ユーザーの判断を待たずに必ず残す。削除はこの変更の対象外とする。例えば、Bluetooth、印刷、`i18n.extraLocaleSettings`、管理者でないほかのユーザー、`users.users.user` のうち1に入らず認証情報でもないもの（`description` など）、仕様のアプリ以外の `environment.systemPackages`。一覧にしてユーザーに提示し、引き継ぐかどうかの決定を受ける。引き継ぐものは `hosts/desktop/default.nix` に置く。

## Risks / Trade-offs

- [実機の `hardware-configuration.nix` がないと、実機ホストを評価できず、CIも失敗する] → 実装タスクの最初に、ユーザーからファイルの内容と既存の `configuration.nix` の全文を受け取る。受け取るまでは、実機ホストの追加に進まない。ファイルの内容は変えずに置く。`nixfmt` による整形だけは認め、整形の前後で `nix-instantiate --parse` の出力が同じであることを確認する。
- [ハードウェア設定のESPのマウント先が `/boot` 以外（例: `/boot/efi`）の場合、systemd-bootのインストール先がずれる] → `hosts/desktop/default.nix` で `boot.loader.efi.efiSysMountPoint` をその値に合わせる。テストで一致を確認する。
- [ESPが2つあるので、Windows用のESPにsystemd-bootを書き込むおそれがある] → ESPはどちらも同じパーティション種別なので、マウント先だけではどちらがWindows用か分からない。そのため、実装の前に次の3つを受け取って照合する。
  - `lsblk -o PATH,PARTTYPE,PARTUUID,UUID,FSTYPE,MOUNTPOINTS`: `hardware-configuration.nix` の `/dev/disk/by-uuid/...` に対応するパーティションを特定する。
  - `sudo efibootmgr -v`: Windows Boot Managerの起動項目のPARTUUIDから、Windows用ESPを特定する。
  - `ls <ESPのマウント先>/EFI`: `Microsoft` ディレクトリがないことを確認する。

  NixOS用のESPが、Windows用と異なるPARTUUIDを持ち、`EFI/Microsoft` を含まないことを確かめる。確かめられない場合、またはWindows用を指している場合は、実装を止めてユーザーに確認する。
- [初回適用後に `user` のパスワードがなく、GDMへのログインや `sudo` ができなくなる] → `users.mutableUsers = true` なので、既存のパスワードは保たれる。既存ユーザー名が `user` でない場合に備えて、READMEに次の順序を書く。
  1. 既存の構成で宣言されている `user` 以外の管理者ユーザーは、`wheel` グループごと構成に残す（D8）。NixOSは、以前に宣言されていて新しい構成にないユーザーを `switch` で削除するため、残さないと手順3の `sudo` が使えなくなる。削除はこの変更の対象外とし、必要ならユーザーが別の作業で行う。
  2. 初回の `switch` は、既存の管理者ユーザーのセッションで実行する。直前に `findmnt --mountpoint <ESPのマウント先> -o SOURCE,TARGET` と `lsblk -o PATH,PARTUUID` で、実際にマウントされているESPのPARTUUIDが1.3で照合したNixOS用ESPと同じであることを確かめる。違う場合は適用しない。
  3. 再起動の前に、`sudo passwd user` で `user` のパスワードを設定する（`user` が既存のユーザーならそのまま）。
  4. 別のTTY（または `su - user`）で `user` としてログインし、`sudo -v` が通ることを確かめてから再起動する。
- [Windowsが別のEFIパーティションにあるので、systemd-bootのメニューに出ない] → 対象外として合意済み。READMEに、UEFIのブートメニューで選ぶことを書く。
- [実機での起動やGNOME・アプリの動作は、macOSやCIでは確認できない] → eval testsで構成値を確認する。実機での `switch` と動作確認は、ユーザーによる手動の確認項目とする。
- [モジュールの移動でWSLの評価結果が変わる] → 比較基準のdrvPathとの一致を、実装時の完了条件にする。一致しない場合は差分の原因を調べ、意図しない変更なら直す。避けられない場合はユーザーに判断を求める。

## Migration Plan

1. 実機で次のものを確認し、提供してもらう（実装の前提）。
   - `/etc/nixos/hardware-configuration.nix` の内容
   - 既存の `configuration.nix` の全文（認証情報の値は伏せ字にする。D8）
   - `lsblk`、`efibootmgr -v`、`ls <ESP>/EFI` の出力
2. 実機でこのリポジトリをcloneし、Risksの初回適用の手順に従って `sudo nixos-rebuild switch --flake .#desktop` を実行する（READMEの手順）。
3. 再起動してGNOMEにログインし、設定画面で入力ソースにMozcを追加する（READMEの手順）。
4. 戻すとき: systemd-bootのメニューから以前の世代を選んで起動する。または `sudo nixos-rebuild switch --rollback` を実行する。
