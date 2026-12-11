"""Drive the Dart analysis server over LSP from outside Dart.

Dart's own `dart analyze` cannot run in this sandbox: Dart's Process.start uses
Windows named pipes and dies with `CreateFile failed 231 (All pipe instances are
busy)`. Python's subprocess uses anonymous pipes and is unaffected, so we launch
`dartaotruntime.exe <analysis_server snapshot>` ourselves and speak LSP to it.

Usage: python dart-analyze.py [project_dir]
Exit code 0 = no errors, 1 = errors found.
"""
import json
import os
import subprocess
import sys
import threading
import time

SDK = r"C:\flutter\src\flutter\bin\cache\dart-sdk"
RUNTIME = os.path.join(SDK, "bin", "dartaotruntime.exe")
SNAPSHOT = os.path.join(SDK, "bin", "snapshots", "analysis_server_aot.dart.snapshot")

PROJECT = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else ".")
ROOT_URI = "file:///" + PROJECT.replace("\\", "/")

DEBUG = os.environ.get("DART_ANALYZE_DEBUG") == "1"
SHOW_ALL = os.environ.get("DART_ANALYZE_ALL") == "1"

SEVERITY = {1: "ERROR", 2: "WARNING", 3: "INFO", 4: "HINT"}

diagnostics = {}
lock = threading.Lock()
status = {"analyzing": None, "seen_analysis": False}


def frame(obj):
    body = json.dumps(obj).encode("utf-8")
    return b"Content-Length: %d\r\n\r\n%s" % (len(body), body)


def reader(stream):
    while True:
        headers = {}
        while True:
            line = stream.readline()
            if not line:
                return
            line = line.strip()
            if not line:
                break
            key, _, value = line.decode("utf-8", "replace").partition(":")
            headers[key.strip().lower()] = value.strip()
        length = int(headers.get("content-length", 0) or 0)
        if not length:
            continue
        try:
            msg = json.loads(stream.read(length).decode("utf-8", "replace"))
        except Exception:
            continue
        method = msg.get("method")
        if DEBUG:
            if method:
                print("[recv method] %s" % method, file=sys.stderr)
            elif "id" in msg:
                print("[recv result id=%s] %s" % (
                    msg.get("id"), json.dumps(msg.get("result"))[:300]), file=sys.stderr)
        if method == "textDocument/publishDiagnostics":
            params = msg["params"]
            with lock:
                diagnostics[params["uri"]] = params.get("diagnostics", [])
            if DEBUG:
                print("[diag] %s (%d)" % (
                    params["uri"].rsplit("/", 1)[-1], len(params.get("diagnostics", []))),
                    file=sys.stderr)
        elif method == "$/analyzerStatus":
            params = msg.get("params") or {}
            with lock:
                status["analyzing"] = params.get("isAnalyzing")
                if params.get("isAnalyzing"):
                    status["seen_analysis"] = True
        elif method in ("window/showMessage", "window/logMessage"):
            text = msg["params"].get("message", "")
            print("[server %s] %s" % (method, text), file=sys.stderr)


def main():
    if not os.path.exists(RUNTIME) or not os.path.exists(SNAPSHOT):
        print("analysis server not found under " + SDK, file=sys.stderr)
        return 2

    package_config = os.path.join(PROJECT, ".dart_tool", "package_config.json")

    args = [
        RUNTIME, SNAPSHOT,
        "--protocol=lsp",
        "--client-id=workbuddy",
        "--client-version=1.0",
        "--dart-sdk=" + SDK,
    ]
    if os.path.exists(package_config):
        args.append("--packages=" + package_config)

    proc = subprocess.Popen(
        args,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        cwd=PROJECT,
        bufsize=0,
    )

    threading.Thread(target=reader, args=(proc.stdout,), daemon=True).start()
    threading.Thread(target=reader, args=(proc.stderr,), daemon=True).start()

    def send(obj):
        proc.stdin.write(frame(obj))
        proc.stdin.flush()

    send({
        "jsonrpc": "2.0", "id": 1, "method": "initialize",
        "params": {
            "processId": os.getpid(),
            "rootUri": ROOT_URI,
            "capabilities": {},
            "workspaceFolders": [{"uri": ROOT_URI, "name": "project"}],
        },
    })
    send({"jsonrpc": "2.0", "method": "initialized", "params": {}})
    time.sleep(1.5)

    # Open every .dart file so the server publishes diagnostics for it.
    opened = 0
    for dirpath, dirnames, filenames in os.walk(PROJECT):
        dirnames[:] = [d for d in dirnames
                       if d not in (".dart_tool", "build", ".git", "windows", "android", "ios", "web")]
        for name in filenames:
            if not name.endswith(".dart"):
                continue
            path = os.path.join(dirpath, name)
            uri = "file:///" + path.replace("\\", "/")
            try:
                with open(path, "r", encoding="utf-8") as fh:
                    text = fh.read()
            except Exception:
                continue
            send({
                "jsonrpc": "2.0", "method": "textDocument/didOpen",
                "params": {"textDocument": {
                    "uri": uri, "languageId": "dart", "version": 1, "text": text}},
            })
            opened += 1
    if DEBUG:
        print("[opened %d dart files]" % opened, file=sys.stderr)

    # Wait for the server to report that analysis has finished. `$/analyzerStatus`
    # carries `isAnalyzing`; a fixed quiet period exits far too early because the
    # server publishes diagnostics in bursts.
    deadline = time.time() + 240
    while time.time() < deadline:
        time.sleep(2)
        with lock:
            done = status["seen_analysis"] and status["analyzing"] is False
            n = len(diagnostics)
        if done and n:
            # Confirm it stays idle rather than starting another pass.
            time.sleep(4)
            with lock:
                if status["analyzing"] is False and len(diagnostics) == n:
                    break

    try:
        send({"jsonrpc": "2.0", "id": 2, "method": "shutdown", "params": {}})
        send({"jsonrpc": "2.0", "method": "exit", "params": {}})
    except Exception:
        pass
    try:
        proc.kill()
    except Exception:
        pass

    errors = 0
    warnings = 0
    infos = 0
    with lock:
        items = sorted(diagnostics.items())

    for uri, diags in items:
        rel = uri.replace(ROOT_URI + "/", "").replace("file:///", "")
        shown = False
        for d in diags:
            sev = SEVERITY.get(d.get("severity", 4), "HINT")
            if sev == "ERROR":
                errors += 1
            elif sev == "WARNING":
                warnings += 1
            else:
                infos += 1
            if sev in ("ERROR", "WARNING") or SHOW_ALL:
                if not shown:
                    print("\n" + rel)
                    shown = True
                line = d["range"]["start"]["line"] + 1
                col = d["range"]["start"]["character"] + 1
                code = (d.get("code") or "")
                print("  %-7s %d:%-4d %s  [%s]" % (sev, line, col, d["message"], code))

    print("\n%s" % ("-" * 60))
    print("files analyzed: %d   errors: %d   warnings: %d   infos/hints: %d"
          % (len(items), errors, warnings, infos))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
