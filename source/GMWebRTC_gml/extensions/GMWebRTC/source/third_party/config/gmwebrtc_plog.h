// Included before every libdatachannel file (not with MSVC). plog names the function of each log line with
// __PRETTY_FUNCTION__, which with older clang holds the build machine's folders for lambdas ("lambda at /home/...").
// __func__ gives the bare name. Log.h has #pragma once, so this definition stays.
#pragma once
#ifdef __cplusplus
#include <plog/Log.h>
#undef PLOG_GET_FUNC
#define PLOG_GET_FUNC() __func__
#endif
