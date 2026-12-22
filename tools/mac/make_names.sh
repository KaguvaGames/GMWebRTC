#!/bin/bash
# From the laptop, after a macOS build on the Mac (tools/mac/wr_run_mac.sh): writes third_party/config/gmwebrtc_names.h,
# which gives every global C name of Mbed TLS, libjuice, usrsctp and libdatachannel's C API the prefix gmwrtc_.
# On iOS all extensions of a game end in one program: another one may hold its own copy of these libraries (GMMQTT has
# Mbed TLS 3.6.8 too). Run it again after updating a library.
set -e
. "$(dirname "$0")/common.sh"
cd "$(dirname "$0")/../.."
OUT=source/GMWebRTC_gml/extensions/GMWebRTC/source/third_party/config/gmwebrtc_names.h
mac "cd ~/Github/$E/source/out/build/macos-release && find . -path '*tp_*' -name '*.o' | xargs nm -gjU 2>/dev/null | grep '^_' | grep -v '^__' | sed 's/^_//' | sort -u" > /tmp/gmw_names.txt
N=$(wc -l < /tmp/gmw_names.txt)
[ "$N" -gt 1000 ] || { echo "only $N names: is there a macOS build?"; exit 1; }
{
  echo '// Made by tools/mac/make_names.sh: every global C name of the libraries in third_party gets the prefix gmwrtc_, so'
  echo '// that another extension with its own copy of them cannot clash with ours in one program (iOS). Included before'
  echo '// every file of the libraries and of GMWebRTC (third_party/CMakeLists.txt).'
  echo '#pragma once'
  sed 's/.*/#define & gmwrtc_&/' /tmp/gmw_names.txt
} > "$OUT"
rm /tmp/gmw_names.txt
wc -l "$OUT"
