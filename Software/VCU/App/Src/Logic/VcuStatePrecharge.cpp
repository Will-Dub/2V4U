#include "VcuStatePrecharge.hpp"

#include "Calibration.hpp"
#include "FaultCode.h"
#include "VcuController.hpp"

using namespace App::Logic;

void VcuStatePrecharge::onEnter(const VcuInputs& inputs)
{
    m_logger.debugf("OnEnter: Precharge");
    m_prechargeStartTimeMs = inputs.tickMs;
}

VcuStateId VcuStatePrecharge::update(const VcuInputs& inputs, VcuOutputs& outputs)
{
    if (!inputs.pilot.isKeyOn)
        return VcuStateId::SHUTDOWN;

    outputs.power.prechargeRelay = true;
    outputs.power.contactor = false;

    const uint32_t timeInStateMs = VcuState::getTimeInStateMs(inputs.tickMs);

    const bool readingsValid = inputs.bms.isOk && inputs.vesc.isOk;
    const bool isCharged = readingsValid &&
                           inputs.vesc.inputVoltage >
                               inputs.bms.packVoltageV * Calibration::PRECHARGE_DONE_RATIO;

    if (isCharged)
        return VcuStateId::DRIVE;

    if (timeInStateMs >= Calibration::PRECHARGE_TIMEOUT_MS) {
        outputs.power.prechargeRelay = false;
        m_context->raiseFault(Shared::FAULT_CODE_PRECHARGE_TIMEOUT, inputs.tickMs);
        return VcuStateId::FAULT;
    }

    return VcuStateId::SAME;
}

VcuStateId VcuStatePrecharge::getId()
{
    return VcuStateId::PRECHARGE;
}
