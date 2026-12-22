// Signalling for the demo: talks to the example server (signalling/server.py or server.js) with http_request, and
// one WrLink per other player joins their WebRTC peer to ours. Your game can use any other way to pass the texts
// (your own server, a lobby service, a WebSocket): GMWebRTC only needs them handed to the other side.
//
// The rule that decides who makes the offer: the player who joins the room later offers to everyone already there.

/// A connection to the example signalling server. on_message(from, type, data) gets "joined", "left" and "signal".
/// Call http_event() from the Async - HTTP event and update() every step.
function WrSignal(_url, _room, _on_message) constructor
{
    url = string_trim_end(_url, ["/"]);
    room_name = _room;
    on_message = _on_message;
    me = "";
    others = [];          // who was in the room when we joined
    joined = false;
    failed = "";
    join_request = -1;
    poll_request = -1;
    retry_at = 0;
    sent = 0;
    headers = wr_json_headers();

    static start = function()
    {
        join_request = http_request(url + "/join", "POST", headers, wr_json(["room", room_name]));
    };

    static send = function(_to, _data)
    {
        if (!joined) return;
        sent++;
        http_request(url + "/send", "POST", headers, wr_json(["room", room_name, "from", me, "to", _to, "data", _data]));
    };

    static leave = function()
    {
        if (!joined) return;
        joined = false;
        http_request(url + "/leave", "POST", headers, wr_json(["room", room_name, "id", me]));
    };

    static poll = function()
    {
        poll_request = http_get(url + "/poll?room=" + room_name + "&id=" + me + "&wait=4000");
    };

    static update = function()
    {
        if (joined && poll_request == -1 && current_time >= retry_at) poll();
    };

    static http_event = function(_load)
    {
        var _id = _load[? "id"], _status = _load[? "status"];
        if (_status == 1) return; // still downloading
        if (_id == join_request)
        {
            join_request = -1;
            var _answer = _status == 0 ? json_parse_safe(_load[? "result"]) : undefined;
            if (!is_struct(_answer) || !is_string(_answer[$ "id"]))
            {
                failed = $"no signalling server at {url} (start signalling/server.py)";
                return;
            }
            me = _answer[$ "id"];
            others = _answer[$ "peers"] ?? [];
            joined = true;
            poll();
            for (var _i = 0; _i < array_length(others); _i++) on_message(others[_i], "present", undefined);
            return;
        }
        if (_id != poll_request) return;
        poll_request = -1;
        var _answer = _status == 0 ? json_parse_safe(_load[? "result"]) : undefined;
        if (!is_struct(_answer) || !is_array(_answer[$ "messages"]))
        {
            if (_load[? "http_status"] == 404) // the server forgot us (it restarted, or we were away for 20 s)
            {
                joined = false;
                failed = "the signalling server forgot this player: back to the menu and in again";
                return;
            }
            retry_at = current_time + 1000;
            return;
        }
        var _list = _answer.messages;
        for (var _i = 0; _i < array_length(_list); _i++)
        {
            var _m = _list[_i];
            if (is_struct(_m)) on_message(_m[$ "from"], _m[$ "type"], _m[$ "data"]);
        }
    };
}

/// The headers of every request: one map for the whole game
function wr_json_headers()
{
    static _headers = undefined;
    if (_headers == undefined)
    {
        _headers = ds_map_create();
        _headers[? "Content-Type"] = "application/json";
    }
    return _headers;
}

/// JSON text of [name, value, name, value...]. The names "room" and "id" are GameMaker's own variables, so a struct
/// literal can't have them: the struct is filled with [$ name]
function wr_json(_pairs)
{
    var _s = {};
    for (var _i = 0; _i + 1 < array_length(_pairs); _i += 2) _s[$ _pairs[_i]] = _pairs[_i + 1];
    return json_stringify(_s);
}

/// json_parse without an error on a bad text
function json_parse_safe(_text)
{
    if (!is_string(_text) || _text == "") return undefined;
    try
    {
        return json_parse(_text);
    }
    catch (_e)
    {
        return undefined;
    }
}

/// The WebRTC peer that joins us to one other player, with two channels: "chat" (reliable, in order) and "dot"
/// (unreliable: lost or late positions are not sent again). on_link_event(link, event) gets every event.
function WrLink(_signal, _remote, _offerer, _ice, _on_link_event) constructor
{
    signal = _signal;
    remote = _remote;
    offerer = _offerer;
    on_link_event = _on_link_event;
    chat = -1;
    dot = -1;
    state = WebRtcPeerState.New;
    open = 0;
    error = "";
    events = 0;
    candidates_out = 0;
    candidates_in = 0;

    var _settings = new WebRtcSettings();
    _settings.ice_servers = _ice;
    peer = webrtc_peer_create(_settings, method(self, function(_e)
    {
        events++;
        switch (_e.kind)
        {
            case WebRtcEventKind.LocalDescription:
                signal.send(remote, { t: _e.sdp_type, sdp: _e.sdp });
                break;
            case WebRtcEventKind.LocalCandidate:
                candidates_out++;
                signal.send(remote, { t: "cand", cand: _e.candidate, mid: _e.mid });
                break;
            case WebRtcEventKind.StateChange:
                state = _e.state;
                if (_e.error != "") error = _e.error;
                break;
            case WebRtcEventKind.DataChannel:
                if (_e.label == "chat") chat = _e.channel;
                else if (_e.label == "dot") dot = _e.channel;
                break;
            case WebRtcEventKind.ChannelOpen:
                open++;
                break;
            case WebRtcEventKind.ChannelClose:
                open = max(0, open - 1);
                break;
            case WebRtcEventKind.Error:
            case WebRtcEventKind.ChannelError:
                error = _e.error;
                break;
        }
        on_link_event(self, _e);
    }));
    if (peer <= 0) error = webrtc_last_error();
    else if (offerer)
    {
        chat = webrtc_channel_create(peer, "chat", undefined);
        dot = webrtc_channel_create(peer, "dot", webrtc_settings_unreliable());
        var _r = webrtc_create_offer(peer);
        if (_r != WebRtcError.Ok) error = webrtc_last_error();
    }

    /// The other player's texts, from the signalling server
    static on_signal = function(_data)
    {
        if (!is_struct(_data) || peer <= 0) return;
        var _t = _data[$ "t"], _r = WebRtcError.Ok;
        if (_t == "offer" || _t == "answer") _r = webrtc_set_remote_description(peer, _t, _data[$ "sdp"] ?? "");
        else if (_t == "cand")
        {
            candidates_in++;
            _r = webrtc_add_remote_candidate(peer, _data[$ "cand"] ?? "", _data[$ "mid"] ?? "");
        }
        if (_r != WebRtcError.Ok) error = webrtc_last_error();
    };

    static is_open = function()
    {
        return chat > 0 && webrtc_channel_get_state(chat) == WebRtcChannelState.Open;
    };

    static close = function()
    {
        if (peer > 0) webrtc_peer_close(peer);
        peer = -1;
    };
}
