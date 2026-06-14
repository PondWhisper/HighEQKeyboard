import json
from http.server import BaseHTTPRequestHandler, HTTPServer


HOST = "127.0.0.1"
PORT = 8765


def build_mock_suggestions(text: str) -> list[str]:
    text = text.strip()
    if not text:
        return [
            "我现在有点没想好，可以等我整理一下再回复吗？",
            "谢谢你告诉我，我认真想一下再回你。",
            "这个问题我需要确认一下，再给你一个更准确的答复。",
        ]

    return [
        "我理解你的意思，我们可以慢慢说。",
        "这个点很重要，我想再确认一下你的想法。",
        "谢谢你告诉我，我会认真考虑。",
    ]


class SuggestHandler(BaseHTTPRequestHandler):
    def _send_json(self, status: int, payload: dict) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        if self.path == "/health":
            self._send_json(200, {"ok": True})
            return
        self._send_json(404, {"error": "not_found"})

    def do_POST(self) -> None:
        if self.path != "/suggest":
            self._send_json(404, {"error": "not_found"})
            return

        try:
            content_length = int(self.headers.get("Content-Length", "0"))
            raw_body = self.rfile.read(content_length)
            payload = json.loads(raw_body.decode("utf-8"))
        except (ValueError, json.JSONDecodeError, UnicodeDecodeError):
            self._send_json(400, {"error": "invalid_json"})
            return

        text = payload.get("text", "")
        if not isinstance(text, str):
            self._send_json(400, {"error": "text_must_be_string"})
            return

        suggestions = build_mock_suggestions(text)
        self._send_json(200, {"suggestions": suggestions, "source": "mock"})


def main() -> None:
    server = HTTPServer((HOST, PORT), SuggestHandler)
    print(f"HighEQKeyboard proxy listening on http://{HOST}:{PORT}")
    print("POST /suggest with JSON body: {\"text\":\"...\"}")
    server.serve_forever()


if __name__ == "__main__":
    main()

