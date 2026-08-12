#!/usr/bin/env bash
#
# リポジトリ直下に Laravel プロジェクトと Laravel Sail を用意する初回セットアップスクリプト

set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$(pwd)"

APP_PORT="${APP_PORT:-8080}"

if [ -f artisan ]; then
    echo "artisan が既に存在します。セットアップ済みのため何もしません"
    exit 0
fi

if ! docker info >/dev/null 2>&1; then
    echo "Docker が動いていません。Docker Desktop を起動してから再実行してください" >&2
    exit 1
fi

composer_run() {
    docker run --rm \
        -u "$(id -u):$(id -g)" \
        -e COMPOSER_HOME=/tmp/composer \
        -v "$ROOT:/app" \
        -w /app \
        composer:2 "$@"
}

# create-project は空でないディレクトリを拒むため、コンテナ内の /tmp で作ってから配る
# 既存の README.md は上書きしたくないので事前に取り除く
echo "==> Laravel プロジェクトを作成"
composer_run sh -euc '
    composer create-project laravel/laravel /tmp/laravel
    rm -f /tmp/laravel/README.md
    cp -a /tmp/laravel/. /app/
'

echo "==> laravel/sail を追加"
composer_run require laravel/sail --dev

apply_sail_env() {
    local target="$1" wwwuser="$2" wwwgroup="$3"

    {
        # 既存の該当行と、前回このスクリプトが付けたマーカー行を落としてから書き直す
        grep -vE '^[[:space:]]*#?[[:space:]]*(APP_URL=|APP_PORT=|WWWUSER=|WWWGROUP=)|^# --- Laravel Sail' "$target" \
            | awk 'NF { for (i = 0; i < held; i++) print ""; held = 0; print; next } { held++ }' || true
        printf '\n# --- Laravel Sail (compose.yaml が参照する) ---\n'
        printf 'APP_URL=http://localhost:%s\n' "$APP_PORT"
        printf 'APP_PORT=%s\n' "$APP_PORT"
        printf 'WWWUSER=%s\n' "$wwwuser"
        printf 'WWWGROUP=%s\n' "$wwwgroup"
    } > "$target.bootstrap" && mv "$target.bootstrap" "$target"
}

echo "==> .env と .env.example に dev container 用の設定を追記"
[ -f .env ] || cp .env.example .env

# .env には実際の uid / gid を書く。
apply_sail_env .env "$(id -u)" "$(id -g)"

# .env.example はコミット対象のサンプル。APP_KEY は skeleton のまま空なので
# 秘密情報は入らない。uid / gid は環境依存のため一般的な既定値を置いておく
apply_sail_env .env.example 1000 1000

echo
echo "完了しました。VS Code or PHPStorm or IntelliJ IDEA でこのフォルダを開き、"
echo '"Dev Containers: Reopen in Container" を実行してください'
