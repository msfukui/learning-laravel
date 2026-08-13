# Learning Laravel

書籍「プロフェッショナル Web プログラミング Laravel 改訂版 for Laravel 13」で学ぶためのリポジトリです。

## 開発環境

dev container 経由で Laravel Sail を使います。ホストに必要なのは Docker と VS Code
(Dev Containers 拡張) or PHPStorm or IntelliJ IDEA + PHP サポート だけで、PHP / Composer のインストールは不要です。

| ファイル | 役割 |
| --- | --- |
| `compose.yaml` | Sail のスタック定義 (PHP 8.5 + MySQL 8.4。アプリの既定 DB は SQLite) |
| `.devcontainer/devcontainer.json` | `laravel.test` サービスに接続する dev container |
| `.devcontainer/bootstrap.sh` | Laravel 本体と Sail を用意する初回セットアップ |

### 初回セットアップ

`compose.yaml` は `vendor/laravel/sail/runtimes/8.5` をビルドするため、Laravel 本体が
無いうちは dev container を開けません。まず一度だけホストで以下を実行します。

```bash
./.devcontainer/bootstrap.sh
```

Docker コンテナ内の Composer で `laravel/laravel` の作成と `laravel/sail` の追加を行います。

その後 IDE から dev container を開くと、`laravel.test` コンテナの中で作業できます。

- **IntelliJ IDEA Ultimate / PhpStorm** - `.devcontainer/devcontainer.json` をエディタで開き、
  ガターの「Create Dev Container and Mount Sources」から起動します。
- **VS Code** - 「Dev Containers: Reopen in Container」を実行します。

`devcontainer.json` では `customizations.jetbrains.backend` を**あえて指定していません**。
指定するとコンテナ内で動くバックエンド IDE が固定されてしまうため、接続元の IDE
(IDEA Ultimate なら IntelliJ、PhpStorm なら PhpStorm) に合わせて選ばれるようにしています。

### 日常の操作

dev container の中は `laravel.test` コンテナそのものなので、`sail` を挟まずに直接実行します。

```bash
php artisan migrate
composer require ...
npm run dev
```

ホスト側のターミナルから操作したい場合は `sail` 経由になります。

```bash
./vendor/bin/sail artisan migrate
./vendor/bin/sail shell
```

**dev container を開いている間に `sail up` を実行しないでください。** IDE と `sail` は
同じ compose プロジェクト (`learning-laravel`) を操作するため、`-d` なしの `sail up` は
起動中のコンテナにアタッチします。この状態で Ctrl+C を押したりターミナルを閉じたりすると
コンテナごと停止し、IDE の dev container 接続が切れます。

dev container を開いた時点で IDE がスタックを起動済みなので、そもそも `sail up` は不要です。
上記の `artisan` や `shell` は起動中なら `docker compose exec` に委譲されるため安全です。

dev container を使わずホストだけで起動したい場合は `./vendor/bin/sail up -d` を使います
(`-d` を付けてアタッチしないこと)。

アプリは http://localhost:8080 、Vite は 5173 で公開されます。
変えたい場合は `.env` の `APP_PORT` で上書きできます。

### MySQL

`mysql` サービス (MySQL 8.4) が同梱されています。CLI はこれで開きます。

```bash
./vendor/bin/sail mysql
```

`sail` の `mysql` コマンドはサービス名が `mysql` であることを前提に
`docker compose exec mysql ...` を実行するため、**サービス名は変更しないでください。**

ホストからは **3308 番**で接続できます (3306 と 3307 は他プロジェクトが使用中のため)。
変えたい場合は `.env` の `FORWARD_DB_PORT` で上書きできます。

| 項目 | 値 |
| --- | --- |
| データベース | `laravel` (テスト用に `testing` も自動作成) |
| ユーザー | `sail` / パスワード `password` |
| ホスト | コンテナ間は `mysql`、ホストからは `127.0.0.1:3308` |

**アプリの接続先は既定では SQLite です。** MySQL に切り替えるには `.env` を
次のようにします。

```
DB_CONNECTION=mysql
DB_HOST=mysql
DB_PORT=3306
DB_DATABASE=laravel
DB_USERNAME=sail
DB_PASSWORD=password
```

切り替えたら `./vendor/bin/sail artisan migrate` を実行してください。

なお `compose.yaml` の MySQL の設定値を `${DB_DATABASE:-laravel}` のような形にしてあるのは、
SQLite のままでも MySQL コンテナが正しい値で起動できるようにするためです。`.env` に
`DB_DATABASE=laravel` と書くと SQLite はそれをファイルパスとして扱って壊れるので、
SQLite を使う間は `DB_*` を未設定のままにしておく必要があります。

### Xdebug

`.env` に以下を設定します。

```
SAIL_XDEBUG_MODE=develop,debug
```

接続先の指定に注意が必要です。Sail の既定値は `client_host=host.docker.internal` で、
IDE がホスト側で待ち受けている前提になっています。dev container 経由の場合は IDE の
バックエンドが `laravel.test` コンテナ内で動くため、コンテナ内向けに変更します。

```
SAIL_XDEBUG_CONFIG=client_host=127.0.0.1
```

JetBrains 系 IDE はサーバ名によるパスマッピングを要求するため、`compose.yaml` で
`PHP_IDE_CONFIG=serverName=laravel.test` を渡しています。IDE 側の Settings →
PHP → Servers で同名のサーバを作り、ルートを `/var/www/html` に対応付けてください。
サーバ名を変えたい場合は `.env` の `PHP_IDE_SERVER_NAME` で上書きできます。
