#pragma once
#include "FaultManager.hpp"
#include "ILogger.hpp"
#include "VcuStateDrive.hpp"
#include "VcuStateFault.hpp"
#include "VcuStateInit.hpp"
#include "VcuStatePrecharge.hpp"
#include "VcuStateShutdown.hpp"
#include "VcuStateSleep.hpp"
#include "VcuStateStandby.hpp"
#include "VcuStruct.hpp"

namespace App::Logic {
class VcuController
{
  private:
    FaultManager& m_faultManager;
    ILogger& m_logger;
    VcuStateStandby m_stateStandby;
    VcuStatePrecharge m_statePrecharge;
    VcuStateDrive m_stateDrive;
    VcuStateFault m_stateFault;
    VcuStateShutdown m_stateShutdown;
    VcuStateInit m_stateInit;
    VcuStateSleep m_stateSleep;
    VcuState* m_currentState;
    bool m_isInReverse = false;
    bool m_isBrakeThrottleLatched = true;

    VcuState* getStateInstance(VcuStateId id);
    void transitionToState(VcuStateId nextStateId, const VcuInputs& inputs);
    void enterFault(const VcuInputs& inputs);
    void enterShutdown(const VcuInputs& inputs);
    void handleFaults(const VcuInputs& inputs);

  public:
    VcuController(ILogger& logger, FaultManager& faultManager);
    void run(const VcuInputs& inputs, VcuOutputs& outputs);
    void init(const VcuInputs& inputs);
    VcuStateId getCurrentVcuStateId() const;
    VcuStatus getStatus() const;
    bool getHasFault() const;
    bool getIsInReverse() const;
    bool getIsBrakeThrottleLatched() const;
    void raiseFault(Shared::FaultCode faultCode, uint32_t currentMs);
    void clearFaults();
};
} // namespace App::Logic