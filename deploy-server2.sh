#!/usr/bin/env bash
# Деплой сайта ООО АМ Сервис на сервер 2 (Caddy в Docker, слот site2 уже подготовлен).
#  - ставит SSH-ключ (пароль из server2.env, вводить не нужно)
#  - кладёт статику в /opt/sites/site2  (смонтировано в контейнер как /srv/site2)
#  - заменяет закомментированный placeholder в /opt/caddy/Caddyfile на наш домен
#  - бэкап + validate + reload через контейнер caddy (без простоя соседнего сайта)
# Запуск на своём компьютере:  bash deploy-server2.sh
set -euo pipefail
cd "$(dirname "$0")"
[ -f server2.env ] && source server2.env
SERVER_USER="${SERVER_USER:-root}"
SERVER_IP="${SERVER_IP:-89.110.96.8}"
SERVER_PASS="${SERVER_PASS:-}"
DOMAIN="ooo-am-service.ru"
HOST_DIR="/opt/sites/site2"      # хостовая папка слота (примонтирована в контейнер)
ROOT_IN_CT="/srv/site2"          # путь этой папки ВНУТРИ контейнера caddy
CADDY_MAIN="/opt/caddy/Caddyfile"
CADDY_CT="caddy"
TARGET="$SERVER_USER@$SERVER_IP"
KEY="$HOME/.ssh/id_ed25519"
SSH_OPTS="-o StrictHostKeyChecking=accept-new -o ConnectTimeout=10"

# 1) Ключ
[ -f "$KEY" ] || ssh-keygen -t ed25519 -N "" -f "$KEY" -C "am-service-deploy" >/dev/null
if ssh $SSH_OPTS -o BatchMode=yes "$TARGET" true 2>/dev/null; then
  echo "==> Вход по ключу уже работает."
else
  echo "==> Устанавливаю SSH-ключ (пароль автоматически)..."
  command -v expect >/dev/null 2>&1 || { echo "ОШИБКА: нужен expect."; exit 1; }
  expect <<EOF
set timeout 40
spawn ssh-copy-id $SSH_OPTS -i "$KEY.pub" "$TARGET"
expect {
  -re {[Pp]assword:} { send "$SERVER_PASS\r"; exp_continue }
  -re {\(yes/no.*\)\?} { send "yes\r"; exp_continue }
  eof
}
EOF
fi
SSH="ssh $SSH_OPTS -o BatchMode=yes $TARGET"

# 2) Копируем статику в слот site2
echo "==> Копирую сайт в $HOST_DIR ..."
$SSH "mkdir -p '$HOST_DIR'"
rsync -az --delete -e "ssh $SSH_OPTS -o BatchMode=yes" \
  --exclude '.git' --exclude '.DS_Store' --exclude '**/.DS_Store' \
  --exclude 'deploy*.sh' --exclude 'setup-https.sh' --exclude '*.env' \
  --exclude 'Dockerfile' --exclude 'docker-compose.yml' --exclude '.dockerignore' \
  --exclude 'Caddyfile' --exclude 'DEPLOY*.md' --exclude '*.mov' \
  ./ "$TARGET:$HOST_DIR/"
$SSH "chmod -R a+rX '$HOST_DIR'"

# 3) Правим Caddyfile: заменяем placeholder «Сайт 2» на наш домен
echo "==> Настраиваю Caddy..."
$SSH "DOMAIN='$DOMAIN' ROOT_IN_CT='$ROOT_IN_CT' MAIN='$CADDY_MAIN' CT='$CADDY_CT' bash -s" <<'REMOTE'
set -e
TS=$(date +%Y%m%d-%H%M%S)
cp -a "$MAIN" "$MAIN.bak.$TS"
echo ">> Бэкап: $MAIN.bak.$TS"

# Наш блок
read -r -d '' BLOCK <<EOF || true
# Сайт 2: ООО АМ Сервис (.ru)
$DOMAIN {
    root * $ROOT_IN_CT
    file_server
    encode gzip
    header {
        Strict-Transport-Security "max-age=31536000; includeSubDomains"
        X-Frame-Options SAMEORIGIN
        X-Content-Type-Options nosniff
        Referrer-Policy strict-origin-when-cross-origin
        -Server
    }
    @static path *.jpg *.jpeg *.png *.webp *.ico *.svg *.mp4 *.woff *.woff2
    header @static Cache-Control "public, max-age=2592000, immutable"
    @assets path *.css *.js
    header @assets Cache-Control "public, max-age=604800"
    try_files {path} /index.html
}
EOF

if grep -q "$DOMAIN" "$MAIN"; then
  echo ">> $DOMAIN уже есть в конфиге — пропускаю добавление."
else
  # убираем закомментированный placeholder-блок «Сайт 2» (от строки '# Сайт 2' до '# }')
  perl -0777 -pe 's/#\s*Сайт 2:.*?\n#\s*\}\n//s' -i "$MAIN"
  # дописываем наш блок
  printf '\n%s\n' "$BLOCK" >> "$MAIN"
  echo ">> Placeholder заменён на блок $DOMAIN."
fi

# Проверка и reload внутри контейнера (конфиг примонтирован, правки уже видны)
echo ">> Проверяю конфиг..."
if docker exec "$CT" caddy validate --adapter caddyfile --config /etc/caddy/Caddyfile 2>/tmp/cv; then
  docker exec "$CT" caddy reload --adapter caddyfile --config /etc/caddy/Caddyfile
  echo ">> Caddy перезагружен."
else
  echo "!! Конфиг невалиден — откатываю."; tail -20 /tmp/cv
  cp -a "$MAIN.bak.$TS" "$MAIN"
  docker exec "$CT" caddy reload --adapter caddyfile --config /etc/caddy/Caddyfile || true
  exit 1
fi

echo ">> Домены в конфиге:"; grep -E '^[a-z0-9.]+ \{|^[a-z0-9.]+,' "$MAIN" | sed 's/ {//' || true
REMOTE

echo ""
echo "✅ Готово. https://$DOMAIN — Caddy выпустит SSL за 10–60 сек (DNS уже указывает на сервер)."
echo "   Лог SSL:  ssh $TARGET 'docker logs --tail 60 $CADDY_CT'"
