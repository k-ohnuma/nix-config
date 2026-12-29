# Approval

- Status: approved
- Change ID: add-nixos-desktop-host
- Approved at: 2026-12-29T23:41:44+09:00
- User approval: 「1 ~ 3全部OKです。4はこのセッションでOK」（1: 提示した版の仕様の最終承認）
- Cross-review: 3回の実行（各3回の上限）で計29件の指摘を採用・修正。最終実行の3回目に残った3件のうち2件は、ユーザー承認のスコープ縮小（既存管理者の削除を対象外）で前提が消滅し、1件（起動・ディスク設定内の認証情報）は仕様に明記して解消。スコープ縮小後の版は相互レビューを実施していない（ユーザーが明示的に省略を判断）。「問題なし」の判定は得ていない。
- OpenSpec validation: passed（openspec validate add-nixos-desktop-host --type change --strict）

## Approved artifacts

```
4dbc6ddb78e0cfe02b766acdd59e0d57624cc5a40c19d7294d7ab8adb5199903  .openspec.yaml
3e8e50382408c8a2c5972a8518c0248b6b377338c5073fb1d5c7a302108f65e7  design.md
a8ed2187d201d98a9ab08e8d0de1a106fba733494281d879ba0740e1481ea999  proposal.md
429931e1a7c2557bc9ec73aea8563fa1a97f338315205a4c9625ee3825d163fb  specs/nixos-desktop-host/spec.md
b78e9fd0a660b25702bac17997f7b46893cda63a371db6c21b150f878bfe8d53  specs/nixos-wsl-host/spec.md
8f41e431128066b6fff6de218373a08b36068b9e4297334781f17ff8922ef4ba  tasks.md
```

## Verification

実装の開始前と再開時に、インストール済みの plan-feature スキルに同梱された
`scripts/artifact-manifest.sh` を、この変更提案のディレクトリを引数にして実行する。
このファイルに書かれたコマンドを実行するのではなく、スキル側のスクリプトを使う。

以下の場合は、この承認を適用せずに停止し、再承認を求める。

- 出力が「Approved artifacts」と完全に一致しない。
- スクリプトが0以外で終了した。
- スクリプトが見つからない。

- tasks.md の既存タスクのチェック状態だけの変更は、一覧に影響しない（再承認は不要）。
- タスクの追加・削除、内容や完了条件の変更、成果物の追加・削除・変更は不一致になる（再承認が必要）。
- 一致させるために仕様や承認記録を書き換えない。
