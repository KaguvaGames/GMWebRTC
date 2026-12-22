// The demo's pages: "Chat and dot" (players in one room of the example signalling server talk and move dots, straight
// from game to game) and "Self-test". The menu is in obj_wr_app's Draw GUI event.

#macro WR_PAIR_TEXTS 30
#macro WR_PAIR_BINARIES 30
#macro WR_PAIR_LARGE 65536
#macro WR_AREA_X 640
#macro WR_AREA_Y 80
#macro WR_AREA_W 620
#macro WR_AREA_H 560

/// Players in one room: every pair of players has its own WebRTC peer (a mesh), made by WrLink.
/// _pair: the autotest between two copies of the demo (two computers, or a game and a browser)
function DemoChatPage(_pair) constructor
{
    title = "Chat and dot";
    pair = _pair;
    links = {};
    chat_lines = [];
    my_x = WR_AREA_X + 60 + random(WR_AREA_W - 120);
    my_y = WR_AREA_Y + 60 + random(WR_AREA_H - 120);
    my_seq = 0;
    next_dot = 0;
    typed = "";
    keyboard_string = "";
    started = current_time;
    var _ice = demo_setting("ice", "");
    ice = _ice == "" ? [] : string_split(_ice, ",", true);
    signal = new WrSignal(demo_signal_url(), demo_setting("room", "demo"), method(self, on_signal_message));
    signal.start();
    // the pair test
    test = { link: undefined, sent: false, texts: 0, texts_bad: 0, binaries: 0, binaries_bad: 0, large: false, dots: 0,
             done_sent: false, done_got: false, result: "", end_at: 0, remote_platform: "?", hello: false };

    static add_line = function(_text, _color = DEMO_TEXT)
    {
        array_push(chat_lines, { text: _text, color: _color });
        if (array_length(chat_lines) > 14) array_delete(chat_lines, 0, 1);
        if (pair) demo_log("chat: " + _text);
    };

    static on_signal_message = function(_from, _type, _data)
    {
        if (!is_string(_from)) return;
        switch (_type)
        {
            case "present": // already in the room when we came: we offer
                if (links[$ _from] == undefined) links[$ _from] = make_link(_from, true);
                break;
            case "joined":
                add_line($"{_from} came into the room", DEMO_SOFT);
                break;
            case "signal":
                if (links[$ _from] == undefined) links[$ _from] = make_link(_from, false);
                links[$ _from].on_signal(_data);
                break;
            case "left":
                var _l = links[$ _from];
                if (_l != undefined)
                {
                    _l.close();
                    struct_remove(links, _from);
                }
                add_line($"{_from} left", DEMO_SOFT);
                break;
        }
    };

    static make_link = function(_remote, _offerer)
    {
        var _l = new WrLink(signal, _remote, _offerer, ice, method(self, on_link_event));
        _l.rx = -100;
        _l.ry = -100;
        _l.rseq = -1;
        _l.platform = "?";
        _l.color = demo_color(struct_names_count(links) + 1);
        if (_l.error != "") add_line(_l.error, DEMO_BAD);
        return _l;
    };

    static on_link_event = function(_link, _e)
    {
        switch (_e.kind)
        {
            case WebRtcEventKind.ChannelOpen:
                if (_e.label == "chat")
                {
                    webrtc_send_text(_link.chat, "p:" + demo_platform_name());
                    add_line($"connected to {_link.remote}", DEMO_GOOD);
                }
                break;
            case WebRtcEventKind.StateChange:
                if (_e.state == WebRtcPeerState.Failed) add_line($"{_link.remote}: {_e.error}", DEMO_BAD);
                break;
            case WebRtcEventKind.Error:
                add_line($"{_link.remote}: {_e.error}", DEMO_BAD);
                break;
            case WebRtcEventKind.Message:
                if (_e.label == "dot" && _e.binary)
                {
                    var _b = webrtc_message_to_buffer(_e);
                    if (_b < 0) break;
                    if (_e.size == 12)
                    {
                        var _seq = buffer_read(_b, buffer_u32);
                        if (_seq > _link.rseq) // unreliable and unordered: an older position may come late
                        {
                            _link.rseq = _seq;
                            _link.rx = buffer_read(_b, buffer_f32);
                            _link.ry = buffer_read(_b, buffer_f32);
                        }
                        if (pair) test.dots++;
                    }
                    buffer_delete(_b);
                }
                else if (_e.label == "chat") on_chat(_link, _e);
                break;
        }
    };

    static on_chat = function(_link, _e)
    {
        if (_e.binary) // the pair test's binary messages
        {
            var _b = webrtc_message_to_buffer(_e);
            if (_e.size == WR_PAIR_LARGE) test.large = wr_payload_matches(_b, 777777, WR_PAIR_LARGE);
            else if (wr_payload_matches(_b, test.binaries, wr_payload_size(test.binaries * 3))) test.binaries++;
            else test.binaries_bad++;
            if (_b >= 0) buffer_delete(_b);
            return;
        }
        var _kind = string_copy(_e.text, 1, 2), _rest = string_delete(_e.text, 1, 2);
        switch (_kind)
        {
            case "c:": add_line($"{_link.platform}: {_rest}", _link.color); break;
            case "p:":
                _link.platform = _rest;
                test.remote_platform = _rest;
                add_line($"{_link.remote} plays on {_rest}", DEMO_SOFT);
                break;
            case "t:":
                if (_rest == string(test.texts)) test.texts++;
                else test.texts_bad++;
                break;
            case "d:": test.done_got = true; break;
        }
    };

    static say = function(_text)
    {
        if (_text == "") return;
        var _sent = 0, _names = struct_get_names(links);
        for (var _i = 0; _i < array_length(_names); _i++)
        {
            var _l = links[$ _names[_i]];
            if (_l.is_open() && webrtc_send_text(_l.chat, "c:" + _text) == WebRtcError.Ok) _sent++;
        }
        add_line(_sent > 0 ? $"me: {_text}" : $"me: {_text} (nobody here yet)", DEMO_HOT);
    };

    static step = function(_dt)
    {
        signal.update();
        // my dot: drag it, or the arrow keys
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        if (mouse_check_button(mb_left) && point_in_rectangle(_mx, _my, WR_AREA_X, WR_AREA_Y, WR_AREA_X + WR_AREA_W, WR_AREA_Y + WR_AREA_H))
        {
            my_x = lerp(my_x, _mx, min(1, 12 * _dt));
            my_y = lerp(my_y, _my, min(1, 12 * _dt));
        }
        var _kx = keyboard_check(vk_right) - keyboard_check(vk_left), _ky = keyboard_check(vk_down) - keyboard_check(vk_up);
        if (pair) // the autotest moves in a circle
        {
            _kx = cos(current_time / 400);
            _ky = sin(current_time / 400);
        }
        my_x = clamp(my_x + _kx * 320 * _dt, WR_AREA_X + 16, WR_AREA_X + WR_AREA_W - 16);
        my_y = clamp(my_y + _ky * 320 * _dt, WR_AREA_Y + 16, WR_AREA_Y + WR_AREA_H - 16);
        // 20 times a second to everyone, on the unreliable channel
        if (current_time >= next_dot)
        {
            next_dot = current_time + 50;
            my_seq++;
            var _b = buffer_create(12, buffer_fixed, 1);
            buffer_write(_b, buffer_u32, my_seq);
            buffer_write(_b, buffer_f32, my_x);
            buffer_write(_b, buffer_f32, my_y);
            var _names = struct_get_names(links);
            for (var _i = 0; _i < array_length(_names); _i++)
            {
                var _l = links[$ _names[_i]];
                if (_l.dot > 0 && webrtc_channel_get_state(_l.dot) == WebRtcChannelState.Open) webrtc_send(_l.dot, _b, 0, 12);
            }
            buffer_delete(_b);
        }
        // typing (desktop keyboards, and the phone's keyboard after a touch on the box)
        if (keyboard_string != "")
        {
            typed = string_copy(typed + keyboard_string, 1, 120);
            keyboard_string = "";
        }
        if (keyboard_check_pressed(vk_backspace)) typed = string_copy(typed, 1, max(0, string_length(typed) - 1));
        if (keyboard_check_pressed(vk_enter))
        {
            say(typed);
            typed = "";
        }
        if (pair) pair_step();
    };

    /// The autotest between two copies: messages both ways, checked, then RESULT in the log
    static pair_step = function()
    {
        if (test.result != "")
        {
            if (current_time >= test.end_at && test.end_at > 0)
            {
                test.end_at = 0;
                obj_wr_app.press = "< Back to menu";
            }
            return;
        }
        if (test.link == undefined)
        {
            var _names = struct_get_names(links);
            for (var _i = 0; _i < array_length(_names); _i++) if (links[$ _names[_i]].is_open()) test.link = links[$ _names[_i]];
        }
        var _l = test.link;
        if (_l != undefined && !test.sent && _l.dot > 0 && webrtc_channel_get_state(_l.dot) == WebRtcChannelState.Open)
        {
            test.sent = true;
            var _ok = true;
            for (var _i = 0; _i < WR_PAIR_TEXTS; _i++) if (webrtc_send_text(_l.chat, $"t:{_i}") != WebRtcError.Ok) _ok = false;
            for (var _i = 0; _i < WR_PAIR_BINARIES; _i++)
            {
                var _p = wr_make_payload(_i, wr_payload_size(_i * 3));
                if (webrtc_send(_l.chat, _p, 0, buffer_get_size(_p)) != WebRtcError.Ok) _ok = false;
                buffer_delete(_p);
            }
            var _big = wr_make_payload(777777, WR_PAIR_LARGE);
            if (webrtc_send(_l.chat, _big, 0, WR_PAIR_LARGE) != WebRtcError.Ok) _ok = false;
            buffer_delete(_big);
            demo_log(_ok ? "sent the test messages" : "FAIL sending: " + webrtc_last_error());
            obj_wr_app.press = "Hello!"; // and a chat message through the button
        }
        var _got_all = test.texts == WR_PAIR_TEXTS && test.binaries == WR_PAIR_BINARIES && test.large;
        if (_l != undefined && _got_all && !test.done_sent)
        {
            test.done_sent = true;
            webrtc_send_text(_l.chat, "d:");
        }
        var _timeout = current_time - started > 90000;
        if ((_got_all && test.done_got && test.dots >= 5) || _timeout)
        {
            var _ok = _got_all && test.done_got && test.dots >= 5 && test.texts_bad == 0 && test.binaries_bad == 0;
            demo_log($"this side: {demo_platform_name()}, other side: {test.remote_platform}");
            demo_log($"texts {test.texts}/{WR_PAIR_TEXTS} in order (wrong {test.texts_bad}), binary {test.binaries}/{WR_PAIR_BINARIES} (wrong {test.binaries_bad}), {WR_PAIR_LARGE} B message {test.large ? "ok" : "missing"}, dots {test.dots}, other side done {test.done_got}");
            if (_l != undefined)
            {
                var _st = webrtc_peer_get_stats(_l.peer);
                if (is_struct(_st)) demo_log($"route: {_st.local_type} {_st.local_address} -> {_st.remote_type} {_st.remote_address}, rtt {_st.rtt_ms} ms, sent {_st.bytes_sent} B, received {_st.bytes_received} B");
                demo_log($"candidates sent {_l.candidates_out}, received {_l.candidates_in}, errors: {_l.error}");
            }
            else demo_log($"no connection; signalling: joined {signal.joined}, {signal.failed}");
            test.result = _ok ? "PASS" : "FAIL";
            demo_log($"pair test {test.result} after {(current_time - started) div 1000} s");
            demo_write_log("gmwebrtc_pair_log" + demo_setting("tag", "") + ".txt", test.result);
            obj_wr_app.shot = "pair";
            test.end_at = current_time + 4000; // the other side may still wait for our "done"
        }
    };

    static draw = function()
    {
        // chat
        demo_round(20, 80, 600, 440, DEMO_PANEL, 18);
        if (signal.failed != "") demo_text(40, 96, signal.failed, DEMO_BAD, 20);
        else if (!signal.joined) demo_text(40, 96, $"Joining room \"{signal.room_name}\" at {signal.url}...", DEMO_SOFT, 20);
        else if (struct_names_count(links) == 0) demo_text(40, 96, $"In room \"{signal.room_name}\" as {signal.me}. Start a second copy of the demo\n(here, on another computer, or in a browser) to talk.", DEMO_SOFT, 20);
        for (var _i = 0; _i < array_length(chat_lines); _i++)
        {
            var _line = chat_lines[array_length(chat_lines) - 1 - _i];
            var _y = 480 - _i * 28;
            if (_y < 150) break;
            demo_text(40, _y, _line.text, _line.color, 20);
        }
        // typing box and buttons
        var _over_box = demo_mouse_in(20, 532, 460, 56);
        demo_round(20, 532, 460, 56, _over_box ? #27324a : DEMO_PANEL, 14);
        demo_text(36, 546, typed == "" ? "Type here, Enter sends" : typed + ((current_time div 500) mod 2 ? "|" : ""), typed == "" ? DEMO_SOFT : DEMO_TEXT, 22);
        if (_over_box && mouse_check_button_pressed(mb_left) && !obj_wr_app.autotest) keyboard_virtual_show(kbv_type_default, kbv_returnkey_send, kbv_autocapitalize_sentences, false);
        if (demo_button(490, 532, 130, 56, "Send"))
        {
            say(typed);
            typed = "";
        }
        var _quick = ["Hello!", "Good game", "Ready?"];
        for (var _i = 0; _i < 3; _i++) if (demo_button(20 + _i * 204, 604, 192, 56, _quick[_i])) say(_quick[_i]);

        // the dots
        demo_round(WR_AREA_X, WR_AREA_Y, WR_AREA_W, WR_AREA_H, DEMO_PANEL, 18);
        demo_text(WR_AREA_X + WR_AREA_W / 2, WR_AREA_Y + 12, "Drag your dot (or the arrow keys)", DEMO_SOFT, 20, fa_center);
        var _names = struct_get_names(links), _y = 660;
        for (var _i = 0; _i < array_length(_names); _i++)
        {
            var _l = links[$ _names[_i]];
            if (_l.rseq >= 0) demo_dot(_l.rx, _l.ry, 16, _l.color);
            var _st = webrtc_peer_get_state(_l.peer) ?? WebRtcPeerState.Closed;
            if (_i < 2)
            {
                var _route = "";
                if (_st == WebRtcPeerState.Connected)
                {
                    var _stats = webrtc_peer_get_stats(_l.peer);
                    if (is_struct(_stats)) _route = $", {_stats.local_type} to {_stats.remote_type}, {_stats.rtt_ms} ms";
                }
                demo_dot(WR_AREA_X + 10, _y + 14 + _i * 24, 7, _l.color);
                demo_text(WR_AREA_X + 24, _y + _i * 24, $"{_l.remote} ({_l.platform}): {webrtc_peer_state_name(_st)}{_route}", DEMO_SOFT, 18);
            }
        }
        demo_dot(my_x, my_y, 18, c_white);
        demo_dot(my_x, my_y, 12, DEMO_HOT);
        if (pair) demo_text(DEMO_W - 20, 14, test.result == "" ? "pair test..." : "pair test " + test.result, test.result == "FAIL" ? DEMO_BAD : DEMO_GOOD, 24, fa_right);
    };

    static http_event = function(_load) { signal.http_event(_load); };

    static clean = function()
    {
        var _names = struct_get_names(links);
        for (var _i = 0; _i < array_length(_names); _i++) links[$ _names[_i]].close();
        links = {};
        signal.leave();
    };
}

/// The self-test page: runs WrSelfTest and shows its lines
function DemoTestsPage() constructor
{
    title = "Self-test";
    if (!variable_global_exists("wr_test") || global.wr_test.done) global.wr_test = new WrSelfTest();
    static step = function(_dt) { global.wr_test.update(); };
    static draw = function()
    {
        var _t = global.wr_test, _n = array_length(_t.lines);
        demo_round(20, 80, DEMO_W - 40, 600, DEMO_PANEL, 18);
        var _first = max(0, _n - 26);
        for (var _i = _first; _i < _n; _i++)
        {
            var _line = _t.lines[_i];
            demo_text(40, 92 + (_i - _first) * 22, _line, string_copy(_line, 1, 4) == "FAIL" ? DEMO_BAD : DEMO_SOFT, 17);
        }
        var _summary = _t.done ? $"{_t.passed} passed, {_t.failed} failed" : $"running... {_t.passed} passed, {_t.failed} failed";
        demo_text(DEMO_W - 30, 690, _summary, _t.failed > 0 ? DEMO_BAD : DEMO_GOOD, 22, fa_right);
    };
    static http_event = function(_load) {};
    static clean = function() {};
}
