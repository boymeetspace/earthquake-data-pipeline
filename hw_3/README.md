# дз3. аналитическая витрина и дашборд

продолжение дз2 по сбору и обработке данных о землетрясениях из usgs api

цель работы: создать витрину и дашборд для анализа количества землетрясений, их динамики по дням и магнитуды

## витрина

источник данных: ods.earthquakes

структура пайплайна: usgs api > raw > ods > dm > superset

витрина dm.earthquake_daily_stats хранит следующие поля:

- event_date: дата события в utc
- magnitude_group: категория магнитуды
- earthquake_count: количество событий
- max_magnitude: максимальная магнитуда

одна строка соответствует дате и категории магнитуды. эти два поля образуют составной ключ

категории магнитуды: меньше 2, от 2 до 4, от 4 до 6, от 6 и выше. отсутствующая магнитуда относится к unknown. верхние границы интервалов не включаются

в витрину попадают только землетрясения с заполненной датой. обновление идет через полный пересчёт таблицы с использованием truncate и insert

## запуск

для работы нужен docker

```bash
git clone https://github.com/boymeetspace/earthquake-data-pipeline.git
cd earthquake-data-pipeline
```

если нет файла .env, создать его из .env.example и заполнить

```bash
docker compose up -d --wait postgres
```

если ods ещё не заполнен, запустить пайплайн из дз2:

```bash
docker compose exec -T postgres psql -U earthquake_user -d earthquakes_db < hw_2/sql/01_create_layers.sql

cd hw_2
docker compose --env-file ../.env up -d --build
```

открыть http://localhost:8080, запустить earthquake_usgs_pipeline и ждать пока звериштся

вернуться в корень проекта:

```bash
cd ..
```

создание витрины и проверки:

```bash
docker compose exec -T postgres psql -U earthquake_user -d earthquakes_db -v ON_ERROR_STOP=1 < hw_3/sql/01_create_mart.sql

docker compose exec -T postgres psql -U earthquake_user -d earthquakes_db -v ON_ERROR_STOP=1 < hw_3/sql/02_quality_checks.sql
```

просмотр витрины:

```bash
docker compose exec -T postgres psql -U earthquake_user -d earthquakes_db -c "SELECT * FROM dm.earthquake_daily_stats;"
```

## superset

```bash
cd hw_3
```

если файла .env ещё нет:

```bash
printf 'SUPERSET_SECRET_KEY=%s\nSUPERSET_ADMIN_PASSWORD=%s\n' "$(openssl rand -hex 32)" "$(openssl rand -hex 12)" > .env
```

```bash
docker compose build

docker compose run --rm superset sh -c '
superset db upgrade &&
superset fab create-admin --username admin --firstname Admin --lastname User --email admin@example.com --password "$SUPERSET_ADMIN_PASSWORD" &&
superset init
'

docker compose up -d
```

дашборд http://localhost:13000

логин admin, пароль из hw_3/.env

подключение к postgresql:

- host: postgres
- port: 5432
- database: earthquakes_db
- user: earthquake_user
- password: из корневого .env

dataset: dm.earthquake_daily_stats

визуализации:

- big number: sum(earthquake_count)
- big number: max(max_magnitude)
- line chart: количество событий по дням
- bar chart: количество событий по категориям магнитуды

фильтр magnitude_group применяется ко всем графикам

## результаты

данные за 1–7 декабря 2026 года:

- 23 строки витрины
- 2902 землетрясения
- максимальная магнитуда 6.4

проверки структуры и показателей прошли. после повторного построения контрольная сумма не менялаь

![quality checks](screenshots/quality_checks.jpg)

![dashboard](screenshots/dashboard.jpg)

при выборе категории 2-4 получено 913 землетрясений с максимальной магнитудой 3.9

![filtered dashboard](screenshots/dashboard_filtered.jpg)

![sql comparison](screenshots/bi_sql_comparison.jpg)

результаты дашборда и sql совпадают. при повторной загрузке из usgs показатели могут менятбся