# CoffeeChain — Сервис сети кофеен

Демонстрационный веб-сервис к базе данных сети кофеен «CoffeeChain». Создано в рамках учебных проектов по дисциплинам «Облачные сервера» и «Базы данных». На данный момент не активен, поэтому все IP скрыты.

## Назначение сервиса и основные возможности

Сервис предоставляет единый веб-интерфейс для работы с сетью из 15 кофеен.

Возможности:
- Просмотр списка кофеен и их меню (категории, цены, калорийность).
- Оформление заказа с автоматической проверкой остатков ингредиентов на складе конкретной кофейни. При нехватке — заказ не создаётся, возвращается ошибка 400.
- Списание ингредиентов со склада при успешном оформлении.
- Аналитический дашборд: выручка по кофейням, топ-10 продуктов, ингредиенты ниже минимального порога, статистика заказов по статусам.
- Интерактивная документация API (Swagger UI) по адресу /docs.

Стек приложения: Python 3.14, FastAPI, Uvicorn, psycopg v3, PostgreSQL, Nginx, systemd.

## Сценарий работы сервиса

1. Пользователь открывает http://<PUBLIC_IP>/ — видит главную страницу с описанием сервиса и навигацией.
2. Переходит в раздел «Оформить заказ» (/static/order.html).
3. В выпадающем списке выбирает кофейню → через GET /api/menu/{shop_id} загружается её меню.
4. Клик по карточке товара добавляет его в корзину; количество регулируется кнопками +/-.
5. Выбирается способ оплаты (наличные / карта / бонусы / смешанный) и нажимается «Оформить заказ».
6. Фронт отправляет POST /api/orders/. Бэкенд:
   - собирает потребность в ингредиентах по таблице recipes;
   - сверяет её с таблицей shop_ingredients;
   - если хватает — создаёт запись в orders и order_items, списывает остатки;
   - если нет — возвращает 400 Bad Request с указанием дефицитного ингредиента.
7. Пользователь видит подтверждение с номером заказа и итоговой суммой.
8. В разделе «Аналитика» (/static/analytics.html) доступны 4 вкладки с отчётами по сети.

## Используемые компоненты облачной инфраструктуры Selectel

- Виртуальный сервер (IaaS): хостинг приложения (FastAPI + Nginx). Ubuntu 22.04, 1 vCPU, 1 ГБ RAM, 5 ГБ SSD, имя coffee-app-vm.
- Managed PostgreSQL (PaaS): хранение данных сервиса. Кластер coffee_claster, регион Москва ru-6.
- Security Groups: разграничение доступа к ВМ и БД.
- Облачный роутер: маршрутизация и применение Security Groups, привязан к подсети ВМ и кластеру БД.
- Публичный IP: точка входа для пользователей, 1 адрес закреплён за ВМ.
- Веб-приложение: FastAPI + HTML/CSS/JS фронтенд, REST API + статические страницы.

Правила Security Group coffee-service-sg:
- Ingress TCP 22 от <MY_IP>/32 — SSH только с моего адреса.
- Ingress TCP 80 от 0.0.0.0/0 — HTTP-доступ к веб-сервису.
- Ingress TCP 6432 от <PRIVATE_IP_VM>/32 — PostgreSQL только от ВМ.
- Egress Any — исходящий трафик (apt, pip).

## Архитектура решения

Пользователь (браузер) :80 → ВМ (IaaS) → Nginx :80 → FastAPI/Uvicorn :8000 (localhost) → Managed PostgreSQL :6432 (приватная сеть + SSL + Security Groups).

Nginx работает как reverse proxy, принимает HTTP-запросы на публичный IP и передаёт их на локальный Uvicorn. FastAPI подключается к Managed PostgreSQL по внутреннему хосту через приватную сеть Selectel с обязательным TLS (sslmode=require). systemd-юнит coffee.service обеспечивает автозапуск и перезапуск приложения.

Структура проекта на ВМ:
/opt/coffee-service/
├── app/
│   ├── main.py            — инициализация FastAPI, подключение роутеров
│   ├── database.py        — get_connection() через psycopg v3
│   ├── models.py          — Pydantic-схемы запросов/ответов
│   └── routers/
│       ├── shops.py       — GET /api/shops
│       ├── menu.py        — GET /api/menu/{shop_id}
│       ├── orders.py      — POST /api/orders/ + проверка склада
│       ├── analytics.py   — GET /api/analytics/*
│       └── clients.py     — GET /api/clients/
├── static/
│   ├── index.html         — главная
│   ├── order.html         — корзина + оформление
│   └── analytics.html     — дашборд (4 вкладки)
├── .env                   — DATABASE_URL (не в git)
├── requirements.txt
└── README.md              — этот файл

Структура БД (13 таблиц): coffee_shops, products, shop_menu, ingredients, shop_ingredients, recipes, employees, shifts, clients, loyalty_accounts, orders, order_items, supply_requests.

Объём данных: 15 кофеен, 120 продуктов, 60 ингредиентов, 200 клиентов, 900 заказов, ~2700 позиций заказов.

## 5. Взаимодействие компонентов

1. Клиент → ВМ. Браузер отправляет HTTP-запрос на публичный IP ВМ, порт 80. Правило Security Group allow-http пропускает трафик от 0.0.0.0/0.
2. Nginx → FastAPI. Nginx работает как reverse proxy: принимает запрос на :80 и передаёт его на 127.0.0.1:8000, где слушает Uvicorn с FastAPI. Оба процесса на одной ВМ, трафик не покидает её.
3. FastAPI → PostgreSQL. Приложение использует psycopg.connect() со строкой из .env.
   Соединение идёт по приватной сети Selectel (не через интернет) с обязательным TLS. Правило Security Group разрешает порт 6432 только с приватного IP ВМ — прямой доступ к БД извне невозможен.
4. Автозапуск. systemd-юнит coffee.service запускает Uvicorn при загрузке ОС и перезапускает при падении (Restart=always). Nginx управляется стандартным nginx.service.
5. Изоляция секретов. Пароль БД хранится только в файле .env на ВМ, права на файл ограничены (chmod 600), в код не попадает.

## IP-адрес, по которому доступен сервис

- http://<PUBLIC_IP>/ — главная страница
- http://<PUBLIC_IP>/static/order.html — оформление заказа
- http://<PUBLIC_IP>/static/analytics.html — аналитический дашборд
- http://<PUBLIC_IP>/docs — Swagger UI (API)
- http://<PUBLIC_IP>/README.md — эта документация

## Ключевые эндпоинты API

- GET /api/shops — список кофеен (id, name, city)
- GET /api/menu/{shop_id} — меню кофейни с ценами и калорийностью
- POST /api/orders/ — создание заказа с проверкой склада
- GET /api/clients/ — список клиентов
- GET /api/analytics/revenue — выручка по кофейням (выданные заказы)
- GET /api/analytics/top-products — топ-10 продуктов по количеству
- GET /api/analytics/low-stock — ингредиенты ниже минимального остатка
- GET /api/analytics/orders-stats — статистика заказов по статусам

Пример успешного POST /api/orders/:
{"shop_id": 1, "payment_method": "карта", "items": [{"product_id": 1, "quantity": 2}]}
Ответ 200: {"order_id": 901, "total": 600.00, "status": "готовится"}
Ответ 400: {"detail": "Недостаточно ингредиента #3 на складе"}

## Как запустить

1. Создать ВМ и Managed PostgreSQL в одной подсети Selectel.
2. Создать Security Group с правилами из раздела 3.
3. Загрузить SQL-скрипты на ВМ и выполнить через psql.
4. Установить зависимости: sudo apt install -y python3 python3-venv nginx; python3 -m venv venv; pip install -r requirements.txt.
5. Создать .env с DATABASE_URL.
6. Настроить systemd-юнит coffee.service и конфиг nginx.
7. sudo systemctl enable --now coffee; sudo systemctl reload nginx.

## 10. Примечания

- Проект учебный. После защиты все облачные ресурсы (ВМ, кластер БД, роутер, IP) будут удалены, чтобы не оплачивать следующий расчётный период.
- Фронтенд реализован на статическом HTML + vanilla JS без сборщика — по требованиям курса это допустимо.
- Проверка склада выполняется в одном SQL-соединении; в production-сценарии потребовалась бы транзакция с блокировкой строк (SELECT ... FOR UPDATE) для защиты от гонок.

Проект выполнен: декабрь 2026. Курс «Облачные технологии», Selectel.
README_EOF
