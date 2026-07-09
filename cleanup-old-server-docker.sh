#!/usr/bin/env bash
# Финальная чистка СТАРОГО сервера (89.124.89.232) после миграции на новый.
# Удаляет ТОЛЬКО наше: контейнер сайта на :8080, временную сеть shared-web,
# наш docker-образ и папку проекта. Соседний .рф-контейнер (am-service) НЕ трогает.
set -euo pipefail
cd "$(dirname "$0")"
[ -f deploy.env ] && source deploy.env
SERVER_IP="${SERVER_IP:-89.124.89.232}"
TARGET="${SERVER_USER:-root}@$SERVER_IP"
SSH="ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes $TARGET"

echo "==> Чищу старый сервер ($SERVER_IP)..."
$SSH 'bash -s' <<'REMOTE'
set -e
export PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH
DIR=/opt/am-service-website
NET=shared-web
NEIGHBOR=am-service          # .рф-контейнер — не трогаем, только отцепим от временной сети

# команда compose (v2 или v1)
if docker compose version >/dev/null 2>&1; then DC="docker compose"
elif command -v docker-compose >/dev/null 2>&1; then DC="docker-compose"
else DC=""; fi

# 1) Останавливаем и удаляем наш проект (контейнер + его сеть)
if [ -n "$DC" ] && [ -d "$DIR" ]; then
  echo ">> Останавливаю наш контейнер..."
  ( cd "$DIR" && $DC down --remove-orphans ) || true
fi
# подстраховка, если контейнер остался
docker rm -f am-service-prototype 2>/dev/null || true

# 2) Убираем временную сеть shared-web (сначала отцепим соседа, если подключён)
docker network disconnect -f "$NET" "$NEIGHBOR" 2>/dev/null || true
docker network rm "$NET" 2>/dev/null || true

# 3) Удаляем наш образ и папку проекта
docker image rm am-service-prototype 2>/dev/null || true
rm -rf "$DIR" 2>/dev/null || true

echo ""
echo ">> Готово. Проверка, что сосед (.рф) жив и работает:"
docker ps --format '{{.Names}} | {{.Image}} | {{.Ports}}'
echo ">> Сети:"
docker network ls --format '{{.Name}}' | grep -E 'shared-web|am-service' || echo "   временных сетей нашего проекта нет"
REMOTE

echo ""
echo "✅ Старый сервер очищен от нашего проекта. Соседний .рф-сайт не затронут."
