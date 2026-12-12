#pragma once

#ifndef CFG_DEBUG_LOG
#define CFG_DEBUG_LOG 1
#endif

#ifndef CFG_LOG_COLORS
#define CFG_LOG_COLORS 1
#endif

#ifndef CFG_LOG_TIMESTAMP
#define CFG_LOG_TIMESTAMP 1
#endif

#ifndef CFG_BMS_BRIDGE
#define CFG_BMS_BRIDGE 0
#endif

#ifndef CFG_WATCHDOG
#define CFG_WATCHDOG 1
#endif

#ifndef CFG_LOG_LEVEL
#define CFG_LOG_LEVEL LEVEL_INFO
#endif

#define CFG_DASH_FORMAT_PACKET 0
#define CFG_DASH_FORMAT_TELEPLOT 1

#ifndef CFG_DASH_FORMAT
#define CFG_DASH_FORMAT CFG_DASH_FORMAT_PACKET
#endif