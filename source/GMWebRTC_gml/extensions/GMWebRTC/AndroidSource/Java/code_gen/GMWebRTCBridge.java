package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMWebRTCBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMWebRTC");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMWebRTC_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMWebRTC_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__webrtc_get_version();
    public static native String __EXT_JNI__webrtc_last_error();
    public static native double __EXT_JNI__webrtc_is_supported();
    public static native double __EXT_JNI__webrtc_shutdown();
    public static native double __EXT_JNI__webrtc_set_log_level(double level);
    public static native double __EXT_JNI__webrtc_peer_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__webrtc_peer_close(double peer);
    public static native double __EXT_JNI__webrtc_create_offer(double peer);
    public static native double __EXT_JNI__webrtc_set_remote_description(double peer, String type, String sdp);
    public static native double __EXT_JNI__webrtc_add_remote_candidate(double peer, String candidate, String mid);
    public static native double __EXT_JNI__webrtc_peer_get_state(double peer, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__webrtc_peer_get_gathering_state(double peer, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__webrtc_peer_get_local_description(double peer);
    public static native double __EXT_JNI__webrtc_peer_get_stats(double peer, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__webrtc_channel_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__webrtc_channel_close(double channel);
    public static native double __EXT_JNI__webrtc_send(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__webrtc_send_text(double channel, String text);
    public static native double __EXT_JNI__webrtc_channel_get_state(double channel, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__webrtc_channel_get_peer(double channel);
    public static native String __EXT_JNI__webrtc_channel_get_label(double channel);
    public static native String __EXT_JNI__webrtc_channel_get_protocol(double channel);
    public static native double __EXT_JNI__webrtc_channel_get_id(double channel);
    public static native double __EXT_JNI__webrtc_channel_is_ordered(double channel);
    public static native double __EXT_JNI__webrtc_channel_is_reliable(double channel);
    public static native double __EXT_JNI__webrtc_channel_get_buffered_amount(double channel);
    public static native double __EXT_JNI__webrtc_channel_set_buffered_low(double channel, double bytes);
    public static native double __EXT_JNI__webrtc_channel_get_max_message_size(double channel);
    public static native double __EXT_JNI__webrtc_message_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__webrtc_message_free(double message);
}