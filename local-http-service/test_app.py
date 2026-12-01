import json
import io
import unittest
from http.server import BaseHTTPRequestHandler

from app import Handler


class ServiceTests(unittest.TestCase):
    def request(self, path):
        request = (
            f"GET {path} HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n"
        ).encode("ascii")
        output = io.BytesIO()
        class FakeSocket:
            def makefile(self, mode, buffering=None):
                return io.BytesIO(request)

            def sendall(self, data):
                output.write(data)

        class FakeServer:
            server_name = "localhost"
            server_port = 8080

        Handler(FakeSocket(), ("127.0.0.1", 12345), FakeServer())
        response = output.getvalue().split(b"\r\n\r\n", 1)
        status = int(response[0].split(b"\r\n", 1)[0].split()[1])
        return status, json.loads(response[1])

    def test_health_endpoint(self):
        status, body = self.request("/health")
        self.assertEqual(status, 200)
        self.assertEqual(body, {"status": "ok"})

    def test_root_endpoint(self):
        status, body = self.request("/")
        self.assertEqual(status, 200)
        self.assertEqual(body, {"message": "Hello from the local service!"})

    def test_unknown_path_returns_404(self):
        status, body = self.request("/missing")
        self.assertEqual(status, 404)
        self.assertEqual(body, {"error": "not found"})


if __name__ == "__main__":
    unittest.main()
