HyperSwitch代替アプリ開発 Plan

目的

macOS向けに、HyperSwitch風のウィンドウ／アプリ切替ユーティリティを開発する。まずは実用最小限のMVPを作り、段階的に高度な機能へ拡張する。

⸻

ゴール

MVP
	•	常駐アプリとして起動する
	•	Option + Tab でオーバーレイを表示する
	•	開いている候補を一覧表示する
	•	Tab / Shift+Tab で候補を移動する
	•	キーを離す、または Enter で選択中アプリを前面化する

将来的な拡張
	•	ウィンドウ単位の厳密なフォーカス
	•	サムネイル表示
	•	最小化ウィンドウの復帰
	•	Spaces / フルスクリーン対応の改善
	•	タブ化ウィンドウの扱い改善

⸻

技術方針
	•	言語: Swift
	•	UI基盤: AppKit 主体
	•	必要に応じて SwiftUI を部分利用
	•	パッケージ管理: Swift Package Manager
	•	配布想定: まずは notarized direct distribution を想定

AppKitを主に使う理由
	•	常駐アプリとの相性が良い
	•	透明オーバーレイウィンドウの制御がしやすい
	•	グローバルショートカットや Event Tap と親和性が高い
	•	Accessibility やウィンドウ制御周りが扱いやすい

⸻

MVPスコープ

含める機能
	1.	LSUIElement による常駐化
	2.	Option + Tab 検知
	3.	CGWindowListCopyWindowInfo による候補取得
	4.	オーバーレイUI表示
	5.	候補選択移動
	6.	NSRunningApplication.activate による前面化

含めない機能
	•	サムネイル表示
	•	ScreenCaptureKit 連携
	•	最小化ウィンドウの復帰
	•	特定ウィンドウ単位の厳密フォーカス
	•	Spaces 完全対応

⸻

アーキテクチャ

4レイヤー構成で進める。

1. App / Lifecycle
	•	アプリ起動
	•	権限確認
	•	各サービス初期化

2. Domain
	•	切替候補モデル
	•	選択状態
	•	フィルタルール
	•	ユースケース

3. Infrastructure
	•	Window 列挙
	•	Event Tap
	•	Accessibility
	•	Frontmost app activation
	•	将来的に ScreenCaptureKit

4. Presentation
	•	オーバーレイウィンドウ
	•	候補一覧UI
	•	選択状態の反映

⸻

想定ディレクトリ構成

HyperSwitchClone/
├─ App/
│  ├─ HyperSwitchApp.swift
│  ├─ AppDelegate.swift
│  ├─ MenuBarController.swift
│  └─ AppEnvironment.swift
│
├─ Domain/
│  ├─ Model/
│  │  ├─ WindowCandidate.swift
│  │  ├─ AppCandidate.swift
│  │  └─ SwitcherState.swift
│  ├─ UseCase/
│  │  ├─ LoadSwitchCandidatesUseCase.swift
│  │  ├─ MoveSelectionUseCase.swift
│  │  └─ ActivateSelectionUseCase.swift
│  └─ Filter/
│     └─ WindowFilter.swift
│
├─ Infrastructure/
│  ├─ Window/
│  │  ├─ CGWindowEnumerator.swift
│  │  ├─ RunningApplicationResolver.swift
│  │  └─ FrontmostApplicationActivator.swift
│  ├─ Input/
│  │  ├─ EventTapService.swift
│  │  └─ ShortcutStateMachine.swift
│  ├─ Permissions/
│  │  ├─ AccessibilityPermissionService.swift
│  │  └─ ScreenRecordingPermissionService.swift
│  ├─ AX/
│  │  └─ AXWindowFocusService.swift
│  └─ Capture/
│     └─ WindowThumbnailService.swift
│
├─ Presentation/
│  ├─ Switcher/
│  │  ├─ SwitcherWindowController.swift
│  │  ├─ SwitcherViewController.swift
│  │  ├─ SwitcherCollectionViewItem.swift
│  │  └─ SwitcherViewModel.swift
│  └─ Shared/
│     └─ BlurBackgroundView.swift
│
├─ Resources/
│  ├─ Assets.xcassets
│  └─ Info.plist
│
└─ Supporting/
   ├─ Constants.swift
   └─ Logger.swift


⸻

主要モデル

WindowCandidate
	•	windowID
	•	ownerPID
	•	appName
	•	windowTitle
	•	bounds
	•	layer
	•	isOnScreen
	•	icon

SwitcherState
	•	candidates
	•	selectedIndex
	•	isVisible

⸻

主要コンポーネント

CGWindowEnumerator

役割:
	•	CGWindowListCopyWindowInfo から候補取得
	•	辞書をモデルへ変換
	•	ノイズを除外

初期フィルタ例:
	•	自アプリを除外
	•	layer 0 を優先
	•	極小ウィンドウを除外
	•	owner name がないものを除外
	•	画面上にないものを優先度低下または除外

EventTapService

役割:
	•	グローバルショートカット検知
	•	Option + Tab 開始
	•	Tab / Shift+Tab / Enter / Esc / modifier key up の監視

ShortcutStateMachine

状態例:
	•	Idle
	•	Switching

イベント例:
	•	Option+Tab down → Switching
	•	Tab → next
	•	Shift+Tab → previous
	•	Enter → commit
	•	Esc → cancel
	•	Option up → commit

SwitcherWindowController

役割:
	•	オーバーレイウィンドウの表示・非表示
	•	透明背景、中央表示
	•	最前面化

SwitcherViewModel

役割:
	•	一覧表示用の状態保持
	•	選択位置の移動
	•	表示状態の更新

FrontmostApplicationActivator

役割:
	•	選択されたアプリを前面化
	•	MVPでは app 単位で完結させる

⸻

処理フロー

1. App起動
2. 権限確認
3. EventTap開始

4. Option+Tab
   -> window列挙
   -> filter
   -> candidates作成
   -> switcher表示

5. Tab / Shift+Tab
   -> selectedIndex更新
   -> UI更新

6. Optionを離す or Enter
   -> selected candidate取得
   -> PIDのappをactivate
   -> switcher閉じる


⸻

権限方針

Accessibility

用途:
	•	将来的なウィンドウ単位フォーカス
	•	他アプリUIの操作

MVPでの扱い:
	•	起動時に確認
	•	未許可でも一覧表示や app 前面化中心でまず動かす
	•	必要に応じて案内UIを用意する

Screen Recording

用途:
	•	ウィンドウサムネイル表示

MVPでの扱い:
	•	まだ未使用
	•	将来拡張用の責務分離のみしておく

⸻

UI方針

初期UI
	•	画面中央の半透明オーバーレイ
	•	横並びのカード一覧
	•	各カードに以下を表示
	•	アプリアイコン
	•	ウィンドウタイトル
	•	アプリ名
	•	選択中カードを強調表示

キー操作
	•	Option + Tab: 次へ
	•	Option + Shift + Tab: 前へ
	•	Enter: 確定
	•	Esc: キャンセル
	•	Option key up: 確定

⸻

開発ステップ

Phase 1: 土台
	1.	LSUIElement の常駐アプリ化
	2.	AppDelegate / Lifecycle 構築
	3.	Menu bar or hidden utility app の土台作成

Phase 2: 入力
	4.	EventTapService 実装
	5.	ShortcutStateMachine 実装
	6.	Option + Tab でイベントを拾えるようにする

Phase 3: 候補取得
	7.	CGWindowEnumerator 実装
	8.	フィルタ設計
	9.	候補モデルへのマッピング

Phase 4: 表示
	10.	SwitcherWindowController 実装
	11.	SwitcherViewModel 実装
	12.	一覧UI表示

Phase 5: 切替
	13.	FrontmostApplicationActivator 実装
	14.	commit / cancel フロー実装
	15.	一連のMVP動作確認

Phase 6: 改善
	16.	フィルタ精度改善
	17.	候補並び順の改善
	18.	UI洗練
	19.	Accessibility 連携準備

Phase 7: 将来拡張
	20.	AXWindowFocusService 実装
	21.	ScreenCaptureKit によるサムネイル対応
	22.	Spaces / minimized / tabbed windows 改善

⸻

優先順位
	1.	ショートカット検知
	2.	候補一覧の品質
	3.	オーバーレイUI
	4.	確定処理
	5.	ウィンドウ単位フォーカス
	6.	サムネイル

⸻

主要リスク

1. ウィンドウ定義の曖昧さ

補助ウィンドウやシステムUIが混ざる可能性がある。
対策:
	•	初期は雑でもよいので除外ルールを持つ
	•	フィルタは継続改善対象とする

2. Spaces / フルスクリーン対応

完全対応は難度が高い。
対策:
	•	MVPでは現Space中心に割り切る

3. 権限UX

Accessibility や Screen Recording の案内が必要になる。
対策:
	•	初期から PermissionService を分離
	•	機能ごとに必要権限を明確化する

4. App Store配布との相性

入力監視や権限周りで制約が出る可能性がある。
対策:
	•	初期は direct distribution 前提

⸻

完了条件

MVP完了条件
	•	常駐起動できる
	•	Option + Tab でオーバーレイが開く
	•	候補一覧が表示される
	•	Tab / Shift+Tab で選択移動できる
	•	キー離し or Enter で対象アプリが前面化される
	•	Esc でキャンセルできる

次フェーズ移行条件
	•	候補一覧品質に大きな破綻がない
	•	主なアプリで安定して切替できる
	•	UI/UXの大枠が固まる

⸻

次アクション
	•	この plan をもとに Xcode プロジェクトの最小構成を作る
	•	最初に AppDelegate, EventTapService, CGWindowEnumerator, SwitcherCoordinator, FrontmostApplicationActivator の5点を実装する
	•	その後、オーバーレイUIを載せて MVP を通す
