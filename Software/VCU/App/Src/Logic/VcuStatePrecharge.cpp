#include "VcuStatePrecharge.hpp"

#include "Calibration.hpp"
#include "VcuController.hpp"

using namespace App::Logic;

void VcuStatePrecharge::onEnter(const VcuInputs& inputs)
{
    m_logger.debugf("OnEnter: Precharge");
    m_prechargeStartTimeMs = inputs.tickMs;
}

VcuStateId VcuStatePrecharge::update(const VcuInputs& inputs, VcuOutputs& outputs)
{
    outputs.power.prechargeRelay = true;
    outputs.power.contactor = false;

    if (inputs.vesc.inputVoltage > (inputs.bms.packVoltageV * Calibration::PRECHARGE_DONE_RATIO)) {
        return VcuStateId::DRIVE;
    }

    return VcuStateId::SAME;
}

VcuStateId VcuStatePrecharge::getId()
{
    return VcuStateId::PRECHARGE;
}
