"""Check the retained MCP exchange without launching the observed executable."""
import json
from pathlib import Path
import sys


def frames(path):
    data = path.read_bytes()
    messages = []
    while data:
        header, data = data.split(b"\r\n\r\n", 1)
        prefix = b"Content-Length: "
        assert header.startswith(prefix) and header[len(prefix):].isdigit()
        size = int(header[len(prefix):])
        assert 0 < size <= len(data)
        message = json.loads(data[:size])
        assert message["jsonrpc"] == "2.0"
        messages.append(message)
        data = data[size:]
    return messages


assets = Path(sys.argv[1])
init, ready, listing = frames(assets / "requests.wire")
assert [init["method"], ready["method"], listing["method"]] == [
    "initialize", "notifications/initialized", "tools/list"
]
assert init["id"] == "1" and listing["id"] == "2" and "id" not in ready
hello, tools, change = frames(assets / "responses.wire")
assert hello["id"] == init["id"] and tools["id"] == listing["id"]
assert hello["result"]["protocolVersion"] == init["params"]["protocolVersion"] == "2025-06-18"
assert hello["result"]["serverInfo"] == {"name": "simple-mcp-full", "version": "4.0.0"}
entries = tools["result"]["tools"]
assert len(entries) == len({tool["name"] for tool in entries}) == 20
assert all(isinstance(tool["inputSchema"], dict) for tool in entries)
assert change["method"] == "notifications/tools/list_changed" and "id" not in change
summary = (assets / "workflow.txt").read_text()
assert "Tools returned: 20" in summary
assert all(tool["name"] in summary for tool in entries[:6])

launcher = summary.split("\nBubblewrap argv\n", 1)[1].splitlines()
assert launcher[:4] == ["/usr/bin/bwrap", "--unshare-all", "--die-with-parent", "--clearenv"]
assert launcher[4:7] == ["--ro-bind", "/usr", "/usr"]
assert launcher[-7:] == [
    "--ro-bind",
    "<simple-checkout>/bin/release/x86_64-unknown-linux-gnu/simple_mcp_server",
    "/simple_mcp_server", "--chdir", "/work", "--", "/simple_mcp_server",
]
