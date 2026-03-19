# MacTabSwitcher

macOS 向けのシンプルなアプリ切り替えツールです。  
メニューバーに常駐し、`Option + Tab` で候補ウィンドウを一覧表示して切り替えます。

## Features

- メニューバー常駐の軽量アプリ
- `Option + Tab` で切り替え UI を表示
- `Option + Tab` / `Option + Shift + Tab` で候補を移動
- `Option` を離す、または `Return` で選択を確定
- `Escape` でキャンセル
- アプリアイコンとウィンドウ名を一覧表示

## Current Behavior

- 切り替え対象は画面上に表示されている通常ウィンドウです
- アプリ起動時にキーボード監視を開始します
- UI は中央に半透明パネルとして表示されます
- メニューバーのメニューから終了できます

## Permissions

このアプリは直接配布を前提にしており、App Sandbox は無効化しています。

### Accessibility

必須です。  
グローバルショートカットを監視するため、初回起動時に Accessibility 権限が必要です。

権限がない場合は、次の設定画面に案内されます。

`System Settings > Privacy & Security > Accessibility`

### Screen Recording

必須ではありませんが、推奨です。  
許可がない場合でもアプリは動作しますが、他アプリのウィンドウタイトルを取得できず、同じアプリの複数ウィンドウを見分けにくくなることがあります。

ウィンドウタイトルが取得できなかった場合、アプリ内から権限リクエストを表示できます。

必要に応じて次の設定画面から許可してください。

`System Settings > Privacy & Security > Screen & System Audio Recording`

## Run

Xcode から `MacTabSwitcher` スキームを実行してください。

CLI でビルドする場合:

```sh
xcodebuild -scheme MacTabSwitcher -destination 'generic/platform=macOS' build
```

## Project Structure

```text
MacTabSwitcher/
  App/                    アプリ起動とメニューバー制御
  Domain/                 モデルとユースケース
  Infrastructure/Input/   キーボードイベント監視
  Infrastructure/Window/  ウィンドウ列挙とアプリ切り替え
  Presentation/Switcher/  切り替え UI
```

## Known Limitations

- 現在は画面上のウィンドウのみを候補にしています
- Screen Recording 未許可時はウィンドウタイトルが空になることがあります
- macOS の標準 App Switcher と完全に同じ挙動ではありません

## Development Notes

- ユーザーとの会話は日本語で行います
- コミットメッセージは Conventional Commits を使用します
