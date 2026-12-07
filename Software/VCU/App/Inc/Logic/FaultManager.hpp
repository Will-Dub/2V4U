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

struct FaultConfig
{
    Shared::FaultCode code;
    FaultSeverity severity;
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

    void update(const VcuInputs& inputs, const VcuOutputs& outputs, VcuStateId stateId);
    bool hasActive(FaultSeverity severity) const;
    uint8_t getActive(Shared::FaultCode* out, uint8_t bufferSize) const;

  private:
    static constexpr FaultConfig FAULT_CONFIGS[Shared::FAULT_CODE_LENGTH] = {
        {Shared::FAULT_CODE_NONE, WARNING, 0},
        {Shared::FAULT_CODE_ESTOP, FAULT, 0},
        {Shared::FAULT_CODE_THROTTLE_INVALID, FAULT, 100},
        {Shared::FAULT_CODE_PRECHARGE_TIMEOUT, FAULT, 0},
        {Shared::FAULT_CODE_VESC_LOST, FAULT, 500},
        {Shared::FAULT_CODE_VESC_LOW_VOLTAGE, FAULT, 1000},
        {Shared::FAULT_CODE_VESC_HIGH_CURRENT, FAULT, 200},
        {Shared::FAULT_CODE_VESC_HIGH_TEMPERATURE, FAULT, 2000},
        {Shared::FAULT_CODE_BMS_LOST, WARNING, 1000},
        {Shared::FAULT_CODE_BMS_HIGH_CELL_DELTA, WARNING, 5000},
        {Shared::FAULT_CODE_BMS_HIGH_CURRENT, FAULT, 200},
        {Shared::FAULT_CODE_BMS_PROTECTION, FAULT, 0},
        {Shared::FAULT_CODE_BMS_LOW_VOLTAGE, FAULT, 2000},
        {Shared::FAULT_CODE_BMS_HIGH_TEMPERATURE, FAULT, 2000},
    };
    FaultState m_faultStates[Shared::FAULT_CODE_LENGTH] = {};
    ILogger& m_logger;
    void evaluate(Shared::FaultCode faultCode, bool condition, uint32_t currentMs);
    static bool isBmsTooHot(const App::Logic::BmsData& bms);
};

} // namespace App::Logic