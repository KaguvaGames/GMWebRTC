#!/bin/bash
# Copies the repo (with extgen's generated CMake files, without build outputs) to a Windows PC, into <GMW_PC_DIR>\GMWebRTC.
# It prints how many files arrived.
# GMW_PC: the ssh host of the PC (default "windowspc"); GMW_PC_DIR: the folder there (default C:\gmx). Run tools/mac/pull_generated.sh first after an extgen run.
set -e
cd "$(dirname "$0")/../../.."
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude=.git --exclude=docs/pictures GMWebRTC \
  | ssh -o BatchMode=yes "${GMW_PC:-windowspc}" "(if not exist ${GMW_PC_DIR:-C:\gmx} mkdir ${GMW_PC_DIR:-C:\gmx}) & cd /d ${GMW_PC_DIR:-C:\gmx} && tar xvf - 2>&1 | find /c \"x \""
