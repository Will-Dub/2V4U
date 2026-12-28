#include "VcuController.hpp"

#include "Calibration.hpp"
#include "FaultCode.h"
#include "VcuStruct.hpp"

using namespace App::Logic;

VcuController::VcuController(ILogger& logger, FaultManager& faultManager)
    : m_faultManager(faultManager), m_logger(logger), m_stateStandby(this, logger),
      m_statePrecharge(this, logger), m_stateDrive(this, logger), m_stateFault(this, logger),
      m_stateShutdown(this, logger), m_stateInit(this, logger), m_stateSleep(this, logger)
{
    m_currentState = &m_stateInit;
}

void VcuController::init(const VcuInputs& inputs)
{
    m_currentState->enter(inputs);
}

VcuStateId App::Logic::VcuController::getCurrentVcuStateId() const
{
    return m_currentState->getId();
}

bool App::Logic::VcuController::getHasFault() const
{
    return m_faultManager.hasActive(Shared::SEVERITY_FAULT);
}

VcuStatus App::Logic::VcuController::getStatus() const
{
    return {getCurrentVcuStateId(), m_faultManager.getFaultFlags()};
}

bool App::Logic::VcuController::getIsInReverse() const
{
    return m_isInReverse;
}

bool App::Logic::VcuController::getIsBrakeThrottleLatched() const
{
    return m_isBrakeThrottleLatched;
}

void App::Logic::VcuController::enterFault(const VcuInputs& inputs)
{
    transitionToState(VcuStateId::FAULT, inputs);
}

void App::Logic::VcuController::enterShutdown(const VcuInputs& inputs)
{
    transitionToState(VcuStateId::SHUTDOWN, inputs);
}

VcuState* VcuController::getStateInstance(VcuStateId id)
{
    switch (id) {
        case VcuStateId::INIT:
            return &m_stateInit;
        case VcuStateId::STANDBY:
            return &m_stateStandby;
        case VcuStateId::PRECHARGE:
            return &m_statePrecharge;
        case VcuStateId::DRIVE:
            return &m_stateDrive;
        case VcuStateId::FAULT:
            return &m_stateFault;
        case VcuStateId::SAME:
            return m_currentState;
        case VcuStateId::SHUTDOWN:
            return &m_stateShutdown;
        case VcuStateId::SLEEP:
            return &m_stateSleep;
        default:
            return nullptr;
    }
}

void VcuController::transitionToState(VcuStateId nextStateId, const VcuInputs& inputs)
{
    VcuState* nextState = getStateInstance(nextStateId);

    if (nextState == nullptr)
        return;

    if (nextState != m_currentState) {
        m_currentState->exit();
        m_currentState = nextState;
        m_currentState->enter(inputs);
    }
}

void VcuController::raiseFault(Shared::FaultCode faultCode, uint32_t currentMs)
{
    m_faultManager.raise(faultCode, currentMs);
}

void VcuController::clearFaults()
{
    m_faultManager.clear();
}

void VcuController::handleFaults(const VcuInputs& inputs)
{
    const VcuStateId currentStateId = m_currentState->getId();
    m_faultManager.update(inputs, currentStateId, m_currentState->getTimeInStateMs(inputs.tickMs));

    if (!m_faultManager.hasActive(Shared::SEVERITY_FAULT) || currentStateId == VcuStateId::FAULT)
        return;

    if (m_faultManager.hasActiveImmediateFault())
        enterFault(inputs);
    else if (currentStateId != VcuStateId::SHUTDOWN)
        enterShutdown(inputs);
}

void VcuController::run(const VcuInputs& inputs, VcuOutputs& outputs)
{
    if (m_currentState->getId() != VcuStateId::SLEEP)
        handleFaults(inputs);

    // Pressing brake and throttle
    if (inputs.pilot.isBrakePressed || m_currentState->getId() != VcuStateId::DRIVE)
        m_isBrakeThrottleLatched = true;
    else if (inputs.pilot.throttleRatio < Calibration::THROTTLE_RELEASE_THRESHOLD)
        m_isBrakeThrottleLatched = false;

    // Reverse and forward change
    if (inputs.vesc.rpm == 0.0f) {
        if (inputs.pilot.isForwardDirection) {
            m_isInReverse = false;
        } else {
            m_isInReverse = true;
        }
    }

    VcuStateId nextStateId = m_currentState->update(inputs, outputs);
    transitionToState(nextStateId, inputs);
}
