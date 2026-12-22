// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum WebRtcError
{
    Ok = 0,
    InvalidArgument = -1,
    InvalidHandle = -2,
    WrongState = -3,
    NotOpen = -4,
    TooLarge = -5,
    Failed = -6,
    Unsupported = -7,
    Limit = -8
}

enum WebRtcPeerState
{
    New = 0,
    Connecting = 1,
    Connected = 2,
    Disconnected = 3,
    Failed = 4,
    Closed = 5
}

enum WebRtcGatheringState
{
    New = 0,
    InProgress = 1,
    Complete = 2
}

enum WebRtcChannelState
{
    Connecting = 0,
    Open = 1,
    Closing = 2,
    Closed = 3
}

enum WebRtcEventKind
{
    LocalDescription = 1,
    LocalCandidate = 2,
    StateChange = 3,
    GatheringChange = 4,
    DataChannel = 5,
    ChannelOpen = 6,
    ChannelClose = 7,
    ChannelError = 8,
    Message = 9,
    BufferedLow = 10,
    Error = 11
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.WebRtcSettings}
 */
function WebRtcSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3527075009;

    self.ice_servers = undefined;
    self.relay_only = undefined;
    self.port_range_begin = undefined;
    self.port_range_end = undefined;
    self.max_message_size = undefined;
    self.max_unread_messages = undefined;

}

/**
 * @returns {Struct.WebRtcChannelSettings}
 */
function WebRtcChannelSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2917954674;

    self.ordered = undefined;
    self.max_retransmits = undefined;
    self.max_packet_life_time = undefined;
    self.protocol = undefined;
    self.negotiated_id = undefined;

}

/**
 * @returns {Struct.WebRtcEvent}
 */
function WebRtcEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4019694900;

    self.kind = undefined;
    self.peer = undefined;
    self.channel = undefined;
    self.label = undefined;
    self.state = undefined;
    self.sdp_type = undefined;
    self.sdp = undefined;
    self.candidate = undefined;
    self.mid = undefined;
    self.binary = undefined;
    self.size = undefined;
    self.text = undefined;
    self.message = undefined;
    self.error = undefined;

}

/**
 * @returns {Struct.WebRtcStats}
 */
function WebRtcStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4112960599;

    self.state = undefined;
    self.bytes_sent = undefined;
    self.bytes_received = undefined;
    self.rtt_ms = undefined;
    self.local_type = undefined;
    self.remote_type = undefined;
    self.local_address = undefined;
    self.remote_address = undefined;
    self.channels = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __WebRtcSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WebRtcSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WebRtcSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: ice_servers, type: optional<String[]>
        if (is_undefined(self.ice_servers))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.ice_servers)) show_error($"{_where} :: self.ice_servers expected array", true);
            var __length__ = array_length(self.ice_servers);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.ice_servers[_i])) show_error($"{_where} :: self.ice_servers[_i] expected string", true);
                buffer_write(_buffer, buffer_u32, string_byte_length(self.ice_servers[_i]));
                buffer_write(_buffer, buffer_string, self.ice_servers[_i]);
            }
        }

        // field: relay_only, type: optional<Bool>
        if (is_undefined(self.relay_only))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.relay_only)) show_error($"{_where} :: self.relay_only expected bool", true);
            buffer_write(_buffer, buffer_bool, self.relay_only);
        }

        // field: port_range_begin, type: optional<Int32>
        if (is_undefined(self.port_range_begin))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.port_range_begin)) show_error($"{_where} :: self.port_range_begin expected number", true);
            buffer_write(_buffer, buffer_s32, self.port_range_begin);
        }

        // field: port_range_end, type: optional<Int32>
        if (is_undefined(self.port_range_end))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.port_range_end)) show_error($"{_where} :: self.port_range_end expected number", true);
            buffer_write(_buffer, buffer_s32, self.port_range_end);
        }

        // field: max_message_size, type: optional<Int32>
        if (is_undefined(self.max_message_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_message_size)) show_error($"{_where} :: self.max_message_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_message_size);
        }

        // field: max_unread_messages, type: optional<Int32>
        if (is_undefined(self.max_unread_messages))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_unread_messages)) show_error($"{_where} :: self.max_unread_messages expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_unread_messages);
        }

    }
}

/**
 * @func __WebRtcSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WebRtcSettings}
 * @ignore
 */
function __WebRtcSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WebRtcSettings();
    with (_inst)
    {
        // field: ice_servers, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.ice_servers = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.ice_servers[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.ice_servers = undefined;
        }

        // field: relay_only, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.relay_only = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.relay_only = undefined;
        }

        // field: port_range_begin, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.port_range_begin = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.port_range_begin = undefined;
        }

        // field: port_range_end, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.port_range_end = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.port_range_end = undefined;
        }

        // field: max_message_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_message_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_message_size = undefined;
        }

        // field: max_unread_messages, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_unread_messages = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_unread_messages = undefined;
        }

    }

    return _inst;
}

/**
 * @func __WebRtcChannelSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WebRtcChannelSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WebRtcChannelSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: ordered, type: optional<Bool>
        if (is_undefined(self.ordered))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.ordered)) show_error($"{_where} :: self.ordered expected bool", true);
            buffer_write(_buffer, buffer_bool, self.ordered);
        }

        // field: max_retransmits, type: optional<Int32>
        if (is_undefined(self.max_retransmits))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_retransmits)) show_error($"{_where} :: self.max_retransmits expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_retransmits);
        }

        // field: max_packet_life_time, type: optional<Int32>
        if (is_undefined(self.max_packet_life_time))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_packet_life_time)) show_error($"{_where} :: self.max_packet_life_time expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_packet_life_time);
        }

        // field: protocol, type: optional<String>
        if (is_undefined(self.protocol))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.protocol)) show_error($"{_where} :: self.protocol expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.protocol));
            buffer_write(_buffer, buffer_string, self.protocol);
        }

        // field: negotiated_id, type: optional<Int32>
        if (is_undefined(self.negotiated_id))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.negotiated_id)) show_error($"{_where} :: self.negotiated_id expected number", true);
            buffer_write(_buffer, buffer_s32, self.negotiated_id);
        }

    }
}

/**
 * @func __WebRtcChannelSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WebRtcChannelSettings}
 * @ignore
 */
function __WebRtcChannelSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WebRtcChannelSettings();
    with (_inst)
    {
        // field: ordered, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.ordered = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.ordered = undefined;
        }

        // field: max_retransmits, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_retransmits = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_retransmits = undefined;
        }

        // field: max_packet_life_time, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_packet_life_time = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_packet_life_time = undefined;
        }

        // field: protocol, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.protocol = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.protocol = undefined;
        }

        // field: negotiated_id, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.negotiated_id = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.negotiated_id = undefined;
        }

    }

    return _inst;
}

/**
 * @func __WebRtcEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WebRtcEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WebRtcEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: kind, type: Int32
        if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
        buffer_write(_buffer, buffer_s32, self.kind);

        // field: peer, type: Int32
        if (!is_numeric(self.peer)) show_error($"{_where} :: self.peer expected number", true);
        buffer_write(_buffer, buffer_s32, self.peer);

        // field: channel, type: Int32
        if (!is_numeric(self.channel)) show_error($"{_where} :: self.channel expected number", true);
        buffer_write(_buffer, buffer_s32, self.channel);

        // field: label, type: String
        if (!is_string(self.label)) show_error($"{_where} :: self.label expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.label));
        buffer_write(_buffer, buffer_string, self.label);

        // field: state, type: Int32
        if (!is_numeric(self.state)) show_error($"{_where} :: self.state expected number", true);
        buffer_write(_buffer, buffer_s32, self.state);

        // field: sdp_type, type: String
        if (!is_string(self.sdp_type)) show_error($"{_where} :: self.sdp_type expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.sdp_type));
        buffer_write(_buffer, buffer_string, self.sdp_type);

        // field: sdp, type: String
        if (!is_string(self.sdp)) show_error($"{_where} :: self.sdp expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.sdp));
        buffer_write(_buffer, buffer_string, self.sdp);

        // field: candidate, type: String
        if (!is_string(self.candidate)) show_error($"{_where} :: self.candidate expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.candidate));
        buffer_write(_buffer, buffer_string, self.candidate);

        // field: mid, type: String
        if (!is_string(self.mid)) show_error($"{_where} :: self.mid expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.mid));
        buffer_write(_buffer, buffer_string, self.mid);

        // field: binary, type: Bool
        if (!is_bool(self.binary)) show_error($"{_where} :: self.binary expected bool", true);
        buffer_write(_buffer, buffer_bool, self.binary);

        // field: size, type: Int32
        if (!is_numeric(self.size)) show_error($"{_where} :: self.size expected number", true);
        buffer_write(_buffer, buffer_s32, self.size);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.text));
        buffer_write(_buffer, buffer_string, self.text);

        // field: message, type: Int32
        if (!is_numeric(self.message)) show_error($"{_where} :: self.message expected number", true);
        buffer_write(_buffer, buffer_s32, self.message);

        // field: error, type: String
        if (!is_string(self.error)) show_error($"{_where} :: self.error expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.error));
        buffer_write(_buffer, buffer_string, self.error);

    }
}

/**
 * @func __WebRtcEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WebRtcEvent}
 * @ignore
 */
function __WebRtcEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WebRtcEvent();
    with (_inst)
    {
        // field: kind, type: Int32
        self.kind = buffer_read(_buffer, buffer_s32);

        // field: peer, type: Int32
        self.peer = buffer_read(_buffer, buffer_s32);

        // field: channel, type: Int32
        self.channel = buffer_read(_buffer, buffer_s32);

        // field: label, type: String
        buffer_read(_buffer, buffer_u32);
        self.label = buffer_read(_buffer, buffer_string);

        // field: state, type: Int32
        self.state = buffer_read(_buffer, buffer_s32);

        // field: sdp_type, type: String
        buffer_read(_buffer, buffer_u32);
        self.sdp_type = buffer_read(_buffer, buffer_string);

        // field: sdp, type: String
        buffer_read(_buffer, buffer_u32);
        self.sdp = buffer_read(_buffer, buffer_string);

        // field: candidate, type: String
        buffer_read(_buffer, buffer_u32);
        self.candidate = buffer_read(_buffer, buffer_string);

        // field: mid, type: String
        buffer_read(_buffer, buffer_u32);
        self.mid = buffer_read(_buffer, buffer_string);

        // field: binary, type: Bool
        self.binary = bool(buffer_read(_buffer, buffer_bool));

        // field: size, type: Int32
        self.size = buffer_read(_buffer, buffer_s32);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

        // field: message, type: Int32
        self.message = buffer_read(_buffer, buffer_s32);

        // field: error, type: String
        buffer_read(_buffer, buffer_u32);
        self.error = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __WebRtcStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.WebRtcStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __WebRtcStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: state, type: Int32
        if (!is_numeric(self.state)) show_error($"{_where} :: self.state expected number", true);
        buffer_write(_buffer, buffer_s32, self.state);

        // field: bytes_sent, type: Float64
        if (!is_numeric(self.bytes_sent)) show_error($"{_where} :: self.bytes_sent expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes_sent);

        // field: bytes_received, type: Float64
        if (!is_numeric(self.bytes_received)) show_error($"{_where} :: self.bytes_received expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes_received);

        // field: rtt_ms, type: Float64
        if (!is_numeric(self.rtt_ms)) show_error($"{_where} :: self.rtt_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.rtt_ms);

        // field: local_type, type: String
        if (!is_string(self.local_type)) show_error($"{_where} :: self.local_type expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.local_type));
        buffer_write(_buffer, buffer_string, self.local_type);

        // field: remote_type, type: String
        if (!is_string(self.remote_type)) show_error($"{_where} :: self.remote_type expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.remote_type));
        buffer_write(_buffer, buffer_string, self.remote_type);

        // field: local_address, type: String
        if (!is_string(self.local_address)) show_error($"{_where} :: self.local_address expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.local_address));
        buffer_write(_buffer, buffer_string, self.local_address);

        // field: remote_address, type: String
        if (!is_string(self.remote_address)) show_error($"{_where} :: self.remote_address expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.remote_address));
        buffer_write(_buffer, buffer_string, self.remote_address);

        // field: channels, type: Int32
        if (!is_numeric(self.channels)) show_error($"{_where} :: self.channels expected number", true);
        buffer_write(_buffer, buffer_s32, self.channels);

    }
}

/**
 * @func __WebRtcStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.WebRtcStats}
 * @ignore
 */
function __WebRtcStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new WebRtcStats();
    with (_inst)
    {
        // field: state, type: Int32
        self.state = buffer_read(_buffer, buffer_s32);

        // field: bytes_sent, type: Float64
        self.bytes_sent = buffer_read(_buffer, buffer_f64);

        // field: bytes_received, type: Float64
        self.bytes_received = buffer_read(_buffer, buffer_f64);

        // field: rtt_ms, type: Float64
        self.rtt_ms = buffer_read(_buffer, buffer_f64);

        // field: local_type, type: String
        buffer_read(_buffer, buffer_u32);
        self.local_type = buffer_read(_buffer, buffer_string);

        // field: remote_type, type: String
        buffer_read(_buffer, buffer_u32);
        self.remote_type = buffer_read(_buffer, buffer_string);

        // field: local_address, type: String
        buffer_read(_buffer, buffer_u32);
        self.local_address = buffer_read(_buffer, buffer_string);

        // field: remote_address, type: String
        buffer_read(_buffer, buffer_u32);
        self.remote_address = buffer_read(_buffer, buffer_string);

        // field: channels, type: Int32
        self.channels = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function webrtc_get_version (no wrapper is required)


// Skipping function webrtc_last_error (no wrapper is required)


// Skipping function webrtc_is_supported (no wrapper is required)


// Skipping function webrtc_shutdown (no wrapper is required)


// Skipping function webrtc_set_log_level (no wrapper is required)


/**
 * @param {Struct.WebRtcSettings} _settings
 * @param {Function} _on_event
 * @returns {Real}
 */
function webrtc_peer_create(_settings, _on_event)
{
    var __available__ = __GMWebRTC_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMWebRTC_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _settings, type: optional<struct WebRtcSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 3527075009) show_error($"{_GMFUNCTION_} :: _settings expected WebRtcSettings", true);
        __WebRtcSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _on_event, type: Function
    if (!is_callable(_on_event)) show_error($"{_GMFUNCTION_} :: _on_event expected callable type", true);
    var _on_event_handle = __ext_core_function_register(_on_event, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_event_handle);

    var __return_value__ = __webrtc_peer_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function webrtc_peer_close (no wrapper is required)


// Skipping function webrtc_create_offer (no wrapper is required)


// Skipping function webrtc_set_remote_description (no wrapper is required)


// Skipping function webrtc_add_remote_candidate (no wrapper is required)


/**
 * @param {Real} _peer
 * @returns {Enum.WebRtcPeerState}
 */
function webrtc_peer_get_state(_peer)
{
    var __available__ = __GMWebRTC_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __webrtc_peer_get_state(_peer, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

/**
 * @param {Real} _peer
 * @returns {Enum.WebRtcGatheringState}
 */
function webrtc_peer_get_gathering_state(_peer)
{
    var __available__ = __GMWebRTC_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __webrtc_peer_get_gathering_state(_peer, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

// Skipping function webrtc_peer_get_local_description (no wrapper is required)


/**
 * @param {Real} _peer
 * @returns {Struct.WebRtcStats}
 */
function webrtc_peer_get_stats(_peer)
{
    var __available__ = __GMWebRTC_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __webrtc_peer_get_stats(_peer, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __WebRtcStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _peer
 * @param {String} _label
 * @param {Struct.WebRtcChannelSettings} _settings
 * @returns {Real}
 */
function webrtc_channel_create(_peer, _label, _settings)
{
    var __available__ = __GMWebRTC_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _peer, type: Int32
    if (!is_numeric(_peer)) show_error($"{_GMFUNCTION_} :: _peer expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _peer);

    // param: _label, type: String
    if (!is_string(_label)) show_error($"{_GMFUNCTION_} :: _label expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_label));
    buffer_write(__args_buffer__, buffer_string, _label);

    // param: _settings, type: optional<struct WebRtcChannelSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 2917954674) show_error($"{_GMFUNCTION_} :: _settings expected WebRtcChannelSettings", true);
        __WebRtcChannelSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __webrtc_channel_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function webrtc_channel_close (no wrapper is required)


/**
 * @param {Real} _channel
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function webrtc_send(_channel, _data, _offset, _size)
{
    var __available__ = __GMWebRTC_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _channel, type: Int32
    if (!is_numeric(_channel)) show_error($"{_GMFUNCTION_} :: _channel expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channel);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    __GMWebRTC_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));
    var __return_value__ = __webrtc_send(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function webrtc_send_text (no wrapper is required)


/**
 * @param {Real} _channel
 * @returns {Enum.WebRtcChannelState}
 */
function webrtc_channel_get_state(_channel)
{
    var __available__ = __GMWebRTC_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __webrtc_channel_get_state(_channel, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_s32);
    return __result__;
}

// Skipping function webrtc_channel_get_peer (no wrapper is required)


// Skipping function webrtc_channel_get_label (no wrapper is required)


// Skipping function webrtc_channel_get_protocol (no wrapper is required)


// Skipping function webrtc_channel_get_id (no wrapper is required)


// Skipping function webrtc_channel_is_ordered (no wrapper is required)


// Skipping function webrtc_channel_is_reliable (no wrapper is required)


// Skipping function webrtc_channel_get_buffered_amount (no wrapper is required)


// Skipping function webrtc_channel_set_buffered_low (no wrapper is required)


// Skipping function webrtc_channel_get_max_message_size (no wrapper is required)


/**
 * @param {Real} _message
 * @param {Id.Buffer} _dest
 * @param {Real} _offset
 * @returns {Real}
 */
function webrtc_message_read(_message, _dest, _offset)
{
    var __available__ = __GMWebRTC_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _message, type: Int32
    if (!is_numeric(_message)) show_error($"{_GMFUNCTION_} :: _message expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _message);

    // param: _dest, type: Buffer
    if (!buffer_exists(_dest)) show_error($"{_GMFUNCTION_} :: _dest expected Id.Buffer", true);

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    __GMWebRTC_queue_buffer(buffer_get_address(_dest), buffer_get_size(_dest));
    var __return_value__ = __webrtc_message_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function webrtc_message_free (no wrapper is required)


/// @ignore
function __GMWebRTC_get_decoders()
{
    static __decoders__ = [
        __WebRtcSettings_decode,
        __WebRtcChannelSettings_decode,
        __WebRtcEvent_decode,
        __WebRtcStats_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMWebRTC_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMWebRTC_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMWebRTC_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMWebRTC_is_available()
{
    static __available__ = extension_exists("GMWebRTC");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export WebRtcError, WebRtcPeerState, WebRtcGatheringState, WebRtcChannelState, WebRtcEventKind, WebRtcSettings, WebRtcChannelSettings, WebRtcEvent, WebRtcStats, webrtc_peer_create, webrtc_peer_get_state, webrtc_peer_get_gathering_state, webrtc_peer_get_stats, webrtc_channel_create, webrtc_send, webrtc_channel_get_state, webrtc_message_read
