"""Run the local orders demo beside a separate, disposable browser session."""

import secrets
import signal
import subprocess
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from threading import Thread


def stop(signum, frame):
    raise KeyboardInterrupt


def main() -> None:
    sibling = ["agent-browser", "--session", "desk-" + secrets.token_hex(8)]
    page = "http://127.0.0.1:8130/#" + secrets.token_hex(12)
    handler = partial(SimpleHTTPRequestHandler, directory="site")
    with ThreadingHTTPServer(("127.0.0.1", 8130), handler) as server:
        signal.signal(signal.SIGTERM, stop)
        Thread(target=server.serve_forever, daemon=True).start()
        try:
            subprocess.run(
                [*sibling, "--allowed-domains", "127.0.0.1", "open", page], check=True, timeout=45
            )
            print("Orders ready; separate session:", sibling[-1], flush=True)
            try:
                signal.pause()
            except KeyboardInterrupt:
                url = subprocess.check_output([*sibling, "get", "url"], text=True, timeout=15)
                if url.strip() != page:
                    raise SystemExit("Separate session lost its original page")
                print("Separate session preserved", flush=True)
        finally:
            server.shutdown()
            subprocess.run([*sibling, "close"], check=True, timeout=15)


if __name__ == "__main__":
    main()
