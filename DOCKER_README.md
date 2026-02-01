# Internet Banking - Docker セットアップガイド

このガイドでは、Docker Composeを使用してInternet Bankingアプリケーションを起動する方法を説明します。

## 前提条件

- Docker Desktop がインストールされていること
- Docker Compose がインストールされていること（Docker Desktopに含まれています）

## 構成

このセットアップには以下のサービスが含まれています：

### 1. データベース (SQL Server)
- **イメージ**: Microsoft SQL Server 2022
- **ポート**: 1433
- **認証情報**:
  - ユーザー名: `sa`
  - パスワード: `YourStrong@Passw0rd`
- **データベース名**: `InternetBanking`

### 2. Webアプリケーション (ASP.NET Core)
- **フレームワーク**: .NET 6.0
- **ポート**: 5000 (HTTP)
- **URL**: http://localhost:5000

## 起動方法

### 1. 初回起動

リポジトリのルートディレクトリで以下のコマンドを実行してください：

```bash
docker-compose up --build
```

このコマンドは以下を実行します：
- Dockerイメージのビルド
- SQL Serverコンテナの起動
- データベースの準備完了を待機
- Entity Frameworkマイグレーションの自動実行
- デフォルトユーザーのシード（Admin/Client）
- Webアプリケーションの起動

### 2. 2回目以降の起動

イメージが既にビルドされている場合は、以下のコマンドで起動できます：

```bash
docker-compose up
```

### 3. バックグラウンドで起動

```bash
docker-compose up -d
```

## デフォルトユーザー

アプリケーションには以下のデフォルトユーザーが自動的に作成されます：

### 管理者ユーザー
- **ユーザー名**: （Seeds/DefaultAdminUser.csを確認してください）
- **役割**: Admin

### クライアントユーザー
- **ユーザー名**: （Seeds/DefaultClientUser.csを確認してください）
- **役割**: Client

## アクセス方法

アプリケーションが起動したら、ブラウザで以下のURLにアクセスしてください：

```
http://localhost:5000
```

## 停止方法

### アプリケーションの停止

```bash
docker-compose down
```

### データベースのボリュームも削除する場合

```bash
docker-compose down -v
```

⚠️ **注意**: `-v` オプションを使用すると、データベース内のすべてのデータが削除されます。

## トラブルシューティング

### ポートが既に使用されている場合

ポート5000または1433が既に使用されている場合、`docker-compose.yml`ファイルでポート番号を変更してください：

```yaml
services:
  webapp:
    ports:
      - "5001:80"  # 5000から5001に変更
  
  db:
    ports:
      - "1434:1433"  # 1433から1434に変更
```

### ログの確認

アプリケーションのログを確認するには：

```bash
docker-compose logs webapp
```

データベースのログを確認するには：

```bash
docker-compose logs db
```

リアルタイムでログを追跡するには：

```bash
docker-compose logs -f webapp
```

### コンテナの再ビルド

コードを変更した場合は、以下のコマンドでコンテナを再ビルドしてください：

```bash
docker-compose up --build
```

### データベースのリセット

データベースを初期状態に戻したい場合：

```bash
docker-compose down -v
docker-compose up --build
```

## データベース接続

外部ツール（SQL Server Management Studio、Azure Data Studioなど）からデータベースに接続する場合：

- **サーバー**: `localhost,1433`
- **認証**: SQL Server認証
- **ユーザー名**: `sa`
- **パスワード**: `YourStrong@Passw0rd`
- **データベース**: `InternetBanking`

## セキュリティに関する注意事項

⚠️ **重要**: このセットアップは開発環境用です。本番環境では以下の変更を行ってください：

1. SQL Serverのパスワードを強力なものに変更
2. 環境変数を`.env`ファイルに移動
3. HTTPSを有効化
4. セキュリティのベストプラクティスに従う

## ファイル構成

```
.
├── Dockerfile              # アプリケーションのDockerイメージ定義
├── docker-compose.yml      # Docker Composeの設定
├── .dockerignore          # Dockerビルドから除外するファイル
├── entrypoint.sh          # コンテナ起動時のスクリプト
└── DOCKER_README.md       # このファイル
```

## 追加情報

- マイグレーションはアプリケーション起動時に自動実行されます
- データはDockerボリューム`sqlserver_data`に永続化されます
- アプリケーションは開発モードで起動します

## サポート

問題が発生した場合は、以下を確認してください：
1. Dockerが正常に動作していること
2. 必要なポートが空いていること
3. ログファイルでエラーメッセージを確認