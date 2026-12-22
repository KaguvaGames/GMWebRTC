# Shared by the Mac scripts. GMW_MAC: the ssh host of the Mac (default "macmini"); GMW_SSH: extra ssh options.
MAC_HOST="${GMW_MAC:-macmini}"
mac() { ssh -o BatchMode=yes $GMW_SSH "$MAC_HOST" "$@"; }
E=GMWebRTC/source/GMWebRTC_gml/extensions/GMWebRTC
