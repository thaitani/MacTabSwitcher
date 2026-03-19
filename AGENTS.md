# AGENTS.md

このリポジトリで作業するエージェント向けの共通ルールです。

## Communication

- ユーザーとの会話は必ず日本語で行う。
- 説明は簡潔にしつつ、実施内容・影響範囲・未確認事項を明確に伝える。
- 破壊的な変更や設計判断を伴う変更を行う前には、必要に応じて確認を取る。

## Commits

- コミットメッセージは必ず Conventional Commits を使う。
- 形式は `type(scope): summary` を基本とする。
- `scope` が不要な場合は `type: summary` でもよい。
- 例:
  - `feat: add app switcher window`
  - `fix(permission): disable app sandbox for direct distribution`
  - `docs: add agent instructions`

## Code Changes

- 既存の構成と命名に合わせ、必要以上のリファクタリングは避ける。
- 権限、署名、配布設定の変更時は、実装だけでなく Xcode プロジェクト設定も確認する。
- 変更後は可能な範囲でビルドまたは関連コマンドを実行し、結果を共有する。
