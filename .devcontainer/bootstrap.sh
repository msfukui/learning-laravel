#!/usr/bin/env bash
#
# リポジトリ直下に Laravel プロジェクトと Laravel Sail を用意する初回セットアップ。
# ホストに必要なのは Docker だけで、PHP / Composer はインストール不要。
#
#     ./.devcontainer/bootstrap.sh
#
# 実行後に VS Code の "Reopen in Container" で dev container を開く。

set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$(pwd)"

if [ -f artisan ]; then
    echo "artisan が既に存在します。セットアップ済みのため何もしません。"
    exit 0
fi

if ! docker info >/dev/null 2>&1; then
    echo "Docker が動いていません。Docker Desktop を起動してから再実行してください。" >&2
    exit 1
fi

# composer:2 は PHP 8.5 系。Sail のランタイムに合わせてあり、
# laravel/laravel 13 の "php": "^8.3" も満たす。
composer_run() {
    docker run --rm \
        -u "$(id -u):$(id -g)" \
        -e COMPOSER_HOME=/tmp/composer \
        -v "$ROOT:/app" \
        -w /app \
        composer:2 "$@"
}

# create-project は空でないディレクトリを拒むため、コンテナ内の /tmp で作ってから配る。
# 既存の README.md は上書きしたくないので事前に取り除く。
echo "==> Laravel プロジェクトを作成"
composer_run sh -euc '
    composer create-project laravel/laravel /tmp/laravel
    rm -f /tmp/laravel/README.md
    cp -a /tmp/laravel/. /app/
'

echo "==> laravel/sail を追加"
composer_run require laravel/sail --dev

echo "==> .env を compose.yaml 向けに設定"
[ -f .env ] || cp .env.example .env

# DB_* は mariadb サービス向けに置き換える。WWWUSER / WWWGROUP は通常 sail
# スクリプトが export するが、dev container では VS Code が直接 docker compose を
# 呼ぶため .env に書いておく必要がある（値は sail スクリプトと同じ算出方法）。
{
    grep -vE '^[[:space:]]*#?[[:space:]]*(DB_|WWWUSER|WWWGROUP)' .env || true
    printf '\nDB_CONNECTION=mariadb\n'
    printf 'DB_HOST=mariadb\n'
    printf 'DB_PORT=3306\n'
    printf 'DB_DATABASE=laravel\n'
    printf 'DB_USERNAME=sail\n'
    printf 'DB_PASSWORD=password\n'
    printf '\nWWWUSER=%s\n' "$(id -u)"
    printf 'WWWGROUP=%s\n' "$(id -g)"
} > .env.bootstrap && mv .env.bootstrap .env

echo
echo "完了しました。VS Code or PHPStorm or IntelliJ IDEA でこのフォルダを開き、"
echo '"Dev Containers: Reopen in Container" を実行してください。'
