# Software implementation progress database plan

The Simply catalog joins subject codes to software kinds and named products. Add **one fourth table**, `software_implementations`, for dated progress and quality per **kind, implementation, and target**. This lets the catalog show the same software kind in Simple, a second repository or an integrated provider at different levels of completion. [Three catalog tables](../../data/software_catalog_seed.sql) · [Proposed SQLite schema](../../data/software_implementation_progress_schema.sql) · [Delivery tracker](../../data/software_delivery_plan.sdn)

## Record shape

| Field or relation | Meaning and authority |
|---|---|
| `kind_id` | Required FK to `software_kinds`, with label and subject inherited from the catalog. Do not fork the software-kind dictionary. |
| `product_id` | Optional FK to a named catalog product when it corresponds to the implementation. Proposed deliveries have their own keys and may leave this blank. |
| `implementation_key`, `target_key`, `recorded_at_utc` | Stable implementation/profile key such as `WIFI-HOST`, declared target/profile, and UTC observation time. Together with kind they key an immutable observation. |
| `owner_label`, `repo_state`, `repository_url` | Responsible owner and its existing repository, proposed repo/profile or unassigned state. Qualifying a provider can specify the repo owning the implementation and cite the upstream provider independently. |
| `work_state`, `quality_grade` | Keep implementation progress discrete from quality evidence. States are unassessed, not started, planned, in progress, evidence pending and qualified. Record E0 unconfirmed, E1 foundation, E2 documented functional source, E3 scoped test, E4 clean installed workflow, E5 supported qualification. |
| `evidence_scope`, `evidence_url` | Declared test boundary and link to recorded output, receipt or matrix. E3 and higher require a scope and link. Baseline/design links alone support lower grades. |
| `source_revision`, `artifact_id`, `next_event` | Exact revisions and artifact identity for installed or qualified results, and the next milestone for this scope. Grades E4/E5 require a named target and repo, revision, and artifact. |

A row can carry E3 for a seeded Wi-Fi manager fixture while the physical station and firmware rows are E0. Record a QEMU xHCI pass as its own profile before recording a physical host pass. Record OPNsense itself in the software reference catalog if added, or cite its upstream docs from comparable gateway work. Reference tooling never contributes Simple implementation credit on its own.

## Population and release rules

1. Load the three-table seed into a clean SQLite database. Apply the fourth-table schema. This is additive and uses the existing IDs and foreign keys.
2. Use the current SDN tracker as the initial assessment input. Preserve kind rows and linked work packages, repo provenance and the baseline date. Allocate controlled target keys for fixture, supported physical board, native app host or deployed environment. Keep aggregate/catalog rows explicitly scoped.
3. Append an observation for each changed scope. A promotion incorporates the exact product or repo evidence, observed date, target, runtime/SDK and test outcome. Represent stale or failed results as new observations with updated state and scope. Retain the historical record.
4. Validate every product link against its primary or reviewed secondary kind, normalize repository URLs, resolve work-package keys and reject conflicting duplicates. Keep ambiguous records staged for review. Expose only reviewed evidence and redact credentials, private device IDs and licensed fixtures from public receipts.
5. Importer validates test semantics. E3 requires a passing declared test. E4 requires an independently reproducible installed workflow. E5 requires the published scope’s acceptance, recovery and performance matrix. Derive grade currentness from the exact artifact, target, observation and linked receipt rather than a date-only promotion.
6. Generate subject, kind, repo and work-state projections from latest observations. Show history and allow filters for target, evidence grade, and proposed/existing repo. Count functional coverage by distinct kinds, never by number of observations or providers.

## Import mapping

`scripts/delivery_tracker_db.shs` validates the [delivery tracker](../../data/software_delivery_plan.sdn) and has three modes. `check` prints a summary, `sql` prints the import to load after the seed and the schema, and `page` renders the [delivery progress page](../../docs/delivery/index.html). `scripts/update_site.sh` runs `page`, so the daily job refreshes it.

| Column | Value from the tracker |
|---|---|
| `kind_id` | Each `kind_refs` entry. A work package with several kinds becomes one row per kind. |
| `product_id` | NULL. The tracker names no catalog product. |
| `implementation_key` | Tracker ID. |
| `target_key` | `catalog` for kind rows, `unspecified` for work packages. |
| `recorded_at_utc` | Midnight KST at the start of the header's baseline day. 2026-12-23 KST is `2026-12-22T15:00:00Z`, so any later observation on that day sorts after the baseline. |
| `owner_label` | Owner text, unchanged. |
| `repo_state`, `repository_url` | `existing` with a URL only when the whole owner text is one known ormastes repository. `proposed` without a URL when any part of the owner is marked "(proposed)". `unassigned` without a URL for every other owner, including several repositories or a repository plus an unnamed party, because no single repository is assigned. A single name that is not a known repository fails validation. |
| `work_state`, `quality_grade`, `next_event` | Tracker values, unchanged. |
| `evidence_url` | `baseline_source` for E1 and E2, where a baseline or design link is enough. NULL for E0, which claims nothing. |
| `evidence_scope`, `source_revision`, `artifact_id` | NULL. The tracker does not hold them. |

Label and phase have no column in the table. The page reads them from the tracker by ID.

Rows at E3 or higher need an evidence scope that the tracker does not hold. They are not imported. The script and the page list them as staged for review, and the page counts leave them out. Their state and grade are still checked against the schema, using placeholder evidence that is rolled back. To import one, record its reviewed scope and evidence link first.

## Example queries

```sql
WITH latest AS (
    SELECT i.*, ROW_NUMBER() OVER (
        PARTITION BY kind_id, implementation_key, target_key
        ORDER BY recorded_at_utc DESC
    ) AS position
    FROM software_implementations i
)
SELECT k.label AS software_type, i.implementation_key, i.target_key,
       i.work_state, i.quality_grade, i.owner_label, i.repository_url, i.next_event
FROM latest i
JOIN software_kinds k USING (kind_id)
WHERE i.position = 1
ORDER BY k.label, i.implementation_key, i.target_key;
```

Implementation sequence is schema validation, reviewed import from the SDN tracker, then a site projection with the existing proof pipeline. The schema defines the new relation. Validation, the baseline import and the delivery page are in place. History, filters, and scoped evidence for staged rows are the remaining steps.
