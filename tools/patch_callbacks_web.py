"""Run after every extgen run (tools/mac/extgen.sh does): callbacks on HTML5.

GMWebRTC_API.gml gives ExtensionCore the extension function __GMWebRTC_invocation_handler as a value, which is undefined in a browser,
and strings that JavaScript wrote read as "" because GameMaker's used size of the buffer never moved.

A wrapper queued a buffer and then looked at the next argument. When that was wrong and the game caught the error, the buffer stayed in
the queue, and every later call used the wrong one, or memory that was freed. Now the buffers are queued when all arguments are good."""
import pathlib
import re

p = pathlib.Path(__file__).resolve().parents[1] / 'source/GMWebRTC_gml/scripts/GMWebRTC_API/GMWebRTC_API.gml'
t = p.read_text(encoding='utf-8')
old = 'new __GMNativeFunctionDispatcher(__GMWebRTC_invocation_handler, __GMWebRTC_get_decoders());'
new = '''new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMWebRTC_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMWebRTC_get_decoders());'''
if old in t:
    p.write_text(t.replace(old, new), encoding='utf-8', newline='\n')
    print('patched: GMWebRTC_API.gml')
elif 'patch_callbacks_web' not in t:
    raise SystemExit('extgen changed the code this patches')

t = p.read_text(encoding='utf-8')
parts, moved = re.split(r'(?m)^(?=function )', t), 0
for i, f in enumerate(parts):
    queue = re.findall(r'(?m)^    __GMWebRTC_queue_buffer\(.*\);\n', f)
    if not queue:
        continue
    f = re.sub(r'(?m)^    __GMWebRTC_queue_buffer\(.*\);\n', '', f)
    f, k = re.subn(r'(?m)^(?=    (?:var __return_value__ = )?__\w+\(buffer_get_address\(__args_buffer__\))', lambda m: ''.join(queue), f, count=1)
    if k != 1:
        raise SystemExit('extgen changed how it calls: ' + f[:60])
    parts[i], moved = f, moved + len(queue)
p.write_text(''.join(parts), encoding='utf-8', newline='\n')
print(moved, 'buffers queued last')

# A returned struct: JavaScript writes into the return buffer behind the runner's back, so its used size stays 1 and
# buffer_read(buffer_string) gives "" there without moving on. In a browser the whole buffer counts as used.
core = pathlib.Path(__file__).resolve().parents[1] / 'source/GMWebRTC_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml'
text = core.read_text(encoding='utf-8')
if 'the whole buffer counts' not in text:
    old = '\tbuffer_poke(__internal_ret, 0, buffer_u8, EXT_CORE_GM_TYPE_UNDEFINED);\n\treturn __internal_ret;'
    assert text.count(old) == 1, 'patch_callbacks_web: __ext_core_get_ret_buffer has changed'
    text = text.replace(old, '\tbuffer_poke(__internal_ret, 0, buffer_u8, EXT_CORE_GM_TYPE_UNDEFINED);\n'
                             '\tif (os_browser != browser_not_a_browser) buffer_set_used_size(__internal_ret, buffer_get_size(__internal_ret)); // the whole buffer counts: tools/patch_callbacks_web.py\n'
                             '\treturn __internal_ret;')
    core.write_text(text, encoding='utf-8', newline='\n')
    print('ExtensionCore_api: return buffer in browsers')
