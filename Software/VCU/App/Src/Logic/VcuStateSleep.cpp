#include "VcuStateSleep.hpp"

#include "Calibration.hpp"
#include "FaultCode.h"
#include "VcuController.hpp"

#include <cstdlib>

using namespace App::Logic;

void VcuStateSleep::onEnter(const VcuInputs& inputs)
{
    m_logger.debugf("OnEnter: Sleep");
    m_context->clearFaults();
}

VcuStateId VcuStateSleep::update(const VcuInputs& inputs, VcuOutputs& outputs)
{
    return inputs.pilot.isKeyOn ? VcuStateId::STANDBY : VcuStateId::SAME;
}

VcuStateId VcuStateSleep::getId()
{
    return VcuStateId::SLEEP;
}
