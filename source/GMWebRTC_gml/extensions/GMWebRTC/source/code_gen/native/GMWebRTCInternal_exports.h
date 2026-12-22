// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMWebRTC_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMWebRTC_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__webrtc_get_version();
GMEXPORT char* __EXT_NATIVE__webrtc_last_error();
GMEXPORT double __EXT_NATIVE__webrtc_is_supported();
GMEXPORT double __EXT_NATIVE__webrtc_shutdown();
GMEXPORT double __EXT_NATIVE__webrtc_set_log_level(double level);
GMEXPORT double __EXT_NATIVE__webrtc_peer_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__webrtc_peer_close(double peer);
GMEXPORT double __EXT_NATIVE__webrtc_create_offer(double peer);
GMEXPORT double __EXT_NATIVE__webrtc_set_remote_description(double peer, char* type, char* sdp);
GMEXPORT double __EXT_NATIVE__webrtc_add_remote_candidate(double peer, char* candidate, char* mid);
GMEXPORT double __EXT_NATIVE__webrtc_peer_get_state(double peer, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__webrtc_peer_get_gathering_state(double peer, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__webrtc_peer_get_local_description(double peer);
GMEXPORT double __EXT_NATIVE__webrtc_peer_get_stats(double peer, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__webrtc_channel_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__webrtc_channel_close(double channel);
GMEXPORT double __EXT_NATIVE__webrtc_send(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__webrtc_send_text(double channel, char* text);
GMEXPORT double __EXT_NATIVE__webrtc_channel_get_state(double channel, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__webrtc_channel_get_peer(double channel);
GMEXPORT char* __EXT_NATIVE__webrtc_channel_get_label(double channel);
GMEXPORT char* __EXT_NATIVE__webrtc_channel_get_protocol(double channel);
GMEXPORT double __EXT_NATIVE__webrtc_channel_get_id(double channel);
GMEXPORT double __EXT_NATIVE__webrtc_channel_is_ordered(double channel);
GMEXPORT double __EXT_NATIVE__webrtc_channel_is_reliable(double channel);
GMEXPORT double __EXT_NATIVE__webrtc_channel_get_buffered_amount(double channel);
GMEXPORT double __EXT_NATIVE__webrtc_channel_set_buffered_low(double channel, double bytes);
GMEXPORT double __EXT_NATIVE__webrtc_channel_get_max_message_size(double channel);
GMEXPORT double __EXT_NATIVE__webrtc_message_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__webrtc_message_free(double message);

