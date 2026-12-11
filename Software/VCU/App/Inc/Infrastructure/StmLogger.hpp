#pragma once

#include "ILogger.hpp"
#include "main.h"
#include <stdarg.h>

#include <stdio.h>

#include "BuildConfig.h"

#if CFG_LOG_COLORS
  #define LOG_COLOR_RED    "\x1b[31m"
  #define LOG_COLOR_GREEN  "\x1b[32m"
  #define LOG_COLOR_YELLOW "\x1b[33m"
  #define LOG_COLOR_CYAN   "\x1b[36m"
  #define LOG_COLOR_RESET  "\x1b[0m"
#else
  #define LOG_COLOR_RED    ""
  #define LOG_COLOR_GREEN  ""
  #define LOG_COLOR_YELLOW ""
  #define LOG_COLOR_CYAN   ""
  #define LOG_COLOR_RESET  ""
#endif

namespace App::Infrastructure {

class StmLogger : public App::Logic::ILogger
{
  public:
    StmLogger() : m_currentLogLevel(App::Logic::LogLevel::CFG_LOG_LEVEL) {};

    void setLogLevel(App::Logic::LogLevel level) override;
    void debugf(const char* format, ...);
    void infof(const char* format, ...);
    void warnf(const char* format, ...);
    void errorf(const char* format, ...);

  private:
    App::Logic::LogLevel m_currentLogLevel = App::Logic::LogLevel::LEVEL_DEBUG;

    void logRaw(const char* message);
    void processLog(const char* color, const char* levelStr, const char* format, va_list args);
};
} // namespace App::Infrastructure