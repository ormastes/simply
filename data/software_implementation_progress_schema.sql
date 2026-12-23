-- Add the implementation-progress table after loading software_catalog_seed.sql.
PRAGMA foreign_keys = ON;
BEGIN;

CREATE TABLE software_implementations (
    kind_id TEXT NOT NULL REFERENCES software_kinds(kind_id),
    product_id TEXT REFERENCES software_products(product_id),
    implementation_key TEXT NOT NULL CHECK (length(trim(implementation_key)) > 0),
    target_key TEXT NOT NULL CHECK (length(trim(target_key)) > 0),
    recorded_at_utc TEXT NOT NULL
        CHECK (strftime('%Y-%m-%dT%H:%M:%SZ', recorded_at_utc) IS recorded_at_utc),
    owner_label TEXT NOT NULL CHECK (length(trim(owner_label)) > 0),
    repo_state TEXT NOT NULL CHECK (repo_state IN ('existing', 'proposed', 'unassigned')),
    repository_url TEXT CHECK (repository_url LIKE 'https://%'),
    work_state TEXT NOT NULL CHECK (work_state IN (
        'unassessed', 'not_started', 'planned', 'in_progress', 'evidence_pending', 'qualified'
    )),
    quality_grade INTEGER NOT NULL
        CHECK (typeof(quality_grade) = 'integer' AND quality_grade BETWEEN 0 AND 5),
    evidence_scope TEXT,
    evidence_url TEXT CHECK (evidence_url LIKE 'https://%'),
    source_revision TEXT,
    artifact_id TEXT,
    next_event TEXT NOT NULL CHECK (length(trim(next_event)) > 0),
    PRIMARY KEY (kind_id, implementation_key, target_key, recorded_at_utc),
    CHECK (repo_state <> 'existing' OR repository_url IS NOT NULL),
    CHECK (repo_state <> 'unassigned' OR repository_url IS NULL),
    CHECK (work_state NOT IN ('not_started', 'unassessed') OR quality_grade = 0),
    CHECK ((work_state = 'qualified') = (quality_grade = 5)),
    CHECK (quality_grade < 3 OR (
        evidence_scope IS NOT NULL AND length(trim(evidence_scope)) > 0
        AND evidence_url IS NOT NULL
    )),
    CHECK (quality_grade < 4 OR (
        repo_state = 'existing' AND target_key NOT IN ('unspecified', 'catalog')
        AND source_revision IS NOT NULL AND length(trim(source_revision)) > 0
        AND artifact_id IS NOT NULL AND length(trim(artifact_id)) > 0
    ))
);

CREATE INDEX software_implementations_by_repo
    ON software_implementations(repository_url, recorded_at_utc);
CREATE INDEX software_implementations_by_product
    ON software_implementations(product_id);

COMMIT;
