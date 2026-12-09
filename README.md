# RetroPC Graphic Converter GUI

レトロPC向け画像変換スクリプトをWindows GUIから実行し、元画像・変換後PNG・生成ファイルを確認するためのVisual Studioソリューションです。
現在の公開バージョンは `0.1.4-alpha` です。[変更履歴](CHANGELOG.md) / [リリースメモ](docs/releases/v0.1.4-alpha.md)

## Repository Layout

```text
MzGraphicConv/
  MzGraphConvApp/
    MzGraphConvApp.sln
    MzRubyConvGui/       # 現在のRuby変換GUI
```

現在の開発対象は `MzGraphConvApp/MzRubyConvGui` です。旧サンプルプロジェクト `MzGraphConvApp/MzGraphConvApp` は削除済みです。

## Requirements

- Windows
- Visual Studio 2022
- .NET SDK 8.0
- Ruby
- 画像変換Rubyスクリプト
  - https://github.com/issaUt/mz-ruby-graphic-core
  - 例: `C:\RetroPC\mz-ruby-graphic-core\pngconvMZ.rb`

Rubyスクリプト本体はこのGUIプロジェクトの外部に置き、GUIの `Settings` タブにある `Script` 欄で指定する運用を想定しています。

## Initial Setup

初回起動後、まず `Settings` タブでRuby実行ファイルと変換スクリプトを指定してください。

![Settings tab](docs/images/settings-ruby-script.svg)

### 1. Ruby

`Ruby` にはRuby実行ファイルを指定します。

RubyにPATHが通っている場合は、既定値のまま `ruby` で動作します。動作しない場合は `参照...` から `ruby.exe` を指定してください。

なお、Ruby本体のインストール方法は  [mz-ruby-graphic-core](https://github.com/issaUt/mz-ruby-graphic-core) の README.md を参照してください。

例:

```text
ruby
```

または:

```text
C:\Ruby32-x64\bin\ruby.exe
```

### 2. Script

`Script` にはRuby変換スクリプト `pngconvMZ.rb` を指定します。

例:

```text
C:\RetroPC\mz-ruby-graphic-core\pngconvMZ.rb
```

このGUIにはRubyスクリプト本体を同梱しません。別途 [mz-ruby-graphic-core](https://github.com/issaUt/mz-ruby-graphic-core) から `pngconvMZ.rb` を取得し、Ruby側READMEに従って必要なgemをインストールしてください。

### 3. Script Version

`Get` ボタンを押すと、指定したスクリプトに対して以下を実行し、バージョン情報を表示します。

```powershell
ruby pngconvMZ.rb --json --info
```

正常に取得できる場合は、以下のように表示されます。

```text
pngconvMZ 0.1.5
```

ここまで確認できれば、`Convert` タブで入力画像、出力先、変換条件を指定して実行できます。

## Build

ソリューションをVisual Studioで開く場合:

```text
MzGraphConvApp/MzGraphConvApp.sln
```

コマンドラインでビルドする場合:

```powershell
dotnet build .\MzGraphConvApp\MzRubyConvGui\MzRubyConvGui.csproj
```

## MzRubyConvGui

主な機能:

- Rubyスクリプトのコマンドライン引数をGUIから指定
- `Settings` タブでRuby実行ファイルと変換スクリプトを指定
- `Settings` タブで変換スクリプトのバージョン情報を確認
- 入力画像 PNG/JPEG、出力フォルダ、ベース名の指定と履歴保存
- `Machine` 切り替えによる機種別モード制御 (`MZ-2500` / `MZ-2861`)
- PNGのみ出力の指定
- 変換後PNG/BRD/BSD/Paletteファイルの一覧表示
- 元画像とPreview画像の比較表示
- 拡大ウィンドウでの同期ズーム/同期パン
- split320x200出力のUpper/Lower比較表示
- Preview表示のアスペクト補正切替
- 実行中キャンセル
- 上書き確認
- D88ディスクイメージ生成
- `BRD/BSDファイルを残す` チェックによる sidecar ファイル保持切替
- D88内部ファイル名の長さ事前チェック

ユーザー設定は以下に保存されます。

```text
%LOCALAPPDATA%\MzRubyConvGui\settings.json
```

この設定ファイルは個人環境依存のためGit管理対象外です。

## 注意事項

本ツールは個人開発のソフトウェアです。動作確認は可能な範囲で行っていますが、すべての環境での動作を保証するものではありません。

生成されたファイルの利用や、実機・エミュレータでの読み込みは、利用者ご自身の責任で行ってください。重要なデータを扱う場合は、事前にバックアップを取ることをおすすめします。

## D88 Support

### Output Format

`Convert` タブの `Format` で形式を選択できます。選択は再起動後も保持します。

- `BRD + BASIC`: 従来形式。既定値です。
- `GRF (SLASH)`: パレット・CBLOCK・上下画像情報を含む `.GRF.BRD` を生成します。MZ-2500限定です。

GRF出力にはRuby core `0.1.5` 以降が必要です。GUIは `--graphic-format grf` を渡します。
GRF形式ではBASICローダーと `.palette` は生成しません。PNGプレビューは維持します。
`split320x200` の上下データは単一GRFにまとめ、プレビューPNGは上下2枚に分けます。

Windows / HOST上の `sample.GRF.BRD` は、MZへ取り込むと `sample.GRF`・BRD属性になります。
読込み例は `grload HOST:images/sample.GRF.BRD` または `grload FD2:sample.GRF` です。
既存GRFがある場合は上書き確認を表示します。Yesなら置換し、Noなら変換を中止して既存ファイルを維持します。
GUIは同意した実行に限ってRubyへ `--overwrite-grf` を渡します。GRFは書込み完了後に置換します。
MZ-2861ではGRFを選択できません。

GRF形式でD88を生成する場合、保持チェックは `GRFファイルを残す` に切り替わります。
チェックなしならD88保存後にGRFを削除し、PNGは残します。D88内の同名GRFの置換も、上書き確認への同意が必要です。
GRFの内部名は `.GRF` を含めて16 bytes以内にしてください。

### Disk Image

`Convert` タブで `D88ディスクイメージを生成` を有効にすると、変換後の `BRD` / `BSD` をD88ディスクイメージへ追加できます。

- `BRD/BSDファイルを残す` にチェックがある場合:
  - D88追加後も `BRD` / `BSD` を出力フォルダへ残します。
- チェックがない場合:
  - D88追加後に `BRD` / `BSD` を削除します。

D88ファイル名は `Output Dir` と `Base Name` から自動決定されます。

## File Naming Notes

512色モードでは固定色出力ファイル名に `_FR` / `_FG` / `_FB` を使用します。

例:

- `sample_FR.png`
- `sample_FR.brd`
- `sample_FR.bas.bsd`

`split320x200` では upper / lower に加えて、結合BSDファイルとして `_c.bas.bsd` を使用します。

例:

- `sample_FR_u.brd`
- `sample_FR_l.brd`
- `sample_FR_c.bas.bsd`

## D88 Name Length Limit

D88内部ファイル名は安全側の運用として **16 bytes以内** を前提にしています。
GUIは変換開始前にこの条件をチェックし、長すぎる場合は `Base Name` を短くするよう警告します。
