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
