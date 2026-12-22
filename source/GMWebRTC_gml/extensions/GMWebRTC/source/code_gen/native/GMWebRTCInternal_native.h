// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class WebRtcError : std::int32_t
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
    };

    enum class WebRtcPeerState : std::int32_t
    {
        New = 0,
        Connecting = 1,
        Connected = 2,
        Disconnected = 3,
        Failed = 4,
        Closed = 5
    };

    enum class WebRtcGatheringState : std::int32_t
    {
        New = 0,
        InProgress = 1,
        Complete = 2
    };

    enum class WebRtcChannelState : std::int32_t
    {
        Connecting = 0,
        Open = 1,
        Closing = 2,
        Closed = 3
    };

    enum class WebRtcEventKind : std::int32_t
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
    };

}


namespace gm_structs
{
    struct WebRtcSettings;
    struct WebRtcChannelSettings;
    struct WebRtcEvent;
    struct WebRtcStats;

    struct WebRtcSettings
    {
        std::optional<std::vector<std::string>> ice_servers;
        std::optional<bool> relay_only;
        std::optional<std::int32_t> port_range_begin;
        std::optional<std::int32_t> port_range_end;
        std::optional<std::int32_t> max_message_size;
        std::optional<std::int32_t> max_unread_messages;
    };

    struct WebRtcChannelSettings
    {
        std::optional<bool> ordered;
        std::optional<std::int32_t> max_retransmits;
        std::optional<std::int32_t> max_packet_life_time;
        std::optional<std::string> protocol;
        std::optional<std::int32_t> negotiated_id;
    };

    struct WebRtcEvent
    {
        std::int32_t kind;
        std::int32_t peer;
        std::int32_t channel;
        std::string label;
        std::int32_t state;
        std::string sdp_type;
        std::string sdp;
        std::string candidate;
        std::string mid;
        bool binary;
        std::int32_t size;
        std::string text;
        std::int32_t message;
        std::string error;
    };

    struct WebRtcStats
    {
        std::int32_t state;
        double bytes_sent;
        double bytes_received;
        double rtt_ms;
        std::string local_type;
        std::string remote_type;
        std::string local_address;
        std::string remote_address;
        std::int32_t channels;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::WebRtcSettings>(gm::byteio::IByteWriter& _buf, const gm_structs::WebRtcSettings& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.ice_servers);
        gm::wire::codec::writeValue(_buf, obj.relay_only);
        gm::wire::codec::writeValue(_buf, obj.port_range_begin);
        gm::wire::codec::writeValue(_buf, obj.port_range_end);
        gm::wire::codec::writeValue(_buf, obj.max_message_size);
        gm::wire::codec::writeValue(_buf, obj.max_unread_messages);
    }

    template<>
    inline gm_structs::WebRtcSettings readValue<gm_structs::WebRtcSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WebRtcSettings obj;
        obj.ice_servers = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.relay_only = gm::wire::codec::readOptional<bool>(_buf);
        obj.port_range_begin = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.port_range_end = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_message_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_unread_messages = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WebRtcChannelSettings>(gm::byteio::IByteWriter& _buf, const gm_structs::WebRtcChannelSettings& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.ordered);
        gm::wire::codec::writeValue(_buf, obj.max_retransmits);
        gm::wire::codec::writeValue(_buf, obj.max_packet_life_time);
        gm::wire::codec::writeValue(_buf, obj.protocol);
        gm::wire::codec::writeValue(_buf, obj.negotiated_id);
    }

    template<>
    inline gm_structs::WebRtcChannelSettings readValue<gm_structs::WebRtcChannelSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WebRtcChannelSettings obj;
        obj.ordered = gm::wire::codec::readOptional<bool>(_buf);
        obj.max_retransmits = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_packet_life_time = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.protocol = gm::wire::codec::readOptional<std::string>(_buf);
        obj.negotiated_id = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WebRtcEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::WebRtcEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.peer);
        gm::wire::codec::writeValue(_buf, obj.channel);
        gm::wire::codec::writeValue(_buf, obj.label);
        gm::wire::codec::writeValue(_buf, obj.state);
        gm::wire::codec::writeValue(_buf, obj.sdp_type);
        gm::wire::codec::writeValue(_buf, obj.sdp);
        gm::wire::codec::writeValue(_buf, obj.candidate);
        gm::wire::codec::writeValue(_buf, obj.mid);
        gm::wire::codec::writeValue(_buf, obj.binary);
        gm::wire::codec::writeValue(_buf, obj.size);
        gm::wire::codec::writeValue(_buf, obj.text);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.error);
    }

    template<>
    inline gm_structs::WebRtcEvent readValue<gm_structs::WebRtcEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WebRtcEvent obj;
        obj.kind = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.peer = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.channel = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.label = gm::wire::codec::readValue<std::string>(_buf);
        obj.state = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.sdp_type = gm::wire::codec::readValue<std::string>(_buf);
        obj.sdp = gm::wire::codec::readValue<std::string>(_buf);
        obj.candidate = gm::wire::codec::readValue<std::string>(_buf);
        obj.mid = gm::wire::codec::readValue<std::string>(_buf);
        obj.binary = gm::wire::codec::readValue<bool>(_buf);
        obj.size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        obj.message = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::WebRtcStats>(gm::byteio::IByteWriter& _buf, const gm_structs::WebRtcStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.state);
        gm::wire::codec::writeValue(_buf, obj.bytes_sent);
        gm::wire::codec::writeValue(_buf, obj.bytes_received);
        gm::wire::codec::writeValue(_buf, obj.rtt_ms);
        gm::wire::codec::writeValue(_buf, obj.local_type);
        gm::wire::codec::writeValue(_buf, obj.remote_type);
        gm::wire::codec::writeValue(_buf, obj.local_address);
        gm::wire::codec::writeValue(_buf, obj.remote_address);
        gm::wire::codec::writeValue(_buf, obj.channels);
    }

    template<>
    inline gm_structs::WebRtcStats readValue<gm_structs::WebRtcStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::WebRtcStats obj;
        obj.state = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.bytes_sent = gm::wire::codec::readValue<double>(_buf);
        obj.bytes_received = gm::wire::codec::readValue<double>(_buf);
        obj.rtt_ms = gm::wire::codec::readValue<double>(_buf);
        obj.local_type = gm::wire::codec::readValue<std::string>(_buf);
        obj.remote_type = gm::wire::codec::readValue<std::string>(_buf);
        obj.local_address = gm::wire::codec::readValue<std::string>(_buf);
        obj.remote_address = gm::wire::codec::readValue<std::string>(_buf);
        obj.channels = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::WebRtcSettings>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::WebRtcChannelSettings>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::WebRtcEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::WebRtcStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

}

std::string webrtc_get_version();
std::string webrtc_last_error();
bool webrtc_is_supported();
void webrtc_shutdown();
std::int32_t webrtc_set_log_level(std::int32_t level);
std::int32_t webrtc_peer_create(const std::optional<gm_structs::WebRtcSettings>& settings, const gm::wire::GMFunction& on_event);
std::int32_t webrtc_peer_close(std::int32_t peer);
std::int32_t webrtc_create_offer(std::int32_t peer);
std::int32_t webrtc_set_remote_description(std::int32_t peer, std::string_view type, std::string_view sdp);
std::int32_t webrtc_add_remote_candidate(std::int32_t peer, std::string_view candidate, std::string_view mid);
gm_enums::WebRtcPeerState webrtc_peer_get_state(std::int32_t peer);
gm_enums::WebRtcGatheringState webrtc_peer_get_gathering_state(std::int32_t peer);
std::string webrtc_peer_get_local_description(std::int32_t peer);
std::optional<gm_structs::WebRtcStats> webrtc_peer_get_stats(std::int32_t peer);
std::int32_t webrtc_channel_create(std::int32_t peer, std::string_view label, const std::optional<gm_structs::WebRtcChannelSettings>& settings);
std::int32_t webrtc_channel_close(std::int32_t channel);
std::int32_t webrtc_send(std::int32_t channel, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t webrtc_send_text(std::int32_t channel, std::string_view text);
gm_enums::WebRtcChannelState webrtc_channel_get_state(std::int32_t channel);
std::int32_t webrtc_channel_get_peer(std::int32_t channel);
std::string webrtc_channel_get_label(std::int32_t channel);
std::string webrtc_channel_get_protocol(std::int32_t channel);
std::int32_t webrtc_channel_get_id(std::int32_t channel);
bool webrtc_channel_is_ordered(std::int32_t channel);
bool webrtc_channel_is_reliable(std::int32_t channel);
std::int32_t webrtc_channel_get_buffered_amount(std::int32_t channel);
std::int32_t webrtc_channel_set_buffered_low(std::int32_t channel, std::int32_t bytes);
std::int32_t webrtc_channel_get_max_message_size(std::int32_t channel);
std::int32_t webrtc_message_read(std::int32_t message, gm::wire::GMBuffer dest, std::int32_t offset);
std::int32_t webrtc_message_free(std::int32_t message);
