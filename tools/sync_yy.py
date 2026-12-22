"""Run after every extgen run (tools/mac/extgen.sh does): puts back into GMWebRTC.yy what extgen's output lacks.

- GMWebRTC.js as the HTML5 proxy file of GMWebRTC.ext (extgen has no web target): browsers run the same functions.
- copyToTargets -1 on the extension and its file: without HTML5 in it, a web build compiles every call to a stub.
- The function that closes everything at game end."""
import pathlib, re

ROOT = pathlib.Path(__file__).resolve().parents[1]
path = ROOT / 'source/GMWebRTC_gml/extensions/GMWebRTC/GMWebRTC.yy'
text = path.read_text(encoding='utf-8')
if '"GMWebRTC.js"' not in text:
    entry = '''
        {
          "$GMProxyFile": "",
          "%Name": "GMWebRTC.js",
          "name": "GMWebRTC.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },'''
    assert '"ProxyFiles": [' in text, 'no ProxyFiles in GMWebRTC.yy'
    text = text.replace('"ProxyFiles": [', '"ProxyFiles": [' + entry, 1)
    print('GMWebRTC.js added to GMWebRTC.yy')
text = re.sub(r'"copyToTargets": -?\d+', '"copyToTargets": -1', text)
text = text.replace('"final": ""', '"final": "webrtc_shutdown"')
path.write_text(text, encoding='utf-8', newline='\n')
