from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import sys
import webbrowser

HOST = "127.0.0.1"
CANDIDATE_PORTS = [*range(18080, 18090), 0]
HTML_FILE = Path(__file__).with_name("index.html")
PORT_RECORD = Path(__file__).with_name(".serve_port")


class CodeHtmlHandler(SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path in ("/", "/index.html"):
            self.path = f"/{HTML_FILE.name}"
        return super().do_GET()

    def log_message(self, format, *args):
        pass


def bind_server(handler):
    last_err = None
    for port in CANDIDATE_PORTS:
        try:
            return ThreadingHTTPServer((HOST, port), handler)
        except OSError as exc:
            last_err = exc
    raise RuntimeError(f"Could not bind any local port: {last_err}")


if __name__ == "__main__":
    if not HTML_FILE.is_file():
        raise FileNotFoundError(f"Missing {HTML_FILE}")

    handler = partial(CodeHtmlHandler, directory=str(HTML_FILE.parent))
    with bind_server(handler) as server:
        actual_port = server.server_address[1]
        url = f"http://{HOST}:{actual_port}/"
        PORT_RECORD.write_text(url, encoding="utf-8")

        if "--no-browser" not in sys.argv:
            webbrowser.open(url)

        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
        finally:
            PORT_RECORD.unlink(missing_ok=True)