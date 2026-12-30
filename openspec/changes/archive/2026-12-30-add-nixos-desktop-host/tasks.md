# Tasks

## 1. 準備

- [x] 1.1 比較基準のdrvPathを確認する。変更前の作業ツリーで次の2つを評価し、design.md の Context に書いた値と一致することを確かめる。一致しない場合は、`flake.lock` の差異などの原因を報告して止まる。
  - `nix eval --raw .#nixosConfigurations.wsl.config.system.build.toplevel.drvPath`
  - `nix eval --raw .#darwinConfigurations.user.system.drvPath`
- [x] 1.2 ユーザーから以下を受け取る。受け取った内容が記録として残っていることを完了条件とする。受け取るまでグループ4に進まない。
  - 実機の `/etc/nixos/hardware-configuration.nix` の全文
  - 既存の `/etc/nixos/configuration.nix` の全文（`system.stateVersion` とキーボード配列を含む）。認証情報の値は伏せ字にしたもの（design.md の D8）
  - 実機の `lsblk -o PATH,PARTTYPE,PARTUUID,UUID,FSTYPE,MOUNTPOINTS`、`sudo efibootmgr -v`、`ls <ESPのマウント先>/EFI` の出力
- [x] 1.3 1.2の内容を確認する。完了条件は次の3つ。
  - 記録とリポジトリのどこにも、認証情報の値が含まれていない。
  - design.md の Risks に書いた方法で、`hardware-configuration.nix` がESPとしてマウントするパーティションを照合した記録がある。照合では、そのPARTUUIDがWindows Boot Managerの起動項目のPARTUUIDと異なり、`EFI/Microsoft` を含まないことを確かめる。確かめられない場合は止まってユーザーに確認する。
  - 既存の `configuration.nix` の設定を、design.md の D8 に従って振り分けた一覧がある。「ユーザーが決める設定」について、ユーザーの決定が記録されている。

## 2. NixOSモジュールの分割とWSLホストの維持（spec: nixos-wsl-host）

- [x] 2.1 `outputs/x86_64-linux/default.nix` を、macOSと同じく `haumea.lib.loadEvalTests` で `./tests` を読み込む形にする。`outputs/x86_64-linux/tests/wsl-core/{expr,expected}.nix` を追加する（design.md の D7 の `wsl-core` の項目。実機向けアプリが含まれないことも含める）。`just test` が成功することを確認する。
- [x] 2.2 design.md の D1 と D2 に従って変更する。
  - `modules/nixos/common/` と `modules/nixos/wsl/` を作る。
  - `modules/nixos/default.nix` と `modules/nixos/wsl.nix` を削除する。
  - `libx/nixosSystem.nix` から `nixos-wsl.nixosModules.default` を外す。
  - `outputs/x86_64-linux/src/wsl.nix` のモジュール一覧を更新する。

  完了条件: `just test` が成功し、WSLのdrvPathが1.1の値と一致する。

## 3. フォント定義の共有（spec: nixos-desktop-host「フォント定義の共有」）

- [x] 3.1 design.md の D6 に従い、Bizin Gothic NFのderivationを `pkgs/bizin-gothic-nf.nix` に移す。`modules/darwin/fonts.nix` は `pkgs.callPackage` で読み込むように変える。`outputs/aarch64-darwin/tests/fonts/` を追加し、`darwinConfigurations.user` の `fonts.packages` に `bizin-gothic-nf-regular` が含まれることを確認する。完了条件: `just test` と `just eval-darwin` が成功し、`darwinConfigurations.user.system.drvPath` が1.1の値と一致する。

## 4. 実機ホストの追加（spec: nixos-desktop-host）

- [x] 4.1 `outputs/x86_64-linux/tests/hosts/` を追加する（期待値 `[ "desktop" "wsl" ]`）。`outputs/x86_64-linux/tests/desktop-core/` も追加する（design.md の D7 に書いた項目）。`just test` が、実機ホストがないために失敗することを確認する。
- [x] 4.2 `hosts/desktop/hardware-configuration.nix` に、1.2で受け取った内容を、意味を変えずに置く。`hosts/desktop/default.nix` を作り、以下を設定する。
  - ハードウェア設定の読み込み
  - `system.stateVersion`（1.2の値）
  - 必要なら `boot.loader.efi.efiSysMountPoint`（ESPのマウント先に合わせる）
  - 1.3で引き継ぐと決めた設定

  完了条件: ファイルが存在し、`nixfmt --check` が成功する。`hardware-configuration.nix` が整形されていない場合は `just fmt` で整形する。その場合、受け取った内容と整形後の内容で `nix-instantiate --parse` の出力が同じであることを確認する。
- [x] 4.3 `modules/nixos/desktop/` の `boot.nix`、`gnome.nix`、`locale.nix`、`fonts.nix`、`apps.nix` と `default.nix` を作る（design.md の D4、D5、D6）。キーボード配列は1.2の値を引き継ぐ。完了条件: 各ファイルが存在し、`nixfmt --check` が成功する。構成値の検証は4.4で行う（実機ホストを公開するまでは評価できないため）。
- [x] 4.4 `home/hosts/desktop/user.nix` と `outputs/x86_64-linux/src/desktop.nix` を作る（design.md の D3）。完了条件:
  - `just test` が成功する（hosts、desktop-core、wsl-core、macOSの既存テスト）。
  - `just eval-nixos desktop` が成功する。
  - `desktop-core` で、以下を確認している。
    - `efiSysMountPoint` が `hardware-configuration.nix` のESPのマウント先と一致する
    - 評価後の `fileSystems.${efiSysMountPoint}.device` が、1.3で照合したNixOS用ESPと同じパーティションを指す
    - `options ? wsl` が `false` である
    - `pkgs.stdenv.hostPlatform.system`、`users.mutableUsers`、`user` のシェル、`fileSystems."/"` のデバイスと種類、home-managerのホームディレクトリ
    - 1.3で引き継いだ起動・ディスク関連の設定がある
  - 既存の構成で `user` 以外の管理者ユーザーが宣言されていた場合は、評価コマンド（`nix eval .#nixosConfigurations.desktop.config.users.users --apply builtins.attrNames` など）で、そのユーザーが `wheel` グループごと構成に残っていることを確認し、結果を記録する。

## 5. チェックと文書

- [x] 5.1 `Justfile` の `check`、`ci-nixos`、`doctor` に実機ホストの評価を追加する（design.md の D7）。`ci-nixos` で実機ホストをビルドしないことも含める。完了条件: `just check` が成功する。`ci-nixos` の定義に、実機ホストの `eval-nixos desktop` があり、`build-nixos desktop` がないことを確認する。
- [x] 5.2 READMEを更新する。
  - 対象ホストと構成の説明に、実機NixOS（`desktop`）と、`modules/nixos/{common,wsl,desktop}`、`hosts/`、`pkgs/` を追加する。
  - 初回適用の手順を書く: `hardware-configuration.nix` の配置、既存の管理者ユーザーを残すこと（削除は対象外）、既存の管理者セッションでの `sudo nixos-rebuild switch --flake .#desktop`、`switch` の直前に実際にマウントされているESPのPARTUUIDを再照合する手順、再起動前の `sudo passwd user` と、別のTTYで `user` としてログインして `sudo -v` を確認する手順（design.md の Risks）。
  - 初回の `switch` と再起動の後に、GNOMEの設定画面で入力ソースにMozcを追加する手順を書く。
  - `just` コマンドでのホスト指定（`just switch-nixos desktop`）を書く。
  - Windowsの起動方法（UEFIのブートメニュー）を書く。

  完了条件: READMEに書いたコマンドとパスが、実際のファイルやJustfileと一致する。

## 6. 統合確認

- [x] 6.1 最終確認として以下を実行し、すべて成功することを確かめる。
  - `just fmt-check`
  - `just test`
  - `just eval-darwin`
  - `just eval-nixos`（wsl）
  - `just eval-nixos desktop`
  - WSLと `darwinConfigurations.user` のdrvPathが1.1の値と一致する
  - `git status` で、想定外のファイルを変更していないことを確認する

## Workflow follow-up

- 実機で、`switch` の直前にESPのPARTUUIDを再照合してから `sudo nixos-rebuild switch --flake .#desktop` を実行し、以下を手動で確認する（ユーザーが行う）。
  - systemd-bootから起動できる
  - GNOMEにログインできる
  - 日本語入力ができる
  - アプリが起動し、Zoomで画面共有ができる
  - ghostty、kitty、weztermが起動し、ウィンドウを操作できる（macOS向けの値によるLinuxでの不都合は記録するだけにし、調整は今回の対象外）
  - `docker run hello-world` が動く
  - UEFIのブートメニューからWindowsを起動できる
- レビュー要件を満たしたら、変更提案をアーカイブする。
