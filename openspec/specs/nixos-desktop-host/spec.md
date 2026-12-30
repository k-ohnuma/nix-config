# nixos-desktop-host Specification

## Purpose

Windowsとデュアルブートしている実機のNixOSを、GNOMEデスクトップ、日本語環境、Nixで管理するデスクトップアプリを含めて、このリポジトリから再現できるホスト `desktop` として定義する。

## Requirements

### Requirement: 実機ホストの公開
flakeは `nixosConfigurations.desktop`（x86_64-linux）を公開しなければならない（SHALL）。このホストのホスト名は `desktop`、ログインユーザーは `user` で、`user` は `wheel` グループに属し、ログインシェルはfishでなければならない（SHALL）。既存の `nixosConfigurations.wsl` も引き続き公開しなければならない（SHALL）。

#### Scenario: NixOSホストの一覧
- **WHEN** flakeの `nixosConfigurations` の属性名を評価する
- **THEN** `desktop` と `wsl` が含まれる

#### Scenario: 実機ホストの評価
- **WHEN** `nixosConfigurations.desktop.config.system.build.toplevel.drvPath` を評価する
- **THEN** エラーなく評価でき、`networking.hostName` が `desktop` で、`users.users.user` が `wheel` グループに属しfishをシェルとする

### Requirement: 実機の起動とハードウェア
実機ホストは、systemd-bootをUEFIで使い、実機で生成した `hardware-configuration.nix` のファイルシステムとハードウェアの設定を適用しなければならない（SHALL）。systemd-bootのインストール先は、Windows用とは別のNixOS用EFIシステムパーティションでなければならない（SHALL）。

#### Scenario: ブートローダー
- **WHEN** 実機ホストの構成を評価する
- **THEN** `boot.loader.systemd-boot.enable` と `boot.loader.efi.canTouchEfiVariables` が `true` である

#### Scenario: ハードウェア設定の適用
- **WHEN** 実機ホストの構成を評価する
- **THEN** `fileSystems."/"` のデバイスと種類が `hardware-configuration.nix` の定義どおり（ext4）であり、`boot.loader.efi.efiSysMountPoint` が同ファイルのEFIシステムパーティションのマウント先と一致する

#### Scenario: 最終構成のESPデバイス
- **WHEN** 既存の設定を引き継いだ後の実機ホストの構成を評価する
- **THEN** `fileSystems.<efiSysMountPoint>.device` が、「NixOS用ESPの特定」で確認したNixOS用ESPと同じパーティションを指す

#### Scenario: NixOS用ESPの特定
- **WHEN** 実機ホストを追加する前に、実機の `lsblk -o PATH,PARTTYPE,PARTUUID,UUID,FSTYPE,MOUNTPOINTS`、`efibootmgr -v`、`ls <ESPのマウント先>/EFI` の出力を照合する
- **THEN** 次の2点が確認されている。確認できない場合は、実機ホストを追加しない
  - `hardware-configuration.nix` が `efiSysMountPoint` にマウントするESPのPARTUUIDが、Windows Boot Managerの起動項目のPARTUUIDと異なる
  - そのESPが `EFI/Microsoft` を含まない

#### Scenario: WSL専用の設定が入らない
- **WHEN** 実機ホストの構成を評価する
- **THEN** NixOS-WSLのオプション自体が存在しない（`options ? wsl` が `false`）

### Requirement: GNOMEデスクトップ環境
実機ホストは、GNOMEデスクトップをGDMでログインして使え、NetworkManagerでネットワークを、PipeWireで音声を扱えなければならない（SHALL）。

#### Scenario: デスクトップ関連サービス
- **WHEN** 実機ホストの構成を評価する
- **THEN** GNOMEデスクトップ、GDM、NetworkManager、PipeWireがいずれも有効である

### Requirement: 日本語の入力と表示
実機ホストは、ibusとmozcで日本語を入力できるよう入力メソッドとエンジンを提供し、Noto CJKとBizin Gothic NFのフォントを使えなければならない（SHALL）。タイムゾーンは `Asia/Tokyo`、システムのロケールは `en_US.UTF-8` でなければならない（SHALL）。キーボード配列は、実機の既存の `/etc/nixos/configuration.nix` の設定を引き継がなければならない（SHALL）。

#### Scenario: 入力メソッド
- **WHEN** 実機ホストの構成を評価する
- **THEN** 入力メソッドが有効で種類がibusであり、ibusのエンジンにmozcが含まれる

#### Scenario: GNOMEの入力ソース
- **WHEN** READMEを読む
- **THEN** GNOMEの設定画面で入力ソースにMozcを追加する手順が書かれている（入力ソースの宣言的な設定は行わない）

#### Scenario: フォント
- **WHEN** 実機ホストの構成を評価する
- **THEN** `fonts.packages` にNoto CJK（Sans）とBizin Gothic NFが含まれる

#### Scenario: 地域設定
- **WHEN** 実機ホストの構成を評価する
- **THEN** `time.timeZone` が `Asia/Tokyo`、`i18n.defaultLocale` が `en_US.UTF-8` である

#### Scenario: キーボード配列の引き継ぎ
- **WHEN** 実機の既存の設定にキーボード配列（`services.xserver.xkb` や `console.keyMap`）の指定がある
- **THEN** 実機ホストの構成に同じ値が設定されている。指定がない場合は追加しない

### Requirement: 既存のマシン固有設定の扱い
既存の `/etc/nixos/configuration.nix` の設定のうち、仕様が値を決めていない起動・ディスク関連の設定（例: `boot.initrd.luks.devices`）は引き継ぎ（SHALL）、`user` 以外の管理者ユーザーは残さなければならない（SHALL）。仕様が値を決めている設定は仕様の値で置き換え、それ以外はユーザーが引き継ぐかを決め、記録する（SHALL）。認証情報の値は、どの設定でも構成と記録に含めてはならない（SHALL NOT）。

#### Scenario: 起動に必要な設定の引き継ぎ
- **WHEN** 既存の `configuration.nix` に起動やディスクの利用に必要な設定がある
- **THEN** 実機ホストの構成に同じ値が設定されている。ただし認証情報の値は含めず、必要なものは実機で設定し直す

#### Scenario: 既存の管理者ユーザーの維持
- **WHEN** 既存の構成で `user` 以外の管理者ユーザーが宣言されている
- **THEN** そのユーザーを `wheel` グループごと実機ホストの構成に残す（削除はこの変更の対象外）

#### Scenario: パスワードの管理方式
- **WHEN** 実機ホストの構成を評価する
- **THEN** `users.mutableUsers` が `true` であり、手動で設定したパスワードが適用後も保たれる

#### Scenario: その他の設定の判断
- **WHEN** 既存の `configuration.nix` に、この仕様が値を決めておらず、起動やディスクの利用にも関わらない設定（Bluetooth、印刷、管理者でないほかのユーザー、仕様のアプリ以外のパッケージなど）がある
- **THEN** 引き継ぐか捨てるかのユーザーの決定が、認証情報の値を含まない形で記録され、引き継ぐものだけが実機ホストに設定されている（認証情報の値は含めない）

### Requirement: デスクトップアプリ
実機ホストは、Firefox、Google Chrome、Brave、Slack、Zoom、KeePassXC、Obsidian、Burp Suite、ZAP、HTTPie Desktopをシステムにインストールしなければならない（SHALL）。

#### Scenario: アプリのインストール
- **WHEN** 実機ホストの構成を評価する
- **THEN** システムのパッケージに、列挙した10個のアプリがすべて含まれる

### Requirement: Docker
実機ホストはDockerをシステムのサービスとして提供し、`user` がsudoなしでDockerを使えなければならない（SHALL）。

#### Scenario: Dockerの利用
- **WHEN** 実機ホストの構成を評価する
- **THEN** Dockerが有効で、`users.users.user` が `docker` グループに属する

### Requirement: 実機ホストのhome-manager構成
実機ホストの `user` には、Linux共通のhome-manager構成と、デスクトップ用プロファイル（ghostty、kitty、wezterm）を適用しなければならない（SHALL）。WSL専用のhome-manager設定を適用してはならない（SHALL NOT）。

#### Scenario: デスクトップ用プロファイル
- **WHEN** 実機ホストの `home-manager.users.user` の構成を評価する
- **THEN** ghostty、kitty、weztermが有効で、ホームディレクトリが `/home/user` である

#### Scenario: WSL専用設定の除外
- **WHEN** 実機ホストの `home-manager.users.user` の構成を評価する
- **THEN** WSL専用のセッション変数 `NIX_CONFIG_PROFILE` が設定されていない

### Requirement: フォント定義の共有
Bizin Gothic NFのフォント定義は、macOSホストと実機ホストで1つの定義を共有しなければならない（SHALL）。macOSホスト `darwinConfigurations.user` は、引き続きBizin Gothic NFを使えなければならない（SHALL）。

#### Scenario: macOSでのフォント
- **WHEN** `darwinConfigurations.user` の構成を評価する
- **THEN** `fonts.packages` にBizin Gothic NF（名前 `bizin-gothic-nf-regular`）が含まれる

### Requirement: 評価と検証の入口
`just check` とCIのNixOSジョブは、実機ホストの評価を含めなければならない（SHALL）。eval testsは、NixOSホストの一覧と実機ホストの主要な設定を検証しなければならない（SHALL）。CIは実機ホストをビルドしない。

#### Scenario: just check
- **WHEN** `just check` を実行する
- **THEN** 実機ホストの評価が含まれ、すべて成功する

#### Scenario: CIのNixOSジョブ
- **WHEN** CIのNixOSジョブ（`just ci-nixos`）を実行する
- **THEN** WSLホストの評価とビルドに加えて実機ホストの評価が行われ、実機ホストはビルドされない

#### Scenario: eval tests
- **WHEN** `just test` を実行する
- **THEN** NixOSホストの一覧と実機ホストの主要な設定（ブートローダー、GNOME、入力メソッド、Docker、NixOS-WSLのオプションがないこと）を検証するテストが成功する

### Requirement: 実機NixOSの手順の文書化
READMEは、実機NixOSを対象として記載し、初回適用の手順（`hardware-configuration.nix` の配置、`sudo nixos-rebuild switch --flake .#desktop`）、GNOMEでMozcを入力ソースに追加する手順、Windowsの起動方法（UEFIのブートメニュー）を説明しなければならない（SHALL）。

#### Scenario: READMEの記載
- **WHEN** READMEを読む
- **THEN** 対象ホストに実機NixOS（`desktop`）があり、初回適用の手順（`switch` 直前のESPのPARTUUIDの再照合を含む）、`just` コマンドでのホスト指定、Mozcの入力ソースの追加手順、Windowsの起動方法が書かれている
