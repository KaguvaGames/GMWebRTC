#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac / iOS binaries) back into this repo. Run it after every extgen
# run, before the next sync: those send this repo's GMWebRTC.yy, which must be the one extgen patched.
set -e
. "$(dirname "$0")/common.sh"
cd "$(dirname "$0")/../../.."
mac "cd ~/Github && tar cf - GMWebRTC/docs/extgen_docs.js GMWebRTC/source/GMWebRTC_gml/scripts/GMWebRTC_API GMWebRTC/source/GMWebRTC_gml/scripts/ExtensionCore_api \
  $E/GMWebRTC.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json \$(cd ~/Github && ls -d $E/source/src/CMakeLists.txt $E/source/src/native $E/source/src/ios 2>/dev/null) \
  \$(cd ~/Github && ls -d $E/libGMWebRTC.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
