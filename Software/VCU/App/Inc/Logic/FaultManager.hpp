#pragma once

#include "FaultCode.h"
#include "ILogger.hpp"
#include "VcuState.hpp"
#include "VcuStruct.hpp"

namespace App::Logic {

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

    bool hasActive(Shared::FaultSeverity severity) const;
    bool hasActiveImmediateFault() const;
    uint8_t getActive(Shared::FaultCode* out, uint8_t bufferSize) const;
    uint16_t getFaultFlags() const;
    uint16_t getFaultCount(Shared::FaultCode faultCode) const;
    void raise(Shared::FaultCode faultCode, uint32_t currentMs);

    bool tryReset();
    void clear();

  private:
    FaultState m_faultStates[Shared::FAULT_CODE_LENGTH] = {};
    ILogger& m_logger;

    void evaluate(Shared::FaultCode faultCode, bool condition, uint32_t currentMs);
    static bool isBmsTooHot(const BmsData& bms);
};

} // namespace App::Logic