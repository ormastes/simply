"""Exercise a fresh Simply installation over loopback TLS in a private directory."""
import hashlib
from http.server import BaseHTTPRequestHandler, HTTPServer
import os
from pathlib import Path
import re
import ssl
import subprocess
import sys
import tempfile
import threading


payload = bytes(range(256)) * 8192
digest = hashlib.sha256(payload).hexdigest()


class Peer(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/binary" or self.headers.get("Cookie") or self.headers.get("Authorization"):
            self.send_error(403)
            return
        self.send_response(200)
        self.send_header("Content-Length", str(len(payload)))
        self.send_header("ETag", '"sample"')
        self.end_headers()
        self.wfile.write(payload)


def workflow(binaries, root, url):
    def invoke(program, *args):
        return subprocess.check_output(
            [binaries / program, *args], cwd=root, text=True, timeout=30,
            env={"PATH": "/usr/bin:/bin", "SSL_CERT_FILE": str(root / "ca.pem")}
        ).strip()

    worker = binaries / "download"
    file = root / "sample.bin"
    job = invoke("browser-downloads", worker, "submit", url, file.name, digest)
    if not re.fullmatch("[0-9a-f]{32}", job) or invoke("download", "status", job) != "queued":
        raise RuntimeError("queue handoff failed")
    for action, state in [("pause", "paused"), ("resume", "queued")]:
        invoke("download", action, job)
        if invoke("browser-downloads", worker, "status", job) != state:
            raise RuntimeError(f"browser missed {state}")
    invoke("simple-wget", "-c", job)
    if invoke("browser-downloads", worker, "status", job) != "published":
        raise RuntimeError("browser did not observe publication")
    invoke("consumer", "verify", file.name, digest)
    if "--background" in sys.argv:
        second = root / "background.bin"
        token = invoke("browser-downloads", worker, "submit", url, second.name, digest)
        invoke("download", "start", token)
        progress = invoke("download", "watch", token)
        if not progress.endswith("published staged_bytes=-"):
            raise RuntimeError("detached worker did not complete")
        if invoke("browser-downloads", worker, "status", token) != "published":
            raise RuntimeError("browser missed background publication")
        if second.read_bytes() != payload:
            raise RuntimeError("background transfer bytes changed")
        print("PASS detached worker, watch and Browser status")
    if "--parallel" in sys.argv:
        batch = {}
        for name in ("left.bin", "right.bin"):
            token = invoke("browser-downloads", worker, "submit", url, name, digest)
            batch[token] = root / name
        reports = invoke("download", "drain", "2", "8388608").splitlines()
        if len(batch) != 2 or sorted(reports) != sorted(f"{job} exit 0" for job in batch):
            raise RuntimeError("incomplete batch")
        for token, target in batch.items():
            if invoke("browser-downloads", worker, "status", token) != "published":
                raise RuntimeError("missing batch publication")
            if target.read_bytes() != payload:
                raise RuntimeError("wrong batch bytes")
        print("PASS parallel Browser queue handoff and independent byte comparisons")
    original = file.stat().st_ino
    preview = invoke("consumer-trash", "preview", file.name).splitlines()[1].split()[0]
    invoke("consumer-trash", "move", file.name, preview)
    if file.exists() or preview not in invoke("consumer-trash", "list"):
        raise RuntimeError("recovery entry not found")
    invoke("consumer-trash", "restore", preview)
    if file.stat().st_ino != original or file.read_bytes() != payload:
        raise RuntimeError("restored file changed")
    print("PASS Browser submission, wget publication, SHA-256, move and restore")


def main():
    binaries = Path(sys.argv[1]).resolve() / "bin"
    with tempfile.TemporaryDirectory() as tmp, HTTPServer(("127.0.0.1", 0), Peer) as server:
        root = Path(tmp)
        subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes",
                        "-days", "1", "-subj", "/CN=localhost", "-addext",
                        "subjectAltName=IP:127.0.0.1", "-keyout", "key", "-out", "ca.pem"],
                       cwd=root, check=True, stderr=subprocess.DEVNULL)
        context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        context.load_cert_chain(root / "ca.pem", root / "key")
        server.socket = context.wrap_socket(server.socket, server_side=True)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        try:
            workflow(binaries, root, f"https://127.0.0.1:{server.server_port}/binary")
        finally:
            server.shutdown()


if __name__ == "__main__":
    main()
