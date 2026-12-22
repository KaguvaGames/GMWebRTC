#!/bin/bash
# Regenerates the glue code after a change of the API: spec.gmidl -> Mac (extgen) -> back here, then the HTML5 fixes.
set -e
. "$(dirname "$0")/common.sh"
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
mac "cd ~/Github/$E/source && ~/tools/extgen/extgen --config config.json"
bash tools/mac/pull_generated.sh
perl tools/mac/patch_ios_min.pl
perl tools/patch_extcore_web.pl source/GMWebRTC_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml
python tools/patch_callbacks_web.py
python tools/sync_yy.py
