package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMWebRTCBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMWebRTCInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMWebRTC_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMWebRTC_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMWebRTC_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMWebRTC_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__webrtc_get_version()
    {
        return __EXT_JNI__webrtc_get_version();
    }
    public String __EXT_NATIVE__webrtc_last_error()
    {
        return __EXT_JNI__webrtc_last_error();
    }
    public double __EXT_NATIVE__webrtc_is_supported()
    {
        return __EXT_JNI__webrtc_is_supported();
    }
    public double __EXT_NATIVE__webrtc_shutdown()
    {
        return __EXT_JNI__webrtc_shutdown();
    }
    public double __EXT_NATIVE__webrtc_set_log_level(double level)
    {
        return __EXT_JNI__webrtc_set_log_level(level);
    }
    public double __EXT_NATIVE__webrtc_peer_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__webrtc_peer_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__webrtc_peer_close(double peer)
    {
        return __EXT_JNI__webrtc_peer_close(peer);
    }
    public double __EXT_NATIVE__webrtc_create_offer(double peer)
    {
        return __EXT_JNI__webrtc_create_offer(peer);
    }
    public double __EXT_NATIVE__webrtc_set_remote_description(double peer, String type, String sdp)
    {
        return __EXT_JNI__webrtc_set_remote_description(peer, type, sdp);
    }
    public double __EXT_NATIVE__webrtc_add_remote_candidate(double peer, String candidate, String mid)
    {
        return __EXT_JNI__webrtc_add_remote_candidate(peer, candidate, mid);
    }
    public double __EXT_NATIVE__webrtc_peer_get_state(double peer, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__webrtc_peer_get_state(peer, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__webrtc_peer_get_gathering_state(double peer, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__webrtc_peer_get_gathering_state(peer, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__webrtc_peer_get_local_description(double peer)
    {
        return __EXT_JNI__webrtc_peer_get_local_description(peer);
    }
    public double __EXT_NATIVE__webrtc_peer_get_stats(double peer, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__webrtc_peer_get_stats(peer, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__webrtc_channel_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__webrtc_channel_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__webrtc_channel_close(double channel)
    {
        return __EXT_JNI__webrtc_channel_close(channel);
    }
    public double __EXT_NATIVE__webrtc_send(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__webrtc_send(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__webrtc_send_text(double channel, String text)
    {
        return __EXT_JNI__webrtc_send_text(channel, text);
    }
    public double __EXT_NATIVE__webrtc_channel_get_state(double channel, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__webrtc_channel_get_state(channel, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__webrtc_channel_get_peer(double channel)
    {
        return __EXT_JNI__webrtc_channel_get_peer(channel);
    }
    public String __EXT_NATIVE__webrtc_channel_get_label(double channel)
    {
        return __EXT_JNI__webrtc_channel_get_label(channel);
    }
    public String __EXT_NATIVE__webrtc_channel_get_protocol(double channel)
    {
        return __EXT_JNI__webrtc_channel_get_protocol(channel);
    }
    public double __EXT_NATIVE__webrtc_channel_get_id(double channel)
    {
        return __EXT_JNI__webrtc_channel_get_id(channel);
    }
    public double __EXT_NATIVE__webrtc_channel_is_ordered(double channel)
    {
        return __EXT_JNI__webrtc_channel_is_ordered(channel);
    }
    public double __EXT_NATIVE__webrtc_channel_is_reliable(double channel)
    {
        return __EXT_JNI__webrtc_channel_is_reliable(channel);
    }
    public double __EXT_NATIVE__webrtc_channel_get_buffered_amount(double channel)
    {
        return __EXT_JNI__webrtc_channel_get_buffered_amount(channel);
    }
    public double __EXT_NATIVE__webrtc_channel_set_buffered_low(double channel, double bytes)
    {
        return __EXT_JNI__webrtc_channel_set_buffered_low(channel, bytes);
    }
    public double __EXT_NATIVE__webrtc_channel_get_max_message_size(double channel)
    {
        return __EXT_JNI__webrtc_channel_get_max_message_size(channel);
    }
    public double __EXT_NATIVE__webrtc_message_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__webrtc_message_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__webrtc_message_free(double message)
    {
        return __EXT_JNI__webrtc_message_free(message);
    }
}