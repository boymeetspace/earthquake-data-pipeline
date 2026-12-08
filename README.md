# дз-1. etl-пайплайн для данных о землетрясениях

в этой работе я сделал небольшой etl-пайплайн, который получает данные о землетрясениях из открытого api USGS, обрабатывает их и сохраняет в базу данных PostgreSQL

для работы использовал Python, Pandas, Requests, Psycopg2, Docker и Jupyter Notebook

## источник данных

для проекта выбрал USGS Earthquake Catalog API. это открытый источник, который содержит информацию о землетрясениях по всему миру

ссылка на api: [https://earthquake.usgs.gov/fdsnws/event/1/query](https://earthquake.usgs.gov/fdsnws/event/1/query)

данные получаю за последние 7 дней. api возвращает их в формате GeoJSON. так как за один запрос можно получить до 500 записей, для загрузки всего набора используется пагинация

из источника получаю следующие данные:

- id - идентификатор события;
- mag - магнитуда;
- place - место землетрясения;
- time и updated - время события и обновления;
- coordinates - долгота, широта и глубина;
- magType - тип магнитуды;
- felt - количество сообщений;
- alert - уровень предупреждения;
- status - статус события;
- tsunami - признак цунами;
- sig - значимость события;
- net - сеть-источник;
- type - тип события;
- url - ссылка на событие.

пример полученной записи:

```json
{
  "id": "aka2026xuelvn",
  "properties": {
    "mag": 1.7,
    "place": "16 km ENE of Silver Springs, Alaska"
  }
}
```

выбрал этот источник, тк он предоставляет реальные данные, не требует регистрации + позволяет получать актуальную информацию через обычные http-запросы

## база данных

для хранения данных использую PostgreSQL 15, запущенный в Docker

создал схему `stg` и таблицу `earthquakes`

в таблицу записываются 17 полей:

- event_id - TEXT, идентификатор события и первичный ключ;
- magnitude - NUMERIC(5,2), магнитуда;
- place - TEXT, местоположение;
- event_time - TIMESTAMPTZ, время события;
- updated_at - TIMESTAMPTZ, время обновления;
- longitude - DOUBLE PRECISION, долгота;
- latitude - DOUBLE PRECISION, широта;
- depth_km - DOUBLE PRECISION, глубина;
- magnitude_type - TEXT, тип магнитуды;
- felt - INTEGER, количество сообщений;
- alert - TEXT, уровень предупреждения;
- status - TEXT, статус;
- tsunami - BOOLEAN, признак цунами;
- significance - INTEGER, значимость;
- source_network - TEXT, сеть-источник;
- event_type - TEXT, тип события;
- event_url - TEXT, ссылка на событие

## как работает пайплайн

вся работа выполняется в ноутбуке `notebooks/etl.ipynb`

сначала получаю данные из USGS API. затем преобразую их в таблицу Pandas: разделяю координаты, меняю типы данных, обрабатываю пропуски, удаляю дубликаты

после этого подключаюсь к PostgreSQL и загружаю записи в таблицу `stg.earthquakes`

для защиты от повторной загрузки используется `ON CONFLICT DO NOTHING`. поэтому при повторном запуске уже существующие события не дублируются

также добавил обработку ошибок и логирование основных этапов работы

общая схема:

`USGS API - Python - обработка данных - PostgreSQL`

## структура проекта

```text
earthquake-data-pipeline/
├── README.md
├── .gitignore
├── .env.example
├── requirements.txt
├── docker-compose.yml
├── init/
│   └── init.sql
└── notebooks/
    └── etl.ipynb
```

## как запустить проект

1. скачать репозиторий:

```bash
git clone https://github.com/boymeetspace/earthquake-data-pipeline.git
cd earthquake-data-pipeline
```

2. создать файл с настройками:

```bash
cp .env.example .env
```

3. создать виртуальное окружение и установить библиотеки:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

4. запустить PostgreSQL:

```bash
docker compose up -d
```

5. открыть проект в PyCharm, открыть `notebooks/etl.ipynb` и запустить все ячейки сверху вниз, выбрав Python-интерпретатор из `.venv`

6. проверить количество записей в базе:

```bash
docker compose exec postgres psql -U earthquake_user -d earthquakes_db -c "SELECT COUNT(*) FROM stg.earthquakes;"
```

## результат работы

по результатам последнего запуска в базу было загружено 2466 событий

проверка показала:

- всего записей: 2466;
- уникальных событий: 2466;
- дубликатов: 0

повторный запуск пайплайна прошёл успешно, повторные записи не появились

## что можно улучшить

в дальнейшем можно добавить автоматический запуск загрузки через Airflow, настроить регулярное обновление данных, добавить дополнительные проверки качества данных
