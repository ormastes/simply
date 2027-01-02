"""Validate consumer owners, registry privacy and delivery projection together."""
from pathlib import Path
import sqlite3
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def rows(name):
    for line in (ROOT / "data" / name).read_text().splitlines():
        if line and not line.startswith("#"):
            yield line.split("|")


repos = {r[0]: r for r in rows("project_repositories.sdn")}
checks = list(rows("project_ci_checks.sdn"))
for owner in ("simple-os", "simple-caret-suite", "simple-browser"):
    assert repos[owner][4] == "public" and repos[owner][-1] == "connected"
    jobs = [r[3] for r in checks if r[:3] == [owner, ".github/workflows/ci.yml", "push"]]
    assert jobs.count(f"Manifest, Build & No-Crash Test ({owner})") == 1
    if owner == "simple-caret-suite":
        assert "Every spec group succeeded" in jobs
private = "simple-app-collaboration"
assert repos[private][4] == "private"
assert all(r[0] != private for r in checks)

import_sql = subprocess.check_output(["sh", "scripts/delivery_tracker_db.shs", "sql"],
                                     cwd=ROOT, text=True)
db = sqlite3.connect(":memory:")
for file in ("software_catalog_seed.sql", "software_implementation_progress_schema.sql"):
    db.executescript((ROOT / "data" / file).read_text())
db.executescript(import_sql)
records = db.execute("""SELECT DISTINCT implementation_key, owner_label, repository_url
                        FROM software_implementations WHERE implementation_key LIKE 'CONSUMER-%'""")
owners = {}
for key, owner, url in records:
    assert url == "https://github.com/" + repos[owner][2], key
    owners[key] = owner
for suffix, owner in {"CHAT": private, "BROWSER": "simple-browser",
                      "REMOTE": "simple-caret-suite", "DOWNLOAD": "simple-os"}.items():
    assert owners["CONSUMER-" + suffix] == owner
print("PASS public job selection, private CI exclusion and", len(owners), "consumer owner mappings")
