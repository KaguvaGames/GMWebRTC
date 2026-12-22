cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: WebRTC data channels for the native platforms (VERSION.txt names every download and its checksum).
#
#  - libdatachannel 0.25.0 (MPL-2.0): peer connections, DTLS, SCTP data channels. Built without media (no SRTP, no
#    codecs) and without its WebSocket client: GMWebRTC only needs data channels, and signalling is the game's own.
#  - libjuice (MPL-2.0): ICE, STUN and TURN.            usrsctp (BSD-3-Clause): SCTP over DTLS.
#  - Mbed TLS 3.6.8 LTS (Apache-2.0): DTLS 1.2 and the certificates. plog (MIT): libdatachannel's log, header only.
#  - The files are unmodified; our settings are compile definitions here and config/gmwebrtc_mbedtls_config.h.
#  - Every library is an OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET). On iOS a static
#    library never takes in the static libraries it links, so this is the only way they end in the xcframework.
#  - config/gmwebrtc_names.h gives every global C name of libjuice, usrsctp and Mbed TLS a prefix (gmwrtc_): on iOS all
#    extensions end in one program, and another extension may bring its own copy of Mbed TLS (made by tools/mac/make_names.sh).
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)

set(GMW_TP "${CMAKE_CURRENT_LIST_DIR}")
if(NOT EXT_MAIN_TARGET)
  message(FATAL_ERROR "[third_party] EXT_MAIN_TARGET is not set (include this folder from the generated CMakeLists.txt)")
endif()
foreach(_f libdatachannel/src/peerconnection.cpp libjuice/src/agent.c usrsctp/usrsctplib/user_socket.c mbedtls/library/ssl_tls.c plog/include/plog/Log.h)
  if(NOT EXISTS "${GMW_TP}/${_f}")
    message(FATAL_ERROR "[third_party] missing ${GMW_TP}/${_f}: the vendored sources are incomplete (see VERSION.txt)")
  endif()
endforeach()

set(GMW_NAMES "${GMW_TP}/config/gmwebrtc_names.h")
set(GMW_IS_IOS OFF)
if(EXTGEN_IS_APPLE_MOBILE OR CMAKE_OSX_SYSROOT MATCHES "iphone|appletv")
  set(GMW_IS_IOS ON)
endif()

# iOS: one program holds every extension of a game, so our copies of the C libraries get their own names
# (config/gmwebrtc_names.h, made by tools/mac/make_names.sh). GMWebRTC's own files call them, so they get it too
if(GMW_IS_IOS AND EXISTS "${GMW_NAMES}")
  target_compile_options(${EXT_MAIN_TARGET} PRIVATE "SHELL:-include ${GMW_NAMES}")
endif()

# No build machine's folders in the built files (__FILE__, lambda names, debug info): the extension's source folder
# and the build folder get short names
get_filename_component(GMW_SRC_ROOT "${GMW_TP}" DIRECTORY)
function(gmw_no_paths lib)
  if(MSVC)
    # no separator at the end: a "\" before the closing quote would swallow the quote
    file(TO_NATIVE_PATH "${GMW_SRC_ROOT}" _s)
    file(TO_NATIVE_PATH "${CMAKE_BINARY_DIR}" _b)
    target_compile_options(${lib} PRIVATE "/d1trimfile:${_s}" "/d1trimfile:${_b}")
  else()
    target_compile_options(${lib} PRIVATE "-ffile-prefix-map=${GMW_SRC_ROOT}=gmwebrtc" "-ffile-prefix-map=${CMAKE_BINARY_DIR}=build")
  endif()
endfunction()
gmw_no_paths(${EXT_MAIN_TARGET})
if(MSVC)
  target_link_options(${EXT_MAIN_TARGET} PRIVATE "/PDBALTPATH:%_PDB%")
endif()

# gmw_wrap(<out list> <prefix> <c|cpp> <files>): one file <prefix>_<name>.<ext> per source that only includes it.
# The target needs GMW_TP among its include folders
function(gmw_wrap out prefix ext)
  set(_list "")
  foreach(_f ${ARGN})
    get_filename_component(_n "${_f}" NAME_WE)
    set(_w "${CMAKE_CURRENT_BINARY_DIR}/wrapped/${prefix}_${_n}.${ext}")
    file(RELATIVE_PATH _r "${GMW_TP}" "${_f}") # relative to GMW_TP, so that __FILE__ is trimmed like the others
    file(CONFIGURE OUTPUT "${_w}" CONTENT "#include \"${_r}\"\n" @ONLY)
    list(APPEND _list "${_w}")
  endforeach()
  set(${out} ${_list} PARENT_SCOPE)
endfunction()

function(gmw_third_party_flags lib)
  set_target_properties(${lib} PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden CXX_VISIBILITY_PRESET hidden
                                          VISIBILITY_INLINES_HIDDEN ON)
  if(MSVC)
    target_compile_definitions(${lib} PRIVATE _CRT_SECURE_NO_WARNINGS WIN32_LEAN_AND_MEAN NOMINMAX)
    target_compile_options(${lib} PRIVATE /W0 /wd4996 /utf-8)
  else()
    target_compile_options(${lib} PRIVATE -w)
  endif()
  gmw_no_paths(${lib})
  if(GMW_IS_IOS AND EXISTS "${GMW_NAMES}")
    target_compile_options(${lib} PRIVATE "SHELL:-include ${GMW_NAMES}")
  endif()
  target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:${lib}>)
endfunction()

# ---------------------------------------------------------------- Mbed TLS
set(GMW_MBEDTLS_DEF "MBEDTLS_USER_CONFIG_FILE=\"gmwebrtc_mbedtls_config.h\"")
file(GLOB _MBEDTLS_SRC CONFIGURE_DEPENDS "${GMW_TP}/mbedtls/library/*.c")
add_library(tp_mbedtls OBJECT ${_MBEDTLS_SRC})
set_target_properties(tp_mbedtls PROPERTIES C_STANDARD 99)
target_include_directories(tp_mbedtls PRIVATE "${GMW_TP}/mbedtls/include" "${GMW_TP}/mbedtls/library" "${GMW_TP}/config")
target_compile_definitions(tp_mbedtls PRIVATE ${GMW_MBEDTLS_DEF})
gmw_third_party_flags(tp_mbedtls)

# ---------------------------------------------------------------- libjuice
file(GLOB _JUICE_SRC CONFIGURE_DEPENDS "${GMW_TP}/libjuice/src/*.c")
gmw_wrap(_JUICE_WRAPPED juice c ${_JUICE_SRC}) # names of their own (see libdatachannel below)
add_library(tp_juice OBJECT ${_JUICE_WRAPPED})
set_target_properties(tp_juice PROPERTIES C_STANDARD 11)
target_include_directories(tp_juice PRIVATE "${GMW_TP}/libjuice/include" "${GMW_TP}/libjuice/include/juice")
target_include_directories(tp_juice AFTER PRIVATE "${GMW_TP}") # for the wrappers
target_compile_definitions(tp_juice PRIVATE JUICE_STATIC JUICE_EXPORTS USE_NETTLE=0 NO_SERVER RELEASE=1)
gmw_third_party_flags(tp_juice)

# ---------------------------------------------------------------- usrsctp (what its own CMake would find on each system)
file(GLOB _SCTP_SRC CONFIGURE_DEPENDS "${GMW_TP}/usrsctp/usrsctplib/*.c" "${GMW_TP}/usrsctp/usrsctplib/netinet/*.c"
                                      "${GMW_TP}/usrsctp/usrsctplib/netinet6/*.c")
add_library(tp_usrsctp OBJECT ${_SCTP_SRC})
set_target_properties(tp_usrsctp PROPERTIES C_STANDARD 99)
target_include_directories(tp_usrsctp PRIVATE "${GMW_TP}/usrsctp/usrsctplib")
target_compile_definitions(tp_usrsctp PRIVATE __Userspace__ SCTP_SIMPLE_ALLOCATOR SCTP_PROCESS_LEVEL_LOCKS)
if(WIN32)
  target_compile_definitions(tp_usrsctp PRIVATE _LIB)
else()
  target_compile_definitions(tp_usrsctp PRIVATE HAVE_SYS_QUEUE_H HAVE_NETINET_IP_ICMP_H HAVE_STDATOMIC_H)
endif()
if(APPLE)
  target_compile_definitions(tp_usrsctp PRIVATE HAVE_SA_LEN HAVE_SIN_LEN HAVE_SIN6_LEN HAVE_SCONN_LEN HAVE_NET_ROUTE_H __APPLE_USE_RFC_2292)
elseif(UNIX)  # Linux and Android
  target_compile_definitions(tp_usrsctp PRIVATE _GNU_SOURCE HAVE_LINUX_IF_ADDR_H HAVE_LINUX_RTNETLINK_H HAVE_NET_ROUTE_H)
endif()
gmw_third_party_flags(tp_usrsctp)

# ---------------------------------------------------------------- libdatachannel
# libdatachannel's src/ and src/impl/ have files of the same name (peerconnection.cpp...), and libjuice and Mbed TLS both
# have a base64.c. A static library (iOS) keeps only one object of each name, so the files of src/ are compiled through
# wrappers with names of their own
file(GLOB _RTC_API CONFIGURE_DEPENDS "${GMW_TP}/libdatachannel/src/*.cpp")
file(GLOB _RTC_IMPL CONFIGURE_DEPENDS "${GMW_TP}/libdatachannel/src/impl/*.cpp")
gmw_wrap(_RTC_WRAPPED rtc_api cpp ${_RTC_API})
add_library(tp_datachannel OBJECT ${_RTC_IMPL} ${_RTC_WRAPPED})
set_target_properties(tp_datachannel PROPERTIES CXX_STANDARD 17 CXX_STANDARD_REQUIRED ON)
target_include_directories(tp_datachannel PRIVATE
  "${GMW_TP}/libdatachannel/include" "${GMW_TP}/libdatachannel/include/rtc" "${GMW_TP}/libdatachannel/src"
  "${GMW_TP}/libjuice/include" "${GMW_TP}/usrsctp/usrsctplib" "${GMW_TP}/plog/include" "${GMW_TP}/mbedtls/include" "${GMW_TP}/config")
target_include_directories(tp_datachannel AFTER PRIVATE "${GMW_TP}") # for the wrappers
if(NOT MSVC)
  target_compile_options(tp_datachannel PRIVATE "SHELL:-include ${GMW_TP}/config/gmwebrtc_plog.h")  # SHELL: CMake drops a repeated -include otherwise
endif()
target_compile_definitions(tp_datachannel PRIVATE
  RTC_STATIC RTC_EXPORTS RTC_ENABLE_MEDIA=0 RTC_ENABLE_WEBSOCKET=0 USE_GNUTLS=0 USE_MBEDTLS=1 USE_NICE=0 RTC_SYSTEM_JUICE=0
  JUICE_STATIC ${GMW_MBEDTLS_DEF})
if(MSVC)
  target_compile_options(tp_datachannel PRIVATE /bigobj)
endif()
gmw_third_party_flags(tp_datachannel)

# ---------------------------------------------------------------- what our own sources see
target_include_directories(ext_third_party SYSTEM INTERFACE "${GMW_TP}/libdatachannel/include" "${GMW_TP}/plog/include"
                                                           "${GMW_TP}/mbedtls/include" "${GMW_TP}/config")
target_compile_definitions(ext_third_party INTERFACE RTC_STATIC RTC_ENABLE_MEDIA=0 RTC_ENABLE_WEBSOCKET=0 ${GMW_MBEDTLS_DEF})

if(WIN32)
  target_link_libraries(ext_third_party INTERFACE ws2_32 iphlpapi bcrypt crypt32)
elseif(APPLE)
  target_link_libraries(ext_third_party INTERFACE "-framework Security" "-framework CoreFoundation")
elseif(ANDROID)
  target_link_libraries(ext_third_party INTERFACE log)
elseif(UNIX)
  find_package(Threads REQUIRED)
  target_link_libraries(ext_third_party INTERFACE Threads::Threads)
endif()

set(EXT_TP_RUNTIME_DLLS "" PARENT_SCOPE)
