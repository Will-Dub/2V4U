cmake_minimum_required(VERSION 3.22)

#
# This file is generated only once,
# and is not re-generated if converter is called multiple times.
#
# User is free to modify the file as much as necessary
#

# Setup compiler settings
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Define the build type
if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE "Debug")
endif()

# Set the project name
set(CMAKE_PROJECT_NAME 2V4U_VCU)

# Enable compile command to ease indexing with e.g. clangd
set(CMAKE_EXPORT_COMPILE_COMMANDS TRUE)

# Core project settings
project(${CMAKE_PROJECT_NAME})
message("Build type: " ${CMAKE_BUILD_TYPE})

# Enable CMake support for ASM and C languages
enable_language(C ASM CXX)

# Create an executable object type
add_executable(${CMAKE_PROJECT_NAME})

# Add STM32CubeMX generated sources
add_subdirectory(cmake/stm32cubemx)

# Link directories setup
target_link_directories(${CMAKE_PROJECT_NAME} PRIVATE

    # Add user defined library search paths
)

# Add sources to executable
target_sources(${CMAKE_PROJECT_NAME} PRIVATE
)

# Add include paths
target_include_directories(${CMAKE_PROJECT_NAME} PRIVATE
)

# Add project symbols (macros)
target_compile_definitions(${CMAKE_PROJECT_NAME} PRIVATE

    # Add user defined symbols
)

# Remove wrong libob.a library dependency when using cpp files
list(REMOVE_ITEM CMAKE_C_IMPLICIT_LINK_LIBRARIES ob)

# Add linked libraries
target_link_libraries(${CMAKE_PROJECT_NAME}
    stm32cubemx

    # Add user defined libraries
)

target_link_options(${CMAKE_PROJECT_NAME} PRIVATE -u _printf_float)

target_include_directories(${CMAKE_PROJECT_NAME} PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Inc/Drivers
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Inc/Infrastructure
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Inc/Logic
    ${CMAKE_CURRENT_SOURCE_DIR}/../Shared
)

target_sources(${CMAKE_PROJECT_NAME} PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/App.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Drivers/BmsDriver.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Drivers/Buzzer.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Drivers/DebounceButton.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Drivers/ImuDriver.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Drivers/ThrottleHallSensor.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Drivers/VescCanDriver.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Infrastructure/DashTransmitter.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Infrastructure/StmLogger.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/vesc.c
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/FaultManager.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/ThrottleMapper.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/VcuStateInit.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/VcuStateStandby.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/VcuStatePrecharge.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/VcuStateDrive.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/VcuStateFault.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/VcuStateShutdown.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/VcuStateSleep.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App/Src/Logic/VcuController.cpp
)

set(SETTINGS_FILE ${CMAKE_SOURCE_DIR}/build.config.json)

if(NOT EXISTS ${SETTINGS_FILE})
    set(SETTINGS_FILE ${CMAKE_SOURCE_DIR}/build.config.exemple.json)
endif()

set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS ${SETTINGS_FILE})
file(READ ${SETTINGS_FILE} SETTINGS_JSON)

function(cfg_flag json_key define_name default_value)
    string(JSON value ERROR_VARIABLE err GET "${SETTINGS_JSON}" ${json_key})

    if(err)
        set(value ${default_value})
    elseif(value STREQUAL "ON" OR value STREQUAL "true")
        set(value 1)
    elseif(value STREQUAL "OFF" OR value STREQUAL "false")
        set(value 0)
    endif()

    target_compile_definitions(${CMAKE_PROJECT_NAME} PRIVATE ${define_name}=${value})
endfunction()

cfg_flag(debugLog CFG_DEBUG_LOG 1)
cfg_flag(logColors CFG_LOG_COLORS 1)
cfg_flag(logTimestamp CFG_LOG_TIMESTAMP 1)
cfg_flag(bmsBridge CFG_BMS_BRIDGE 0)
cfg_flag(watchdog CFG_WATCHDOG 1)

string(JSON level ERROR_VARIABLE err GET "${SETTINGS_JSON}" logLevel)

if(err)
    set(level "info")
endif()

string(TOUPPER ${level} level)
target_compile_definitions(${CMAKE_PROJECT_NAME} PRIVATE CFG_LOG_LEVEL=LEVEL_${level})

string(JSON dashFormat ERROR_VARIABLE err GET "${SETTINGS_JSON}" dashFormat)

if(err)
    set(dashFormat "packet")
endif()

string(TOUPPER ${dashFormat} dashFormat)
target_compile_definitions(${CMAKE_PROJECT_NAME} PRIVATE CFG_DASH_FORMAT=CFG_DASH_FORMAT_${dashFormat})

target_compile_options(${CMAKE_PROJECT_NAME} PRIVATE -Wundef)