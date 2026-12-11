#pragma once
#include "stdint.h"

namespace Shared
{
    enum FaultCode : uint8_t
    {
        FAULT_CODE_NONE = 0,
        FAULT_CODE_ESTOP,
        FAULT_CODE_THROTTLE_INVALID,
        FAULT_CODE_PRECHARGE_TIMEOUT,
        FAULT_CODE_VESC_LOST,
        FAULT_CODE_VESC_LOW_VOLTAGE,
        FAULT_CODE_VESC_HIGH_CURRENT,
        FAULT_CODE_VESC_HIGH_TEMPERATURE,
        FAULT_CODE_BMS_LOST,
        FAULT_CODE_BMS_HIGH_CELL_DELTA,
        FAULT_CODE_BMS_HIGH_CURRENT,
        FAULT_CODE_BMS_PROTECTION,
        FAULT_CODE_BMS_LOW_VOLTAGE,
        FAULT_CODE_BMS_HIGH_TEMPERATURE,
        FAULT_CODE_LENGTH,
    };

    enum FaultSeverity : uint8_t
    {
        SEVERITY_WARNING,
        SEVERITY_FAULT
    };

    enum FaultResponse : uint8_t
    {
        RESPONSE_NONE,
        RESPONSE_SHUTDOWN,
        RESPONSE_IMMEDIATE_SHUTDOWN
    };

    struct FaultInfo
    {
        FaultCode code;
        const char *name;
        FaultSeverity severity;
        FaultResponse response;
        uint16_t debounceMs;
        bool isLatched;
    };

    inline constexpr FaultInfo FAULT_TABLE[FAULT_CODE_LENGTH] = {
        {FAULT_CODE_NONE, "NONE", SEVERITY_WARNING, RESPONSE_NONE, 0, false},
        {FAULT_CODE_ESTOP, "ESTOP", SEVERITY_FAULT, RESPONSE_IMMEDIATE_SHUTDOWN, 0, true},
        {FAULT_CODE_THROTTLE_INVALID, "THROTTLE INVALID", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 100, true},
        {FAULT_CODE_PRECHARGE_TIMEOUT, "PRECHARGE TIMEOUT", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 0, true},
        {FAULT_CODE_VESC_LOST, "VESC LOST", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 500, true},
        {FAULT_CODE_VESC_LOW_VOLTAGE, "VESC LOW VOLTAGE", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 1000, true},
        {FAULT_CODE_VESC_HIGH_CURRENT, "VESC HIGH CURRENT", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 200, true},
        {FAULT_CODE_VESC_HIGH_TEMPERATURE, "VESC HIGH TEMP", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 2000, true},
        {FAULT_CODE_BMS_LOST, "BMS LOST", SEVERITY_WARNING, RESPONSE_NONE, 1000, false},
        {FAULT_CODE_BMS_HIGH_CELL_DELTA, "BMS CELL DELTA", SEVERITY_WARNING, RESPONSE_NONE, 5000, false},
        {FAULT_CODE_BMS_HIGH_CURRENT, "BMS HIGH CURRENT", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 200, true},
        {FAULT_CODE_BMS_PROTECTION, "BMS PROTECTION", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 0, true},
        {FAULT_CODE_BMS_LOW_VOLTAGE, "BMS LOW VOLTAGE", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 2000, true},
        {FAULT_CODE_BMS_HIGH_TEMPERATURE, "BMS HIGH TEMP", SEVERITY_FAULT, RESPONSE_SHUTDOWN, 2000, true},
    };

    constexpr bool isFaultTableOrdered()
    {
        for (uint8_t i = 0; i < FAULT_CODE_LENGTH; i++)
        {
            if (FAULT_TABLE[i].code != i)
                return false;
        }
        return true;
    }
    static_assert(isFaultTableOrdered(), "FAULT_TABLE rows must match the FaultCode enum order");
}
