# zzz

Swift Concurrencyを使って構築する、学習用のストリーミング・コーディングエージェントです。

## 開発環境

Windowsでは[Dev Containers](https://code.visualstudio.com/docs/devcontainers/containers)の利用を推奨します。

1. Docker DesktopとVS Codeをインストールする
2. VS CodeへDev Containers拡張をインストールする
3. このリポジトリを開き、`Dev Containers: Reopen in Container`を実行する
4. 動作を確認する

```sh
swift test

export OPENAI_API_KEY="..."
export OPENAI_MODEL="gpt-4.1-mini"
swift run zzz "SwiftのActorを説明して"
```

OpenAI互換エンドポイントを使う場合は、`OPENAI_BASE_URL`にChat Completions APIの完全なURLを指定します。

Dev Containerは公式の`swift:6.2-noble`イメージを使用します。WindowsへSwiftを直接導入する場合は、[Swift.orgの手順](https://www.swift.org/install/windows/)も利用できます。

## 方針

- Swift 6のStrict Concurrencyを前提にする
- LLMレスポンスを`AsyncSequence`として逐次処理する
- プロバイダー固有形式を共通のストリームイベントへ変換する
- ファイル操作は`workspace`以下に制限する
- 書き込みやコマンド実行には承認ゲートを設ける

## ロードマップ

- [x] SSEパーサー
- [x] OpenAI互換ストリーミングAPI
- [ ] エージェントループとtool calling
- [ ] ファイル読み書き・編集ツール
- [ ] 承認とコマンド実行
- [ ] コンテキスト管理
