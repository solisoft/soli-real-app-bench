# Soli real-app benchmark

A [Soli](https://soli.solisoft.net) port of
[qalainau/laravel-13-real-app-bench](https://github.com/qalainau/laravel-13-real-app-bench):
the same 50-row admin page, from the same rows, so the two can be measured side by side.

`GET /bench/app-page/50` goes through a table of about 200 routes, four
middleware and a graph of six service classes. It reads 50 orders with their
customer and their items (three queries), works out a discount and a tax for
each, and renders an HTML table with two components per row.

## Run it

You need Soli 3.10 or later. SQLite works out of the box:

```bash
cp .env.example .env
echo "SOLI_SESSION_SECRET=$(openssl rand -hex 32)" >> .env
soli db:migrate up
soli db:seed
APP_ENV=production soli serve . --port 8000 --workers 4
```

For PostgreSQL or MySQL, set these in `.env` before `soli db:migrate up`:

```bash
SOLI_DB_ADAPTER=postgres        # or mysql
DATABASE_URL=postgres://user:password@localhost:5432/bench
```

Then measure it as the original does:

```bash
oha -z 10s -c 16 http://127.0.0.1:8000/bench/app-page/50
```

| Path | What it does |
|---|---|
| `/bench/app-page/:rows` | The whole page: routes, middleware, services, database, components, currency |
| `/bench/di?tier=enterprise&subtotal=125000` | Routes, middleware and services, answered as JSON |
| `/bench/blade/:rows` | The table from rows built in memory, without a database |
| `/bench/blade-no-number/:rows` | The same table without the currency formatter |

## Results

`GET /bench/app-page/50` on Soli 3.12.0, the binary published on GitHub, on
2026-12-30. Page cache off: the page is rendered for each request.

| Database | Load | Requests/s | p50 | p99 | Memory |
|---|---|---|---|---|---|
| SQLite | 4 workers, 16 connections | 6,210 | 2.6 ms | 2.9 ms | 58 MB |
| SQLite | 16 workers, 200 connections | 14,860 | 13.5 ms | 14.6 ms | 138 MB |
| PostgreSQL 18 | 4 workers, 16 connections | 4,670 | 3.4 ms | 3.9 ms | 58 MB |
| PostgreSQL 18 | 16 workers, 200 connections | 11,510 | 17.4 ms | 18.4 ms | 139 MB |

Each line is the mean of two runs of 10 seconds with `oha`, less than 1.1 %
apart, after 5 seconds of warm-up. Every answer was a `200`. The machine is a
Ryzen 9 9950X; Soli had 4 cores for 4 workers and 8 cores for 16, and `oha` ran
on the same machine, on 4 cores of its own. PostgreSQL ran there too, free to
use any core. Memory is Soli's alone, without PostgreSQL's.

The original was not run on this machine, so these figures do not compare Soli
with Laravel.

## What is the same

- The tables, their indexes and their rows: 20,000 customers, 20,000 orders, 40,000 items and 200 tags.
- The sums, made on whole cents with the same rounding.
- The HTML that the original's templates give: tags, attributes, classes and text. Only the white space between tags differs.

## What differs

- **Page cache.** Soli gives a page back without rendering it again when a view
  gets the same plain data. Laravel renders each time, so this app turns that
  cache off. `BENCH_PAGE_CACHE=on` turns it back on: say so if you quote a figure
  measured that way.
- **Services.** Laravel's container builds the six classes for each request.
  Soli has no container: the constructors build them, once per request too.
- **Middleware.** A Soli middleware runs before the action. The response header
  and the work after the action are done by the controller's `after_action`.
- **Session.** Laravel's `web` routes start a session, stored in the database by
  default. This app starts none. To compare like with like, run the original
  with `SESSION_DRIVER=array`.
- **`order_tag`.** The table is created but stays empty: no page reads it.
- **Not ported:** the two `POST /bench/validate` routes, the command-line
  workloads and the 200 feature tests.

## Tests

```bash
APP_ENV=test soli db:migrate up
soli test
```

## License

MIT, as the original by Yuichi Okada. See [LICENSE](LICENSE).
