/**
 * @function_partial webrtc_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial webrtc_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial webrtc_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial webrtc_shutdown
 * @function_end
 */

/**
 * @function_partial webrtc_set_log_level
 * @param {Real} level
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_peer_create
 * @param {Struct.WebRtcSettings} [settings]
 * @param {Function} on_event
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_peer_close
 * @param {Real} peer
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_create_offer
 * @param {Real} peer
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_set_remote_description
 * @param {Real} peer
 * @param {String} type
 * @param {String} sdp
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_add_remote_candidate
 * @param {Real} peer
 * @param {String} candidate
 * @param {String} mid
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_peer_get_state
 * @param {Real} peer
 * @returns {Enum.WebRtcPeerState}
 * @function_end
 */

/**
 * @function_partial webrtc_peer_get_gathering_state
 * @param {Real} peer
 * @returns {Enum.WebRtcGatheringState}
 * @function_end
 */

/**
 * @function_partial webrtc_peer_get_local_description
 * @param {Real} peer
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial webrtc_peer_get_stats
 * @param {Real} peer
 * @returns {Struct.WebRtcStats}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_create
 * @param {Real} peer
 * @param {String} label
 * @param {Struct.WebRtcChannelSettings} [settings]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_close
 * @param {Real} channel
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_send
 * @param {Real} channel
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_send_text
 * @param {Real} channel
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_get_state
 * @param {Real} channel
 * @returns {Enum.WebRtcChannelState}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_get_peer
 * @param {Real} channel
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_get_label
 * @param {Real} channel
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_get_protocol
 * @param {Real} channel
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_get_id
 * @param {Real} channel
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_is_ordered
 * @param {Real} channel
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_is_reliable
 * @param {Real} channel
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_get_buffered_amount
 * @param {Real} channel
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_set_buffered_low
 * @param {Real} channel
 * @param {Real} bytes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_channel_get_max_message_size
 * @param {Real} channel
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_message_read
 * @param {Real} message
 * @param {Buffer} dest
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial webrtc_message_free
 * @param {Real} message
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial WebRtcSettings
 * @member {Array[String]} [ice_servers]
 * @member {Bool} [relay_only]
 * @member {Real} [port_range_begin]
 * @member {Real} [port_range_end]
 * @member {Real} [max_message_size]
 * @member {Real} [max_unread_messages]
 * @struct_end
 */

/**
 * @struct_partial WebRtcChannelSettings
 * @member {Bool} [ordered]
 * @member {Real} [max_retransmits]
 * @member {Real} [max_packet_life_time]
 * @member {String} [protocol]
 * @member {Real} [negotiated_id]
 * @struct_end
 */

/**
 * @struct_partial WebRtcEvent
 * @member {Real} kind
 * @member {Real} peer
 * @member {Real} channel
 * @member {String} label
 * @member {Real} state
 * @member {String} sdp_type
 * @member {String} sdp
 * @member {String} candidate
 * @member {String} mid
 * @member {Bool} binary
 * @member {Real} size
 * @member {String} text
 * @member {Real} message
 * @member {String} error
 * @struct_end
 */

/**
 * @struct_partial WebRtcStats
 * @member {Real} state
 * @member {Real} bytes_sent
 * @member {Real} bytes_received
 * @member {Real} rtt_ms
 * @member {String} local_type
 * @member {String} remote_type
 * @member {String} local_address
 * @member {String} remote_address
 * @member {Real} channels
 * @struct_end
 */

/**
 * @enum_partial WebRtcError
 * @member Ok
 * @member InvalidArgument
 * @member InvalidHandle
 * @member WrongState
 * @member NotOpen
 * @member TooLarge
 * @member Failed
 * @member Unsupported
 * @member Limit
 * @enum_end
 */

/**
 * @enum_partial WebRtcPeerState
 * @member New
 * @member Connecting
 * @member Connected
 * @member Disconnected
 * @member Failed
 * @member Closed
 * @enum_end
 */

/**
 * @enum_partial WebRtcGatheringState
 * @member New
 * @member InProgress
 * @member Complete
 * @enum_end
 */

/**
 * @enum_partial WebRtcChannelState
 * @member Connecting
 * @member Open
 * @member Closing
 * @member Closed
 * @enum_end
 */

/**
 * @enum_partial WebRtcEventKind
 * @member LocalDescription
 * @member LocalCandidate
 * @member StateChange
 * @member GatheringChange
 * @member DataChannel
 * @member ChannelOpen
 * @member ChannelClose
 * @member ChannelError
 * @member Message
 * @member BufferedLow
 * @member Error
 * @enum_end
 */

