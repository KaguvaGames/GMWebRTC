// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMWebRTCInternal_ios.h"
#import "native/GMWebRTCInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMWebRTCInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMWebRTCInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__webrtc_get_version
{
    return __EXT_NATIVE__webrtc_get_version();
}
- (char*)__EXT_NATIVE__webrtc_last_error
{
    return __EXT_NATIVE__webrtc_last_error();
}
- (double)__EXT_NATIVE__webrtc_is_supported
{
    return __EXT_NATIVE__webrtc_is_supported();
}
- (double)__EXT_NATIVE__webrtc_shutdown
{
    return __EXT_NATIVE__webrtc_shutdown();
}
- (double)__EXT_NATIVE__webrtc_set_log_level:(double)level
{
    return __EXT_NATIVE__webrtc_set_log_level(level);
}
- (double)__EXT_NATIVE__webrtc_peer_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__webrtc_peer_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__webrtc_peer_close:(double)peer
{
    return __EXT_NATIVE__webrtc_peer_close(peer);
}
- (double)__EXT_NATIVE__webrtc_create_offer:(double)peer
{
    return __EXT_NATIVE__webrtc_create_offer(peer);
}
- (double)__EXT_NATIVE__webrtc_set_remote_description:(double)peer arg1:(char*)type arg2:(char*)sdp
{
    return __EXT_NATIVE__webrtc_set_remote_description(peer, type, sdp);
}
- (double)__EXT_NATIVE__webrtc_add_remote_candidate:(double)peer arg1:(char*)candidate arg2:(char*)mid
{
    return __EXT_NATIVE__webrtc_add_remote_candidate(peer, candidate, mid);
}
- (double)__EXT_NATIVE__webrtc_peer_get_state:(double)peer arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__webrtc_peer_get_state(peer, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__webrtc_peer_get_gathering_state:(double)peer arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__webrtc_peer_get_gathering_state(peer, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__webrtc_peer_get_local_description:(double)peer
{
    return __EXT_NATIVE__webrtc_peer_get_local_description(peer);
}
- (double)__EXT_NATIVE__webrtc_peer_get_stats:(double)peer arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__webrtc_peer_get_stats(peer, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__webrtc_channel_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__webrtc_channel_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__webrtc_channel_close:(double)channel
{
    return __EXT_NATIVE__webrtc_channel_close(channel);
}
- (double)__EXT_NATIVE__webrtc_send:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__webrtc_send(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__webrtc_send_text:(double)channel arg1:(char*)text
{
    return __EXT_NATIVE__webrtc_send_text(channel, text);
}
- (double)__EXT_NATIVE__webrtc_channel_get_state:(double)channel arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__webrtc_channel_get_state(channel, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__webrtc_channel_get_peer:(double)channel
{
    return __EXT_NATIVE__webrtc_channel_get_peer(channel);
}
- (char*)__EXT_NATIVE__webrtc_channel_get_label:(double)channel
{
    return __EXT_NATIVE__webrtc_channel_get_label(channel);
}
- (char*)__EXT_NATIVE__webrtc_channel_get_protocol:(double)channel
{
    return __EXT_NATIVE__webrtc_channel_get_protocol(channel);
}
- (double)__EXT_NATIVE__webrtc_channel_get_id:(double)channel
{
    return __EXT_NATIVE__webrtc_channel_get_id(channel);
}
- (double)__EXT_NATIVE__webrtc_channel_is_ordered:(double)channel
{
    return __EXT_NATIVE__webrtc_channel_is_ordered(channel);
}
- (double)__EXT_NATIVE__webrtc_channel_is_reliable:(double)channel
{
    return __EXT_NATIVE__webrtc_channel_is_reliable(channel);
}
- (double)__EXT_NATIVE__webrtc_channel_get_buffered_amount:(double)channel
{
    return __EXT_NATIVE__webrtc_channel_get_buffered_amount(channel);
}
- (double)__EXT_NATIVE__webrtc_channel_set_buffered_low:(double)channel arg1:(double)bytes
{
    return __EXT_NATIVE__webrtc_channel_set_buffered_low(channel, bytes);
}
- (double)__EXT_NATIVE__webrtc_channel_get_max_message_size:(double)channel
{
    return __EXT_NATIVE__webrtc_channel_get_max_message_size(channel);
}
- (double)__EXT_NATIVE__webrtc_message_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__webrtc_message_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__webrtc_message_free:(double)message
{
    return __EXT_NATIVE__webrtc_message_free(message);
}
- (double)__EXT_NATIVE__GMWebRTC_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMWebRTC_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMWebRTC_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMWebRTC_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

