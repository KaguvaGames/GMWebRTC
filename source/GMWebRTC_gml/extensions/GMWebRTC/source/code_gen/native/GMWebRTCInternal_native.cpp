// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMWebRTCInternal_native.h"
#include "GMWebRTCInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMWebRTC_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMWebRTC_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__webrtc_get_version()
{
    static std::string __result;
    __result = webrtc_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__webrtc_last_error()
{
    static std::string __result;
    __result = webrtc_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__webrtc_is_supported()
{
    auto&& __result = webrtc_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_shutdown()
{
    webrtc_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__webrtc_set_log_level(double level)
{
    auto&& __result = webrtc_set_log_level(static_cast<std::int32_t>(level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_peer_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: settings, type: optional<struct WebRtcSettings>
    std::optional<gm_structs::WebRtcSettings> settings = gm::wire::codec::readOptional<gm_structs::WebRtcSettings>(__br);

    // field: on_event, type: Function
    gm::wire::GMFunction on_event = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = webrtc_peer_create(settings, on_event);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_peer_close(double peer)
{
    auto&& __result = webrtc_peer_close(static_cast<std::int32_t>(peer));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_create_offer(double peer)
{
    auto&& __result = webrtc_create_offer(static_cast<std::int32_t>(peer));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_set_remote_description(double peer, char* type, char* sdp)
{
    auto&& __result = webrtc_set_remote_description(static_cast<std::int32_t>(peer), type, sdp);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_add_remote_candidate(double peer, char* candidate, char* mid)
{
    auto&& __result = webrtc_add_remote_candidate(static_cast<std::int32_t>(peer), candidate, mid);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_peer_get_state(double peer, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = webrtc_peer_get_state(static_cast<std::int32_t>(peer));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum WebRtcPeerState
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__webrtc_peer_get_gathering_state(double peer, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = webrtc_peer_get_gathering_state(static_cast<std::int32_t>(peer));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum WebRtcGatheringState
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__webrtc_peer_get_local_description(double peer)
{
    static std::string __result;
    __result = webrtc_peer_get_local_description(static_cast<std::int32_t>(peer));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__webrtc_peer_get_stats(double peer, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = webrtc_peer_get_stats(static_cast<std::int32_t>(peer));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct WebRtcStats>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: peer, type: Int32
    std::int32_t peer = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: label, type: String
    std::string_view label = gm::wire::codec::readValue<std::string_view>(__br);

    // field: settings, type: optional<struct WebRtcChannelSettings>
    std::optional<gm_structs::WebRtcChannelSettings> settings = gm::wire::codec::readOptional<gm_structs::WebRtcChannelSettings>(__br);

    auto&& __result = webrtc_channel_create(peer, label, settings);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_close(double channel)
{
    auto&& __result = webrtc_channel_close(static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_send(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: channel, type: Int32
    std::int32_t channel = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = webrtc_send(channel, data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_send_text(double channel, char* text)
{
    auto&& __result = webrtc_send_text(static_cast<std::int32_t>(channel), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_get_state(double channel, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = webrtc_channel_get_state(static_cast<std::int32_t>(channel));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: enum WebRtcChannelState
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_get_peer(double channel)
{
    auto&& __result = webrtc_channel_get_peer(static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__webrtc_channel_get_label(double channel)
{
    static std::string __result;
    __result = webrtc_channel_get_label(static_cast<std::int32_t>(channel));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__webrtc_channel_get_protocol(double channel)
{
    static std::string __result;
    __result = webrtc_channel_get_protocol(static_cast<std::int32_t>(channel));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_get_id(double channel)
{
    auto&& __result = webrtc_channel_get_id(static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_is_ordered(double channel)
{
    auto&& __result = webrtc_channel_is_ordered(static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_is_reliable(double channel)
{
    auto&& __result = webrtc_channel_is_reliable(static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_get_buffered_amount(double channel)
{
    auto&& __result = webrtc_channel_get_buffered_amount(static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_set_buffered_low(double channel, double bytes)
{
    auto&& __result = webrtc_channel_set_buffered_low(static_cast<std::int32_t>(channel), static_cast<std::int32_t>(bytes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_channel_get_max_message_size(double channel)
{
    auto&& __result = webrtc_channel_get_max_message_size(static_cast<std::int32_t>(channel));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_message_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: message, type: Int32
    std::int32_t message = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: dest, type: Buffer
    gm::wire::GMBuffer dest = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = webrtc_message_read(message, dest, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__webrtc_message_free(double message)
{
    auto&& __result = webrtc_message_free(static_cast<std::int32_t>(message));
    return static_cast<double>(__result);
}

