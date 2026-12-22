// GMWebRTC's changes to Mbed TLS's default configuration (mbedtls/mbedtls_config.h), read through
// MBEDTLS_USER_CONFIG_FILE by Mbed TLS, libdatachannel and GMWebRTC's own sources.
#pragma once

// libdatachannel runs every peer connection on its own threads, and PSA crypto has global state: it requires this.
#define MBEDTLS_THREADING_C
#if defined(_WIN32)
    // Windows has no pthreads: GMWebRTC installs SRW-lock mutexes with mbedtls_threading_set_alt (threading_alt.h)
    #define MBEDTLS_THREADING_ALT
#else
    #define MBEDTLS_THREADING_PTHREAD
#endif

// WebRTC needs DTLS 1.2 (on in the defaults) and the DTLS-SRTP extension (libdatachannel offers its profiles
// even for data channels)
#define MBEDTLS_SSL_DTLS_SRTP

// Not used here, and smaller without them:
#undef MBEDTLS_SSL_CACHE_C
#undef MBEDTLS_SSL_TICKET_C
#undef MBEDTLS_NET_C
#undef MBEDTLS_PSA_ITS_FILE_C
#undef MBEDTLS_PSA_CRYPTO_STORAGE_C
#undef MBEDTLS_DEBUG_C
#undef MBEDTLS_TIMING_C
