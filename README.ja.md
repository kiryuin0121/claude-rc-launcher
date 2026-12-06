<div align="center">

<img src="docs/images/banner.png" alt="CLAUDE RC バナー" width="640">

# Claude RC Launcher

**`claude remote-control` を、Windows Terminal でワンクリック起動できる、見やすい専用ウィンドウにします。**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platform: Windows](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D6)
![PowerShell 5.1 | 7](https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE)
![Unofficial](https://img.shields.io/badge/Anthropic-%E9%9D%9E%E5%85%AC%E5%BC%8F-lightgrey)

[English](README.md) | **日本語** | [简体中文](README.zh-CN.md) | [한국어](README.ko.md)

</div>

---

## 概要

[Claude Code のリモートコントロール](https://code.claude.com/docs)を使うと、PC 上で動く Claude Code のセッションを、スマホやブラウザから操作できます。ただし、ターミナルで `claude remote-control` が動き続けている間しか使えません。そのターミナルのタブは、うっかり閉じてしまいがちです。

**Claude RC Launcher** は、このコマンドに、専用で見分けやすい居場所を用意します。

- 専用の Windows Terminal **プロファイルとウィンドウ**で動くので、作業用のタブと混ざりません。
- **デスクトップ(またはタスクバー)のショートカット**を押すと、ウィンドウが開きます。すでに開いていれば、新しく起動せず、そのウィンドウを前面に出します。
- Claude らしい**見た目**にします。暖色系の暗い配色、オレンジのカーソル、マスコット付きの大きな `CLAUDE RC` バナー、専用アイコンです。

## デモ

<div align="center">
<img src="docs/images/screenshot.png" alt="Claude Remote Control ウィンドウのスクリーンショット" width="860">
</div>

> スクリーンショット内のユーザー名、フォルダーのパス、セッション名、接続 URL には、モザイクをかけています。

## 特長

- **専用のウィンドウとプロファイル**: 「Claude Remote Control」が、Windows Terminal の新規タブのメニューに追加されます。
- **開く or 前面に出すショートカット**: 1回押すと起動し、もう一度押すと同じウィンドウを前面に出します。最小化されていても元に戻します。
- **安全な導入**: プロファイルは、Windows Terminal の[JSON フラグメント拡張](https://learn.microsoft.com/windows/terminal/json-fragment-extensions)で追加します。そのため、あなたの `settings.json` を書き換えません。
- **きれいに削除できる**: スクリプト1つで、作ったものをすべて取り除けます。
- **ただの PowerShell**: 実行ファイルや追加のランタイムはありません。実行前に、全行を読めます。

## 動作環境

| 項目 | 備考 |
| --- | --- |
| Windows 10 / 11 | Windows 11 で開発・動作確認しています |
| [Windows Terminal](https://aka.ms/terminal) | 1.24 で確認しています |
| [PowerShell 7](https://aka.ms/powershell)(推奨) | `pwsh` がなければ、Windows PowerShell 5.1 で動きます |
| [Claude Code](https://code.claude.com/docs) CLI | `claude` に PATH が通っていて、リモートコントロールを使えるプランでログイン済みであること(2.1.x で確認) |

## インストール

```powershell
git clone https://github.com/kiryuin0121/claude-rc-launcher.git
cd claude-rc-launcher
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`git` がない場合は、リポジトリのページから ZIP をダウンロードして展開し、展開したフォルダーの中で、最後のコマンドを実行してください。

先に確認したいときは、`-WhatIf` を付けると、何も変更せずに、実行内容だけが表示されます。

インストーラが行うこと:

1. スクリプトとアイコンを `%LOCALAPPDATA%\claude-rc-launcher` にコピーします。
2. Windows Terminal のフラグメントを `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\claude-rc-launcher\` に書き込みます(プロファイルと、配色 `Claude RC`)。
3. デスクトップに、**Claude Remote Control** のショートカットを作ります。
4. `settings.json` に `"showTerminalTitleInTitlebar": false` がある場合だけ、`true` に変更します。変更前のバックアップ(`settings.json.claude-rc-backup`)も残します。ショートカットはウィンドウを題名で探すため、この設定が必要です。変更したくない場合は、`-NoTitlebarPatch` を付けてください。

新しいプロファイルが一覧に出ないときは、Windows Terminal をすべて終了して、起動し直してください。

## 使い方

- **Windows Terminal から**: 新規タブの「▼」メニューから、**Claude Remote Control** を選びます。
- **ショートカットから**: デスクトップの **Claude Remote Control** をダブルクリックします。あとでもう一度押すと、すでにあるウィンドウを前面に出すだけです。
- **タスクバーにピン留め**: デスクトップのショートカットを右クリックして、「その他のオプションを表示」→「タスクバーにピン留めする」を選びます。留めるのは、動いているウィンドウではなく、**ショートカット**です。動いているウィンドウを留めると、Windows Terminal 本体が留まります。

初回は、Claude Code が、フォルダーを信頼するかどうかと、リモートコントロールを有効にするかどうかを確認してきます。`y` と答えると、Claude モバイルアプリや <https://claude.ai/code> から接続できます。

## 仕組み

```
 デスクトップ/タスクバーのショートカット
        │  powershell -WindowStyle Hidden -File open-claude-rc.ps1
        ▼
 題名が "Claude Remote Control" のウィンドウはある? ──ある──► 元に戻して前面に出す
        │ ない
        ▼
 wt -w new -p {プロファイルの GUID}   (プロファイルはフラグメントの JSON から)
        ▼
 pwsh -File rc-banner.ps1  ──►  バナーを描画  ──►  claude remote-control
```

| ファイル | 役割 |
| --- | --- |
| `install.ps1` / `uninstall.ps1` | 導入 / 削除 |
| `src/rc-banner.ps1` | バナーを描画して、`claude remote-control` を起動します |
| `src/open-claude-rc.ps1` | ウィンドウを開く、または既存のウィンドウを前面に出します |
| `assets/claude-rc.{ico,png}` | ショートカットとプロファイルのアイコン |

## カスタマイズ

インストール後のファイルは、`%LOCALAPPDATA%\claude-rc-launcher` にあります(`install.ps1` を再実行すると、上書きされます)。

- **バナーや説明文**: `rc-banner.ps1` を編集します。大きな文字は、ただのテキストなので、figlet 風のフォントで作った別の文字列に置き換えられます。
- **`claude remote-control` の追加オプション**: `rc-banner.ps1` の最終行を編集します(例: `claude remote-control --name "自宅PC"`)。使えるオプションは、`claude remote-control --help` で確認できます。
- **配色、カーソル、開始フォルダー**: 上記のフラグメントのフォルダーにある `claude-rc.json` を編集して、Windows Terminal を再起動します。`startingDirectory` をホームフォルダーではなく、プロジェクトのフォルダーにすると、毎回の信頼確認も出なくなります。Claude Code は、ホームフォルダーの信頼を保存しないためです。
- **アイコン**: インストール前に、`assets/` の2つのファイルを置き換えます。

## アンインストール

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

フラグメント、インストール先のフォルダー、デスクトップのショートカットを削除します。タスクバーのピン留めは、手動で外してください。インストーラがタイトルの設定を変更していた場合は、元に戻したいときのために、バックアップが `settings.json` の隣に残ります。

## トラブルシューティング

<details>
<summary>ピン留めしたアイコンを押しても、何も起きない</summary>

- 動いている Windows Terminal のウィンドウではなく、**ショートカット**を留めたか確認してください(「使い方」を参照)。
- ショートカットはウィンドウを題名で探すため、Windows Terminal の `settings.json` で `"showTerminalTitleInTitlebar": true` が必要です。`install.ps1` を(`-NoTitlebarPatch` なしで)再実行するか、自分で設定してください。
</details>

<details>
<summary>新規タブのメニューにプロファイルが出ない</summary>

Windows Terminal のウィンドウをすべて閉じて、起動し直してください。フラグメントは、Windows Terminal が設定を読み込むときに、読まれます。
</details>

<details>
<summary>バナーの表示が崩れる、ずれる</summary>

大きな文字には、ブロック文字と罫線文字を使っています。標準の Cascadia Mono のように、これらの文字を持つ等幅フォントを使ってください。これらの文字がないフォントや、2倍の幅で描くフォント(一部のドット絵フォントなど)では、ロゴが崩れることがあります。
</details>

<details>
<summary>タスクバーのアイコンが古い、または汎用のアイコンになる</summary>

ショートカットのピン留めを一度外して、もう一度留めてください。なお、**動いているウィンドウ**のボタンは、常に Windows Terminal のアイコンで表示されます。これは Windows Terminal の仕様です。
</details>

<details>
<summary>起動のたびに「このフォルダーを信頼しますか?」と出る</summary>

作業フォルダーの初期値が、ホームフォルダーです。Claude Code は、ホームフォルダーの信頼を保存しません。`claude-rc.json` の `startingDirectory` を、プロジェクトのフォルダーに変えて、1回だけ `y` と答えてください。
</details>

## コントリビュート

Issue や Pull Request を歓迎します。スクリプトは、Windows PowerShell 5.1 と PowerShell 7 の両方で動くようにして、**BOM 付きの UTF-8** で保存してください(バナーに、ASCII 以外の文字が含まれるためです)。スクリーンショットを追加するときは、個人情報にモザイクをかけてください。

## 免責事項

これは、**非公式のコミュニティプロジェクト**です。Anthropic とは無関係で、承認や後援を受けていません。「Claude」「Claude Code」と、関連する名称、ロゴ、マスコットは、Anthropic の商標または財産です。`assets/` のアイコンと、バナーに描いているマスコットは、Anthropic の作品を元にしていて、利便性のために同梱しています。これらは MIT ライセンスの**対象外**です。使いたくない場合は、`assets/` のファイルと、`src/rc-banner.ps1` のマスコットの行を、置き換えてください。権利者の方で、削除を希望される場合は、Issue でお知らせください。

## ライセンス

スクリプトとドキュメントは、[MIT](LICENSE) です(適用範囲は、ライセンスファイルの注記を参照してください)。

## 謝辞

- [Windows Terminal](https://github.com/microsoft/terminal) と、その JSON フラグメント拡張。
- バナーの大きな文字は、figlet 風のブロック体フォント「ANSI Shadow」で作っています。
