# Order Insights - My First dbt + Snowflake Project

This project demonstrates an end-to-end analytics workflow using sample
customer and order CSV files. It loads them into Snowflake with dbt, cleans
and joins the data, builds reporting tables, and tests the results. The
customer dimension summarizes order counts and completed spend, while the
order fact table is ready for downstream reporting.

## What dbt does (and does not do)

dbt is primarily a transformation and analytics-engineering tool. In this
example, `dbt seed` loads the CSV files in `seeds/` into Snowflake tables.
`dbt run` then executes SQL models in Snowflake.

A dbt `source()` is different: it names and documents a table that already
exists in the warehouse, usually loaded by another ingestion tool. Declaring a
source does not upload a file or create that table. This project uses seeds as
the file-loading step so it can be run with sample files alone.

## 1. Prerequisites

You need:

- Python 3.10 or newer.
- A Snowflake account, user, role, warehouse, and database that you are allowed
  to use.
- Permission to create tables, views, and schemas in the selected database.
- A Snowflake login that supports browser-based SSO. If your account uses
  another authentication method, update the profile accordingly.

From the project directory, create an environment and install the adapter:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

`dbt-snowflake` installs dbt Core together with the Snowflake adapter.
The virtual environment keeps these Python dependencies isolated from other
projects.

## 2. Configure the Snowflake connection

dbt reads connection profiles from `~/.dbt/profiles.yml`, not from the project
folder. Copy the example profile into that location:

```powershell
New-Item -ItemType Directory -Force "$HOME\.dbt" | Out-Null
Copy-Item .\profiles.yml.example "$HOME\.dbt\profiles.yml"
```

Set the connection values in the PowerShell session before running dbt. Use
your Snowflake account identifier (not the full web URL):

```powershell
$env:SNOWFLAKE_ACCOUNT = "your-account-identifier"
$env:SNOWFLAKE_USER = "your-user"
$env:SNOWFLAKE_ROLE = "your-role"
$env:SNOWFLAKE_WAREHOUSE = "your-warehouse"
$env:SNOWFLAKE_DATABASE = "your-database"
```

The example uses `externalbrowser` authentication so it does not put a
password in the project or profile. These environment variables last only for
the current PowerShell session. For another authentication method, follow your
organization's Snowflake and dbt configuration guidance.

Check that dbt can connect:

```powershell
dbt debug
```

Fix any connection or permission error reported here before continuing.

## 3. Load the sample files

```powershell
dbt seed
```

This uploads `seeds/customers.csv` and `seeds/orders.csv` as Snowflake tables.
The profile's base schema is `ORDER_INSIGHTS`; the seed config adds the `raw`
custom schema, so dbt's default schema naming creates a schema such as
`ORDER_INSIGHTS_RAW` in the configured database. The seed tables are the inputs
to the rest of the project.

Seeds are intended for small, static reference/sample data. For production
file ingestion, use an ingestion process or Snowflake loading mechanism, then
declare the resulting warehouse tables as dbt sources.

## 4. Build staging models

```powershell
dbt run --select path:models/staging
```

The SQL files in `models/staging/` use `{{ ref(...) }}` to refer to the seed
tables. dbt resolves these references to the correct Snowflake relations and
orders work based on dependencies. The models trim and standardize text and
cast IDs, dates, and amounts into useful data types.

Staging models are configured as views. Their custom schema is `staging`, so
they are created in a schema such as `ORDER_INSIGHTS_STAGING`.

## 5. Build reporting models

```powershell
dbt run --select path:models/marts
```

The models in `models/marts/` use the staging models:

- `dim_customers` has one row per customer and summarizes orders and completed
  order amounts.
- `fct_orders` has one row per order with customer attributes for reporting.

These models are configured as tables in a schema such as
`ORDER_INSIGHTS_MARTS`. You can also build every model in dependency order with
`dbt run`.

## 6. Check data quality

```powershell
dbt test
```

The YAML file `models/schema.yml` defines tests. dbt checks that key columns
are present and unique, every order refers to a known customer, and order
statuses belong to the allowed set. Tests execute SQL against the Snowflake
relations and report failures.

To load seeds, build all models, and run tests in one dependency-aware
command, use:

```powershell
dbt build
```

## 7. Explore generated documentation

```powershell
dbt docs generate
dbt docs serve
```

Open the local address printed by dbt. The docs site shows model and column
descriptions, tests, and the dependency graph. Stop the local server with
`Ctrl+C`.

## Project objects and where to learn next

| Object/topic | Where it appears | What to learn |
| --- | --- | --- |
| Project and profile | `dbt_project.yml`, `profiles.yml.example` | Project configuration versus warehouse connection configuration; targets and environment variables. |
| Seeds | `seeds/*.csv` | Loading small, version-controlled CSV inputs with `dbt seed`. |
| Models | `models/**/*.sql` | A model is a SELECT statement that dbt materializes in the warehouse. |
| `ref()` and DAG | Staging and mart SQL | How dbt resolves relations and builds models in dependency order. |
| Materializations | `dbt_project.yml` | Views for staging, tables for marts; later learn incremental models and ephemeral models. |
| Tests | `models/schema.yml` | Generic tests such as `unique`, `not_null`, `relationships`, and `accepted_values`; then learn singular tests. |
| Documentation | SQL descriptions in `models/schema.yml` | Model/column descriptions, generated docs, and lineage. |
| Sources and `source()` | Not needed for this seed-only demo | Declaring pre-existing warehouse tables, source freshness, and source tests. Sources describe inputs; they do not ingest them. |
| Snapshots | `snapshots/` (not used yet) | Tracking changes to mutable source records over time. |
| Macros | `macros/` (not used yet) | Reusing SQL through Jinja and project-specific helpers. |
| Packages | `packages.yml` (not used yet) | Reusing community or internal dbt projects. |
| Hooks, exposures, analyses | Not used yet | Run setup/cleanup SQL, document downstream consumers, and keep exploratory SQL in the project. |
| Environments and deployment | Not configured yet | Separate dev/prod targets, CI checks, scheduling, permissions, and safe production runs. |

## Directory guide

```text
dbt_project.yml              Project configuration and model/seed defaults
profiles.yml.example          Safe connection template; copy to ~/.dbt/
requirements.txt              Python dependency for dbt + Snowflake
seeds/                        Small CSV inputs loaded by dbt seed
models/staging/               Lightly cleaned, source-shaped views
models/marts/                 Business-facing reporting tables
models/schema.yml             Model/column docs and data tests
```

The `target/`, `logs/`, and local profile are generated or machine-specific and
are excluded from version control.
