#include "VcuStateShutdown.hpp"

#include "Calibration.hpp"
#include "VcuController.hpp"

#include <cstdlib>

using namespace App::Logic;

void VcuStateShutdown::onEnter(const VcuInputs& inputs)
{
    m_enterMs = inputs.tickMs;
    m_isOpening = false;
    m_logger.debugf("OnEnter: Shutdown");
}

VcuStateId VcuStateShutdown::update(const VcuInputs& inputs, VcuOutputs& outputs)
{
    outputs.vesc.targetAmp = 0.0f;
    outputs.power.prechargeRelay = false;

    const bool currentFlowing = inputs.vesc.isOk && std::abs(inputs.vesc.motorCurrent) >
                                                        Calibration::SHUTDOWN_CURRENT_A;
    const bool timedOut = (inputs.tickMs - m_enterMs) >= Calibration::SHUTDOWN_TIMEOUT_MS;

    if (currentFlowing && !timedOut) {
        outputs.power.contactor = true;
        return VcuStateId::SAME;
    }

    outputs.power.contactor = false;

    if (!m_isOpening) {
        m_isOpening = true;
        m_openStartMs = inputs.tickMs;
    }
    if ((inputs.tickMs - m_openStartMs) < Calibration::SHUTDOWN_OPEN_TIME_MS) {
        return VcuStateId::SAME;
    }

    return (m_context->getHasFault()) ? VcuStateId::FAULT : VcuStateId::STANDBY;
}

VcuStateId VcuStateShutdown::getId()
{
    return VcuStateId::SHUTDOWN;
}
