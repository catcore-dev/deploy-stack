# deploy-stack

**Готовый Docker Compose стек для личного облака. Nextcloud + MariaDB + Redis, бэкапы, безопасность.**

Я собрал этот стек для себя — хотел своё облако на Raspberry Pi 5, чтобы файлы были под рукой с любого устройства. Никаких подписок Google Диска, никаких лимитов. Прошёл путь от HTML-прототипа до полноценного продакшн-окружения за 5 итераций.

---

## Что внутри

| Сервис | Что делает |
|--------|-----------|
| **Nextcloud** | Само облако — файлы, календари, контакты |
| **MariaDB 11.4** | База данных для Nextcloud |
| **Redis 7.2** | Кэширование (снимает нагрузку с базы) |
| **Cron** | Фоновые задачи Nextcloud |
| **Nginx** (опционально) | Reverse proxy с HTTPS |
| **Cloudflare Tunnel** (опционально) | Доступ из интернета без открытых портов |

## Почему это работает

Я не просто кинул `docker compose up` и забыл. Тут каждая мелочь продумана:

- **Безопасность**: все контейнеры с `no-new-privileges`, изолированная сеть, UFW + Fail2ban на хосте, пароли через `.env`
- **Отказоустойчивость**: healthcheck'и для каждого сервиса, авто-перезапуск при падении
- **Бэкапы**: systemd timer делает дамп базы каждые 6 часов + rsync файлов. Скрипт восстановления тоже есть
- **Удалённый доступ**: Cloudflare Tunnel (не нужен белый IP) или Tailscale (VPN)

## Быстрый старт

```bash
git clone https://github.com/catcore-dev/deploy-stack.git
cd deploy-stack
cp .env.example .env
# пропишите пароли в .env
nano .env
docker compose up -d
```

Всё. Облако работает на `http://localhost:8081`.

## Бэкапы

```bash
sudo cp systemd/mini-cloud-backup.* /etc/systemd/system/
sudo systemctl enable --now mini-cloud-backup.timer
```

Бэкапы будут складываться в `/srv/mini-cloud/backups/`. Хранятся 14 дней, старые автоматически удаляются.

## Структура репозитория

```
├── docker-compose.yml          # основной стек (4 сервиса)
├── .env.example                # шаблон переменных
├── config/
│   ├── php/uploads.ini         # PHP-лимиты
│   └── nextcloud/              # кастомные конфиги Nextcloud
├── scripts/
│   ├── backup.sh               # бэкап базы + файлов
│   ├── restore.sh              # восстановление
│   ├── healthcheck.sh          # проверка здоровья
│   └── post-install.sh         # первоначальная настройка
├── systemd/                    # systemd unit + timer для бэкапов
├── security/
│   ├── ufw-rules.sh            # правила фаервола
│   └── fail2ban/jail.local     # защита от брутфорса
└── versions/                   # история развития (v1 → v5)
```

## На чём тестировал

- Raspberry Pi 5 (8 GB RAM) — Debian 12 — работает уже полгода без перебоев
- Debian 13 на виртуалке — всё ок
- Ubuntu Server 22.04 — тоже работает

Системные требования скромные: 2 ядра, 2 ГБ RAM, 20 ГБ диск. На RPi 5 всё летает.

## История версий

Стек развивался от статического HTML до продакшена:

1. **v1** — просто HTML-макет, чисто посмотреть как будет выглядеть
2. **v2** — переработанная вёрстка, адаптив под телефоны
3. **v3** — поднял настоящий сервер на Node.js, порт 8081
4. **v4** — добавил Cloudflare Tunnel для доступа извне, PWA
5. **v5** (текущая) — полноценный Docker Compose, MariaDB, Redis, бэкапы, безопасность

Подробно расписано в [VERSIONS.md](versions/VERSIONS.md).

---

## Почему это тут, а не на Яндекс.Диске

Мне надоело платить за подписки и зависеть от чужих серверов. Хотелось:
- Чтобы файлы были физически у меня
- Чтобы работало без интернета в локальной сети
- Чтобы делиться папками с другими устройствами без регистраций
- И чтобы никто не решал за меня, сколько гигабайт мне можно хранить

Стек решил все эти задачи.

---

## English version

This is my personal cloud stack. Docker Compose with Nextcloud, MariaDB 11.4, Redis 7.2, automated backups, and security hardening. Tested on Raspberry Pi 5 running Debian 12.

### Quick start for non-Russian speakers

```bash
git clone https://github.com/catcore-dev/deploy-stack.git
cd deploy-stack
cp .env.example .env    # edit passwords
docker compose up -d
```

Comes with healthchecks, automated db dumps every 6 hours, firewall rules, and Fail2ban config. Built for self-hosting — no subscriptions, no third-party servers, your data stays on your hardware.

---
**Если хотите такое же облако, но не хотите возиться с настройкой — пишите в Telegram. Настрою за 5000 ₽.**
