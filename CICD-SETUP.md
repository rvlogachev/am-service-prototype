# CI/CD на GitLab — авто-деплой при пуше в main

При каждом пуше в ветку `main` GitLab-раннер по SSH копирует сайт в
`/opt/sites/site2` на сервере `89.110.96.8` и перезагружает Caddy.
Пайплайн — в `.gitlab-ci.yml`.

Выполните шаги один раз. Все команды — на вашем компьютере, в папке проекта.

---

## 1. Отдельный SSH-ключ для CI
Не используем личный ключ — заводим выделенный ключ деплоя (без пароля):

```bash
ssh-keygen -t ed25519 -f ~/ci_deploy_key -N "" -C "gitlab-ci-deploy"

# добавляем ПУБЛИЧНЫЙ ключ на сервер
ssh root@89.110.96.8 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys" < ~/ci_deploy_key.pub
echo "Публичный ключ добавлен на сервер."
```

---

## 2. Создать проект на GitLab
Вариант А — через сайт: gitlab.com → New project → Create blank project
(назовите, например, `ooo-am-service`, Visibility — Private). Скопируйте его SSH-URL
вида `git@gitlab.com:USERNAME/ooo-am-service.git`.

Вариант Б — через CLI (если установлен `glab`):
```bash
glab auth login
glab repo create ooo-am-service --private
```

---

## 3. Добавить переменные CI/CD
В проекте: **Settings → CI/CD → Variables → Add variable**. Создайте две:

| Key | Value | Флаги |
|-----|-------|-------|
| `SSH_PRIVATE_KEY` | весь приватный ключ (вывод `cat ~/ci_deploy_key`) | Protected, **снять** Masked, тип Variable |
| `SERVER_IP` | `89.110.96.8` | Protected |

Приватный ключ показать так:
```bash
cat ~/ci_deploy_key
```
Скопируйте всё целиком, включая строки `-----BEGIN...` и `-----END...`.

> «Protected» означает, что переменные доступны только на защищённых ветках.
> Убедитесь, что ветка `main` защищена (Settings → Repository → Protected branches),
> либо снимите флаг Protected у переменных.

---

## 4. Запушить проект
```bash
cd "путь/к/папке/проекта"     # там, где лежит index.html
git init
git branch -M main
git add .
git commit -m "Сайт ООО АМ Сервис + CI/CD"
git remote add origin git@gitlab.com:USERNAME/ooo-am-service.git
git push -u origin main
```

Пуш сразу запустит пайплайн (вкладка **Build → Pipelines**). Через ~1 минуту
сайт на сервере обновится. Дальше — просто `git push`, и деплой произойдёт сам.

---

## Что НЕ попадёт в репозиторий (защита секретов)
`.gitignore` исключает `*.env` (в т.ч. `deploy.env`, `server2.env` с паролями),
SSH-ключи и временные файлы. Проверьте перед первым коммитом:
```bash
git status --porcelain | grep -iE '\.env|ci_deploy_key|id_ed25519' && echo "!! СЕКРЕТ В ИНДЕКСЕ — НЕ КОММИТИТЬ" || echo "секретов в индексе нет — ок"
```

## Как это работает
- `.gitlab-ci.yml` → job `deploy_site` на ветке `main`;
- раннер ставит ssh/rsync, подключается ключом из `SSH_PRIVATE_KEY`;
- `rsync --delete` синхронизирует файлы сайта в `/opt/sites/site2`
  (служебные файлы — скрипты, конфиги, доки, `*.env` — исключены);
- `caddy reload` подхватывает изменения без простоя.

## Откат
Откатить = запушить предыдущий коммит (`git revert` или `git push` нужной версии).
История в Git — это и есть бэкап сайта.
