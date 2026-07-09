#!/usr/bin/env bash
# Шаг 1 миграции: убрать домен ooo-am-service.ru с Caddy СТАРОГО сервера (89.124.89.232),
# чтобы он перестал конкурировать за сертификат с новым сервером. .рф-сайт не трогаем.
set -euo pipefail
cd "$(dirname "$0")"
[ -f deploy.env ] && source deploy.env
SERVER_IP="${SERVER_IP:-89.124.89.232}"
TARGET="${SERVER_USER:-root}@$SERVER_IP"
SSH="ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes $TARGET"

echo "==> Убираю ooo-am-service.ru из Caddy старого сервера..."
$SSH 'bash -s' <<'REMOTE'
set -e
PROXY=am-service
TS=$(date +%Y%m%d-%H%M%S)
docker cp "$PROXY":/etc/caddy/Caddyfile /tmp/cf.$TS
cp /tmp/cf.$TS /tmp/cf.$TS.bak
echo ">> Бэкап Caddyfile: /tmp/cf.$TS.bak (на сервере)"

# 1) удаляем наш добавленный блок от маркера до конца файла
perl -0777 -pe 's/\n?#\s*===\s*Сайт ООО АМ Сервис.*\z//s' -i /tmp/cf.$TS
# 2) подстраховка: удаляем возможные блоки ooo-am-service.ru {...} и www...{...}
perl -0777 -pe 's/\n?(?:www\.)?ooo-am-service\.ru\s*\{[^}]*\}\n?//gs' -i /tmp/cf.$TS

docker cp /tmp/cf.$TS "$PROXY":/etc/caddy/Caddyfile

echo ">> Проверяю конфиг..."
if docker exec "$PROXY" caddy validate --adapter caddyfile --config /etc/caddy/Caddyfile 2>/tmp/cv; then
  docker exec "$PROXY" caddy reload --adapter caddyfile --config /etc/caddy/Caddyfile
  echo ">> Caddy старого сервера перезагружен."
else
  echo "!! Конфиг невалиден — откатываю."; tail -15 /tmp/cv
  docker cp /tmp/cf.$TS.bak "$PROXY":/etc/caddy/Caddyfile
  docker exec "$PROXY" caddy reload --adapter caddyfile --config /etc/caddy/Caddyfile || true
  exit 1
fi

echo -n ">> Упоминания нашего домена в конфиге старого сервера (должно быть 0): "
docker exec "$PROXY" grep -c ooo-am-service /etc/caddy/Caddyfile || true
echo ">> Домены, оставшиеся на старом сервере:"
docker exec "$PROXY" grep -E '^[a-z0-9.x-]+ \{' /etc/caddy/Caddyfile | sed 's/ {//' || true
REMOTE

echo ""
echo "✅ Шаг 1 готов. Старый сервер больше не претендует на ooo-am-service.ru."
echo "   Дальше — Шаг 2: убедиться, что новый сервер выпустил сертификат."
