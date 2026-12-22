// The self-test: two peers in this one game (A and B) connect to each other through this computer, with the
// signalling done directly in GML, and every function is tried, also with wrong arguments. The same checks run on
// every platform; the autotest counts them (WR_SELFTEST_CHECKS) so that a run that skips some is no PASS.
// Browsers hide their own address in the statistics: local_address may be "" there.

#macro WR_SELFTEST_CHECKS 100
#macro WR_BINARY_COUNT 100
#macro WR_TEXT_COUNT 50
#macro WR_DOT_COUNT 50

/// The bytes of test message number _seq with _size bytes (both sides make it, to compare)
function wr_make_payload(_seq, _size)
{
    var _b = buffer_create(max(1, _size), buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, (_seq * 37 + 11) mod 256, _size);
    if (_size >= 4) buffer_poke(_b, 0, buffer_u32, _seq);
    if (_size >= 8) buffer_poke(_b, 4, buffer_u32, _size);
    if (_size >= 12) buffer_poke(_b, _size - 4, buffer_u32, _seq * 7 + _size);
    return _b;
}

/// The size of binary test message _seq: from 1 byte to about 6 KB
function wr_payload_size(_seq) { return 1 + ((_seq * 997) mod 6000); }

/// True when the received buffer _got (from webrtc_message_to_buffer) is test message _seq of _size bytes
function wr_payload_matches(_got, _seq, _size)
{
    if (_got < 0 || buffer_get_size(_got) != _size) return false;
    var _want = wr_make_payload(_seq, _size);
    var _same = buffer_crc32(_got, 0, _size) == buffer_crc32(_want, 0, _size);
    buffer_delete(_want);
    return _same;
}

function WrSelfTest() constructor
{
    passed = 0;
    failed = 0;
    done = false;
    lines = [];
    step = 0;
    step_start = current_time;
    a = -1;
    b = -1;
    c = -1;
    ch_a = {};          // label -> channel, on A
    ch_b = {};          // label -> channel, on B
    open_a = {};        // label -> true once ChannelOpen came, on A
    open_b = {};
    closed_a = {};      // label -> true once ChannelClose came
    closed_b = {};
    order_ok_b = true;  // B saw DataChannel before ChannelOpen
    state_a = WebRtcPeerState.New;
    state_b = WebRtcPeerState.New;
    closed_state_b = false;
    sdp_type_a = "";
    sdp_type_b = "";
    offer_sdp = "";
    gathered_a = false;
    candidates_a = 0;
    candidates_b = 0;
    errors = [];
    text_b = "";                 // the first text B got on "chat"
    text_b_binary = true;
    text_b_size = -1;
    texts_a = [];                // texts A got
    binaries_ok = 0;             // binary messages B got right, in order
    binaries_bad = 0;
    dots_b = 0;
    neg_text_b = "";
    large_size = 0;
    large_ok = false;
    free_ok = -1;
    free_again = -1;
    read_freed = -1;
    c_answer = "";
    expect_text = "hello: ünïcødé ✓ 🎮";

    static check = function(_name, _ok, _detail = "")
    {
        if (_ok) passed++;
        else failed++;
        var _line = (_ok ? "ok   " : "FAIL ") + _name + (_ok || _detail == "" ? "" : " (" + string(_detail) + ")");
        array_push(lines, _line);
        demo_log(_line);
    };

    static on_a = function(_e)
    {
        switch (_e.kind)
        {
            case WebRtcEventKind.LocalDescription:
                sdp_type_a = _e.sdp_type;
                offer_sdp = _e.sdp;
                var _r = webrtc_set_remote_description(b, _e.sdp_type, _e.sdp);
                if (_r != WebRtcError.Ok) array_push(errors, "B set_remote: " + webrtc_last_error());
                break;
            case WebRtcEventKind.LocalCandidate:
                candidates_a++;
                webrtc_add_remote_candidate(b, _e.candidate, _e.mid);
                break;
            case WebRtcEventKind.GatheringChange:
                if (_e.state == WebRtcGatheringState.Complete) gathered_a = true;
                break;
            case WebRtcEventKind.StateChange:
                state_a = _e.state;
                break;
            case WebRtcEventKind.ChannelOpen:
                open_a[$ _e.label] = true;
                break;
            case WebRtcEventKind.ChannelClose:
                closed_a[$ _e.label] = true;
                break;
            case WebRtcEventKind.Message:
                if (_e.label == "chat" && !_e.binary) array_push(texts_a, _e.text);
                else if (_e.binary) webrtc_message_free(_e.message);
                break;
            case WebRtcEventKind.Error:
                array_push(errors, "A: " + _e.error);
                break;
        }
    };

    static on_b = function(_e)
    {
        switch (_e.kind)
        {
            case WebRtcEventKind.LocalDescription:
                sdp_type_b = _e.sdp_type;
                var _r = webrtc_set_remote_description(a, _e.sdp_type, _e.sdp);
                if (_r != WebRtcError.Ok) array_push(errors, "A set_remote: " + webrtc_last_error());
                break;
            case WebRtcEventKind.LocalCandidate:
                candidates_b++;
                webrtc_add_remote_candidate(a, _e.candidate, _e.mid);
                break;
            case WebRtcEventKind.StateChange:
                state_b = _e.state;
                if (_e.state == WebRtcPeerState.Closed) closed_state_b = true;
                break;
            case WebRtcEventKind.DataChannel:
                ch_b[$ _e.label] = _e.channel;
                break;
            case WebRtcEventKind.ChannelOpen:
                if (_e.label != "neg" && ch_b[$ _e.label] != _e.channel) order_ok_b = false;
                open_b[$ _e.label] = true;
                break;
            case WebRtcEventKind.ChannelClose:
                closed_b[$ _e.label] = true;
                break;
            case WebRtcEventKind.Message:
                on_b_message(_e);
                break;
            case WebRtcEventKind.Error:
                array_push(errors, "B: " + _e.error);
                break;
        }
    };

    static on_b_message = function(_e)
    {
        if (_e.label == "chat" && !_e.binary)
        {
            if (text_b_size < 0)
            {
                text_b = _e.text;
                text_b_binary = _e.binary;
                text_b_size = _e.size;
            }
            return;
        }
        if (_e.label == "dot")
        {
            dots_b++;
            webrtc_message_free(_e.message);
            return;
        }
        if (_e.label == "neg")
        {
            if (!_e.binary) neg_text_b = _e.text;
            else
            {
                // the message to throw away: free it, then it is gone
                free_ok = webrtc_message_free(_e.message);
                free_again = webrtc_message_free(_e.message);
                var _tmp = buffer_create(16, buffer_fixed, 1);
                read_freed = webrtc_message_read(_e.message, _tmp, 0);
                buffer_delete(_tmp);
            }
            return;
        }
        if (_e.label == "chat" && _e.binary)
        {
            var _got = webrtc_message_to_buffer(_e);
            if (_e.size > 100000)
            {
                large_size = _e.size;
                large_ok = wr_payload_matches(_got, 999999, _e.size);
            }
            else
            {
                if (wr_payload_matches(_got, binaries_ok, wr_payload_size(binaries_ok))) binaries_ok++;
                else binaries_bad++;
            }
            if (_got >= 0) buffer_delete(_got);
        }
    };

    static waited = function() { return current_time - step_start; };

    static next = function()
    {
        step++;
        step_start = current_time;
    };

    /// Every step: true when the test is over
    static update = function()
    {
        if (done) return true;
        switch (step)
        {
            case 0: first_checks(); next(); break;
            case 1: make_pair(); next(); break;
            case 2:
                var _ready = state_a == WebRtcPeerState.Connected && state_b == WebRtcPeerState.Connected
                    && (open_a[$ "chat"] ?? false) && (open_a[$ "dot"] ?? false) && (open_a[$ "neg"] ?? false)
                    && (open_b[$ "chat"] ?? false) && (open_b[$ "dot"] ?? false) && (open_b[$ "neg"] ?? false);
                if (_ready || waited() > 20000)
                {
                    check("the two peers connect and all 6 channel ends open", _ready, $"A {webrtc_peer_state_name(state_a)}, B {webrtc_peer_state_name(state_b)}, errors {errors}");
                    next();
                }
                break;
            case 3: connected_checks(); next(); break;
            case 4:
                var _all = text_b_size >= 0 && binaries_ok + binaries_bad >= WR_BINARY_COUNT && array_length(texts_a) >= WR_TEXT_COUNT
                    && neg_text_b != "" && large_size > 0 && free_ok != -1 && dots_b > 0;
                if ((_all && waited() > 500) || waited() > 20000)
                {
                    message_checks();
                    next();
                }
                break;
            case 5:
                // statistics: browsers update them once a second
                if (waited() > 1500 && (gathered_a || waited() > 10000))
                {
                    stats_checks();
                    var _r = webrtc_channel_close(ch_a.dot);
                    check("webrtc_channel_close", _r == WebRtcError.Ok, webrtc_last_error());
                    next();
                }
                break;
            case 6:
                var _both = (closed_a[$ "dot"] ?? false) && (closed_b[$ "dot"] ?? false);
                if (_both || waited() > 10000)
                {
                    check("ChannelClose comes on both ends of the closed channel", _both, $"A {closed_a[$ "dot"] ?? false}, B {closed_b[$ "dot"] ?? false}");
                    check("a closed channel's handle is gone", webrtc_channel_get_state(ch_a.dot) == WebRtcChannelState.Closed && webrtc_send_text(ch_a.dot, "x") == WebRtcError.InvalidHandle);
                    check("the other channels stay open", webrtc_send_text(ch_a.chat, "still here") == WebRtcError.Ok);
                    check("webrtc_peer_close(B)", webrtc_peer_close(b) == WebRtcError.Ok, webrtc_last_error());
                    next();
                }
                break;
            case 7:
                // B's own events: its open channels close, then its state; A sees the other side go
                var _b_done = closed_state_b && (closed_b[$ "chat"] ?? false) && (closed_b[$ "neg"] ?? false);
                var _a_saw = (closed_a[$ "chat"] ?? false) || state_a == WebRtcPeerState.Disconnected || state_a == WebRtcPeerState.Failed || state_a == WebRtcPeerState.Closed;
                if ((_b_done && _a_saw) || waited() > 20000)
                {
                    check("closing B sends ChannelClose for its channels and StateChange Closed", _b_done, $"state {closed_state_b}, chat {closed_b[$ "chat"] ?? false}, neg {closed_b[$ "neg"] ?? false}");
                    check("A sees B leave", _a_saw, $"A state {webrtc_peer_state_name(state_a)}");
                    check("B's handle is gone", webrtc_peer_close(b) == WebRtcError.InvalidHandle && webrtc_create_offer(b) == WebRtcError.InvalidHandle);
                    check("B's channel handles are gone", webrtc_send_text(ch_b.chat, "x") == WebRtcError.InvalidHandle);
                    check("webrtc_peer_close(A)", webrtc_peer_close(a) == WebRtcError.Ok, webrtc_last_error());
                    check("A's channel handles are gone", webrtc_channel_get_label(ch_a.chat) == "" && webrtc_last_error() != "");
                    answer_only_checks();
                    next();
                }
                break;
            case 8:
                if (c_answer != "" || waited() > 10000)
                {
                    check("a peer without channels answers an offer", string_pos("v=0", c_answer) == 1, webrtc_last_error());
                    check("no new offer after the other side's description", webrtc_create_offer(c) == WebRtcError.WrongState);
                    var _desc = webrtc_peer_get_local_description(c);
                    check("webrtc_peer_get_local_description gives the answer", string_pos("v=0", _desc) == 1 && string_pos("a=fingerprint", _desc) > 0 && string_length(_desc) >= string_length(c_answer) - 400);
                    check("webrtc_peer_close(C)", webrtc_peer_close(c) == WebRtcError.Ok);
                    many_peers_checks();
                    check("no Error events came", array_length(errors) == 0, errors);
                    done = true;
                    return true;
                }
                break;
        }
        return false;
    };

    static first_checks = function()
    {
        check("webrtc_get_version", string_pos("GMWebRTC", webrtc_get_version()) == 1, webrtc_get_version());
        check("webrtc_is_supported", webrtc_is_supported());
        check("webrtc_set_log_level refuses 9", webrtc_set_log_level(9) == WebRtcError.InvalidArgument);
        check("webrtc_set_log_level(0)", webrtc_set_log_level(0) == WebRtcError.Ok);
        check("webrtc_peer_close of no peer", webrtc_peer_close(123456) == WebRtcError.InvalidHandle);
        check("webrtc_last_error says why", string_pos("123456", webrtc_last_error()) > 0, webrtc_last_error());
        check("webrtc_create_offer of no peer", webrtc_create_offer(123456) == WebRtcError.InvalidHandle);
        check("webrtc_peer_get_state of no peer", webrtc_peer_get_state(123456) == WebRtcPeerState.Closed);
        check("webrtc_channel_get_state of no channel", webrtc_channel_get_state(123456) == WebRtcChannelState.Closed);
        check("webrtc_message_free of no message", webrtc_message_free(123456) == WebRtcError.InvalidHandle);

        var _s = new WebRtcSettings();
        _s.ice_servers = ["not a server"];
        var _bad = webrtc_peer_create(_s, function(_e) {});
        check("a bad ICE server is refused", _bad == WebRtcError.InvalidArgument, $"{_bad} {webrtc_last_error()}");
        _s = new WebRtcSettings();
        _s.port_range_begin = 6000;
        _s.port_range_end = 5000;
        _bad = webrtc_peer_create(_s, function(_e) {});
        check("a backwards port range is refused", _bad == WebRtcError.InvalidArgument, $"{_bad} {webrtc_last_error()}");
        _s = new WebRtcSettings();
        _s.max_message_size = 10;
        _bad = webrtc_peer_create(_s, function(_e) {});
        check("a tiny max_message_size is refused", _bad == WebRtcError.InvalidArgument, $"{_bad} {webrtc_last_error()}");
    };

    static make_pair = function()
    {
        var _s = new WebRtcSettings();
        _s.ice_servers = []; // the same computer: no STUN or TURN server needed
        a = webrtc_peer_create(_s, method(self, on_a));
        b = webrtc_peer_create(undefined, method(self, on_b));
        check("webrtc_peer_create (two peers)", a > 0 && b > 0 && a != b, $"{a} {b} {webrtc_last_error()}");
        check("a new peer's state is New", webrtc_peer_get_state(a) == WebRtcPeerState.New);
        check("no offer without a channel", webrtc_create_offer(a) == WebRtcError.WrongState);
        check("an answer before any offer is refused", webrtc_set_remote_description(b, "answer", "v=0\r\n") == WebRtcError.WrongState);
        check("a description that is no SDP is refused", webrtc_set_remote_description(b, "offer", "hello") == WebRtcError.InvalidArgument);
        check("a description of an unknown type is refused", webrtc_set_remote_description(b, "pranswer", "v=0\r\n") == WebRtcError.InvalidArgument);
        check("a candidate that is no candidate is refused", webrtc_add_remote_candidate(b, "hello", "0") == WebRtcError.InvalidArgument);
        check("an empty candidate (end of candidates) is fine", webrtc_add_remote_candidate(b, "", "0") == WebRtcError.Ok);

        check("a channel on no peer", webrtc_channel_create(123456, "x", undefined) == WebRtcError.InvalidHandle);
        var _cs = new WebRtcChannelSettings();
        _cs.max_retransmits = 1;
        _cs.max_packet_life_time = 100;
        check("max_retransmits and max_packet_life_time together are refused", webrtc_channel_create(a, "x", _cs) == WebRtcError.InvalidArgument);
        _cs = new WebRtcChannelSettings();
        _cs.negotiated_id = 2000;
        check("negotiated_id 2000 is refused", webrtc_channel_create(a, "x", _cs) == WebRtcError.InvalidArgument);

        ch_a.chat = webrtc_channel_create(a, "chat", undefined);
        var _proto = new WebRtcChannelSettings();
        _proto.protocol = "gmw-test";
        ch_a.dot = webrtc_channel_create(a, "dot", webrtc_settings_unreliable());
        _cs = new WebRtcChannelSettings();
        _cs.negotiated_id = 7;
        _cs.protocol = "gmw-test";
        ch_a.neg = webrtc_channel_create(a, "neg", _cs);
        ch_b.neg = webrtc_channel_create(b, "neg", _cs);
        check("webrtc_channel_create (4 channels)", ch_a.chat > 0 && ch_a.dot > 0 && ch_a.neg > 0 && ch_b.neg > 0, webrtc_last_error());
        check("negotiated_id 7 twice on one peer is refused", webrtc_channel_create(a, "neg2", _cs) == WebRtcError.InvalidArgument);
        check("a new channel is Connecting", webrtc_channel_get_state(ch_a.chat) == WebRtcChannelState.Connecting);
        check("no sending before it is open", webrtc_send_text(ch_a.chat, "x") == WebRtcError.NotOpen);
        check("webrtc_channel_get_label", webrtc_channel_get_label(ch_a.dot) == "dot");
        check("webrtc_channel_get_peer", webrtc_channel_get_peer(ch_a.dot) == a);
        check("webrtc_channel_get_protocol", webrtc_channel_get_protocol(ch_a.neg) == "gmw-test" && webrtc_channel_get_protocol(ch_a.chat) == "");
        check("webrtc_channel_get_id of a negotiated channel", webrtc_channel_get_id(ch_a.neg) == 7);
        check("a reliable channel is ordered and reliable", webrtc_channel_is_ordered(ch_a.chat) && webrtc_channel_is_reliable(ch_a.chat));
        check("an unreliable channel is neither", !webrtc_channel_is_ordered(ch_a.dot) && !webrtc_channel_is_reliable(ch_a.dot));

        check("webrtc_create_offer", webrtc_create_offer(a) == WebRtcError.Ok, webrtc_last_error());
        check("a second offer is refused", webrtc_create_offer(a) == WebRtcError.WrongState);
        check("an offer to the peer that made one is refused", webrtc_set_remote_description(a, "offer", "v=0\r\n") == WebRtcError.WrongState);
    };

    static connected_checks = function()
    {
        check("A made an offer, B an answer", sdp_type_a == "offer" && sdp_type_b == "answer", $"{sdp_type_a} {sdp_type_b}");
        check("both sides found candidates", candidates_a > 0 && candidates_b > 0, $"{candidates_a} {candidates_b}");
        check("webrtc_peer_get_state is Connected", webrtc_peer_get_state(a) == WebRtcPeerState.Connected && webrtc_peer_get_state(b) == WebRtcPeerState.Connected);
        check("B got DataChannel for chat and dot, before ChannelOpen", is_numeric(ch_b[$ "chat"]) && is_numeric(ch_b[$ "dot"]) && order_ok_b);
        check("B has no DataChannel event for the negotiated channel", ch_b[$ "neg"] != undefined && webrtc_channel_get_label(ch_b.neg) == "neg");
        check("the label arrives on B", webrtc_channel_get_label(ch_b.chat) == "chat" && webrtc_channel_get_label(ch_b.dot) == "dot");
        check("B's dot channel is unreliable too", !webrtc_channel_is_ordered(ch_b.dot) && !webrtc_channel_is_reliable(ch_b.dot));
        check("channels are Open", webrtc_channel_get_state(ch_a.chat) == WebRtcChannelState.Open && webrtc_channel_get_state(ch_b.chat) == WebRtcChannelState.Open);
        check("channel ids are set once open", webrtc_channel_get_id(ch_a.chat) >= 0 && webrtc_channel_get_id(ch_b.chat) == webrtc_channel_get_id(ch_a.chat));
        var _max = webrtc_channel_get_max_message_size(ch_a.chat);
        check("webrtc_channel_get_max_message_size", _max >= 65536, _max);
        check("webrtc_channel_get_buffered_amount", webrtc_channel_get_buffered_amount(ch_a.chat) >= 0);
        check("webrtc_channel_set_buffered_low", webrtc_channel_set_buffered_low(ch_a.chat, 1024) == WebRtcError.Ok);
        check("webrtc_channel_set_buffered_low refuses -1", webrtc_channel_set_buffered_low(ch_a.chat, -1) == WebRtcError.InvalidArgument);

        // texts and binary messages
        check("webrtc_send_text", webrtc_send_text(ch_a.chat, expect_text) == WebRtcError.Ok, webrtc_last_error());
        var _ok = true;
        for (var _i = 0; _i < WR_BINARY_COUNT; _i++)
        {
            var _p = wr_make_payload(_i, wr_payload_size(_i));
            if (webrtc_send(ch_a.chat, _p, 0, wr_payload_size(_i)) != WebRtcError.Ok) _ok = false;
            buffer_delete(_p);
        }
        check($"webrtc_send x{WR_BINARY_COUNT} (1 B to 6 KB)", _ok, webrtc_last_error());
        _ok = true;
        for (var _i = 0; _i < WR_TEXT_COUNT; _i++) if (webrtc_send_text(ch_b.chat, $"text {_i}") != WebRtcError.Ok) _ok = false;
        check($"webrtc_send_text x{WR_TEXT_COUNT} from B", _ok, webrtc_last_error());
        _ok = true;
        var _dot = buffer_create(12, buffer_fixed, 1);
        for (var _i = 0; _i < WR_DOT_COUNT; _i++)
        {
            buffer_poke(_dot, 0, buffer_u32, _i);
            if (webrtc_send(ch_a.dot, _dot, 0, 12) != WebRtcError.Ok) _ok = false;
        }
        check($"webrtc_send x{WR_DOT_COUNT} on the unreliable channel", _ok, webrtc_last_error());
        check("webrtc_send with an offset and size outside the buffer is refused", webrtc_send(ch_a.dot, _dot, 8, 8) == WebRtcError.InvalidArgument && webrtc_send(ch_a.dot, _dot, -1, 2) == WebRtcError.InvalidArgument);
        buffer_delete(_dot);
        check("text on the negotiated channel", webrtc_send_text(ch_a.neg, "negotiated") == WebRtcError.Ok);
        var _three = wr_make_payload(1, 3);
        check("a message for B to free", webrtc_send(ch_a.neg, _three, 0, 3) == WebRtcError.Ok);
        buffer_delete(_three);

        // the largest message both sides take, and one byte more
        var _large = min(_max, 262144);
        var _big = wr_make_payload(999999, _large + 1);
        buffer_poke(_big, 4, buffer_u32, _large);
        buffer_poke(_big, _large - 4, buffer_u32, 999999 * 7 + _large);
        check($"a message of the max size ({_large} bytes)", webrtc_send(ch_a.chat, _big, 0, _large) == WebRtcError.Ok, webrtc_last_error());
        check("one byte more is refused (TooLarge)", _large < _max || webrtc_send(ch_a.chat, _big, 0, _large + 1) == WebRtcError.TooLarge, webrtc_last_error());
        buffer_delete(_big);
        check("webrtc_send_text on no channel", webrtc_send_text(123456, "x") == WebRtcError.InvalidHandle);
    };

    static message_checks = function()
    {
        check("the text arrives the same (UTF-8)", text_b == expect_text, text_b);
        check("a text message says binary false and its size in bytes", !text_b_binary && text_b_size == string_byte_length(expect_text), $"{text_b_binary} {text_b_size}");
        check($"all {WR_BINARY_COUNT} binary messages arrive whole and in order", binaries_ok == WR_BINARY_COUNT && binaries_bad == 0, $"{binaries_ok} right, {binaries_bad} wrong");
        var _order = array_length(texts_a) == WR_TEXT_COUNT;
        for (var _i = 0; _order && _i < WR_TEXT_COUNT; _i++) if (texts_a[_i] != $"text {_i}") _order = false;
        check($"all {WR_TEXT_COUNT} texts from B arrive in order", _order, $"{array_length(texts_a)} texts");
        check("messages arrive on the unreliable channel", dots_b > 0 && dots_b <= WR_DOT_COUNT, dots_b);
        check("the negotiated channel carries messages", neg_text_b == "negotiated", neg_text_b);
        check("the largest message arrives whole", large_ok, large_size);
        check("webrtc_message_free", free_ok == WebRtcError.Ok, free_ok);
        check("a freed message is gone", free_again == WebRtcError.InvalidHandle && read_freed == WebRtcError.InvalidHandle, $"{free_again} {read_freed}");
    };

    static stats_checks = function()
    {
        var _st = webrtc_peer_get_stats(a);
        check("webrtc_peer_get_stats", is_struct(_st) && _st.state == WebRtcPeerState.Connected, _st);
        if (!is_struct(_st)) _st = new WebRtcStats();
        check("stats count bytes", (_st.bytes_sent ?? 0) > 300000 && (_st.bytes_received ?? 0) > 0, $"{_st.bytes_sent} {_st.bytes_received}");
        check("stats name the candidates in use", _st.local_type != "" && _st.remote_type != "" && (_st.local_address != "" || os_browser != browser_not_a_browser), $"{_st.local_type} {_st.remote_type} {_st.local_address}");
        check("stats count open channels", _st.channels == 3, _st.channels);
        check("A's gathering is Complete", gathered_a && webrtc_peer_get_gathering_state(a) == WebRtcGatheringState.Complete);
        check("webrtc_peer_get_local_description", string_pos("v=0", webrtc_peer_get_local_description(a)) == 1);
        check("no stats of no peer", webrtc_peer_get_stats(123456) == undefined);
    };

    static answer_only_checks = function()
    {
        c = webrtc_peer_create(undefined, method(self, function(_e)
        {
            if (_e.kind == WebRtcEventKind.LocalDescription && _e.sdp_type == "answer") c_answer = _e.sdp;
        }));
        check("a third peer", c > 0);
        check("an answer to a peer that made no offer is refused", webrtc_set_remote_description(c, "answer", offer_sdp) == WebRtcError.WrongState);
        check("an offer of the wrong type is refused", webrtc_set_remote_description(c, "answer", "v=0\r\n") == WebRtcError.WrongState);
        check("candidates before the description wait", webrtc_add_remote_candidate(c, "candidate:1 1 UDP 2122317823 192.0.2.1 50000 typ host", "0") == WebRtcError.Ok);
        check("webrtc_set_remote_description of A's old offer", webrtc_set_remote_description(c, "offer", offer_sdp) == WebRtcError.Ok, webrtc_last_error());
        check("a second description is refused", webrtc_set_remote_description(c, "offer", offer_sdp) == WebRtcError.WrongState);
    };

    static many_peers_checks = function()
    {
        var _ok = true, _list = [];
        for (var _i = 0; _i < 40; _i++)
        {
            var _p = webrtc_peer_create(undefined, function(_e) {});
            if (_p <= 0) _ok = false;
            else
            {
                array_push(_list, _p);
                if (webrtc_channel_create(_p, "x", undefined) <= 0) _ok = false;
                if (_i mod 2 == 0 && webrtc_create_offer(_p) != WebRtcError.Ok) _ok = false;
            }
        }
        for (var _i = 0; _i < array_length(_list); _i++) if (webrtc_peer_close(_list[_i]) != WebRtcError.Ok) _ok = false;
        check("40 peers made and closed, half while gathering", _ok && array_length(_list) == 40, webrtc_last_error());
    };
}
