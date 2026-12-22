# GMWebRTC guide

Every function, event and setting of GMWebRTC, with examples. For what it does and where it was tested, see the
[README](../README.md).

## Contents

1. [How a connection is made](#1-how-a-connection-is-made)
2. [Signalling](#2-signalling)
3. [A whole example](#3-a-whole-example)
4. [Channels: reliable and unreliable](#4-channels-reliable-and-unreliable)
5. [Sending and receiving](#5-sending-and-receiving)
6. [STUN and TURN servers](#6-stun-and-turn-servers)
7. [Native players and browser players together](#7-native-players-and-browser-players-together)
8. [Function reference](#8-function-reference)
9. [Events](#9-events)
10. [Settings and results](#10-settings-and-results)
11. [Error codes](#11-error-codes)
12. [Limits and things to know](#12-limits-and-things-to-know)

## 1. How a connection is made

WebRTC connects two players straight to each other. To find the way, they must first swap a few short texts. GMWebRTC
makes those texts and uses them, but your game carries them from one player to the other. That part is called
**signalling**.

1. Both players create a **peer** with `webrtc_peer_create`, using the same STUN / TURN servers.
2. The player who calls (the "offerer") creates the **data channels** with `webrtc_channel_create`, then calls
   `webrtc_create_offer`.
3. Events arrive in the peer's callback:
   - `LocalDescription` (an offer or an answer);
   - `LocalCandidate` (an address where this player may be reached).

   Send each of them to the other player. On the other side, hand them to `webrtc_set_remote_description` and
   `webrtc_add_remote_candidate`. The answer is made by itself when an offer arrives.
4. The peer reaches `Connected` and the channels open (`ChannelOpen`). Now send with `webrtc_send` or
   `webrtc_send_text`.

Every event comes on the next frame, on the game's thread, in the order it happened. No polling is needed.

## 2. Signalling

GMWebRTC does not include a server: every game already has its own way to put players together (a lobby, a matchmaker,
a friends list). Anything that can carry a few kilobytes of text from one player to the other works:

- your HTTP server;
- a WebSocket;
- a lobby service;
- even copy and paste for a test.

**Trickle or not.** The usual way ("trickle") sends every candidate as soon as it appears, which connects fastest. If
you can only send one text each way, wait for the `GatheringChange` event with `state == WebRtcGatheringState.Complete`.
Then send `webrtc_peer_get_local_description(peer)`, which already holds every candidate. The other side passes it to
`webrtc_set_remote_description` and needs no `webrtc_add_remote_candidate` calls.

The repository has a tiny example server, `signalling/server.py` (Python 3, no packages) and `signalling/server.js`
(Node, no packages). Both speak the same protocol:

| Request | Body / query | Answer |
|---|---|---|
| `POST /join` | `{"room": "lobby"}` | `{"id": "k3x9ab", "peers": [ids already there]}` |
| `POST /send` | `{"room", "from", "to", "data"}` (`to` `"*"` = everybody else) | `{"ok": true}` |
| `GET /poll?room=&id=&wait=4000` | waits up to 4 s for messages | `{"messages": [{"from", "type", "data"}]}` |
| `POST /leave` | `{"room", "id"}` | `{"ok": true}` |

Message types:

- `joined` and `left` come from the server;
- `signal` carries what another player sent.

A player that has not polled for 20 seconds has left. The server is an example: it has no passwords. It speaks plain
HTTP, so a game on an `https://` page needs it behind HTTPS (a reverse proxy).

The demo's `scr_wr_signal` script is a GML client for it (`WrSignal`, with `http_request`). Its `WrLink` shows a whole
peer with signalling in about 80 lines.

## 3. A whole example

The offerer:

```gml
// Create
var _settings = new WebRtcSettings();
_settings.ice_servers = ["stun:stun.l.google.com:19302"];
peer = webrtc_peer_create(_settings, function(_e)
{
    switch (_e.kind)
    {
        case WebRtcEventKind.LocalDescription: my_send_to_other({ t: _e.sdp_type, sdp: _e.sdp }); break;
        case WebRtcEventKind.LocalCandidate: my_send_to_other({ t: "cand", cand: _e.candidate, mid: _e.mid }); break;
        case WebRtcEventKind.ChannelOpen: webrtc_send_text(_e.channel, "hello"); break;
        case WebRtcEventKind.Message:
            if (!_e.binary) show_debug_message("got " + _e.text);
            break;
        case WebRtcEventKind.StateChange:
            if (_e.state == WebRtcPeerState.Failed) show_debug_message(_e.error);
            break;
    }
});
chat = webrtc_channel_create(peer, "chat", undefined);
webrtc_create_offer(peer);

// when your signalling brings something from the other player:
function my_on_signal(_data)
{
    if (_data.t == "offer" || _data.t == "answer") webrtc_set_remote_description(peer, _data.t, _data.sdp);
    else if (_data.t == "cand") webrtc_add_remote_candidate(peer, _data.cand, _data.mid);
}
```

The other player does the same, but it creates no channel and calls no `webrtc_create_offer`. Its channels arrive with
the `DataChannel` event (keep `_e.channel`), and `ChannelOpen` follows.

## 4. Channels: reliable and unreliable

A peer can have many channels. Each one has its own rules:

| Settings | Behaviour | Good for |
|---|---|---|
| `undefined` (default) | reliable and ordered, like TCP | chat, game events, turns, files |
| `ordered = false, max_retransmits = 0` (`webrtc_settings_unreliable()`) | lost messages are not sent again; may arrive out of order | positions, inputs sent every frame |
| `max_packet_life_time = 100` | resent for at most 100 ms | things that are useless when late |
| `negotiated_id = 0..1023` | both sides create it themselves with the same id; no `DataChannel` event | a fixed set of channels known to both |

A lost position is replaced by the next one anyway, so an unreliable channel never stalls the others while it waits.
Number your unreliable messages and drop ones older than the last you used, as the demo does with its dot.

## 5. Sending and receiving

```gml
// text
webrtc_send_text(chat, "hello");
// binary: any part of a buffer
var _b = buffer_create(12, buffer_fixed, 1);
buffer_write(_b, buffer_u32, seq);
buffer_write(_b, buffer_f32, x);
buffer_write(_b, buffer_f32, y);
webrtc_send(dot, _b, 0, 12);      // or webrtc_send_buffer(dot, _b) for buffer_tell bytes
buffer_delete(_b);                 // the bytes were copied
```

A binary message arrives as a handle in the `Message` event (`_e.binary == true`, `_e.message`, `_e.size`). Read it in
the callback:

```gml
case WebRtcEventKind.Message:
    if (_e.binary)
    {
        var _buf = webrtc_message_to_buffer(_e);   // GMWebRTC_Tools: a new buffer, used size set, read at 0
        var _seq = buffer_read(_buf, buffer_u32);
        ...
        buffer_delete(_buf);
    }
    break;
```

Or read it into your own buffer: `webrtc_message_read(_e.message, buffer, offset)`. It returns the size, or `TooLarge`
if it does not fit (the message is kept). A message nobody reads is dropped after 10 seconds. Free one you don't want
with `webrtc_message_free`.

**In a browser**, a buffer filled by the extension does not move its "used size". `webrtc_message_to_buffer` sets it
for you. If you use `webrtc_message_read` yourself, call `buffer_set_used_size` before `buffer_copy`, `buffer_save` or
`buffer_compress`.

**How much and how fast.**

- `webrtc_channel_get_max_message_size(channel)` is the largest single message. It is usually 262144 bytes (256 KB),
  agreed by both sides. Split bigger data.
- `webrtc_channel_get_buffered_amount(channel)` is how many bytes still wait to leave. Stop sending when it grows on a
  slow route.
- `webrtc_channel_set_buffered_low(channel, bytes)` sends a `BufferedLow` event when that queue falls to `bytes`.

## 6. STUN and TURN servers

- **Same network** (LAN, same computer): no server needed. `ice_servers = []`.
- **Different networks**: a **STUN** server tells each player its public address, which is enough for most home
  routers. Public free STUN servers exist, such as `stun:stun.l.google.com:19302`.
- **Strict networks** (some mobile data, offices, symmetric NAT): a **TURN** server relays the data. You must run one
  yourself (for example coturn) or rent one. Add it as `"turn:user:password@turn.example.com:3478"`. You can also add a
  TCP / TLS form for networks that block UDP: `"turn:user:password@host:443?transport=tcp"`, `"turns:user:password@host:5349"`.
- `relay_only = true` sends everything through TURN, so players never see each other's addresses.

Characters such as `@`, `:` or `/` inside a user name or password must be written as `%40`, `%3A`, `%2F`.

`webrtc_peer_get_stats(peer)` shows the route in use:

- `local_type` / `remote_type`: `host` (same network), `srflx` (through a router), `prflx`, `relay` (TURN);
- `local_address` / `remote_address`;
- `rtt_ms`.

## 7. Native players and browser players together

A Windows, macOS, Linux, Android or iOS game and a game in a browser speak the same WebRTC, so they connect to each
other with no change in your code. Things to know:

- **Browsers hide their local address.** Chrome and Edge give out "mDNS" candidates such as `1f2e...local` instead of
  their local IP address. A native player can't use those, so GMWebRTC skips them without an error. The connection
  still works in most cases:
  - the native player's own candidates reach the browser, which connects to them;
  - with a STUN server, the browser's public address is used.
- **Browsers choose their own ports.** `port_range_begin/end` and `max_message_size` apply to native players only.
- **https pages** can only call `https://` and `wss://` servers. Your signalling server needs a certificate when the game
  is on an https page.

## 8. Function reference

Every function that changes something returns a `WebRtcError`: `Ok` (0) or a negative code. Functions that create
something return the handle (> 0) or a negative code. After a failure, `webrtc_last_error()` says why in words.

### General

| Function | Returns | What it does |
|---|---|---|
| `webrtc_get_version()` | string | `"GMWebRTC 1.0.0 (libdatachannel 0.25.0)"` native, `"GMWebRTC 1.0.0 (browser)"` HTML5 |
| `webrtc_last_error()` | string | why the last call that failed failed ("" after one that worked) |
| `webrtc_is_supported()` | bool | true on native platforms; in browsers, when they have `RTCPeerConnection` |
| `webrtc_shutdown()` | - | closes every peer without events. Called by itself at game end |
| `webrtc_set_log_level(level)` | error | native: libdatachannel's log in the output (0 off ... 5 everything). Browsers: does nothing (use `chrome://webrtc-internals`) |

### Peers

| Function | Returns | What it does |
|---|---|---|
| `webrtc_peer_create(settings, on_event)` | peer or error | a connection to one other player. `settings`: a `WebRtcSettings` or `undefined`. `on_event(event)` gets all its events |
| `webrtc_peer_close(peer)` | error | closes the peer and its channels. `ChannelClose` and `StateChange Closed` still come; then the callback is released |
| `webrtc_create_offer(peer)` | error | starts the connection (create the channels first). `LocalDescription` "offer" follows |
| `webrtc_set_remote_description(peer, type, sdp)` | error | the other side's `"offer"` or `"answer"`. An offer makes the answer by itself |
| `webrtc_add_remote_candidate(peer, candidate, mid)` | error | one of the other side's candidates. Before the description it waits; "" means "no more" |
| `webrtc_peer_get_state(peer)` | `WebRtcPeerState` | `Closed` for a bad handle |
| `webrtc_peer_get_gathering_state(peer)` | `WebRtcGatheringState` | |
| `webrtc_peer_get_local_description(peer)` | string | this side's SDP with every candidate so far ("" before the offer / answer) |
| `webrtc_peer_get_stats(peer)` | `WebRtcStats` or undefined | bytes, round-trip time, the route in use. Browsers update it once a second |

### Channels

| Function | Returns | What it does |
|---|---|---|
| `webrtc_channel_create(peer, label, settings)` | channel or error | `settings`: a `WebRtcChannelSettings` or `undefined` (reliable, ordered) |
| `webrtc_channel_close(channel)` | error | `ChannelClose` follows on both sides; the handle is invalid at once |
| `webrtc_send(channel, buffer, offset, size)` | error | one binary message of `size` bytes from `offset`. Copied at once |
| `webrtc_send_text(channel, text)` | error | one text message (UTF-8) |
| `webrtc_channel_get_state(channel)` | `WebRtcChannelState` | `Closed` for a bad handle |
| `webrtc_channel_get_peer(channel)` | peer | 0 for a bad handle |
| `webrtc_channel_get_label(channel)` | string | |
| `webrtc_channel_get_protocol(channel)` | string | |
| `webrtc_channel_get_id(channel)` | int | stream id, -1 before it is known |
| `webrtc_channel_is_ordered(channel)` | bool | |
| `webrtc_channel_is_reliable(channel)` | bool | |
| `webrtc_channel_get_buffered_amount(channel)` | int | bytes waiting to be sent |
| `webrtc_channel_set_buffered_low(channel, bytes)` | error | the mark for the `BufferedLow` event |
| `webrtc_channel_get_max_message_size(channel)` | int | largest message both sides accept |

### Messages

| Function | Returns | What it does |
|---|---|---|
| `webrtc_message_read(message, buffer, offset)` | bytes or error | copies a binary message into a buffer and frees it |
| `webrtc_message_free(message)` | error | frees a binary message without reading it |

### GMWebRTC_Tools (plain GML)

| Function | What it does |
|---|---|
| `webrtc_message_to_buffer(event)` | a new buffer with the message, used size set, position 0; -1 if gone |
| `webrtc_send_buffer(channel, buffer, [size])` | sends the first `size` bytes (default `buffer_tell`) |
| `webrtc_settings_unreliable()` | `WebRtcChannelSettings` for an unordered channel with no resends |
| `webrtc_error_name(code)`, `webrtc_peer_state_name(state)`, `webrtc_event_kind_name(kind)` | names for logs |

## 9. Events

One callback per peer, `on_event(event)`, with a `WebRtcEvent`:

| `kind` | Fields | Meaning |
|---|---|---|
| `LocalDescription` | `sdp_type`, `sdp` | send to the other player |
| `LocalCandidate` | `candidate`, `mid` | send to the other player |
| `StateChange` | `state` (`WebRtcPeerState`), `error` on Failed | `Closed` is the peer's last event |
| `GatheringChange` | `state` (`WebRtcGatheringState`) | `Complete`: no more candidates |
| `DataChannel` | `channel`, `label` | the other side made a channel; `ChannelOpen` follows |
| `ChannelOpen` | `channel`, `label` | you can send |
| `ChannelClose` | `channel`, `label` | the channel's last event |
| `ChannelError` | `channel`, `label`, `error` | e.g. a message dropped because too many were unread |
| `Message` | `channel`, `label`, `binary`, `size`, `text` or `message` | text in `text`; binary: read `message` now |
| `BufferedLow` | `channel`, `label` | the send queue fell to the mark |
| `Error` | `error` | something without a return value failed (making the offer or answer) |

`peer` is set in every event.

## 10. Settings and results

`WebRtcSettings` (every field optional):

| Field | Default | |
|---|---|---|
| `ice_servers` | `[]` | STUN / TURN URLs (section 6) |
| `relay_only` | false | only through TURN |
| `port_range_begin`, `port_range_end` | 0, 0 (any) | native only: UDP ports |
| `max_message_size` | 262144 | native only: largest message accepted |
| `max_unread_messages` | 4096 | binary messages kept for reading, all peers together |

`WebRtcChannelSettings`: `ordered` (true), `max_retransmits`, `max_packet_life_time`, `protocol` (""),
`negotiated_id` (-1).

`WebRtcStats`: `state`, `bytes_sent`, `bytes_received`, `rtt_ms`, `local_type`, `remote_type`, `local_address`,
`remote_address`, `channels`.

## 11. Error codes

| `WebRtcError` | | When |
|---|---|---|
| `Ok` | 0 | it worked |
| `InvalidArgument` | -1 | a value out of range, a bad SDP, candidate or ICE server URL |
| `InvalidHandle` | -2 | no such peer, channel or message (closed, read or freed) |
| `WrongState` | -3 | e.g. an answer without an offer, a second offer |
| `NotOpen` | -4 | sending on a channel that is not open |
| `TooLarge` | -5 | a message over the max size, or a buffer too small to read into |
| `Failed` | -6 | the WebRTC library refused it (`webrtc_last_error`) |
| `Unsupported` | -7 | no WebRTC here (an old browser) |
| `Limit` | -8 | over 256 peers, 1024 channels on a peer, or 256 waiting candidates |

## 12. Limits and things to know

- Up to 256 peers and 1024 channels per peer. A game of 8 players connected to each other (a "mesh") uses 7 peers on
  each player.
- One callback per peer. To share one function among many peers, use `method()` or look at `event.peer`.
- `webrtc_peer_close` sends the last events; `webrtc_shutdown` does not.
- Native: every peer has its own threads inside libdatachannel; your callback still runs on the game's thread.
- HTML5: the browser does the work. `webrtc_set_log_level`, `port_range_*` and `max_message_size` do nothing there.
- WebRTC data is always encrypted (DTLS). Signalling is not part of WebRTC: protect your own server.
- Android: `http_request` refuses plain `http://` ("Cleartext HTTP traffic not permitted"). Run the signalling server
  with HTTPS, or, only for tests at home, put `android:usesCleartextTraffic="true"` in Game Options > Android > Inject
  to application tag.
- iOS: the first time the game reaches another device on the same Wi-Fi (a server at home, a player in the same house),
  iOS asks the player "find and connect to devices on your local network". Until they allow it, those connections fail.
  Players across the internet do not trigger the question.
