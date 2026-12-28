#include "VcuStateStandby.hpp"

#include "Calibration.hpp"

using namespace App::Logic;

void VcuStateStandby::onEnter(const VcuInputs& inputs)
{
    m_logger.debugf("OnEnter: Standby");
    m_canStart = false;
    m_releasedSinceMs = inputs.tickMs;
}

VcuStateId VcuStateStandby::update(const VcuInputs& inputs, VcuOutputs& outputs)
{
    // Check to go to sleep
    if (!inputs.pilot.isKeyOn)
        return VcuStateId::SLEEP;

    if (inputs.pilot.isStartPressed) {
        if (m_canStart)
            return VcuStateId::PRECHARGE;

        m_releasedSinceMs = inputs.tickMs;
    } else if ((inputs.tickMs - m_releasedSinceMs) >= Calibration::START_CAN_START_TIME_MS) {
        m_canStart = true;
    }

    return VcuStateId::SAME;
}

VcuStateId VcuStateStandby::getId()
{
    return VcuStateId::STANDBY;
}
