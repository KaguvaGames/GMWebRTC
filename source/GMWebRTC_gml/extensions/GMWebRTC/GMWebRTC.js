// GMWebRTC for HTML5: the webrtc_* functions over the browser's RTCPeerConnection and RTCDataChannel.
//
// extgen has no web target, so this file speaks extgen's wire format itself: the generated GML wrappers
// (scripts/GMWebRTC_API) call the same external functions (__EXT_NATIVE__webrtc_*) as on the native platforms. In an
// HTML5 build buffer_get_address() returns the buffer's ArrayBuffer: argument buffers are read here, and callbacks are
// queued here and handed to ExtensionCore's dispatcher by __EXT_NATIVE__GMWebRTC_invocation_handler, like
// code_gen/core/GMExtWire.h does natively (the wire code follows GMMQTT.js).
// The behaviour mirrors the native version (source/src/native/GMWebRTC_native.cpp): keep them in step.
(function () {
    "use strict";

    var VERSION = "1.0.0";
    var E_OK = 0, E_INVALID_ARGUMENT = -1, E_INVALID_HANDLE = -2, E_WRONG_STATE = -3, E_NOT_OPEN = -4,
        E_TOO_LARGE = -5, E_FAILED = -6, E_UNSUPPORTED = -7, E_LIMIT = -8;
    var P_NEW = 0, P_CONNECTING = 1, P_CONNECTED = 2, P_DISCONNECTED = 3, P_FAILED = 4, P_CLOSED = 5;
    var C_CONNECTING = 0, C_OPEN = 1, C_CLOSING = 2, C_CLOSED = 3;
    var K_LOCAL_DESCRIPTION = 1, K_LOCAL_CANDIDATE = 2, K_STATE_CHANGE = 3, K_GATHERING_CHANGE = 4, K_DATA_CHANNEL = 5,
        K_CHANNEL_OPEN = 6, K_CHANNEL_CLOSE = 7, K_CHANNEL_ERROR = 8, K_MESSAGE = 9, K_BUFFERED_LOW = 10, K_ERROR = 11;
    var MAX_PEERS = 256, MAX_CHANNELS_PER_PEER = 1024, DEFAULT_MAX_MESSAGE = 262144, UNREAD_KEEP_MS = 10000,
        MAX_SDP = 1 << 20;

    // ExtensionCore wire tags and the codec id of WebRtcEvent (__GMWebRTC_get_decoders)
    var TAG_ARRAY = 254, TAG_TYPED_STRUCT = 249, CODEC_EVENT = 2;
    var CMD_EXECUTE = 1, CMD_RELEASE = 2;

    var utf8enc = new TextEncoder(), utf8dec = new TextDecoder();

    // ------------------------------------------------------------------------------------------------------------
    // extgen wire: argument buffers (little-endian) and callback packets
    // ------------------------------------------------------------------------------------------------------------

    function Reader(ab) { this.dv = new DataView(ab); this.u8 = new Uint8Array(ab); this.pos = 0; }
    Reader.prototype.bool = function () { return this.dv.getUint8(this.pos++) !== 0; };
    Reader.prototype.i32 = function () { var v = this.dv.getInt32(this.pos, true); this.pos += 4; return v; };
    Reader.prototype.u32 = function () { var v = this.dv.getUint32(this.pos, true); this.pos += 4; return v; };
    Reader.prototype.str = function () {
        var n = this.u32();
        var s = utf8dec.decode(this.u8.subarray(this.pos, this.pos + n));
        this.pos += n + 1; // + NUL
        return s;
    };
    Reader.prototype.strs = function () {
        var n = this.u32(), out = new Array(n);
        for (var i = 0; i < n; i++) out[i] = this.str();
        return out;
    };
    Reader.prototype.fn = function () { // a callback handle: 8 bytes kept and sent back as they are
        var h = this.u8.slice(this.pos, this.pos + 8);
        this.pos += 8;
        return new GMFunction(h);
    };
    Reader.prototype.opt = function (read) { return this.bool() ? read.call(this) : undefined; };
    var R = Reader.prototype;

    function Writer() { this.bytes = []; }
    Writer.prototype.u8 = function (v) { this.bytes.push(v & 255); };
    Writer.prototype.raw = function (arr) { for (var i = 0; i < arr.length; i++) this.bytes.push(arr[i]); };
    Writer.prototype.bool = function (v) { this.u8(v ? 1 : 0); };
    Writer.prototype.u16 = function (v) { this.u8(v); this.u8(v >> 8); };
    Writer.prototype.u32 = function (v) { this.u8(v); this.u8(v >> 8); this.u8(v >> 16); this.u8(v >>> 24); };
    Writer.prototype.i32 = function (v) { this.u32(v | 0); };
    var f64buf = new DataView(new ArrayBuffer(8));
    Writer.prototype.f64 = function (v) {
        f64buf.setFloat64(0, +v, true);
        for (var i = 0; i < 8; i++) this.u8(f64buf.getUint8(i));
    };
    Writer.prototype.str = function (s) {
        var b = utf8enc.encode(s == null ? "" : String(s));
        this.u32(b.length);
        this.raw(b);
        this.u8(0);
    };

    // WebRtcEvent's fields in the order of spec.gmidl
    function putEvent(w, e) {
        w.i32(e.kind); w.i32(e.peer); w.i32(e.channel || 0); w.str(e.label || ""); w.i32(e.state || 0);
        w.str(e.sdp_type || ""); w.str(e.sdp || ""); w.str(e.candidate || ""); w.str(e.mid || "");
        w.bool(!!e.binary); w.i32(e.size || 0); w.str(e.text || ""); w.i32(e.message || 0); w.str(e.error || "");
    }

    var queuedBuffers = []; // buffers passed to a function arrive first through __GMWebRTC_queue_buffer, in order
    function takeBuffer() { return queuedBuffers.shift() || { ab: null, size: 0 }; }

    var queue = []; // callback packets, drained by the invocation handler every frame

    function GMFunction(handle) { this.handle = handle; this.released = false; }
    GMFunction.prototype.call = function (ev) {
        if (this.released) return;
        var w = new Writer();
        w.raw(this.handle); w.u8(CMD_EXECUTE);
        w.u8(TAG_ARRAY); w.u16(1);
        w.u8(TAG_TYPED_STRUCT); w.u32(CODEC_EVENT);
        putEvent(w, ev);
        queue.push(w.bytes);
    };
    GMFunction.prototype.release = function () {
        if (this.released) return;
        this.released = true;
        var w = new Writer();
        w.raw(this.handle); w.u8(CMD_RELEASE);
        queue.push(w.bytes);
    };

    // ------------------------------------------------------------------------------------------------------------
    // State
    // ------------------------------------------------------------------------------------------------------------

    var S = { peers: {}, channels: {}, messages: new Map(), nextPeer: 0, nextChannel: 0, nextMessage: 0,
              maxUnread: 4096, lastError: "", statsTimer: 0 };

    function nextId(key) { S[key] = S[key] >= 0x7FFFFFF0 ? 1 : S[key] + 1; return S[key]; }
    function fail(code, msg) { S.lastError = msg; return code; }
    function ok(v) { S.lastError = ""; return v === undefined ? E_OK : v; }
    function supported() { return typeof RTCPeerConnection === "function"; }
    function utf8len(s) { return utf8enc.encode(s).length; }

    function event(kind, p) { return { kind: kind, peer: p.id }; }
    function emit(p, e) { if (!p.dead && p.cb) p.cb.call(e); }
    function emitChannel(p, c, kind, error) {
        var e = event(kind, p);
        e.channel = c.id; e.label = c.label; e.error = error || "";
        emit(p, e);
    }
    function emitError(p, what, err) {
        var e = event(K_ERROR, p);
        e.error = what + ": " + (err && err.message ? err.message : String(err));
        emit(p, e);
    }

    function dropOldMessages() {
        var now = Date.now();
        S.messages.forEach(function (m, id) { if (now - m.when > UNREAD_KEEP_MS) S.messages.delete(id); });
    }

    // "turn:user:password@host:3478?transport=tcp" -> { urls, username, credential } (the URL form libdatachannel takes)
    function iceServer(url) {
        var m = /^(stuns?|turns?):(?:([^:@]*):([^@]*)@)?(.+)$/.exec(url);
        if (!m || !m[4] || /\s/.test(url)) return null;
        var o = { urls: m[1] + ":" + m[4] };
        if (m[2] !== undefined) {
            try {
                o.username = decodeURIComponent(m[2]);
                o.credential = decodeURIComponent(m[3]);
            } catch (_) { return null; }
        }
        return o;
    }

    // ------------------------------------------------------------------------------------------------------------
    // Channels
    // ------------------------------------------------------------------------------------------------------------

    function addChannel(p, dc) {
        var c = { id: nextId("nextChannel"), peer: p.id, p: p, dc: dc, label: dc.label, state: C_CONNECTING,
                  openSent: false, closeSent: false };
        dc.binaryType = "arraybuffer";
        S.channels[c.id] = c;
        p.channels.push(c);
        return c;
    }

    function hookChannel(p, c) {
        var dc = c.dc;
        dc.onopen = function () {
            c.state = C_OPEN;
            if (!c.openSent) { c.openSent = true; emitChannel(p, c, K_CHANNEL_OPEN); }
        };
        dc.onclose = function () {
            c.state = C_CLOSED;
            if (!c.closeSent) { c.closeSent = true; emitChannel(p, c, K_CHANNEL_CLOSE); }
        };
        dc.onclosing = function () { if (c.state !== C_CLOSED) c.state = C_CLOSING; };
        dc.onerror = function (ev) {
            var er = ev && ev.error;
            emitChannel(p, c, K_CHANNEL_ERROR, er ? (er.message || String(er)) : "data channel error");
        };
        dc.onbufferedamountlow = function () { emitChannel(p, c, K_BUFFERED_LOW); };
        dc.onmessage = function (ev) {
            if (p.dead) return;
            var e = event(K_MESSAGE, p);
            e.channel = c.id; e.label = c.label;
            var d = ev.data;
            if (typeof d === "string") {
                e.binary = false; e.text = d; e.size = utf8len(d);
            } else {
                var bytes = d instanceof ArrayBuffer ? new Uint8Array(d) : new Uint8Array(0);
                e.binary = true; e.size = bytes.length;
                dropOldMessages();
                if (S.messages.size >= S.maxUnread) {
                    emitChannel(p, c, K_CHANNEL_ERROR, "a message was dropped: too many unread messages (read them with webrtc_message_read)");
                    return;
                }
                e.message = nextId("nextMessage");
                S.messages.set(e.message, { bytes: bytes, when: Date.now() });
            }
            emit(p, e);
        };
    }

    // ------------------------------------------------------------------------------------------------------------
    // Peers
    // ------------------------------------------------------------------------------------------------------------

    var PEER_STATES = { "new": P_NEW, "connecting": P_CONNECTING, "connected": P_CONNECTED,
                        "disconnected": P_DISCONNECTED, "failed": P_FAILED, "closed": P_CLOSED };
    var GATHER_STATES = { "new": 0, "gathering": 1, "complete": 2 };

    function sendLocalDescription(p) {
        if (p.dead) return;
        var d = p.pc.localDescription;
        if (!d) return;
        var e = event(K_LOCAL_DESCRIPTION, p);
        e.sdp_type = d.type; e.sdp = d.sdp;
        emit(p, e);
    }

    function addCandidate(p, cand, mid) {
        p.pc.addIceCandidate({ candidate: cand, sdpMid: mid }).catch(function (err) {
            if (cand.indexOf(".local") < 0) emitError(p, "webrtc_add_remote_candidate", err);
        });
    }

    // Statistics are only asynchronous in browsers: kept fresh once a second for webrtc_peer_get_stats
    function refreshStats() {
        Object.keys(S.peers).forEach(function (k) {
            var p = S.peers[k];
            if (!p || p.dead || p.statsBusy) return;
            p.statsBusy = true;
            p.pc.getStats().then(function (report) {
                p.statsBusy = false;
                var pair = null, cands = {}, transport = null, sent = 0, recv = 0;
                report.forEach(function (s) {
                    if (s.type === "transport") transport = s;
                    else if (s.type === "local-candidate" || s.type === "remote-candidate") cands[s.id] = s;
                    else if (s.type === "candidate-pair") {
                        if (s.nominated && s.state === "succeeded" && !pair) pair = s;
                        sent += s.bytesSent || 0; recv += s.bytesReceived || 0;
                    }
                });
                if (transport && transport.selectedCandidatePairId) {
                    var sel = report.get ? report.get(transport.selectedCandidatePairId) : null;
                    if (sel) pair = sel;
                }
                if (transport && transport.bytesSent !== undefined) { sent = transport.bytesSent; recv = transport.bytesReceived; }
                var st = p.stats;
                st.bytes_sent = sent; st.bytes_received = recv;
                st.rtt_ms = pair && pair.currentRoundTripTime !== undefined ? Math.round(pair.currentRoundTripTime * 1000) : -1;
                var lc = pair ? cands[pair.localCandidateId] : null, rc = pair ? cands[pair.remoteCandidateId] : null;
                function addr(c) {
                    if (!c) return "";
                    var a = c.address || c.ip || "";
                    if (!a) return "";
                    if (a.indexOf(":") >= 0) a = "[" + a + "]";
                    return c.port ? a + ":" + c.port : a;
                }
                st.local_type = lc ? lc.candidateType || "" : ""; st.remote_type = rc ? rc.candidateType || "" : "";
                st.local_address = addr(lc); st.remote_address = addr(rc);
            }, function () { p.statsBusy = false; });
        });
    }

    function closePeer(p, withEvents) {
        if (withEvents && !p.dead && p.cb) {
            p.channels.forEach(function (c) {
                if (c.closeSent) return;
                c.closeSent = true;
                var e = event(K_CHANNEL_CLOSE, p);
                e.channel = c.id; e.label = c.label;
                p.cb.call(e);
            });
            var e = event(K_STATE_CHANGE, p);
            e.state = P_CLOSED;
            p.cb.call(e);
        }
        p.dead = true;
        p.state = P_CLOSED;
        p.channels.forEach(function (c) {
            delete S.channels[c.id];
            c.state = C_CLOSED;
            var dc = c.dc;
            dc.onopen = dc.onclose = dc.onclosing = dc.onerror = dc.onbufferedamountlow = dc.onmessage = null;
            try { dc.close(); } catch (_) {}
        });
        var pc = p.pc;
        pc.onicecandidate = pc.onicegatheringstatechange = pc.onconnectionstatechange = pc.ondatachannel = null;
        try { pc.close(); } catch (_) {}
        delete S.peers[p.id];
        if (p.cb) { p.cb.release(); p.cb = null; }
        p.channels = [];
        if (Object.keys(S.peers).length === 0 && S.statsTimer) { clearInterval(S.statsTimer); S.statsTimer = 0; }
    }

    // ------------------------------------------------------------------------------------------------------------
    // The functions GameMaker calls
    // ------------------------------------------------------------------------------------------------------------

    var api = {};

    api.GMWebRTC_invocation_handler = function (ab, size) {
        if (queue.length === 0) return 0;
        var w = new Writer();
        var n = Math.min(queue.length, 65535);
        w.u8(TAG_ARRAY);
        w.u16(n);
        for (var i = 0; i < n; i++) w.raw(queue[i]);
        var u8 = new Uint8Array(ab);
        if (w.bytes.length > Math.min(size, u8.length)) return -w.bytes.length; // GML grows the buffer and asks again
        u8.set(w.bytes, 0);
        queue.splice(0, n);
        return w.bytes.length;
    };

    api.GMWebRTC_queue_buffer = function (ab, size) {
        queuedBuffers.push({ ab: ab instanceof ArrayBuffer ? ab : null, size: size | 0 });
        if (queuedBuffers.length > 16) queuedBuffers.shift();
        return 0;
    };

    api.webrtc_get_version = function () { return "GMWebRTC " + VERSION + " (browser)"; };
    api.webrtc_last_error = function () { return S.lastError; };
    api.webrtc_is_supported = function () { return supported() ? 1 : 0; };

    api.webrtc_shutdown = function () {
        Object.keys(S.peers).forEach(function (k) { closePeer(S.peers[k], false); });
        S.peers = {}; S.channels = {}; S.messages.clear();
        S.lastError = "";
        return 0;
    };

    api.webrtc_set_log_level = function (level) {
        if (!(level >= 0 && level <= 5)) return fail(E_INVALID_ARGUMENT, "webrtc_set_log_level: level must be 0..5");
        return ok(); // browsers log WebRTC themselves (chrome://webrtc-internals, about:webrtc)
    };

    api.webrtc_peer_create = function (ab) {
        var r = new Reader(ab);
        var s = r.opt(function () {
            return { ice_servers: this.opt(R.strs), relay_only: this.opt(R.bool), port_range_begin: this.opt(R.i32),
                     port_range_end: this.opt(R.i32), max_message_size: this.opt(R.i32), max_unread_messages: this.opt(R.i32) };
        }) || {};
        var cb = r.fn();
        var refuse = function (code, msg) { cb.release(); return fail(code, "webrtc_peer_create: " + msg); };
        if (!supported()) return refuse(E_UNSUPPORTED, "this browser has no WebRTC (RTCPeerConnection)");
        var cfg = { iceServers: [] };
        var list = s.ice_servers || [];
        for (var i = 0; i < list.length; i++) {
            if (!list[i]) continue;
            var server = iceServer(list[i]);
            if (!server) return refuse(E_INVALID_ARGUMENT, "bad ICE server '" + list[i] + "'");
            cfg.iceServers.push(server);
        }
        if (s.relay_only) cfg.iceTransportPolicy = "relay";
        var b = s.port_range_begin || 0, e = s.port_range_end || 0;
        if (b < 0 || b > 65535 || e < 0 || e > 65535 || (b && e && e < b) || ((b === 0) !== (e === 0)))
            return refuse(E_INVALID_ARGUMENT, "port_range_begin / end must both be 1..65535 (begin <= end), or both 0");
        if (s.max_message_size !== undefined && s.max_message_size < 1024) return refuse(E_INVALID_ARGUMENT, "max_message_size must be >= 1024");
        if (s.max_unread_messages !== undefined && s.max_unread_messages < 1) return refuse(E_INVALID_ARGUMENT, "max_unread_messages must be >= 1");
        if (Object.keys(S.peers).length >= MAX_PEERS) return refuse(E_LIMIT, "too many peers (256): close the ones you no longer need");
        if (s.max_unread_messages > 0) S.maxUnread = s.max_unread_messages;
        var pc;
        try {
            pc = new RTCPeerConnection(cfg);
        } catch (err) {
            return refuse(E_FAILED, err && err.message ? err.message : String(err));
        }
        var p = { id: nextId("nextPeer"), pc: pc, cb: cb, dead: false, state: P_NEW, gathering: 0, offered: false,
                  remoteSet: false, remoteBusy: false, early: [], channels: [], statsBusy: false,
                  stats: { bytes_sent: 0, bytes_received: 0, rtt_ms: -1, local_type: "", remote_type: "", local_address: "", remote_address: "" } };
        S.peers[p.id] = p;
        if (!S.statsTimer) S.statsTimer = setInterval(refreshStats, 1000);

        pc.onicecandidate = function (ev) {
            if (p.dead || !ev.candidate || !ev.candidate.candidate) return;
            var e = event(K_LOCAL_CANDIDATE, p);
            e.candidate = ev.candidate.candidate; e.mid = ev.candidate.sdpMid || "0";
            emit(p, e);
        };
        pc.onicegatheringstatechange = function () {
            var g = GATHER_STATES[pc.iceGatheringState];
            if (g === undefined || g === p.gathering) return;
            p.gathering = g;
            var e = event(K_GATHERING_CHANGE, p);
            e.state = g;
            emit(p, e);
        };
        pc.onconnectionstatechange = function () {
            var st = PEER_STATES[pc.connectionState];
            if (st === undefined || st === P_CLOSED || st === p.state) return;
            p.state = st;
            var e = event(K_STATE_CHANGE, p);
            e.state = st;
            if (st === P_FAILED) e.error = "no route to the other player (ICE failed): players on different networks may need a TURN server";
            emit(p, e);
            if (st === P_CONNECTED) refreshStats();
        };
        pc.ondatachannel = function (ev) {
            if (p.dead) return;
            var c = addChannel(p, ev.channel);
            hookChannel(p, c);
            emitChannel(p, c, K_DATA_CHANNEL);
            if (ev.channel.readyState === "open" && !c.openSent) {
                c.state = C_OPEN;
                c.openSent = true;
                emitChannel(p, c, K_CHANNEL_OPEN);
            }
        };
        return ok(p.id);
    };

    function peer(id, fn) {
        var p = S.peers[id | 0];
        if (!p) fail(E_INVALID_HANDLE, fn + ": no peer " + id);
        return p;
    }

    api.webrtc_peer_close = function (id) {
        var p = peer(id, "webrtc_peer_close");
        if (!p) return E_INVALID_HANDLE;
        closePeer(p, true);
        return ok();
    };

    api.webrtc_create_offer = function (id) {
        var p = peer(id, "webrtc_create_offer");
        if (!p) return E_INVALID_HANDLE;
        if (p.channels.length === 0) return fail(E_WRONG_STATE, "webrtc_create_offer: create a data channel first (webrtc_channel_create)");
        if (p.remoteSet || p.remoteBusy) return fail(E_WRONG_STATE, "webrtc_create_offer: this peer has the other side's description already");
        if (p.offered) return fail(E_WRONG_STATE, "webrtc_create_offer: this peer made its offer already");
        p.offered = true;
        p.pc.createOffer().then(function (o) { return p.pc.setLocalDescription(o); })
            .then(function () { sendLocalDescription(p); })
            .catch(function (err) { emitError(p, "webrtc_create_offer", err); });
        return ok();
    };

    api.webrtc_set_remote_description = function (id, type, sdp) {
        var p = peer(id, "webrtc_set_remote_description");
        if (!p) return E_INVALID_HANDLE;
        type = String(type); sdp = String(sdp);
        if (type !== "offer" && type !== "answer") return fail(E_INVALID_ARGUMENT, "webrtc_set_remote_description: type must be \"offer\" or \"answer\"");
        if (!sdp || sdp.length > MAX_SDP) return fail(E_INVALID_ARGUMENT, "webrtc_set_remote_description: the SDP is empty or too long");
        if (sdp.indexOf("v=0") !== 0) return fail(E_INVALID_ARGUMENT, "webrtc_set_remote_description: this is not an SDP (it must start with v=0)");
        if (type === "answer" && !p.offered) return fail(E_WRONG_STATE, "webrtc_set_remote_description: an answer, but this peer made no offer");
        if (type === "offer" && p.offered) return fail(E_WRONG_STATE, "webrtc_set_remote_description: an offer, but this peer made its own offer");
        if (p.remoteSet || p.remoteBusy) return fail(E_WRONG_STATE, "webrtc_set_remote_description: this peer has the other side's description already");
        p.remoteBusy = true;
        p.pc.setRemoteDescription({ type: type, sdp: sdp }).then(function () {
            if (p.dead) return;
            p.remoteSet = true;
            var early = p.early;
            p.early = [];
            early.forEach(function (c) { addCandidate(p, c[0], c[1]); });
            if (type === "offer") {
                return p.pc.createAnswer().then(function (a) { return p.pc.setLocalDescription(a); })
                    .then(function () { sendLocalDescription(p); });
            }
        }).catch(function (err) {
            p.remoteBusy = false;
            emitError(p, "webrtc_set_remote_description", err);
        });
        return ok();
    };

    api.webrtc_add_remote_candidate = function (id, cand, mid) {
        var p = peer(id, "webrtc_add_remote_candidate");
        if (!p) return E_INVALID_HANDLE;
        cand = String(cand); mid = String(mid);
        if (cand.length > 4096 || mid.length > 256) return fail(E_INVALID_ARGUMENT, "webrtc_add_remote_candidate: the candidate is too long");
        if (cand === "" || cand === "candidate:") return ok();
        if (!/^(a=)?candidate:/.test(cand)) return fail(E_INVALID_ARGUMENT, "webrtc_add_remote_candidate: not a candidate (it must start with candidate:)");
        if (cand.indexOf("a=") === 0) cand = cand.substring(2);
        if (!p.remoteSet) {
            if (p.early.length >= 256) return fail(E_LIMIT, "webrtc_add_remote_candidate: 256 candidates wait for the description already");
            p.early.push([cand, mid]);
            return ok();
        }
        addCandidate(p, cand, mid);
        return ok();
    };

    function writeI32(ab, v) { new DataView(ab).setInt32(0, v | 0, true); }

    api.webrtc_peer_get_state = function (id, ab) {
        var p = S.peers[id | 0];
        if (!p) { writeI32(ab, P_CLOSED); return fail(E_INVALID_HANDLE, "webrtc_peer_get_state: no peer " + id); }
        writeI32(ab, p.state);
        return ok();
    };

    api.webrtc_peer_get_gathering_state = function (id, ab) {
        var p = S.peers[id | 0];
        if (!p) { writeI32(ab, 0); return fail(E_INVALID_HANDLE, "webrtc_peer_get_gathering_state: no peer " + id); }
        writeI32(ab, p.gathering);
        return ok();
    };

    api.webrtc_peer_get_local_description = function (id) {
        var p = peer(id, "webrtc_peer_get_local_description");
        if (!p) return "";
        ok();
        var d = p.pc.localDescription;
        return d ? d.sdp : "";
    };

    api.webrtc_peer_get_stats = function (id, ab, size) {
        var p = S.peers[id | 0];
        var w = new Writer();
        if (!p) {
            w.bool(false);
            fail(E_INVALID_HANDLE, "webrtc_peer_get_stats: no peer " + id);
        } else {
            var st = p.stats, open = 0;
            p.channels.forEach(function (c) { if (c.state === C_OPEN) open++; });
            w.bool(true);
            w.i32(p.state); w.f64(st.bytes_sent); w.f64(st.bytes_received); w.f64(st.rtt_ms);
            w.str(st.local_type); w.str(st.remote_type); w.str(st.local_address); w.str(st.remote_address); w.i32(open);
            ok();
        }
        var u8 = new Uint8Array(ab);
        if (w.bytes.length <= Math.min(size, u8.length)) u8.set(w.bytes, 0);
        return 0;
    };

    api.webrtc_channel_create = function (ab) {
        var r = new Reader(ab);
        var id = r.i32(), label = r.str();
        var s = r.opt(function () {
            return { ordered: this.opt(R.bool), max_retransmits: this.opt(R.i32), max_packet_life_time: this.opt(R.i32),
                     protocol: this.opt(R.str), negotiated_id: this.opt(R.i32) };
        }) || {};
        var p = peer(id, "webrtc_channel_create");
        if (!p) return E_INVALID_HANDLE;
        var bad = function (msg) { return fail(E_INVALID_ARGUMENT, "webrtc_channel_create: " + msg); };
        if (label.length > 65535) return bad("the label is too long");
        var init = {};
        if (s.ordered !== undefined) init.ordered = s.ordered;
        if (s.max_retransmits !== undefined && s.max_packet_life_time !== undefined) return bad("set max_retransmits or max_packet_life_time, not both");
        if (s.max_retransmits !== undefined) {
            if (s.max_retransmits < 0 || s.max_retransmits > 65535) return bad("max_retransmits must be 0..65535");
            init.maxRetransmits = s.max_retransmits;
        }
        if (s.max_packet_life_time !== undefined) {
            if (s.max_packet_life_time < 0 || s.max_packet_life_time > 65535) return bad("max_packet_life_time must be 0..65535 ms");
            init.maxPacketLifeTime = s.max_packet_life_time;
        }
        if (s.protocol !== undefined) {
            if (s.protocol.length > 65535) return bad("the protocol is too long");
            init.protocol = s.protocol;
        }
        if (s.negotiated_id !== undefined && s.negotiated_id >= 0) {
            if (s.negotiated_id > 1023) return bad("negotiated_id must be 0..1023 (or -1)");
            for (var i = 0; i < p.channels.length; i++) {
                var o = p.channels[i];
                if (o.dc.id === s.negotiated_id && o.state !== C_CLOSED) return bad("negotiated_id " + s.negotiated_id + " is used by another channel");
            }
            init.negotiated = true;
            init.id = s.negotiated_id;
        }
        if (p.channels.length >= MAX_CHANNELS_PER_PEER) return fail(E_LIMIT, "webrtc_channel_create: too many channels on this peer");
        var dc;
        try {
            dc = p.pc.createDataChannel(label, init);
        } catch (err) {
            return fail(E_FAILED, "webrtc_channel_create: " + (err && err.message ? err.message : String(err)));
        }
        var c = addChannel(p, dc);
        hookChannel(p, c);
        if (dc.readyState === "open") dc.onopen();
        return ok(c.id);
    };

    function channel(id, fn) {
        var c = S.channels[id | 0];
        if (!c) fail(E_INVALID_HANDLE, fn + ": no channel " + id);
        return c;
    }

    api.webrtc_channel_close = function (id) {
        var c = channel(id, "webrtc_channel_close");
        if (!c) return E_INVALID_HANDLE;
        delete S.channels[c.id];
        var wasOpen = c.dc.readyState === "open";
        if (c.state !== C_CLOSED) c.state = C_CLOSING;
        try { c.dc.close(); } catch (_) {}
        if (!wasOpen && !c.closeSent) {
            c.closeSent = true;
            c.state = C_CLOSED;
            emitChannel(c.p, c, K_CHANNEL_CLOSE);
        }
        return ok();
    };

    function maxMessage(c) {
        var sctp = c.p.pc.sctp;
        var m = sctp && sctp.maxMessageSize ? sctp.maxMessageSize : DEFAULT_MAX_MESSAGE;
        return m === Infinity ? 0x7FFFFFFF : m;
    }

    function openChannel(id, fn) {
        var c = channel(id, fn);
        if (!c) return { err: E_INVALID_HANDLE };
        if (c.dc.readyState !== "open") return { err: fail(E_NOT_OPEN, fn + ": the channel is not open") };
        return { c: c };
    }

    api.webrtc_send = function (ab) {
        var r = new Reader(ab);
        var id = r.i32(), buf = takeBuffer(), offset = r.i32(), size = r.i32();
        var o = openChannel(id, "webrtc_send");
        if (!o.c) return o.err;
        var avail = buf.ab ? Math.min(buf.size, buf.ab.byteLength) : 0;
        if (!buf.ab || offset < 0 || size < 0 || offset + size > avail) return fail(E_INVALID_ARGUMENT, "webrtc_send: offset / size are outside the buffer");
        var max = maxMessage(o.c);
        if (size > max) return fail(E_TOO_LARGE, "webrtc_send: " + size + " bytes is more than the channel's max message size (" + max + ")");
        try {
            o.c.dc.send(new Uint8Array(buf.ab.slice(offset, offset + size)));
        } catch (err) {
            return fail(E_FAILED, "webrtc_send: " + (err && err.message ? err.message : String(err)));
        }
        return ok();
    };

    api.webrtc_send_text = function (id, text) {
        var o = openChannel(id, "webrtc_send_text");
        if (!o.c) return o.err;
        text = String(text);
        var n = utf8len(text), max = maxMessage(o.c);
        if (n > max) return fail(E_TOO_LARGE, "webrtc_send_text: " + n + " bytes is more than the channel's max message size (" + max + ")");
        try {
            o.c.dc.send(text);
        } catch (err) {
            return fail(E_FAILED, "webrtc_send_text: " + (err && err.message ? err.message : String(err)));
        }
        return ok();
    };

    api.webrtc_channel_get_state = function (id, ab) {
        var c = S.channels[id | 0];
        if (!c) { writeI32(ab, C_CLOSED); return fail(E_INVALID_HANDLE, "webrtc_channel_get_state: no channel " + id); }
        writeI32(ab, c.state);
        return ok();
    };

    api.webrtc_channel_get_peer = function (id) {
        var c = channel(id, "webrtc_channel_get_peer");
        return c ? ok(c.peer) : 0;
    };
    api.webrtc_channel_get_label = function (id) {
        var c = channel(id, "webrtc_channel_get_label");
        return c ? (ok(), c.label) : "";
    };
    api.webrtc_channel_get_protocol = function (id) {
        var c = channel(id, "webrtc_channel_get_protocol");
        return c ? (ok(), c.dc.protocol || "") : "";
    };
    api.webrtc_channel_get_id = function (id) {
        var c = channel(id, "webrtc_channel_get_id");
        if (!c) return E_INVALID_HANDLE;
        return ok(c.dc.id === null || c.dc.id === undefined ? -1 : c.dc.id);
    };
    api.webrtc_channel_is_ordered = function (id) {
        var c = channel(id, "webrtc_channel_is_ordered");
        return c ? (ok(), c.dc.ordered ? 1 : 0) : 0;
    };
    api.webrtc_channel_is_reliable = function (id) {
        var c = channel(id, "webrtc_channel_is_reliable");
        if (!c) return 0;
        ok();
        var d = c.dc;
        return (d.maxRetransmits === null || d.maxRetransmits === undefined) && (d.maxPacketLifeTime === null || d.maxPacketLifeTime === undefined) ? 1 : 0;
    };
    api.webrtc_channel_get_buffered_amount = function (id) {
        var c = channel(id, "webrtc_channel_get_buffered_amount");
        return c ? ok(Math.min(c.dc.bufferedAmount, 0x7FFFFFFF)) : E_INVALID_HANDLE;
    };
    api.webrtc_channel_set_buffered_low = function (id, bytes) {
        var c = channel(id, "webrtc_channel_set_buffered_low");
        if (!c) return E_INVALID_HANDLE;
        if (!(bytes >= 0)) return fail(E_INVALID_ARGUMENT, "webrtc_channel_set_buffered_low: bytes must be >= 0");
        c.dc.bufferedAmountLowThreshold = bytes;
        return ok();
    };
    api.webrtc_channel_get_max_message_size = function (id) {
        var c = channel(id, "webrtc_channel_get_max_message_size");
        return c ? ok(maxMessage(c)) : E_INVALID_HANDLE;
    };

    api.webrtc_message_read = function (ab) {
        var r = new Reader(ab);
        var id = r.i32(), buf = takeBuffer(), offset = r.i32();
        var m = S.messages.get(id);
        if (!m) return fail(E_INVALID_HANDLE, "webrtc_message_read: no message " + id + " (read, freed or older than 10 s)");
        var n = m.bytes.length;
        var avail = buf.ab ? Math.min(buf.size, buf.ab.byteLength) : 0;
        if (!buf.ab || offset < 0 || offset + n > avail)
            return fail(E_TOO_LARGE, "webrtc_message_read: the message (" + n + " bytes) does not fit in the buffer at offset " + offset);
        new Uint8Array(buf.ab).set(m.bytes, offset);
        S.messages.delete(id);
        return ok(n);
    };

    api.webrtc_message_free = function (id) {
        if (!S.messages.delete(id | 0)) return fail(E_INVALID_HANDLE, "webrtc_message_free: no message " + id);
        return ok();
    };

    // The names GameMaker calls (externalName in GMWebRTC.yy)
    var root = (typeof window !== "undefined") ? window : globalThis;
    Object.keys(api).forEach(function (k) { root["__EXT_NATIVE__" + k] = api[k]; });
})();
