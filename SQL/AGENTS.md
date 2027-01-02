# SQL

Applies to `SQL/`. The query rules below also hold for DM code anywhere; the root guide repeats the essential ones. The repo-wide rules are in the root [`AGENTS.md`](../AGENTS.md); the query rules in [`.github/CONTRIBUTING.md`](../.github/CONTRIBUTING.md#sql) (Russian) still hold.

## Schema changes

The database is MariaDB/MySQL. A schema change touches all of these in one PR:

1. `SQL/updates/<N>-<N+1>.sql`: the migration from the current version `N`. New migrations are `.sql` only; `tools/ci/generate_sql_scripts.py` treats `.py` files as a fixed historical exception.
2. [`paradise_schema.sql`](paradise_schema.sql): the full schema, so a fresh install matches a migrated one.
3. `SQL_VERSION` in [`code/__DEFINES/configuration.dm`](../code/__DEFINES/configuration.dm).
4. `DB_VERSION` in [`config/dbconfig.txt`](../config/dbconfig.txt). The `sql_version` unit test fails when it differs from `SQL_VERSION`. CI loads [`tools/ci/dbconfig.txt`](../tools/ci/dbconfig.txt) as `config/overrides.txt`; it holds no `DB_VERSION`.

[CI](../.github/workflows/run_unit_tests.yml) starts MySQL and validates the migration chain from version zero. It then recreates the test database from the full schema before running the server. Keep both paths in sync. [SQL validation script generator](../tools/ci/generate_sql_scripts.py)

## Queries in DM

- Values go only as `:name` arguments: `SSdbcore.NewQuery("... WHERE ckey = :ckey", list("ckey" = ckey))`. Table names come from `format_table_name()`. Never interpolate a value into the query text.
- Name the columns in every `INSERT`.
- Check the result with `if(!query.warn_execute())`, and `qdel()` the query when done, on every return path.
- Queries don't name the database, except through the config values the code already uses.
- `warn_execute()` runs the query async by default: the calling proc sleeps until it finishes, the server doesn't. `async = FALSE` blocks the whole server until the query returns; use it only where the caller must not sleep, with a comment saying why. Many queries in a loop are still slow; batch them.
