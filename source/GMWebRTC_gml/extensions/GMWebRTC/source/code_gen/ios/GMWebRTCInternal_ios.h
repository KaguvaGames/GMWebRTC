// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMWebRTCInternal : NSObject
- (char*)__EXT_NATIVE__webrtc_get_version;
- (char*)__EXT_NATIVE__webrtc_last_error;
- (double)__EXT_NATIVE__webrtc_is_supported;
- (double)__EXT_NATIVE__webrtc_shutdown;
- (double)__EXT_NATIVE__webrtc_set_log_level:(double)level;
- (double)__EXT_NATIVE__webrtc_peer_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__webrtc_peer_close:(double)peer;
- (double)__EXT_NATIVE__webrtc_create_offer:(double)peer;
- (double)__EXT_NATIVE__webrtc_set_remote_description:(double)peer arg1:(char*)type arg2:(char*)sdp;
- (double)__EXT_NATIVE__webrtc_add_remote_candidate:(double)peer arg1:(char*)candidate arg2:(char*)mid;
- (double)__EXT_NATIVE__webrtc_peer_get_state:(double)peer arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__webrtc_peer_get_gathering_state:(double)peer arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__webrtc_peer_get_local_description:(double)peer;
- (double)__EXT_NATIVE__webrtc_peer_get_stats:(double)peer arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__webrtc_channel_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__webrtc_channel_close:(double)channel;
- (double)__EXT_NATIVE__webrtc_send:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__webrtc_send_text:(double)channel arg1:(char*)text;
- (double)__EXT_NATIVE__webrtc_channel_get_state:(double)channel arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__webrtc_channel_get_peer:(double)channel;
- (char*)__EXT_NATIVE__webrtc_channel_get_label:(double)channel;
- (char*)__EXT_NATIVE__webrtc_channel_get_protocol:(double)channel;
- (double)__EXT_NATIVE__webrtc_channel_get_id:(double)channel;
- (double)__EXT_NATIVE__webrtc_channel_is_ordered:(double)channel;
- (double)__EXT_NATIVE__webrtc_channel_is_reliable:(double)channel;
- (double)__EXT_NATIVE__webrtc_channel_get_buffered_amount:(double)channel;
- (double)__EXT_NATIVE__webrtc_channel_set_buffered_low:(double)channel arg1:(double)bytes;
- (double)__EXT_NATIVE__webrtc_channel_get_max_message_size:(double)channel;
- (double)__EXT_NATIVE__webrtc_message_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__webrtc_message_free:(double)message;
- (double)__EXT_NATIVE__GMWebRTC_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMWebRTC_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

