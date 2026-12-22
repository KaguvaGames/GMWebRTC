// GMWebRTC's helpers in plain GML: copy this script into your game together with GMWebRTC_API and ExtensionCore.
// Nothing here talks to a server: signalling (passing the offer, the answer and the candidates to the other player) is
// your game's job. The demo's scr_wr_signal shows one way, with the example server in the repo's signalling folder.

/// Reads a binary message (an event of kind WebRtcEventKind.Message with binary true) into a new buffer.
/// Returns the buffer, its read position at 0 and its used size set, or -1 if the message is gone. Delete it yourself.
/// A message not read in 10 seconds is dropped; read it (or webrtc_message_free it) in the event.
/// @param {Struct.WebRtcEvent} _event
/// @returns {Id.Buffer}
function webrtc_message_to_buffer(_event)
{
    var _buffer = buffer_create(max(1, _event.size), buffer_fixed, 1);
    var _read = webrtc_message_read(_event.message, _buffer, 0);
    if (!is_numeric(_read) || _read < 0)
    {
        buffer_delete(_buffer);
        return -1;
    }
    // the extension writes the bytes; in a browser that does not move the buffer's used size, so set it here
    buffer_set_used_size(_buffer, _read);
    buffer_seek(_buffer, buffer_seek_start, 0);
    return _buffer;
}

/// Sends the used part of a buffer (buffer_tell for a buffer you just wrote) on a channel.
/// @param {Real} _channel
/// @param {Id.Buffer} _buffer
/// @param {Real} _size number of bytes from the start; default buffer_tell(_buffer)
/// @returns {Real} WebRtcError.Ok or an error code
function webrtc_send_buffer(_channel, _buffer, _size = buffer_tell(_buffer))
{
    return webrtc_send(_channel, _buffer, 0, _size);
}

/// The name of a WebRtcError code, for logs
function webrtc_error_name(_code)
{
    switch (_code)
    {
        case WebRtcError.Ok: return "Ok";
        case WebRtcError.InvalidArgument: return "InvalidArgument";
        case WebRtcError.InvalidHandle: return "InvalidHandle";
        case WebRtcError.WrongState: return "WrongState";
        case WebRtcError.NotOpen: return "NotOpen";
        case WebRtcError.TooLarge: return "TooLarge";
        case WebRtcError.Failed: return "Failed";
        case WebRtcError.Unsupported: return "Unsupported";
        case WebRtcError.Limit: return "Limit";
    }
    return string(_code);
}

/// The name of a WebRtcPeerState, for logs and screens
function webrtc_peer_state_name(_state)
{
    switch (_state)
    {
        case WebRtcPeerState.New: return "new";
        case WebRtcPeerState.Connecting: return "connecting";
        case WebRtcPeerState.Connected: return "connected";
        case WebRtcPeerState.Disconnected: return "disconnected";
        case WebRtcPeerState.Failed: return "failed";
        case WebRtcPeerState.Closed: return "closed";
    }
    return string(_state);
}

/// The name of a WebRtcEventKind, for logs
function webrtc_event_kind_name(_kind)
{
    switch (_kind)
    {
        case WebRtcEventKind.LocalDescription: return "LocalDescription";
        case WebRtcEventKind.LocalCandidate: return "LocalCandidate";
        case WebRtcEventKind.StateChange: return "StateChange";
        case WebRtcEventKind.GatheringChange: return "GatheringChange";
        case WebRtcEventKind.DataChannel: return "DataChannel";
        case WebRtcEventKind.ChannelOpen: return "ChannelOpen";
        case WebRtcEventKind.ChannelClose: return "ChannelClose";
        case WebRtcEventKind.ChannelError: return "ChannelError";
        case WebRtcEventKind.Message: return "Message";
        case WebRtcEventKind.BufferedLow: return "BufferedLow";
        case WebRtcEventKind.Error: return "Error";
    }
    return string(_kind);
}

/// Settings for a channel that may lose and reorder messages (positions, inputs sent every frame): no waiting for a
/// lost packet. Pass it to webrtc_channel_create.
function webrtc_settings_unreliable()
{
    var _s = new WebRtcChannelSettings();
    _s.ordered = false;
    _s.max_retransmits = 0;
    return _s;
}
