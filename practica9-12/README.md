# Practices 9, 10, 11 and 12 · Gestorix (ESCOM-IPN, Team Catscoms)

[![CI Practicas 9-12 (Gestorix)](https://github.com/pablo140706/Catscoms/actions/workflows/ci-practica9-12.yml/badge.svg)](https://github.com/pablo140706/Catscoms/actions/workflows/ci-practica9-12.yml)

**Run everything with one command** (Docker Desktop / Docker Engine with Compose v2), without any user interaction:

```bash
cd practica9-12 && docker compose up --abort-on-container-exit --exit-code-from runner
```

**What this single command does:**
1. Starts PostgreSQL 17 and rebuilds the `gestorix` database from scratch via `recrear-base.sh` (`DROP DATABASE` / `CREATE DATABASE`, loads 90 flat SAES rows, applies numbered migrations `001`–`006` creating tables, roles, views, the 120k-row performance table and index, triggers, and `SECURITY DEFINER` stored procedures).
2. Runs all **27 team queries** (`consultas/01-*.sql` – `27-*.sql`) and all **9 individual member queries** (`integrantes/*/*.sql`), printing each domain question and its verified result in order.
3. Loads `universidad_avanzada` (2027-1 revision), runs questions **21–40** (`cuestionario-21-40.sql`), and executes `pruebas/01-triggers-universidad.sql` on a clean copy `universidad_avanzada_copia`.
4. Executes all Gestorix test suites (`pruebas/00`, `02`, `03`, `04`, `05`) and exits with code `0` (or non-zero immediately if any query or assertion fails). All output is saved to `evidencias/salida-del-contenedor.txt`.

---

## Repository structure (`practica9-12/`)

| File / Directory | Content |
|---|---|
| [`compose.yaml`](compose.yaml) / [`.env.example`](.env.example) | One-command container orchestration and test credentials |
| [`recrear-base.sh`](recrear-base.sh) / [`correr-todo.sh`](correr-todo.sh) | Clean database rebuild (Ex. 2.1) and master non-interactive runner (Part 5) |
| [`calculo.md`](calculo.md) | Part 1: 5 TRC queries, 1 DRC comparison, and division in Algebra / TRC / SQL |
| [`portabilidad.md`](portabilidad.md) | Part 2: 2nd rebuild log, 3 views + role security, MariaDB 11 portability, batch transaction |
| [`consultas.md`](consultas.md) | Part 3: 27 SQL queries on Gestorix (Ex. 3.1) + 3 analytical queries on `datawarehouse` (Ex. 3.4) |
| [`cuestionario-21-40.sql`](cuestionario-21-40.sql) / [`cuestionario-21-40.md`](cuestionario-21-40.md) | Part 3.2: Questions 21–40 on `universidad_avanzada` (2027-1) |
| [`rendimiento.md`](rendimiento.md) | Part 3.3: `EXPLAIN (ANALYZE, BUFFERS)` before/after index on 120,000 rows |
| [`consultas-sismos.sql`](consultas-sismos.sql) | Part 3.4: 3 analytical queries on the assigned seismic `datawarehouse` |
| [`disparadores.md`](disparadores.md) | Part 4: `universidad_avanzada` cascade triggers (Ex. 4.1) & 3 Gestorix triggers (Ex. 4.2) |
| [`procedimientos.md`](procedimientos.md) | Part 4: `SECURITY DEFINER` procedures (Ex. 4.3) & updated permissions matrix (Ex. 4.4) |
| [`migraciones/`](migraciones/) | Numbered PostgreSQL migrations (`001`–`006`) + `portabilidad-mariadb.sql` |
| [`consultas/`](consultas/) | 27 numbered SQL queries executed by the container |
| [`pruebas/`](pruebas/) | Automated verification scripts (`00`–`05`) |
| [`integrantes/`](integrantes/) | Signed individual work (`pablo-mora.md`, `emiliano-estrada.md`, `david-espinosa.md`) and `.sql` files |
| [`evidencias/`](evidencias/) | Container logs, 2nd rebuild run log, seismic DW output, and RelaX screenshots |
| [`../.github/workflows/ci-practica9-12.yml`](../.github/workflows/ci-practica9-12.yml) | GitHub Actions workflow triggered on Pull Requests and pushes |

---

## Continuous Integration (GitHub Actions)

The workflow `.github/workflows/ci-practica9-12.yml` runs automatically on every Pull Request against `main`:

- **Failed Pull Request (workflow verification):** [PR #14 — Prueba CI: flujo fallido](https://github.com/pablo140706/Catscoms/pull/14) (`test/ci-fallido` → `main`, closed without merging).

  ![Failed CI Pull Request #14](../evidencias/ci-pr-fallido.jpg)

- **Passed Pull Request (approved and merged to `main`):** [PR #15 — Practica 9-12](https://github.com/pablo140706/Catscoms/pull/15) (`practica9-12` → `main`, all checks passed).

  ![Passed CI Pull Request #15](../evidencias/ci-pr-aprobado.jpg)
  
## Generative AI Declaration

In accordance with the assignment guidelines, the team declares the use of generative AI assistance (**Antigravity**) for drafting SQL migrations, test scripts, Docker/GitHub Actions configuration, and Markdown documentation structure. All SQL statements, `EXPLAIN ANALYZE` plans, row counts, MariaDB portability checks, and trigger/procedure assertions were executed directly against real PostgreSQL 17 and MariaDB 11 instances, and the reported results correspond verbatim to the outputs produced by those database engines.
