// GMWebRTC: the webrtc_* functions on the native platforms, over libdatachannel.
//
// Threads: the webrtc_* functions run on the game's thread. libdatachannel calls our callbacks on its own threads; they
// only build a WebRtcEvent and hand it to GMFunction::call (thread-safe: ExtensionCore delivers it on the next frame).
// Locks: G().mx guards the handle maps and is never held while calling into libdatachannel (its calls may run our
// callbacks on the same thread). Each peer's emit_mx orders its events and makes "dead" final: after webrtc_peer_close
// nothing more of that peer reaches GML.
// Lifetime: channels belong to their peer and are destroyed with it, on the game's thread, after every callback was
// reset (resetCallbacks waits for one that is running). No libdatachannel object dies inside its own callback.
// The behaviour mirrors the browser version (GMWebRTC.js): keep them in step.
#include "GMWebRTC_native.h"

#include <rtc/rtc.hpp>

#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <unordered_map>
#include <vector>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include "mbedtls/threading.h"
#endif
#if defined(__ANDROID__)
#include <android/log.h>
#endif

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

namespace
{
constexpr const char* GMWEBRTC_VERSION = "1.0.0";
constexpr std::int32_t MAX_PEERS = 256;
constexpr std::int32_t MAX_CHANNELS_PER_PEER = 1024;
constexpr std::int32_t DEFAULT_MAX_MESSAGE = 262144;
constexpr std::int32_t DEFAULT_MAX_UNREAD = 4096;
constexpr std::int64_t UNREAD_KEEP_MS = 10000;
constexpr std::size_t MAX_SDP = 1 << 20;

using Clock = std::chrono::steady_clock;

struct ChannelCtx;

struct PeerCtx
{
    std::int32_t id = 0;
    std::shared_ptr<rtc::PeerConnection> pc;
    GMFunction cb;
    std::mutex emit_mx;
    bool dead = false;                                  // under emit_mx
    std::atomic<int> state{0};
    std::atomic<int> gathering{0};
    std::atomic<bool> offered{false};
    std::mutex sig_mx;                                  // remote description + candidates waiting for it
    bool remote_set = false;
    std::vector<std::pair<std::string, std::string>> early_candidates;
    std::vector<std::shared_ptr<ChannelCtx>> channels;  // under G().mx
};

struct ChannelCtx
{
    std::int32_t id = 0;
    std::int32_t peer = 0;
    std::weak_ptr<PeerCtx> owner;
    std::shared_ptr<rtc::DataChannel> dc;
    std::string label;
    std::atomic<int> state{0};                          // WebRtcChannelState
    std::atomic<bool> open_sent{false};
    std::atomic<bool> close_sent{false};
};

struct Message
{
    std::vector<std::byte> data;
    Clock::time_point when;
};

struct Globals
{
    std::mutex mx;
    std::unordered_map<std::int32_t, std::shared_ptr<PeerCtx>> peers;
    std::unordered_map<std::int32_t, std::shared_ptr<ChannelCtx>> channels;
    std::map<std::int32_t, Message> messages;
    std::int32_t next_peer = 0, next_channel = 0, next_message = 0;
    std::int32_t max_unread = DEFAULT_MAX_UNREAD;
    std::mutex err_mx;
    std::string last_error;
};

Globals& G()
{
    static Globals* g = new Globals(); // never destroyed: libdatachannel threads may still look at it while the game exits
    return *g;
}

std::int32_t next_id(std::int32_t& counter)
{
    counter = (counter >= 0x7FFFFFF0) ? 1 : counter + 1;
    return counter;
}

void set_error(std::string msg)
{
    std::lock_guard<std::mutex> lock(G().err_mx);
    G().last_error = std::move(msg);
}

std::int32_t fail(WebRtcError e, std::string msg)
{
    set_error(std::move(msg));
    return (std::int32_t)e;
}

std::int32_t ok(std::int32_t v = 0)
{
    set_error("");
    return v;
}

// ---------------------------------------------------------------------------------------------------------------- init

#if defined(_WIN32)
void win_mutex_init(mbedtls_threading_mutex_t* m)
{
    if (!m) return;
    auto* l = new SRWLOCK;
    InitializeSRWLock(l);
    m->lock = l;
    m->is_valid = 1;
}
void win_mutex_free(mbedtls_threading_mutex_t* m)
{
    if (!m || !m->is_valid) return;
    delete static_cast<SRWLOCK*>(m->lock);
    m->lock = nullptr;
    m->is_valid = 0;
}
int win_mutex_lock(mbedtls_threading_mutex_t* m)
{
    if (!m || !m->is_valid) return MBEDTLS_ERR_THREADING_BAD_INPUT_DATA;
    AcquireSRWLockExclusive(static_cast<SRWLOCK*>(m->lock));
    return 0;
}
int win_mutex_unlock(mbedtls_threading_mutex_t* m)
{
    if (!m || !m->is_valid) return MBEDTLS_ERR_THREADING_BAD_INPUT_DATA;
    ReleaseSRWLockExclusive(static_cast<SRWLOCK*>(m->lock));
    return 0;
}
#endif

void ensure_init()
{
    static std::once_flag once;
    std::call_once(once, [] {
#if defined(_WIN32)
        // Before anything of Mbed TLS runs (libdatachannel starts PSA crypto with the first peer)
        mbedtls_threading_set_alt(win_mutex_init, win_mutex_free, win_mutex_lock, win_mutex_unlock);
#endif
    });
}

// ---------------------------------------------------------------------------------------------------------------- events

WebRtcEvent make_event(WebRtcEventKind kind, std::int32_t peer)
{
    WebRtcEvent e{};
    e.kind = (std::int32_t)kind;
    e.peer = peer;
    e.channel = 0;
    e.state = 0;
    e.binary = false;
    e.size = 0;
    e.message = 0;
    return e;
}

// Hands an event to GML unless the game closed the peer
void emit(PeerCtx& p, const WebRtcEvent& e)
{
    std::lock_guard<std::mutex> lock(p.emit_mx);
    if (p.dead || !p.cb) return;
    p.cb.call(e);
}

void emit_channel(PeerCtx& p, ChannelCtx& c, WebRtcEventKind kind, std::string error = {})
{
    WebRtcEvent e = make_event(kind, p.id);
    e.channel = c.id;
    e.label = c.label;
    e.error = std::move(error);
    emit(p, e);
}

void drop_old_messages_locked()
{
    auto& g = G();
    const auto now = Clock::now();
    for (auto it = g.messages.begin(); it != g.messages.end();)
    {
        if (now - it->second.when > std::chrono::milliseconds(UNREAD_KEEP_MS)) it = g.messages.erase(it);
        else ++it;
    }
}

// The channel's callbacks: for channels we create and for those the other side creates (DataChannel)
void hook_channel(const std::shared_ptr<PeerCtx>& peer, const std::shared_ptr<ChannelCtx>& ch)
{
    std::weak_ptr<PeerCtx> wp = peer;
    std::weak_ptr<ChannelCtx> wc = ch;
    ch->dc->onOpen([wp, wc] {
        auto p = wp.lock();
        auto c = wc.lock();
        if (!p || !c) return;
        c->state = (int)WebRtcChannelState::Open;
        if (!c->open_sent.exchange(true)) emit_channel(*p, *c, WebRtcEventKind::ChannelOpen);
    });
    ch->dc->onClosed([wp, wc] {
        auto p = wp.lock();
        auto c = wc.lock();
        if (!p || !c) return;
        c->state = (int)WebRtcChannelState::Closed;
        if (!c->close_sent.exchange(true)) emit_channel(*p, *c, WebRtcEventKind::ChannelClose);
    });
    ch->dc->onError([wp, wc](std::string error) {
        auto p = wp.lock();
        auto c = wc.lock();
        if (!p || !c) return;
        emit_channel(*p, *c, WebRtcEventKind::ChannelError, std::move(error));
    });
    ch->dc->onBufferedAmountLow([wp, wc] {
        auto p = wp.lock();
        auto c = wc.lock();
        if (!p || !c) return;
        emit_channel(*p, *c, WebRtcEventKind::BufferedLow);
    });
    ch->dc->onMessage([wp, wc](rtc::message_variant data) {
        auto p = wp.lock();
        auto c = wc.lock();
        if (!p || !c) return;
        WebRtcEvent e = make_event(WebRtcEventKind::Message, p->id);
        e.channel = c->id;
        e.label = c->label;
        if (auto* s = std::get_if<std::string>(&data))
        {
            e.binary = false;
            e.size = (std::int32_t)s->size();
            e.text = std::move(*s);
        }
        else if (auto* b = std::get_if<rtc::binary>(&data))
        {
            e.binary = true;
            e.size = (std::int32_t)b->size();
            auto& g = G();
            {
                std::lock_guard<std::mutex> lock(g.mx);
                drop_old_messages_locked();
                if ((std::int32_t)g.messages.size() < g.max_unread)
                {
                    e.message = next_id(g.next_message);
                    g.messages[e.message] = Message{std::move(*b), Clock::now()};
                }
            }
            if (e.message == 0)
            {
                emit_channel(*p, *c, WebRtcEventKind::ChannelError,
                             "a message was dropped: too many unread messages (read them with webrtc_message_read)");
                return;
            }
        }
        emit(*p, e);
    });
}

std::shared_ptr<ChannelCtx> add_channel(const std::shared_ptr<PeerCtx>& peer, std::shared_ptr<rtc::DataChannel> dc)
{
    auto ch = std::make_shared<ChannelCtx>();
    ch->peer = peer->id;
    ch->owner = peer;
    ch->label = dc->label();
    ch->dc = std::move(dc);
    std::lock_guard<std::mutex> lock(G().mx);
    ch->id = next_id(G().next_channel);
    G().channels[ch->id] = ch;
    peer->channels.push_back(ch);
    return ch;
}

std::shared_ptr<PeerCtx> find_peer(std::int32_t id)
{
    std::lock_guard<std::mutex> lock(G().mx);
    auto it = G().peers.find(id);
    return it == G().peers.end() ? nullptr : it->second;
}

std::shared_ptr<ChannelCtx> find_channel(std::int32_t id)
{
    std::lock_guard<std::mutex> lock(G().mx);
    auto it = G().channels.find(id);
    return it == G().channels.end() ? nullptr : it->second;
}

std::string candidate_type(rtc::Candidate::Type t)
{
    switch (t)
    {
    case rtc::Candidate::Type::Host: return "host";
    case rtc::Candidate::Type::ServerReflexive: return "srflx";
    case rtc::Candidate::Type::PeerReflexive: return "prflx";
    case rtc::Candidate::Type::Relayed: return "relay";
    default: return "";
    }
}

std::string candidate_address(const rtc::Candidate& c)
{
    auto a = c.address();
    auto p = c.port();
    if (!a) return "";
    std::string s = a->find(':') != std::string::npos ? "[" + *a + "]" : *a;
    return p ? s + ":" + std::to_string(*p) : s;
}

// Closes a peer: no more events after the ones made here. On the game's thread only.
void close_peer(const std::shared_ptr<PeerCtx>& p, bool with_events)
{
    std::vector<std::shared_ptr<ChannelCtx>> chans;
    {
        std::lock_guard<std::mutex> lock(G().mx);
        chans = p->channels;
        for (auto& c : chans) G().channels.erase(c->id);
        G().peers.erase(p->id);
    }
    {
        std::lock_guard<std::mutex> lock(p->emit_mx);
        if (with_events && !p->dead && p->cb)
        {
            for (auto& c : chans)
            {
                if (c->close_sent.exchange(true)) continue;
                WebRtcEvent e = make_event(WebRtcEventKind::ChannelClose, p->id);
                e.channel = c->id;
                e.label = c->label;
                p->cb.call(e);
            }
            WebRtcEvent e = make_event(WebRtcEventKind::StateChange, p->id);
            e.state = (std::int32_t)WebRtcPeerState::Closed;
            p->cb.call(e);
        }
        p->dead = true;
        p->state = (int)WebRtcPeerState::Closed;
    }
    try
    {
        for (auto& c : chans) c->dc->resetCallbacks();
        p->pc->resetCallbacks();
        for (auto& c : chans)
        {
            c->state = (int)WebRtcChannelState::Closed;
            c->dc->close();
        }
        p->pc->close();
    }
    catch (const std::exception&)
    {
    }
    {
        std::lock_guard<std::mutex> lock(p->emit_mx);
        p->cb = nullptr; // lets ExtensionCore forget the GML function
    }
    std::lock_guard<std::mutex> lock(G().mx);
    p->channels.clear();
}

std::shared_ptr<ChannelCtx> open_channel(std::int32_t channel, const char* fn, std::int32_t& err)
{
    auto c = find_channel(channel);
    if (!c)
    {
        err = fail(WebRtcError::InvalidHandle, std::string(fn) + ": no channel " + std::to_string(channel));
        return nullptr;
    }
    if (!c->dc->isOpen())
    {
        err = fail(WebRtcError::NotOpen, std::string(fn) + ": the channel is not open");
        return nullptr;
    }
    return c;
}

std::int32_t clamp_size(std::size_t n)
{
    return n > 0x7FFFFFFF ? 0x7FFFFFFF : (std::int32_t)n;
}

} // namespace

// ==================================================================================================================== API

std::string webrtc_get_version()
{
    return std::string("GMWebRTC ") + GMWEBRTC_VERSION + " (libdatachannel " + RTC_VERSION + ")";
}

std::string webrtc_last_error()
{
    std::lock_guard<std::mutex> lock(G().err_mx);
    return G().last_error;
}

bool webrtc_is_supported()
{
    return true;
}

void webrtc_shutdown()
{
    std::vector<std::shared_ptr<PeerCtx>> all;
    {
        std::lock_guard<std::mutex> lock(G().mx);
        for (auto& kv : G().peers) all.push_back(kv.second);
    }
    for (auto& p : all) close_peer(p, false);
    {
        std::lock_guard<std::mutex> lock(G().mx);
        G().peers.clear();
        G().channels.clear();
        G().messages.clear();
    }
    try
    {
        rtc::Cleanup().wait_for(std::chrono::seconds(3));
    }
    catch (const std::exception&)
    {
    }
    set_error("");
}

std::int32_t webrtc_set_log_level(std::int32_t level)
{
    if (level < 0 || level > 5) return fail(WebRtcError::InvalidArgument, "webrtc_set_log_level: level must be 0..5");
    ensure_init();
    static const rtc::LogLevel levels[] = {rtc::LogLevel::None, rtc::LogLevel::Error, rtc::LogLevel::Warning,
                                           rtc::LogLevel::Info, rtc::LogLevel::Debug, rtc::LogLevel::Verbose};
    rtc::InitLogger(levels[level], [](rtc::LogLevel, std::string message) {
#if defined(__ANDROID__)
        __android_log_print(ANDROID_LOG_INFO, "GMWebRTC", "%s", message.c_str());
#else
        std::printf("[GMWebRTC] %s\n", message.c_str());
        std::fflush(stdout);
#endif
    });
    return ok();
}

std::int32_t webrtc_peer_create(const std::optional<WebRtcSettings>& settings, const GMFunction& on_event)
{
    if (!on_event) return fail(WebRtcError::InvalidArgument, "webrtc_peer_create: on_event must be a function");
    ensure_init();
    rtc::Configuration cfg;
    cfg.disableAutoNegotiation = true; // offers and answers only when the game asks: the same as in browsers
    std::int32_t max_unread = -1;
    if (settings)
    {
        const auto& s = *settings;
        if (s.ice_servers)
        {
            for (const auto& url : *s.ice_servers)
            {
                if (url.empty()) continue;
                // the same rule as in browsers: a scheme, then a host, no spaces
                const bool scheme = url.rfind("stun:", 0) == 0 || url.rfind("stuns:", 0) == 0 || url.rfind("turn:", 0) == 0 || url.rfind("turns:", 0) == 0;
                if (!scheme || url.find_first_of(" \t\r\n") != std::string::npos || url.back() == ':')
                    return fail(WebRtcError::InvalidArgument, "webrtc_peer_create: bad ICE server '" + url + "' (stun:host:port, turn:user:password@host:port)");
                try
                {
                    cfg.iceServers.emplace_back(url);
                }
                catch (const std::exception& ex)
                {
                    return fail(WebRtcError::InvalidArgument, "webrtc_peer_create: bad ICE server '" + url + "': " + ex.what());
                }
            }
        }
        if (s.relay_only && *s.relay_only) cfg.iceTransportPolicy = rtc::TransportPolicy::Relay;
        const int b = s.port_range_begin.value_or(0), e = s.port_range_end.value_or(0);
        if (b < 0 || b > 65535 || e < 0 || e > 65535 || (b && e && e < b) || ((b == 0) != (e == 0)))
            return fail(WebRtcError::InvalidArgument, "webrtc_peer_create: port_range_begin / end must both be 1..65535 (begin <= end), or both 0");
        if (b)
        {
            cfg.portRangeBegin = (std::uint16_t)b;
            cfg.portRangeEnd = (std::uint16_t)e;
        }
        if (s.max_message_size)
        {
            if (*s.max_message_size < 1024) return fail(WebRtcError::InvalidArgument, "webrtc_peer_create: max_message_size must be >= 1024");
            cfg.maxMessageSize = (std::size_t)*s.max_message_size;
        }
        if (s.max_unread_messages)
        {
            if (*s.max_unread_messages < 1) return fail(WebRtcError::InvalidArgument, "webrtc_peer_create: max_unread_messages must be >= 1");
            max_unread = *s.max_unread_messages;
        }
    }
    if (!cfg.maxMessageSize) cfg.maxMessageSize = DEFAULT_MAX_MESSAGE;

    auto peer = std::make_shared<PeerCtx>();
    {
        std::lock_guard<std::mutex> lock(G().mx);
        if ((std::int32_t)G().peers.size() >= MAX_PEERS)
            return fail(WebRtcError::Limit, "webrtc_peer_create: too many peers (256): close the ones you no longer need");
        if (max_unread > 0) G().max_unread = max_unread;
    }
    peer->cb = on_event;
    try
    {
        peer->pc = std::make_shared<rtc::PeerConnection>(cfg);
    }
    catch (const std::exception& ex)
    {
        return fail(WebRtcError::Failed, std::string("webrtc_peer_create: ") + ex.what());
    }
    {
        std::lock_guard<std::mutex> lock(G().mx);
        peer->id = next_id(G().next_peer);
        G().peers[peer->id] = peer;
    }

    std::weak_ptr<PeerCtx> wp = peer;
    peer->pc->onLocalDescription([wp](rtc::Description d) {
        auto p = wp.lock();
        if (!p) return;
        WebRtcEvent e = make_event(WebRtcEventKind::LocalDescription, p->id);
        e.sdp_type = d.typeString();
        e.sdp = std::string(d);
        emit(*p, e);
    });
    peer->pc->onLocalCandidate([wp](rtc::Candidate c) {
        auto p = wp.lock();
        if (!p) return;
        WebRtcEvent e = make_event(WebRtcEventKind::LocalCandidate, p->id);
        e.candidate = c.candidate();
        e.mid = c.mid();
        if (e.candidate.empty()) return;
        emit(*p, e);
    });
    peer->pc->onStateChange([wp](rtc::PeerConnection::State s) {
        auto p = wp.lock();
        if (!p) return;
        p->state = (int)s;
        if (s == rtc::PeerConnection::State::Closed) return; // only after the game closed it: close_peer sent Closed
        WebRtcEvent e = make_event(WebRtcEventKind::StateChange, p->id);
        e.state = (std::int32_t)s;
        if (s == rtc::PeerConnection::State::Failed)
            e.error = "no route to the other player (ICE failed): players on different networks may need a TURN server";
        emit(*p, e);
    });
    peer->pc->onGatheringStateChange([wp](rtc::PeerConnection::GatheringState s) {
        auto p = wp.lock();
        if (!p) return;
        p->gathering = (int)s;
        WebRtcEvent e = make_event(WebRtcEventKind::GatheringChange, p->id);
        e.state = (std::int32_t)s;
        emit(*p, e);
    });
    peer->pc->onDataChannel([wp](std::shared_ptr<rtc::DataChannel> dc) {
        auto p = wp.lock();
        if (!p) return;
        {
            std::lock_guard<std::mutex> lock(p->emit_mx);
            if (p->dead) return;
        }
        auto ch = add_channel(p, dc);
        ch->state = dc->isOpen() ? (int)WebRtcChannelState::Open : (int)WebRtcChannelState::Connecting;
        hook_channel(p, ch);
        emit_channel(*p, *ch, WebRtcEventKind::DataChannel);
        // A channel from the other side is usually open already: its open event may have gone before our hook
        if (dc->isOpen() && !ch->open_sent.exchange(true))
        {
            ch->state = (int)WebRtcChannelState::Open;
            emit_channel(*p, *ch, WebRtcEventKind::ChannelOpen);
        }
    });
    return ok(peer->id);
}

std::int32_t webrtc_peer_close(std::int32_t peer)
{
    auto p = find_peer(peer);
    if (!p) return fail(WebRtcError::InvalidHandle, "webrtc_peer_close: no peer " + std::to_string(peer));
    close_peer(p, true);
    return ok();
}

std::int32_t webrtc_create_offer(std::int32_t peer)
{
    auto p = find_peer(peer);
    if (!p) return fail(WebRtcError::InvalidHandle, "webrtc_create_offer: no peer " + std::to_string(peer));
    {
        std::lock_guard<std::mutex> lock(G().mx);
        if (p->channels.empty())
            return fail(WebRtcError::WrongState, "webrtc_create_offer: create a data channel first (webrtc_channel_create)");
    }
    {
        std::lock_guard<std::mutex> lock(p->sig_mx);
        if (p->remote_set) return fail(WebRtcError::WrongState, "webrtc_create_offer: this peer has the other side's description already");
    }
    if (p->offered) return fail(WebRtcError::WrongState, "webrtc_create_offer: this peer made its offer already");
    try
    {
        p->offered = true;
        p->pc->setLocalDescription(rtc::Description::Type::Offer);
    }
    catch (const std::exception& ex)
    {
        p->offered = false;
        return fail(WebRtcError::Failed, std::string("webrtc_create_offer: ") + ex.what());
    }
    return ok();
}

std::int32_t webrtc_set_remote_description(std::int32_t peer, std::string_view type, std::string_view sdp)
{
    auto p = find_peer(peer);
    if (!p) return fail(WebRtcError::InvalidHandle, "webrtc_set_remote_description: no peer " + std::to_string(peer));
    const std::string t(type);
    if (t != "offer" && t != "answer") return fail(WebRtcError::InvalidArgument, "webrtc_set_remote_description: type must be \"offer\" or \"answer\"");
    if (sdp.empty() || sdp.size() > MAX_SDP) return fail(WebRtcError::InvalidArgument, "webrtc_set_remote_description: the SDP is empty or too long");
    if (sdp.substr(0, 3) != "v=0") return fail(WebRtcError::InvalidArgument, "webrtc_set_remote_description: this is not an SDP (it must start with v=0)");
    if (t == "answer" && !p->offered) return fail(WebRtcError::WrongState, "webrtc_set_remote_description: an answer, but this peer made no offer");
    if (t == "offer" && p->offered) return fail(WebRtcError::WrongState, "webrtc_set_remote_description: an offer, but this peer made its own offer");
    {
        std::lock_guard<std::mutex> lock(p->sig_mx);
        if (p->remote_set) return fail(WebRtcError::WrongState, "webrtc_set_remote_description: this peer has the other side's description already");
    }
    try
    {
        rtc::Description d{std::string(sdp), t};
        if (d.type() != (t == "offer" ? rtc::Description::Type::Offer : rtc::Description::Type::Answer))
            return fail(WebRtcError::InvalidArgument, "webrtc_set_remote_description: the SDP is not an " + t);
        p->pc->setRemoteDescription(std::move(d));
        if (t == "offer") p->pc->setLocalDescription(rtc::Description::Type::Answer);
    }
    catch (const std::invalid_argument& ex)
    {
        return fail(WebRtcError::InvalidArgument, std::string("webrtc_set_remote_description: ") + ex.what());
    }
    catch (const std::exception& ex)
    {
        return fail(WebRtcError::Failed, std::string("webrtc_set_remote_description: ") + ex.what());
    }
    std::vector<std::pair<std::string, std::string>> early;
    {
        std::lock_guard<std::mutex> lock(p->sig_mx);
        p->remote_set = true;
        early.swap(p->early_candidates);
    }
    for (auto& c : early)
    {
        try
        {
            p->pc->addRemoteCandidate(rtc::Candidate(c.first, c.second));
        }
        catch (const std::exception&)
        {
            // a candidate that can't be used (e.g. a browser's hidden ".local" address): the others still work
        }
    }
    return ok();
}

std::int32_t webrtc_add_remote_candidate(std::int32_t peer, std::string_view candidate, std::string_view mid)
{
    auto p = find_peer(peer);
    if (!p) return fail(WebRtcError::InvalidHandle, "webrtc_add_remote_candidate: no peer " + std::to_string(peer));
    if (candidate.size() > 4096 || mid.size() > 256) return fail(WebRtcError::InvalidArgument, "webrtc_add_remote_candidate: the candidate is too long");
    std::string cand(candidate);
    if (cand.empty() || cand == "candidate:") return ok(); // "end of candidates": nothing to do
    if (cand.rfind("a=", 0) == 0) cand.erase(0, 2);
    if (cand.rfind("candidate:", 0) != 0) return fail(WebRtcError::InvalidArgument, "webrtc_add_remote_candidate: not a candidate (it must start with candidate:)");
    {
        std::lock_guard<std::mutex> lock(p->sig_mx);
        if (!p->remote_set)
        {
            if (p->early_candidates.size() >= 256) return fail(WebRtcError::Limit, "webrtc_add_remote_candidate: 256 candidates wait for the description already");
            p->early_candidates.emplace_back(cand, std::string(mid));
            return ok();
        }
    }
    try
    {
        rtc::Candidate c(cand, std::string(mid));
        p->pc->addRemoteCandidate(std::move(c));
    }
    catch (const std::invalid_argument& ex)
    {
        return fail(WebRtcError::InvalidArgument, std::string("webrtc_add_remote_candidate: ") + ex.what());
    }
    catch (const std::exception& ex)
    {
        // libjuice can't resolve a browser's mDNS name (<uuid>.local): the route is found from the other candidates
        if (cand.find(".local") != std::string::npos) return ok();
        return fail(WebRtcError::Failed, std::string("webrtc_add_remote_candidate: ") + ex.what());
    }
    return ok();
}

WebRtcPeerState webrtc_peer_get_state(std::int32_t peer)
{
    auto p = find_peer(peer);
    if (!p)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_peer_get_state: no peer " + std::to_string(peer));
        return WebRtcPeerState::Closed;
    }
    ok();
    return (WebRtcPeerState)p->state.load();
}

WebRtcGatheringState webrtc_peer_get_gathering_state(std::int32_t peer)
{
    auto p = find_peer(peer);
    if (!p)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_peer_get_gathering_state: no peer " + std::to_string(peer));
        return WebRtcGatheringState::New;
    }
    ok();
    return (WebRtcGatheringState)p->gathering.load();
}

std::string webrtc_peer_get_local_description(std::int32_t peer)
{
    auto p = find_peer(peer);
    if (!p)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_peer_get_local_description: no peer " + std::to_string(peer));
        return "";
    }
    ok();
    try
    {
        auto d = p->pc->localDescription();
        return d ? std::string(*d) : std::string();
    }
    catch (const std::exception&)
    {
        return "";
    }
}

std::optional<WebRtcStats> webrtc_peer_get_stats(std::int32_t peer)
{
    auto p = find_peer(peer);
    if (!p)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_peer_get_stats: no peer " + std::to_string(peer));
        return std::nullopt;
    }
    WebRtcStats s{};
    s.state = p->state.load();
    s.rtt_ms = -1;
    try
    {
        s.bytes_sent = (double)p->pc->bytesSent();
        s.bytes_received = (double)p->pc->bytesReceived();
        if (auto r = p->pc->rtt()) s.rtt_ms = (double)r->count();
        rtc::Candidate local, remote;
        if (p->pc->getSelectedCandidatePair(&local, &remote))
        {
            s.local_type = candidate_type(local.type());
            s.remote_type = candidate_type(remote.type());
            s.local_address = candidate_address(local);
            s.remote_address = candidate_address(remote);
        }
    }
    catch (const std::exception&)
    {
    }
    {
        std::lock_guard<std::mutex> lock(G().mx);
        for (auto& c : p->channels)
            if (c->state.load() == (int)WebRtcChannelState::Open) s.channels++;
    }
    ok();
    return s;
}

std::int32_t webrtc_channel_create(std::int32_t peer, std::string_view label, const std::optional<WebRtcChannelSettings>& settings)
{
    auto p = find_peer(peer);
    if (!p) return fail(WebRtcError::InvalidHandle, "webrtc_channel_create: no peer " + std::to_string(peer));
    if (label.size() > 65535) return fail(WebRtcError::InvalidArgument, "webrtc_channel_create: the label is too long");
    rtc::DataChannelInit init;
    if (settings)
    {
        const auto& s = *settings;
        if (s.ordered) init.reliability.unordered = !*s.ordered;
        if (s.max_retransmits && s.max_packet_life_time)
            return fail(WebRtcError::InvalidArgument, "webrtc_channel_create: set max_retransmits or max_packet_life_time, not both");
        if (s.max_retransmits)
        {
            if (*s.max_retransmits < 0 || *s.max_retransmits > 65535) return fail(WebRtcError::InvalidArgument, "webrtc_channel_create: max_retransmits must be 0..65535");
            init.reliability.maxRetransmits = (unsigned)*s.max_retransmits;
        }
        if (s.max_packet_life_time)
        {
            if (*s.max_packet_life_time < 0 || *s.max_packet_life_time > 65535) return fail(WebRtcError::InvalidArgument, "webrtc_channel_create: max_packet_life_time must be 0..65535 ms");
            init.reliability.maxPacketLifeTime = std::chrono::milliseconds(*s.max_packet_life_time);
        }
        if (s.protocol)
        {
            if (s.protocol->size() > 65535) return fail(WebRtcError::InvalidArgument, "webrtc_channel_create: the protocol is too long");
            init.protocol = *s.protocol;
        }
        if (s.negotiated_id && *s.negotiated_id >= 0)
        {
            if (*s.negotiated_id > 1023) return fail(WebRtcError::InvalidArgument, "webrtc_channel_create: negotiated_id must be 0..1023 (or -1)");
            init.negotiated = true;
            init.id = (std::uint16_t)*s.negotiated_id;
        }
    }
    {
        std::lock_guard<std::mutex> lock(p->emit_mx);
        if (p->dead) return fail(WebRtcError::WrongState, "webrtc_channel_create: the peer is closed");
    }
    {
        std::lock_guard<std::mutex> lock(G().mx);
        if ((std::int32_t)p->channels.size() >= MAX_CHANNELS_PER_PEER)
            return fail(WebRtcError::Limit, "webrtc_channel_create: too many channels on this peer");
        if (init.negotiated)
            for (auto& c : p->channels)
            {
                auto sid = c->dc->stream();
                if (sid && *sid == *init.id && c->state.load() != (int)WebRtcChannelState::Closed)
                    return fail(WebRtcError::InvalidArgument, "webrtc_channel_create: negotiated_id " + std::to_string(*init.id) + " is used by another channel");
            }
    }
    std::shared_ptr<rtc::DataChannel> dc;
    try
    {
        dc = p->pc->createDataChannel(std::string(label), init);
    }
    catch (const std::exception& ex)
    {
        return fail(WebRtcError::Failed, std::string("webrtc_channel_create: ") + ex.what());
    }
    auto ch = add_channel(p, dc);
    ch->state = dc->isOpen() ? (int)WebRtcChannelState::Open : (int)WebRtcChannelState::Connecting;
    hook_channel(p, ch);
    if (dc->isOpen() && !ch->open_sent.exchange(true)) emit_channel(*p, *ch, WebRtcEventKind::ChannelOpen);
    return ok(ch->id);
}

std::int32_t webrtc_channel_close(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c) return fail(WebRtcError::InvalidHandle, "webrtc_channel_close: no channel " + std::to_string(channel));
    {
        std::lock_guard<std::mutex> lock(G().mx);
        G().channels.erase(channel); // the handle ends here; the object lives on with its peer
    }
    if (c->state.load() != (int)WebRtcChannelState::Closed) c->state = (int)WebRtcChannelState::Closing;
    const bool was_open = c->dc->isOpen();
    try
    {
        c->dc->close();
    }
    catch (const std::exception&)
    {
    }
    // A channel that never opened gets no closed callback: the game still hears of it once
    if (!was_open)
        if (auto p = c->owner.lock())
            if (!c->close_sent.exchange(true))
            {
                c->state = (int)WebRtcChannelState::Closed;
                emit_channel(*p, *c, WebRtcEventKind::ChannelClose);
            }
    return ok();
}

std::int32_t webrtc_send(std::int32_t channel, GMBuffer data, std::int32_t offset, std::int32_t size)
{
    std::int32_t err = 0;
    auto c = open_channel(channel, "webrtc_send", err);
    if (!c) return err;
    if (!data.data() || offset < 0 || size < 0 || (std::uint64_t)offset + (std::uint64_t)size > data.length())
        return fail(WebRtcError::InvalidArgument, "webrtc_send: offset / size are outside the buffer");
    try
    {
        const auto max = c->dc->maxMessageSize();
        if ((std::size_t)size > max)
            return fail(WebRtcError::TooLarge, "webrtc_send: " + std::to_string(size) + " bytes is more than the channel's max message size (" + std::to_string(max) + ")");
        const auto* bytes = reinterpret_cast<const std::byte*>(data.data()) + offset;
        c->dc->send(bytes, (std::size_t)size);
    }
    catch (const std::exception& ex)
    {
        return fail(WebRtcError::Failed, std::string("webrtc_send: ") + ex.what());
    }
    return ok();
}

std::int32_t webrtc_send_text(std::int32_t channel, std::string_view text)
{
    std::int32_t err = 0;
    auto c = open_channel(channel, "webrtc_send_text", err);
    if (!c) return err;
    try
    {
        const auto max = c->dc->maxMessageSize();
        if (text.size() > max)
            return fail(WebRtcError::TooLarge, "webrtc_send_text: " + std::to_string(text.size()) + " bytes is more than the channel's max message size (" + std::to_string(max) + ")");
        c->dc->send(std::string(text));
    }
    catch (const std::exception& ex)
    {
        return fail(WebRtcError::Failed, std::string("webrtc_send_text: ") + ex.what());
    }
    return ok();
}

WebRtcChannelState webrtc_channel_get_state(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_channel_get_state: no channel " + std::to_string(channel));
        return WebRtcChannelState::Closed;
    }
    ok();
    return (WebRtcChannelState)c->state.load();
}

std::int32_t webrtc_channel_get_peer(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_channel_get_peer: no channel " + std::to_string(channel));
        return 0;
    }
    return ok(c->peer);
}

std::string webrtc_channel_get_label(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_channel_get_label: no channel " + std::to_string(channel));
        return "";
    }
    ok();
    return c->label;
}

std::string webrtc_channel_get_protocol(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_channel_get_protocol: no channel " + std::to_string(channel));
        return "";
    }
    ok();
    try
    {
        return c->dc->protocol();
    }
    catch (const std::exception&)
    {
        return "";
    }
}

std::int32_t webrtc_channel_get_id(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c) return fail(WebRtcError::InvalidHandle, "webrtc_channel_get_id: no channel " + std::to_string(channel));
    try
    {
        auto s = c->dc->stream();
        return ok(s ? (std::int32_t)*s : -1);
    }
    catch (const std::exception&)
    {
        return ok(-1);
    }
}

bool webrtc_channel_is_ordered(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_channel_is_ordered: no channel " + std::to_string(channel));
        return false;
    }
    ok();
    return !c->dc->reliability().unordered;
}

bool webrtc_channel_is_reliable(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c)
    {
        fail(WebRtcError::InvalidHandle, "webrtc_channel_is_reliable: no channel " + std::to_string(channel));
        return false;
    }
    ok();
    auto r = c->dc->reliability();
    return !r.maxRetransmits && !r.maxPacketLifeTime;
}

std::int32_t webrtc_channel_get_buffered_amount(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c) return fail(WebRtcError::InvalidHandle, "webrtc_channel_get_buffered_amount: no channel " + std::to_string(channel));
    return ok(clamp_size(c->dc->bufferedAmount()));
}

std::int32_t webrtc_channel_set_buffered_low(std::int32_t channel, std::int32_t bytes)
{
    auto c = find_channel(channel);
    if (!c) return fail(WebRtcError::InvalidHandle, "webrtc_channel_set_buffered_low: no channel " + std::to_string(channel));
    if (bytes < 0) return fail(WebRtcError::InvalidArgument, "webrtc_channel_set_buffered_low: bytes must be >= 0");
    c->dc->setBufferedAmountLowThreshold((std::size_t)bytes);
    return ok();
}

std::int32_t webrtc_channel_get_max_message_size(std::int32_t channel)
{
    auto c = find_channel(channel);
    if (!c) return fail(WebRtcError::InvalidHandle, "webrtc_channel_get_max_message_size: no channel " + std::to_string(channel));
    return ok(clamp_size(c->dc->maxMessageSize()));
}

std::int32_t webrtc_message_read(std::int32_t message, GMBuffer dest, std::int32_t offset)
{
    std::lock_guard<std::mutex> lock(G().mx);
    auto it = G().messages.find(message);
    if (it == G().messages.end())
        return fail(WebRtcError::InvalidHandle, "webrtc_message_read: no message " + std::to_string(message) + " (read, freed or older than 10 s)");
    const auto n = it->second.data.size();
    if (!dest.data() || offset < 0 || (std::uint64_t)offset + n > dest.length())
        return fail(WebRtcError::TooLarge, "webrtc_message_read: the message (" + std::to_string(n) + " bytes) does not fit in the buffer at offset " + std::to_string(offset));
    if (n) std::memcpy(reinterpret_cast<std::byte*>(dest.data()) + offset, it->second.data.data(), n);
    G().messages.erase(it);
    return ok((std::int32_t)n);
}

std::int32_t webrtc_message_free(std::int32_t message)
{
    std::lock_guard<std::mutex> lock(G().mx);
    if (G().messages.erase(message) == 0) return fail(WebRtcError::InvalidHandle, "webrtc_message_free: no message " + std::to_string(message));
    return ok();
}
