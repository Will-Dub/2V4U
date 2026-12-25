#include "VcuStateShutdown.hpp"

#include "Calibration.hpp"
#include "FaultCode.h"
#include "VcuController.hpp"

#include <cstdlib>

using namespace App::Logic;

void VcuStateShutdown::onEnter(const VcuInputs& inputs)
{
    m_isOpening = false;
    m_logger.debugf("OnEnter: Shutdown");
}

VcuStateId VcuStateShutdown::update(const VcuInputs& inputs, VcuOutputs& outputs)
{
    outputs.vesc.targetAmp = 0.0f;
    outputs.power.prechargeRelay = false;

    const bool currentFlowing = inputs.vesc.isOk && std::abs(inputs.vesc.motorCurrent) >
                                                        Calibration::SHUTDOWN_CURRENT_A;
    const uint32_t timeInStateMs = VcuState::getTimeInStateMs(inputs.tickMs);

    // Wait for vesc current to drop
    if (!m_isOpening) {
        const bool timedOut = timeInStateMs >= Calibration::SHUTDOWN_TIMEOUT_MS;
        if (currentFlowing && !timedOut) {
            outputs.power.contactor = true;
            return VcuStateId::SAME;
        }

        // Vesc timed out
        if (currentFlowing) {
            outputs.power.contactor = false;
            m_context->raiseFault(Shared::FAULT_CODE_VESC_CURRENT_STUCK, inputs.tickMs);
            return VcuStateId::FAULT;
        }

        m_isOpening = true;
        m_openStartMs = inputs.tickMs;
    }

    // Open the contactor and wait for the vesc voltage drop
    outputs.power.contactor = false;
    if ((inputs.tickMs - m_openStartMs) < Calibration::SHUTDOWN_OPEN_TIME_MS)
        return VcuStateId::SAME;

    // Check if contactor timed out
    const bool vescStillPowered = inputs.bms.isOk && inputs.vesc.isOk &&
                                  inputs.vesc.inputVoltage > inputs.bms.packVoltageV * 0.5f;
    if (vescStillPowered) {
        m_context->raiseFault(Shared::FAULT_CODE_CONTACTOR_STUCK, inputs.tickMs);
        return VcuStateId::FAULT;
    }

    return m_context->getHasFault() ? VcuStateId::FAULT : VcuStateId::STANDBY;
}

VcuStateId VcuStateShutdown::getId()
{
    return VcuStateId::SHUTDOWN;
}
