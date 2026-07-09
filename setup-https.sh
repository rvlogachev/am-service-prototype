#!/usr/bin/env bash
# Подключает домен ooo-am-service.ru (HTTPS, Let's Encrypt) к УЖЕ работающему
# Caddy соседнего проекта (контейнер am-service), не трогая его сайт .рф.
# Запускать со своего компьютера:  bash setup-https.sh
set -euo pipefail
cd "$(dirname "$0")"
[ -f deploy.env ] && source deploy.env
SERVER_USER="${SERVER_USER:-root}"
SERVER_IP="${SERVER_IP:-89.124.89.232}"
TARGET="$SERVER_USER@$SERVER_IP"
SSH="ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes $TARGET"

echo "==> Настраиваю HTTPS для ooo-am-service.ru через Caddy соседа..."
$SSH 'bash -s' <<'REMOTE'
set -e
PROXY=am-service            # контейнер-Caddy соседа (держит 80/443)
SITE=am-service-prototype   # наш контейнер с сайтом (порт 80 внутри)
NET=shared-web

# 1) Общая сеть, чтобы Caddy соседа видел наш контейнер по имени
docker network create "$NET" 2>/dev/null || true
docker network connect "$NET" "$PROXY" 2>/dev/null || true
docker network connect "$NET" "$SITE"  2>/dev/null || true

# 2) Берём текущий Caddyfile соседа и ДОБАВЛЯЕМ наш домен (если ещё не добавлен)
docker cp "$PROXY":/etc/caddy/Caddyfile /tmp/Caddyfile.cur
if grep -q "ooo-am-service.ru" /tmp/Caddyfile.cur; then
  echo ">> Блок для ooo-am-service.ru уже есть — оставляю как есть."
else
  cat >> /tmp/Caddyfile.cur <<'EOF'

# === Сайт ООО АМ Сервис (.ru) — добавлено автоматически ===
ooo-am-service.ru {
    reverse_proxy am-service-prototype:80
    encode gzip
}
www.ooo-am-service.ru {
    redir https://ooo-am-service.ru{uri} permanent
}
EOF
  docker cp /tmp/Caddyfile.cur "$PROXY":/etc/caddy/Caddyfile
  echo ">> Домен добавлен в Caddyfile."
fi

# 3) Проверяем и применяем конфиг без простоя
echo ">> Проверяю конфиг..."
docker exec "$PROXY" caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
echo ">> Перезагружаю Caddy..."
docker exec "$PROXY" caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile

echo ">> Готово. Текущие домены в Caddyfile:"
grep -E "\{$|service" /tmp/Caddyfile.cur | sed 's/{//' | grep -vE "reverse_proxy|redir|encode|header|root|file_server|try_files|@|Cache|Strict|X-|Referrer|-Server" || true
REMOTE

echo ""
echo "✅ Настроено. Через 10–60 секунд Caddy выпустит сертификат."
echo "   Проверка:  https://ooo-am-service.ru"
echo "   Лог SSL:   ssh $TARGET 'docker logs --tail 50 am-service'"
