from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1] / "apps" / "docs" / "out"


class PagesHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT), **kwargs)

    def translate_path(self, path):
        parsed = urlsplit(path)
        request_path = parsed.path
        if request_path == "/lumen":
            request_path = "/lumen/"
        if request_path.startswith("/lumen/"):
            request_path = request_path[len("/lumen") :]
        return super().translate_path(request_path)


ThreadingHTTPServer(("127.0.0.1", 4173), PagesHandler).serve_forever()
