// Mbed TLS mutex type for MBEDTLS_THREADING_ALT (Windows only, see gmwebrtc_mbedtls_config.h). The functions are
// installed by GMWebRTC (mbedtls_threading_set_alt) before libdatachannel starts.
#pragma once

typedef struct mbedtls_threading_mutex_t
{
    void* lock;      // SRWLOCK (one pointer), kept opaque so this header needs no <windows.h>
    char is_valid;
} mbedtls_threading_mutex_t;
