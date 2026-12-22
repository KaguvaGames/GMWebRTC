{
  "$GMExtension": "",
  "%Name": "GMWebRTC",
  "androidactivityinject": null,
  "androidclassname": "GMWebRTC",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMWebRTC",
  "copyToTargets": -1,
  "description": "Peer-to-peer WebRTC data channels between native and browser games (libdatachannel / RTCPeerConnection)",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMWebRTC.ext",
      "final": "webrtc_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__webrtc_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__webrtc_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_is_supported",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_is_supported",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_is_supported",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_set_log_level",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} level\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_set_log_level",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_set_log_level",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__webrtc_peer_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_peer_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__webrtc_peer_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_peer_close",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} peer\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_peer_close",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_peer_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_create_offer",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} peer\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_create_offer",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_create_offer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_set_remote_description",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} peer\n@param {String} type\n@param {String} sdp\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_set_remote_description",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_set_remote_description",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_add_remote_candidate",
          "argCount": 3,
          "args": [
            2,
            1,
            1
          ],
          "documentation": "@param {Real} peer\n@param {String} candidate\n@param {String} mid\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_add_remote_candidate",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_add_remote_candidate",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__webrtc_peer_get_state",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} peer\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_peer_get_state",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__webrtc_peer_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__webrtc_peer_get_gathering_state",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} peer\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_peer_get_gathering_state",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__webrtc_peer_get_gathering_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_peer_get_local_description",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} peer\n@returns {String}",
          "externalName": "__EXT_NATIVE__webrtc_peer_get_local_description",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_peer_get_local_description",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__webrtc_peer_get_stats",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} peer\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_peer_get_stats",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__webrtc_peer_get_stats",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__webrtc_channel_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__webrtc_channel_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_close",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_close",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__webrtc_send",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_send",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__webrtc_send",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_send_text",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} channel\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_send_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_send_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__webrtc_channel_get_state",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_get_state",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__webrtc_channel_get_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_get_peer",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_get_peer",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_get_peer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_get_label",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {String}",
          "externalName": "__EXT_NATIVE__webrtc_channel_get_label",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_get_label",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_get_protocol",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {String}",
          "externalName": "__EXT_NATIVE__webrtc_channel_get_protocol",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_get_protocol",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_get_id",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_get_id",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_get_id",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_is_ordered",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_is_ordered",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_is_ordered",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_is_reliable",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_is_reliable",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_is_reliable",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_get_buffered_amount",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_get_buffered_amount",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_get_buffered_amount",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_set_buffered_low",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} channel\n@param {Real} bytes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_set_buffered_low",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_set_buffered_low",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_channel_get_max_message_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} channel\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_channel_get_max_message_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_channel_get_max_message_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__webrtc_message_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_message_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__webrtc_message_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "webrtc_message_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} message\n@returns {Real}",
          "externalName": "__EXT_NATIVE__webrtc_message_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "webrtc_message_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMWebRTC_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMWebRTC_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMWebRTC_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMWebRTC_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMWebRTC_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMWebRTC_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMWebRTC.js",
          "name": "GMWebRTC.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMWebRTC.dll",
          "name": "GMWebRTC.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMWebRTC.dylib",
          "name": "libGMWebRTC.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMWebRTC.so",
          "name": "libGMWebRTC.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMWebRTC.xcframework",
      "embed": 0,
      "name": "GMWebRTC.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Free with credit (see LICENSE)",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMWebRTC",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMWebRTC",
    "path": "folders/GMWebRTC.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}