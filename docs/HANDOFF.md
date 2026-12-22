# Notes for developers

## Where things are

E = `source/GMWebRTC_gml/extensions/GMWebRTC`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMWebRTC_API` and most of `E/GMWebRTC.yy` from it |
| `S/src/native/GMWebRTC_native.cpp` | every function on Windows, macOS, Linux, Android and iOS, on libdatachannel |
| `E/GMWebRTC.js` | every function in browsers, on `RTCPeerConnection`. Written by hand: it speaks extgen's wire format itself |
| `S/third_party` | libdatachannel, libjuice, usrsctp, Mbed TLS and plog as they come from their authors ([VERSION.txt](../source/GMWebRTC_gml/extensions/GMWebRTC/source/third_party/VERSION.txt)), our `CMakeLists.txt` for them, and `config/` (Mbed TLS settings, Windows mutexes, iOS names) |
| `scripts/GMWebRTC_Tools` | plain GML helpers for games (message to buffer, names of codes) |
| `scripts/scr_wr_*`, `objects/obj_wr_app` | the demo, the self-test (`scr_wr_tests`) and the pair test (`scr_wr_pages`). `tools/gen_demo_yy.py` makes their .yy files and the .yyp |
| `signalling/server.py`, `server.js` | the example signalling server (the same protocol in Python and Node, no packages) |

## How it works

- **The same behaviour twice.** `GMWebRTC_native.cpp` and `GMWebRTC.js` must agree: the same checks of arguments, the same
  error codes and the same events in the same order. The self-test runs on both and counts its checks
  (`WR_SELFTEST_CHECKS`). Change both, or the count tells.
- **Threads (native).** libdatachannel calls back on its own threads. The callbacks only build a `WebRtcEvent` and give it to
  `GMFunction::call`; ExtensionCore hands it to GML on the next frame. A peer's `dead` flag (under `emit_mx`) stops events
  once `webrtc_peer_close` has sent the last ones. The global maps' mutex is never held during a libdatachannel call.
- **Offers and answers only when asked.** `disableAutoNegotiation` is on, so libdatachannel does what a browser does: the
  offer comes from `webrtc_create_offer`, and the answer is made right after a remote offer. Candidates that come before
  the remote description wait in `early_candidates` (both sides).
- **Binary messages** wait in a map until `webrtc_message_read` / `_free`. They are dropped after 10 s, or when there are
  `max_unread_messages` (a `ChannelError` tells).
- **Browsers' hidden addresses.** A browser's `xxxx.local` candidates can't be used by libjuice; they fail quietly. The
  browser then reaches the native side through the native side's candidates (the native side sees a "prflx" route).
- **iOS names.** Every extension of a game ends up in one iOS program, so the C libraries' global names get the prefix `gmwrtc_`
  from `config/gmwebrtc_names.h` (iOS builds only). GMMQTT, for example, has its own Mbed TLS 3.6.8. `tools/mac/make_names.sh`
  writes the file from a macOS build. libdatachannel's C++ names stay in its `rtc` namespace.
- **Mbed TLS settings** (`config/gmwebrtc_mbedtls_config.h`): threading on (libdatachannel needs it; on Windows with SRW locks,
  installed in `ensure_init`), DTLS-SRTP on (libdatachannel always offers its profiles), and the parts nobody uses off.

## Build

| | |
|---|---|
| glue code, after a change of the spec | `tools/mac/extgen.sh` (runs extgen on the Mac), `tools/mac/pull_generated.sh`, then `tools/patch_extcore_web.pl`, `tools/patch_callbacks_web.py`, `tools/sync_yy.py`, `tools/mac/patch_ios_min.pl` (extgen's HTML5 and iOS faults) |
| Windows | `tools/windows/build_win.ps1`; with Igor and the self-test: `wr_task.ps1` (a scheduled task in the desktop session) |
| Linux | `tools/linux/wr_build.sh` (Ubuntu 22.04 for its older glibc) |
| macOS, with the self-test | `tools/mac/wr_run_mac.sh` |
| Android | `tools/mac/wr_android_mac.sh` (NDK r27+), then `tools/windows/wr_apk.ps1` |
| iOS | `tools/mac/wr_ios_build.sh`, then `wr_ios_sim.sh` |
| HTML5 | `tools/web/run_web.sh` (Igor HTML5 build, then headless Edge) |

Never run `gm-cli resourcetool` on the project. Igor builds a copy, never this folder.

## Test

- **Self-test.** The demo tests itself with `GMWEBRTC_AUTOTEST=1`, `-autotest` or `?autotest=1`. Two peers inside one game
  connect, send texts and binary messages both ways, and try every function with good and bad arguments. It writes
  `gmwebrtc_autotest_log.txt` (last line `RESULT=PASS` or `FAIL`) and a picture of each page. It also presses every
  button of the demo once.
- **Pair test.** Two copies of the demo meet through the example signalling server: `GMWEBRTC_PAIR=1 GMWEBRTC_SIGNAL=<url>
  GMWEBRTC_ROOM=<name>`, or `-pair 1 -signal <url> -room <name>`, or `?pair=1&signal=<url>&room=<name>` in a browser. Each
  side sends:
  - 30 texts and 30 binary messages, checked for order and content;
  - one 64 KB message;
  - its dot 20 times a second on the unreliable channel.

  Then it logs the route (`host`, `srflx`, `prflx`, `relay`), the round-trip time and `RESULT=` in
  `gmwebrtc_pair_log<tag>.txt`. The machines can reach the signalling server through an SSH tunnel (`ssh -R
  8787:127.0.0.1:8787 <machine>`): only the signalling goes through it, the game data goes straight between the machines.
- `run_web.sh` with `PAIR=2` runs two browser pages against each other; with `PAIR=1` one page (start the other side
  yourself).

## A newer libdatachannel

1. Replace the folders in `S/third_party` with the versions that libdatachannel's own submodules name.
2. Note the versions and sha256 in `VERSION.txt`.
3. Check `third_party/CMakeLists.txt` against libdatachannel's and usrsctp's own CMake files (new files, new defines).
4. Run `make_names.sh`, then all the tests.

## Traps that cost time

- `room` and `id` are GameMaker's own variables: a struct literal `{ room: x }` sets the game's room instead (it crashed
  with "@@NewGMLObject@@ argument 1 incorrect type"). The demo fills such structs with `[$ "room"]`.
- **Build machines' folders in the libraries.** `__FILE__` texts and plog's function names (`lambda at /home/...` with older
  clang) carry the build folder. `third_party/CMakeLists.txt` maps it away (`-ffile-prefix-map`, MSVC `/d1trimfile`
  without a separator at the end: `"...\"` swallows the quote), and `config/gmwebrtc_plog.h` gives plog `__func__`. After a
  build, search the library for the build folder's name before committing it.
- cmd's `if not exist X mkdir X & cd ...` puts the whole rest of the line inside the `if`: write `(if not exist X mkdir X) & ...`.
- Mbed TLS without `MBEDTLS_SSL_DTLS_SRTP` does not compile with libdatachannel, even with media off.
- libdatachannel's `tls.hpp` refuses Mbed TLS without `MBEDTLS_THREADING_C`. Windows has no pthreads: `MBEDTLS_THREADING_ALT`
  with SRW locks.
- iOS static libraries don't take in other static libraries: every third-party library is an OBJECT library whose objects
  go into the extension's own target.
- In a browser, `RTCPeerConnection.getStats` is asynchronous: `webrtc_peer_get_stats` gives the numbers of up to a second ago.
- A browser game's buffers: the extension's writes don't move the used size (`webrtc_message_to_buffer` sets it).

## Real phones (2026-12-22)

- Phones have no command line: a pair-test APK gets its settings built in (`wr_apk.ps1 -Settings "pair=1&signal=...&room=...&tag=..."`,
  which fills the `DEMO_SETTINGS` macro in a copy). On iOS, `devicectl ... process launch --environment-variables` sets
  the same `GMWEBRTC_*` variables the computers use.
- Android refuses `http://` to the signalling server: `-Settings` with an http address also adds
  `android:usesCleartextTraffic="true"` to the copy's Android options.
- iOS asks about the local network once per install. Keep the app installed between runs, and give every run its own tag:
  the log name carries the tag, and a log left from the last run would otherwise be read as this run's result.
- The iOS library failed to build after the path-trimming flags: CMake drops a repeated `-include`, leaving a bare header
  as a second input ("cannot specify -o when generating multiple output files"). The flags are now written `SHELL:-include ...`.
