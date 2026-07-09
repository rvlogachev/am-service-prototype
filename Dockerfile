# АМ Сервис — статический сайт на nginx
FROM nginx:alpine

# Конфиг nginx (gzip, кэш, заголовки)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Файлы сайта
COPY . /usr/share/nginx/html

# Убираем из выдачи служебные файлы (конфиги, доки) — чтобы не отдавались по http
RUN rm -f \
      /usr/share/nginx/html/Dockerfile \
      /usr/share/nginx/html/docker-compose.yml \
      /usr/share/nginx/html/nginx.conf \
      /usr/share/nginx/html/Caddyfile \
      /usr/share/nginx/html/.dockerignore \
      /usr/share/nginx/html/DEPLOY.md \
      /usr/share/nginx/html/DEPLOY-DOCKER.md \
      "/usr/share/nginx/html/assets/img/КАК-ДОБАВИТЬ-ФОТО.txt" \
    2>/dev/null || true

# Права на чтение для nginx (иначе при исходных правах 600 → 403 Forbidden)
RUN chmod -R a+rX /usr/share/nginx/html

EXPOSE 80
