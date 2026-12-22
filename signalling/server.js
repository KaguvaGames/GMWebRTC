#!/usr/bin/env node
// GMWebRTC's example signalling server in Node.js (no packages needed): the same rooms and mailboxes as server.py.
//
//     node server.js [--host 0.0.0.0] [--port 8787]
//
// WebRTC needs the two players to swap a few short texts (an offer, an answer, candidates) before they can talk
// directly. This server only passes those texts on; game data never goes through it. It keeps everything in memory.
//
// POST /join   {"room": "lobby"}                       -> {"id": "k3x9", "peers": ["a1b2", ...]}
// POST /send   {"room", "from", "to", "data"}          -> {"ok": true}        to "*" = everybody else in the room
// GET  /poll?room=lobby&id=k3x9&wait=4000              -> {"messages": [{"from", "type", "data"}, ...]}
// POST /leave  {"room", "id"}                          -> {"ok": true}
// Message types: "joined", "left" (from the server) and "signal" (data from /send). No poll for 20 s = left.
// An example: no passwords, no TLS. Put it behind HTTPS before games on https:// pages use it.
"use strict";
const http = require("http");

const TIMEOUT_MS = 20000, MAX_BODY = 64 * 1024, MAX_QUEUE = 512, MAX_ROOM = 64;
const rooms = new Map(); // room -> Map(id -> {queue, seen, waiter})

function arg(name, def) {
    const i = process.argv.indexOf("--" + name);
    return i > 0 && process.argv[i + 1] ? process.argv[i + 1] : def;
}

function newId(room) {
    for (;;) {
        let id = "";
        for (let i = 0; i < 6; i++) id += "abcdefghijklmnopqrstuvwxyz0123456789"[Math.floor(Math.random() * 36)];
        if (!room.has(id)) return id;
    }
}

function wake(member) {
    if (member.waiter) { const w = member.waiter; member.waiter = null; w(); }
}

function post(room, to, msg) {
    const m = room.get(to);
    if (m && m.queue.length < MAX_QUEUE) { m.queue.push(msg); wake(m); }
}

function expire() {
    const now = Date.now();
    for (const [name, room] of rooms) {
        for (const [id, m] of room) {
            if (!m.waiter && now - m.seen > TIMEOUT_MS) {
                room.delete(id);
                for (const other of room.keys()) post(room, other, { from: id, type: "left", data: null });
            }
        }
        if (room.size === 0) rooms.delete(name);
    }
}
setInterval(expire, 2000).unref();

function answer(res, code, obj) {
    const body = JSON.stringify(obj);
    res.writeHead(code, {
        "Content-Type": "application/json", "Content-Length": Buffer.byteLength(body),
        "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "Content-Type",
        "Access-Control-Allow-Methods": "GET, POST, OPTIONS", "Cache-Control": "no-store"
    });
    res.end(body);
}

const server = http.createServer((req, res) => {
    const url = new URL(req.url, "http://x");
    if (req.method === "OPTIONS") return answer(res, 204, {});
    if (req.method === "GET") {
        if (url.pathname === "/") return answer(res, 200, { server: "GMWebRTC signalling example", rooms: rooms.size });
        if (url.pathname !== "/poll") return answer(res, 404, { error: "unknown path" });
        const room = rooms.get(url.searchParams.get("room") || ""), me = url.searchParams.get("id") || "";
        const m = room && room.get(me);
        if (!m) return answer(res, 404, { error: "not in the room (join again)" });
        const wait = Math.min(Math.max(parseInt(url.searchParams.get("wait") || "0", 10) || 0, 0), 10000);
        let timer = null;
        const reply = () => { clearTimeout(timer); m.waiter = null; m.seen = Date.now(); const q = m.queue; m.queue = []; answer(res, 200, { messages: q }); };
        m.seen = Date.now();
        if (m.queue.length || wait === 0) return reply();
        wake(m); // an older poll of the same player ends now
        timer = setTimeout(reply, wait);
        m.waiter = reply;
        req.on("close", () => { if (m.waiter === reply) { clearTimeout(timer); m.waiter = null; } });
        return;
    }
    if (req.method !== "POST") return answer(res, 405, { error: "GET or POST" });
    let size = 0;
    const parts = [];
    req.on("data", (d) => { size += d.length; if (size <= MAX_BODY) parts.push(d); });
    req.on("end", () => {
        let b;
        try { b = size <= MAX_BODY ? JSON.parse(Buffer.concat(parts).toString("utf8")) : null; } catch (_) { b = null; }
        if (!b || typeof b !== "object" || Array.isArray(b)) return answer(res, 400, { error: "send a JSON object" });
        const name = String(b.room || "").slice(0, 64);
        if (!name) return answer(res, 400, { error: "room is missing" });
        expire();
        if (!rooms.has(name)) rooms.set(name, new Map());
        const room = rooms.get(name);
        if (url.pathname === "/join") {
            if (room.size >= MAX_ROOM) return answer(res, 409, { error: "the room is full" });
            const me = newId(room), peers = [...room.keys()];
            room.set(me, { queue: [], seen: Date.now(), waiter: null });
            for (const other of peers) post(room, other, { from: me, type: "joined", data: null });
            return answer(res, 200, { id: me, peers: peers });
        }
        const me = String((url.pathname === "/send" ? b.from : b.id) || "");
        if (!room.has(me)) return answer(res, 404, { error: "not in the room (join again)" });
        room.get(me).seen = Date.now();
        if (url.pathname === "/send") {
            const to = String(b.to || ""), msg = { from: me, type: "signal", data: b.data === undefined ? null : b.data };
            for (const other of (to === "*" ? [...room.keys()] : [to])) if (other !== me) post(room, other, msg);
            return answer(res, 200, { ok: true });
        }
        if (url.pathname === "/leave") {
            wake(room.get(me));
            room.delete(me);
            for (const other of room.keys()) post(room, other, { from: me, type: "left", data: null });
            return answer(res, 200, { ok: true });
        }
        return answer(res, 404, { error: "unknown path" });
    });
});

const host = arg("host", "0.0.0.0"), port = parseInt(arg("port", "8787"), 10);
server.listen(port, host, () => console.log(`GMWebRTC signalling example on http://${host}:${port}/ (Ctrl+C to stop)`));
