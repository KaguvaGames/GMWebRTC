#!/usr/bin/env python3
"""GMWebRTC's example signalling server: rooms and mailboxes over plain HTTP, Python 3.8+ standard library only.

WebRTC needs the two players to swap a few short texts (an offer, an answer, candidates) before they can talk
directly. This server only passes those texts on; game data never goes through it. It keeps everything in memory.

    python server.py [--host 0.0.0.0] [--port 8787]

Protocol (JSON bodies, CORS allowed so browser games can call it; signalling/server.js does the same in Node):
    POST /join   {"room": "lobby"}                          -> {"id": "k3x9", "peers": ["a1b2", ...]}
    POST /send   {"room", "from", "to", "data"}             -> {"ok": true}       to "*" = everybody else in the room
    GET  /poll?room=lobby&id=k3x9&wait=4000                 -> {"messages": [{"from", "type", "data"}, ...]}
    POST /leave  {"room", "id"}                             -> {"ok": true}
Message types: "joined" and "left" (from the server: another player came or went) and "signal" (data from /send).
A player that has not polled for 20 s has left. This is an example: it has no passwords and no TLS. Put it behind
HTTPS (a reverse proxy) before games on https:// pages use it: browsers refuse plain http from https pages.
"""
import argparse
import json
import random
import string
import threading
import time
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

TIMEOUT_S = 20.0
MAX_BODY = 64 * 1024
MAX_QUEUE = 512
MAX_ROOM = 64

lock = threading.Condition()
rooms = {}  # room -> {id: {"queue": [...], "seen": time}}


def new_id(room):
    while True:
        i = ''.join(random.choice(string.ascii_lowercase + string.digits) for _ in range(6))
        if i not in room:
            return i


def post(room, to, msg):
    member = room.get(to)
    if member is not None and len(member["queue"]) < MAX_QUEUE:
        member["queue"].append(msg)


def expire():
    now = time.monotonic()
    for name in list(rooms):
        room = rooms[name]
        for i in [i for i, m in room.items() if now - m["seen"] > TIMEOUT_S]:
            del room[i]
            for other in room:
                post(room, other, {"from": i, "type": "left", "data": None})
        if not room:
            del rooms[name]
    lock.notify_all()


class QuietServer(ThreadingHTTPServer):
    def handle_error(self, request, client_address):
        # a player who closes the game during a request is normal: no traceback for that
        if isinstance(sys.exc_info()[1], (ConnectionError, TimeoutError)):
            return
        super().handle_error(request, client_address)


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, fmt, *args):
        pass

    def answer(self, code, obj):
        body = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self.answer(204, {})

    def body(self):
        n = int(self.headers.get("Content-Length") or 0)
        if n <= 0 or n > MAX_BODY:
            return None
        try:
            obj = json.loads(self.rfile.read(n).decode("utf-8"))
            return obj if isinstance(obj, dict) else None
        except ValueError:
            return None

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/":
            return self.answer(200, {"server": "GMWebRTC signalling example", "rooms": len(rooms)})
        if url.path != "/poll":
            return self.answer(404, {"error": "unknown path"})
        q = parse_qs(url.query)
        name, me = q.get("room", [""])[0], q.get("id", [""])[0]
        try:
            wait = min(max(int(q.get("wait", ["0"])[0]), 0), 10000) / 1000.0
        except ValueError:
            wait = 0
        end = time.monotonic() + wait
        with lock:
            expire()
            while True:
                member = rooms.get(name, {}).get(me)
                if member is None:
                    return self.answer(404, {"error": "not in the room (join again)"})
                member["seen"] = time.monotonic()
                if member["queue"] or time.monotonic() >= end:
                    msgs, member["queue"] = member["queue"], []
                    return self.answer(200, {"messages": msgs})
                lock.wait(max(0.0, end - time.monotonic()))

    def do_POST(self):
        path = urlparse(self.path).path
        b = self.body()
        if b is None:
            return self.answer(400, {"error": "send a JSON object"})
        name = str(b.get("room", ""))[:64]
        if not name:
            return self.answer(400, {"error": "room is missing"})
        with lock:
            expire()
            room = rooms.setdefault(name, {})
            if path == "/join":
                if len(room) >= MAX_ROOM:
                    return self.answer(409, {"error": "the room is full"})
                me = new_id(room)
                peers = list(room)
                room[me] = {"queue": [], "seen": time.monotonic()}
                for other in peers:
                    post(room, other, {"from": me, "type": "joined", "data": None})
                lock.notify_all()
                return self.answer(200, {"id": me, "peers": peers})
            me = str(b.get("from" if path == "/send" else "id", ""))
            if me not in room:
                return self.answer(404, {"error": "not in the room (join again)"})
            room[me]["seen"] = time.monotonic()
            if path == "/send":
                to = str(b.get("to", ""))
                msg = {"from": me, "type": "signal", "data": b.get("data")}
                for other in (list(room) if to == "*" else [to]):
                    if other != me:
                        post(room, other, msg)
                lock.notify_all()
                return self.answer(200, {"ok": True})
            if path == "/leave":
                del room[me]
                for other in room:
                    post(room, other, {"from": me, "type": "left", "data": None})
                lock.notify_all()
                return self.answer(200, {"ok": True})
        return self.answer(404, {"error": "unknown path"})


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--host", default="0.0.0.0")
    ap.add_argument("--port", type=int, default=8787)
    a = ap.parse_args()
    server = QuietServer((a.host, a.port), Handler)
    server.daemon_threads = True
    print(f"GMWebRTC signalling example on http://{a.host}:{a.port}/ (Ctrl+C to stop)", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
