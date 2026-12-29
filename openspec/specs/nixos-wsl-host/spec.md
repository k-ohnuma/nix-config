# nixos-wsl-host Specification

## Purpose

NixOS-WSLホスト `wsl` を、WSL専用の設定をそのホストにだけ適用し、ほかのNixOSホスト（実機デスクトップなど）の設定と分離した構成として定義する。

## Requirements

### Requirement: WSL専用設定の適用
WSLホスト `nixosConfigurations.wsl` は、NixOS-WSLを有効にし、既定ユーザーを `user` としなければならない（SHALL）。

#### Scenario: NixOS-WSLの有効化
- **WHEN** WSLホストの構成を評価する
- **THEN** `wsl.enable` が `true` で、`wsl.defaultUser` が `user` である

### Requirement: WSLホストの基本設定
WSLホストは、ホスト名 `wsl`、`wheel` グループに属しfishをシェルとするユーザー `user`、`system.stateVersion = "26.05"` を持たなければならない（SHALL）。

#### Scenario: 基本設定
- **WHEN** WSLホストの構成を評価する
- **THEN** `networking.hostName` が `wsl`、`users.users.user` が `wheel` に属しfishをシェルとし、`system.stateVersion` が `26.05` である

### Requirement: 実機デスクトップ専用設定の除外
WSLホストには、実機デスクトップ専用の設定（ブートローダー、GNOME、日本語入力、デスクトップアプリ、Docker、Bizin Gothic NFのフォント）を適用してはならない（SHALL NOT）。

#### Scenario: デスクトップ設定が入らない
- **WHEN** WSLホストの構成を評価する
- **THEN** GNOMEデスクトップ、systemd-boot、入力メソッド、Dockerが有効になっておらず、システムのパッケージに実機向けのデスクトップアプリ（Firefox、Google Chrome、Brave、Slack、Zoom、KeePassXC、Obsidian、Burp Suite、ZAP、HTTPie Desktop）が1つも含まれず、`fonts.packages` にBizin Gothic NF（`bizin-gothic-nf-regular`）が含まれない
