#!/bin/bash
# Copies the repo's sources (no build outputs) from this computer to the Mac (~/Github/GMWebRTC).
set -e
. "$(dirname "$0")/common.sh"
cd "$(dirname "$0")/../../.."
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude=code_gen --exclude='CMakePresets.json' --exclude=cmake --exclude=.git --exclude=docs/pictures GMWebRTC \
  | mac 'mkdir -p ~/Github && cd ~/Github && tar xf -'
