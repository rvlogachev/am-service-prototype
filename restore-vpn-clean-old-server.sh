#!/usr/bin/env bash
# Старый сервер (89.124.89.232): убрать остатки веб-проектов (.рф и наш) и поднять VPN.
# ТРОГАЕМ только веб-артефакты. НЕ касаемся amnezia (контейнер, сеть amnezia-dns-net, /opt/amnezia).
set -uo pipefail
cd "$(dirname "$0")"
[ -f deploy.env ] && source deploy.env
SERVER_IP="${SERVER_IP:-89.124.89.232}"
TARGET="${SERVER_USER:-root}@$SERVER_IP"
SSH="ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes $TARGET"

echo "==> Чищу веб-хвосты и поднимаю VPN на $SERVER_IP ..."
$SSH 'bash -s' <<'REMOTE'
export PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH

echo ">> Удаляю веб-контейнеры (если остались)..."
docker rm -f am-service am-service-prototype 2>/dev/null || true

echo ">> Удаляю веб-сети (amnezia-dns-net НЕ трогаю)..."
docker network rm am-service-net shared-web 2>/dev/null || true

echo ">> Удаляю веб-тома Caddy..."
docker volume rm caddy_data caddy_config 2>/dev/null || true

echo ">> Удаляю веб-образы..."
docker image rm am-service-img am-service-prototype caddy:alpine 2>/dev/null || true

echo ">> Удаляю веб-файлы (/opt/amnezia НЕ трогаю)..."
rm -rf /opt/caddy /opt/sites /opt/am-service-website 2>/dev/null || true

echo ">> Поднимаю VPN (amnezia-awg2)..."
docker start amnezia-awg2 || { echo "!! не удалось запустить amnezia-awg2"; docker logs --tail 30 amnezia-awg2; exit 1; }
docker update --restart unless-stopped amnezia-awg2 2>/dev/null || true
sleep 3

echo ""
echo ">> Контейнеры сейчас:"
docker ps -a --format '{{.Names}} | {{.Status}} | {{.Ports}}'
echo ">> Слушаемые порты (кроме локального DNS):"
ss -tulnp 2>/dev/null | grep -vE '127.0.0.53' | grep -E 'LISTEN|UNCONN' | head -20
echo ">> Последние строки лога VPN:"
docker logs --tail 15 amnezia-awg2 2>&1
REMOTE

echo ""
echo "✅ Готово. Веб-хвосты убраны, VPN запущен (amnezia-awg2)."
echo "   Проверьте подключение клиентом AmneziaVPN. Если не коннектится — пришлите вывод выше (порты + лог)."
