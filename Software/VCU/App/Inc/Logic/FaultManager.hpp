#pragma once

#include "FaultCode.h"
#include "ILogger.hpp"
#include "VcuState.hpp"
#include "VcuStruct.hpp"

namespace App::Logic {

enum FaultSeverity : uint8_t
{
    WARNING,
    FAULT
};

enum FaultResponse : uint8_t
{
    NONE,
    SHUTDOWN,
    IMMEDIATE_SHUTDOWN
};

struct FaultConfig
{
    Shared::FaultCode code;
    FaultSeverity severity;
    FaultResponse response;
    uint16_t debounceMs;
};

struct FaultState
{
    bool isPending = false;
    bool isActive = false;
    uint32_t startMs = 0;
    uint16_t count = 0;
};

class FaultManager
{
  public:
    explicit FaultManager(ILogger& logger) : m_logger(logger) {}

    void update(const VcuInputs& inputs, VcuStateId stateId, uint32_t timeInStateMs);
    bool hasActive(FaultSeverity severity) const;
    uint8_t getActive(Shared::FaultCode* out, uint8_t bufferSize) const;
    Shared::FaultCode getLastFault() const;
    bool hasActiveImmediateFault() const;
    uint16_t getFaultFlags() const;
    uint32_t getLastFaultMs() const;
    uint16_t getFaultCount(Shared::FaultCode faultCode) const;

  private:
    static constexpr FaultConfig FAULT_CONFIGS[Shared::FAULT_CODE_LENGTH] = {
        {Shared::FAULT_CODE_NONE, WARNING, NONE, 0},
        {Shared::FAULT_CODE_ESTOP, FAULT, IMMEDIATE_SHUTDOWN, 0},
        {Shared::FAULT_CODE_THROTTLE_INVALID, FAULT, SHUTDOWN, 100},
        {Shared::FAULT_CODE_PRECHARGE_TIMEOUT, FAULT, SHUTDOWN, 0},
        {Shared::FAULT_CODE_VESC_LOST, FAULT, SHUTDOWN, 500},
        {Shared::FAULT_CODE_VESC_LOW_VOLTAGE, FAULT, SHUTDOWN, 1000},
        {Shared::FAULT_CODE_VESC_HIGH_CURRENT, FAULT, SHUTDOWN, 200},
        {Shared::FAULT_CODE_VESC_HIGH_TEMPERATURE, FAULT, SHUTDOWN, 2000},
        {Shared::FAULT_CODE_BMS_LOST, WARNING, NONE, 1000},
        {Shared::FAULT_CODE_BMS_HIGH_CELL_DELTA, WARNING, NONE, 5000},
        {Shared::FAULT_CODE_BMS_HIGH_CURRENT, FAULT, SHUTDOWN, 200},
        {Shared::FAULT_CODE_BMS_PROTECTION, FAULT, SHUTDOWN, 0},
        {Shared::FAULT_CODE_BMS_LOW_VOLTAGE, FAULT, SHUTDOWN, 2000},
        {Shared::FAULT_CODE_BMS_HIGH_TEMPERATURE, FAULT, SHUTDOWN, 2000},
    };
    FaultState m_faultStates[Shared::FAULT_CODE_LENGTH] = {};
    Shared::FaultCode m_lastFault = Shared::FAULT_CODE_NONE;
    uint32_t m_lastFaultMs = 0;
    ILogger& m_logger;
    void evaluate(Shared::FaultCode faultCode, bool condition, uint32_t currentMs);
    static bool isBmsTooHot(const App::Logic::BmsData& bms);
};

} // namespace App::Logic