"""A damaged last owner or a partial newer set must not create an installation."""
from pathlib import Path
import hashlib
import subprocess
import tempfile

installer = Path(__file__).resolve().parents[1] / "scripts/install_consumer_preview.sh"


def archive(root, owner, generation):
    name = f"{owner}-0.1.0-preview.{generation}-linux-x86_64.tar.gz"
    data = owner.encode()
    path = root / name
    path.write_bytes(data)
    (root / (name + ".sha256")).write_text(f"{hashlib.sha256(data).hexdigest()}  {name}\n")
    return path


def rejected(root, message):
    dest = root / "tools"
    result = subprocess.run(["sh", installer, root, dest], text=True, capture_output=True,
                            timeout=5, env={"PATH": "/usr/bin:/bin"})
    if result.returncode != 2 or message not in result.stderr or dest.exists():
        raise RuntimeError((message, result, dest.exists()))


with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    archive(root, "simple-caret-suite", 3)
    archive(root, "simple-os", 3)
    browser = archive(root, "simple-browser", 3)
    browser.write_bytes(b"modified")
    rejected(root, "SHA-256 mismatch for simple-browser")
    archive(root, "simple-browser", 3)
    archive(root, "simple-caret-suite", 4)
    rejected(root, "Missing archive or checksum for simple-os (0.1.0-preview.4)")
    print("PASS corrupt final owner and incomplete newer generation rejected before install")
