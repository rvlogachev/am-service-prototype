#!/usr/bin/env bash
# Деплой сайта «АМ Сервис» в Docker. Пароль вводить не нужно:
# скрипт один раз поставит SSH-ключ на сервер (пароль берётся из deploy.env),
# дальше всё работает по ключу. Запускать на своём компьютере:  bash deploy.sh
set -euo pipefail
cd "$(dirname "$0")"

# --- параметры/секрет ---
[ -f deploy.env ] && source deploy.env
SERVER_USER="${SERVER_USER:-root}"
SERVER_IP="${SERVER_IP:-89.124.89.232}"
SERVER_PASS="${SERVER_PASS:-}"
REMOTE_DIR="/opt/am-service-website"
TARGET="$SERVER_USER@$SERVER_IP"
KEY="$HOME/.ssh/id_ed25519"
SSH_OPTS="-o StrictHostKeyChecking=accept-new -o ConnectTimeout=10"

# 1) Локальный SSH-ключ (создаём, если нет)
if [ ! -f "$KEY" ]; then
  echo "==> Создаю SSH-ключ $KEY"
  ssh-keygen -t ed25519 -N "" -f "$KEY" -C "am-service-deploy" >/dev/null
fi

# 2) Проверяем, работает ли вход по ключу; если нет — ставим ключ (пароль автоматически)
if ssh $SSH_OPTS -o BatchMode=yes "$TARGET" true 2>/dev/null; then
  echo "==> Вход по ключу уже работает — пароль не нужен."
else
  echo "==> Устанавливаю SSH-ключ на сервер (пароль подставится автоматически)..."
  if [ -z "$SERVER_PASS" ]; then
    echo "Нет пароля в deploy.env. Запускаю ssh-copy-id вручную (введите пароль один раз):"
    ssh-copy-id $SSH_OPTS -i "$KEY.pub" "$TARGET"
  else
    command -v expect >/dev/null 2>&1 || { echo "ОШИБКА: нужен 'expect' (на macOS он есть по умолчанию)."; exit 1; }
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
fi

# Дальше — только по ключу, без пароля
SSH="ssh $SSH_OPTS -o BatchMode=yes $TARGET"

# 3) Готовим сервер: Docker + порты
echo "==> Готовлю сервер (Docker, фаервол)..."
$SSH "REMOTE_DIR='$REMOTE_DIR' bash -s" <<'REMOTE'
set -e
export PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH
mkdir -p "$REMOTE_DIR"
if ! command -v docker >/dev/null 2>&1; then
  echo "Docker не найден — устанавливаю..."
  curl -fsSL https://get.docker.com | sh
  systemctl enable --now docker || true
fi
# нужен compose (v2-плагин); если его нет, а есть только docker-compose v1 — ок, иначе ставим плагин
if ! docker compose version >/dev/null 2>&1 && ! command -v docker-compose >/dev/null 2>&1; then
  echo "Docker Compose не найден — устанавливаю плагин..."
  (apt-get update -y && apt-get install -y docker-compose-plugin) >/dev/null 2>&1 || curl -fsSL https://get.docker.com | sh
fi
if command -v ufw >/dev/null 2>&1; then
  ufw allow 80/tcp  >/dev/null 2>&1 || true
  ufw allow 443/tcp >/dev/null 2>&1 || true
  ufw allow 8080/tcp >/dev/null 2>&1 || true
fi
REMOTE

# 4) Копируем файлы (deploy.sh и deploy.env на сервер НЕ уезжают)
echo "==> Копирую файлы сайта..."
rsync -az --delete -e "ssh $SSH_OPTS -o BatchMode=yes" \
  --exclude '.git' --exclude '.DS_Store' --exclude '**/.DS_Store' \
  --exclude 'deploy.sh' --exclude 'deploy.env' \
  ./ "$TARGET:$REMOTE_DIR/"

# 5) Сборка и запуск с автопроверкой портов 80/443.
#    WITH_PROXY=auto (по умолчанию) — скрипт сам решит: свободны 80/443 → поднять домен (Caddy),
#    заняты соседним проектом → оставить только :8080.
#    Можно форсировать: WITH_PROXY=1 (включить домен) или WITH_PROXY=0 (только :8080).
WITH_PROXY="${WITH_PROXY:-auto}"
echo "==> Запускаю Docker (с проверкой портов)..."
$SSH "WITH_PROXY='$WITH_PROXY' REMOTE_DIR='$REMOTE_DIR' bash -s" <<'REMOTE'
set -e
export PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH
cd "$REMOTE_DIR"

# определяем рабочую команду compose (v2-плагин или v1 docker-compose)
if docker compose version >/dev/null 2>&1; then DC="docker compose"
elif command -v docker-compose >/dev/null 2>&1; then DC="docker-compose"
else echo "ОШИБКА: docker compose не найден на сервере"; exit 1; fi
echo ">> Использую: $DC"

# гасим только НАШ проект (имя проекта = имя папки), соседний не трогаем
$DC down --remove-orphans 2>/dev/null || true

port_busy() {
  command -v ss >/dev/null 2>&1 && ss -ltnH "sport = :$1" 2>/dev/null | grep -q . && return 0
  docker ps --format '{{.Ports}}' 2>/dev/null | grep -qE ":$1->" && return 0
  return 1
}

USE_PROXY=0
case "$WITH_PROXY" in
  1) USE_PROXY=1 ;;
  0) USE_PROXY=0 ;;
  *) if port_busy 80 || port_busy 443; then USE_PROXY=0; else USE_PROXY=1; fi ;;
esac

echo ">> Пересобираю образ сайта без кэша..."
$DC build --no-cache web

if [ "$USE_PROXY" = "1" ]; then
  echo ">> Порты 80/443 свободны → поднимаю сайт + HTTPS-домен (Caddy)."
  $DC --profile proxy up -d --force-recreate --remove-orphans
else
  echo ">> Порты 80/443 заняты соседним проектом (или домен выключен) → поднимаю только сайт на :8080."
  echo ">> Когда захотите домен на этом сервере — нужен общий реверс-прокси на оба сайта (напишите мне)."
  $DC up -d --force-recreate --remove-orphans
fi

echo ">> Запущенные контейнеры этого проекта:"
$DC ps

echo ">> Проверка отдачи главной страницы (должно быть Content-Type: text/html):"
sleep 2
( curl -sI http://localhost:8080/ 2>/dev/null | grep -iE '^(HTTP|content-type)' ) \
  || ( wget -S -qO /dev/null http://localhost:8080/ 2>&1 | grep -iE 'HTTP/|Content-Type' ) \
  || echo "   (не удалось проверить curl/wget — откройте в браузере)"
REMOTE

echo ""
echo "✅ Деплой завершён!"
echo "   Сайт по IP:  http://$SERVER_IP:8080"
echo "   Домен:       https://ooo-am-service.ru — заработает, если скрипт включил Caddy (см. вывод выше)"
echo "                и когда DNS укажет на сервер. Лог SSL: ssh $TARGET 'cd $REMOTE_DIR && docker compose logs caddy'"
