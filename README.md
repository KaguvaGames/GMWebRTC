# GMWebRTC

Peer-to-peer data channels for GameMaker, between native games and browser games. A player on Windows, macOS, Linux,
Android or iOS and a player in a browser (HTML5 export) connect straight to each other, without a game server in the
middle. Every function starts with `webrtc_`.

- **Native and browser together:** the native platforms use [libdatachannel](https://github.com/paullouisageneau/libdatachannel),
  browsers use their own `RTCPeerConnection`. Both speak standard WebRTC, so any pair connects: native and native,
  browser and browser, native and browser.
- **Reliable or fast:** each channel is reliable and ordered (like TCP), or unreliable and unordered (like UDP), or in
  between (a number of retries, or a time limit).
- **Buffers and text:** send a buffer or a string; messages arrive whole, up to 256 KB.
- **Events, no polling:** connection state, channels, messages and errors come to one callback per peer, on the game's
  thread, in order.
- **STUN and TURN:** give your servers' addresses; through TURN, players behind strict networks still connect.
- **You choose the signalling:** the few texts that two players must swap first go through your own lobby, server or
  service. A tiny example server comes with it ([signalling/](signalling/), Python or Node, no packages).

```gml
var _settings = new WebRtcSettings();
_settings.ice_servers = ["stun:stun.l.google.com:19302"];
peer = webrtc_peer_create(_settings, function(_e)
{
    switch (_e.kind)
    {
        case WebRtcEventKind.LocalDescription: my_signal_send({ t: _e.sdp_type, sdp: _e.sdp }); break;
        case WebRtcEventKind.LocalCandidate: my_signal_send({ t: "cand", cand: _e.candidate, mid: _e.mid }); break;
        case WebRtcEventKind.ChannelOpen: webrtc_send_text(_e.channel, "hello"); break;
        case WebRtcEventKind.Message: if (!_e.binary) show_debug_message(_e.text); break;
    }
});
chat = webrtc_channel_create(peer, "chat", undefined);                          // reliable
moves = webrtc_channel_create(peer, "moves", webrtc_settings_unreliable());     // fast, may lose some
webrtc_create_offer(peer);
```

![The demo in a browser, connected to a player on macOS: they chat and move their dots](docs/pictures/demo.png)

[The guide](docs/GUIDE.md) explains every function, signalling, STUN / TURN and native-with-browser play.
[Notes for developers](docs/HANDOFF.md) say how it is built and tested.

## When to use it

**A good choice for:**

- Games for two to a few players who connect straight to each other, with no game server to pay for.
- A browser player and a phone or computer player in the same match.
- Fast messages that may get lost, such as positions, next to safe ones, such as chat.

**Better with something else:**

- Games where cheating matters, or with many players: a game server that decides is better, and we tried only two players.
- Players on the same Wi-Fi with no browser among them: GameMaker's own network functions need no extra server.
- Going live with no server at all: players need one to find each other, and some networks also need a paid relay (TURN).

## What is in the repository

| | |
|---|---|
| `source/GMWebRTC_gml` | the GameMaker project: the extension `GMWebRTC`, the helper script `GMWebRTC_Tools`, and the demo |
| `signalling/server.py`, `server.js` | an example signalling server (rooms, long polling, no packages). For tests and as a model, not for the internet as it is |
| `tools/` | build and test scripts per platform |

**The demo** has two pages. *Chat and dot*: players in the same room of the signalling server meet; they chat (reliable
channel) and each moves a dot with the mouse or a finger (unreliable channel, 20 times a second). *Self-test*: two peers
inside one game connect and test every function. Both pages have a "Back to menu" button.

Start the server with `python signalling/server.py` (or `node signalling/server.js`), then two copies of the demo.
Native copies look for it at `127.0.0.1:8787`, browser copies at port 8787 of the page's own host. Other addresses:
`-signal http://host:8787 -room name` on the command line, `?signal=...&room=...` in a browser.

## Platforms and tests

**Self-test:** two peers in one game connect through every step (offer, answer, candidates), then:

- texts and binary messages go both ways, of every size up to 64 KB, on reliable and unreliable channels;
- states, stats, buffered amounts and closing are checked;
- every function is called with wrong arguments too.

100 checks in all. **Pair test:** two copies of the demo, on one machine or on two, meet through the example server.
Each side sends:

- 30 texts and 30 binary messages, checked for order and content;
- one 64 KB message;
- its dot 20 times a second.

Results of 2026-12-21 (computers, emulator, simulator) and 2026-12-22 (real phones):

| Platform | Self-test | Built with |
|---|---|---|
| Windows x64 | 100/100 | MSVC 2022 |
| macOS (arm64 + x86_64) | 100/100 | Xcode clang, macOS 11+ |
| Linux x64 | 100/100 | clang, Ubuntu 22.04 (glibc 2.34) |
| HTML5 (Edge, headless) | 100/100 | browser WebRTC |
| Android emulator (x86_64, Android 15) | 100/100 | NDK; also arm64-v8a and armeabi-v7a (not run) |
| iOS simulator (iPhone 17, iOS 27.2) | 100/100 | Xcode, iOS 15+ |
| **Real iPhone 13** | 100/100 | same iOS library |
| **Real Pixel 9** (Android 17, arm64) | 100/100 | same Android library |

| Pair test | Same machine | Two machines |
|---|---|---|
| browser and browser | PASS (two Edge pages) | not tried |
| native and browser | not tried | PASS (macOS and Edge on Windows, over the LAN) |
| native and native | PASS (two macOS copies; two Windows copies) | PASS (Windows and macOS, over the LAN, rtt 22-24 ms) |
| phone and phone | not tried | PASS (real iPhone 13 and real Pixel 9 on home Wi-Fi, rtt 20-23 ms) |
| phone and computer | not tried | PASS (iPhone 13 and Windows, rtt 15-16 ms; Pixel 9 and Windows, rtt 41-49 ms) |

The "route" in a pair log is how the two found each other: `host` (a local address), `srflx` (through STUN), `prflx`
(learned from the other side's packets) or `relay` (TURN).

### Not tried

- **Phones on mobile data** were not tried: the phones were only tested on home Wi-Fi.
- **No TURN server** was used: all tests ran on one machine or one home network, where STUN was not needed either.
  Players behind strict NATs or company firewalls need TURN; that path is libdatachannel's and the browser's own code,
  not tested here.
- **Across the internet** (two different networks) was not tried.
- **Browsers:** only Microsoft Edge (Chromium). Firefox and Safari were not tried.
- **Linux:** only X11 in a virtual machine, one distribution.
- **Many players:** the demo was tried with two players. A mesh of more players works the same way (one peer per other
  player), but was not tested beyond two.
- **Consoles** are not supported.

## Before using it in a game

- **Signalling is yours.** The example server keeps no accounts, checks nobody and has no TLS: run it for tests, or read
  it as a model for your own.
- **Browser pages need HTTPS** (or `localhost`) for WebRTC in most browsers once they are on the internet.
- **Android blocks plain `http://`.** GameMaker's `http_request` on Android refuses a signalling server without HTTPS
  ("Cleartext HTTP traffic not permitted"). Use HTTPS, or for a test on your own network add
  `android:usesCleartextTraffic="true"` in Game Options > Android > Inject to application tag.
- **iPhones ask about the local network.** iOS asks the player once before the game may reach devices on the same Wi-Fi
  (a signalling server or another player at home). Add `NSLocalNetworkUsageDescription` to say why.
- **STUN is free and public, TURN is not.** Public STUN servers (such as Google's) find the address; for the players they
  can't connect, run a TURN server (for example coturn) or rent one.
- **Messages are encrypted** (DTLS), as WebRTC demands. The other player can still send anything: check what you receive.
- **A player's address** (their IP) is seen by the other player, as with any peer-to-peer game.

## Support

GMWebRTC is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

GMWebRTC is free, also in games that you sell. Your game's credits must say "Uses GMWebRTC by Kaguva Games". See
[LICENSE](LICENSE).

The native libraries contain the work of others: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt) has all their
licences; give that text with your game.

- libdatachannel and libjuice: Mozilla Public License 2.0 (MPL). The MPL allows them in a closed, sold game. It asks:
  - keep their licence text with the game (the file above does that);
  - say where their source code can be found: this repository, or the authors' own;
  - if you change *their* files, publish those changed files under the MPL. Your own code stays yours.
- usrsctp: BSD 3-Clause. Mbed TLS: Apache License 2.0. plog: MIT.

Browser games contain none of these libraries: the browser does the work.

Their authors have nothing to do with GMWebRTC and don't recommend it.

## Before there was GMWebRTC

Searched on 2026-12-21: no GameMaker extension offered WebRTC data channels on both native platforms and the browser.
There were browser-only ones, and native networking without browsers. NamazuStudios' crossfire plans GameMaker support,
but it was not out yet.
