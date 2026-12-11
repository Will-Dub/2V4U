#include "FaultManager.hpp"

#include "FaultCode.h"

#include <cstdlib>

namespace App::Logic {
void FaultManager::update(const VcuInputs& inputs, VcuStateId stateId, uint32_t timeInStateMs)
{
    bool isInDrive = stateId == VcuStateId::DRIVE;
    bool isInPrecharge = stateId == VcuStateId::PRECHARGE;

    evaluate(Shared::FAULT_CODE_ESTOP, inputs.pilot.isEStopPressed, inputs.tickMs);
    evaluate(Shared::FAULT_CODE_THROTTLE_INVALID, !inputs.pilot.isThrottleValid, inputs.tickMs);
    evaluate(Shared::FAULT_CODE_PRECHARGE_TIMEOUT,
         isInPrecharge && timeInStateMs >= Calibration::PRECHARGE_TIMEOUT_MS,
         inputs.tickMs);
    evaluate(Shared::FAULT_CODE_VESC_LOST, isInDrive && !inputs.vesc.isOk, inputs.tickMs);
    evaluate(Shared::FAULT_CODE_VESC_LOW_VOLTAGE,
             isInDrive && inputs.vesc.inputVoltage < Calibration::VESC_MIN_VOLTAGE_V,
             inputs.tickMs);
    evaluate(Shared::FAULT_CODE_VESC_HIGH_CURRENT,
             isInDrive && inputs.vesc.inputCurrent > Calibration::VESC_MAX_CURRENT_A,
             inputs.tickMs);
    evaluate(Shared::FAULT_CODE_VESC_HIGH_TEMPERATURE,
             isInDrive && (inputs.vesc.mosfetTemp > Calibration::VESC_MAX_MOSFET_TEMP_C ||
                           inputs.vesc.motorTemp > Calibration::VESC_MAX_MOTOR_TEMP_C),
             inputs.tickMs);
    evaluate(Shared::FAULT_CODE_BMS_LOST, !inputs.bms.isOk, inputs.tickMs);
    evaluate(Shared::FAULT_CODE_BMS_HIGH_CELL_DELTA,
             inputs.bms.isOk &&
                 (inputs.bms.cellMaxV - inputs.bms.cellMinV) > Calibration::BMS_MAX_CELL_DELTA_V,
             inputs.tickMs);
    evaluate(Shared::FAULT_CODE_BMS_HIGH_CURRENT,
             inputs.bms.isOk && std::abs(inputs.bms.packCurrentA) > Calibration::BMS_MAX_CURRENT_A,
             inputs.tickMs);
    evaluate(Shared::FAULT_CODE_BMS_PROTECTION, inputs.bms.isOk && inputs.bms.protectionFlags != 0,
             inputs.tickMs);
    evaluate(Shared::FAULT_CODE_BMS_LOW_VOLTAGE,
             inputs.bms.isOk && inputs.bms.packVoltageV < Calibration::BMS_MIN_VOLTAGE_V,
             inputs.tickMs);
    evaluate(Shared::FAULT_CODE_BMS_HIGH_TEMPERATURE, inputs.bms.isOk && isBmsTooHot(inputs.bms),
             inputs.tickMs);

    if (m_lastFault == Shared::FAULT_CODE_NONE) {
        for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH; i++) {
            if (m_faultStates[i].isActive && FAULT_CONFIGS[i].severity == FAULT) {
                m_lastFault = FAULT_CONFIGS[i].code;
                m_lastFaultMs = inputs.tickMs;
                break;
            }
        }
    }
}

bool FaultManager::hasActive(FaultSeverity severity) const
{
    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH; i++) {
        if (FAULT_CONFIGS[i].severity < severity)
            continue;

        if (m_faultStates[i].isActive)
            return true;
    }
    return false;
}

uint8_t FaultManager::getActive(Shared::FaultCode* out, uint8_t bufferSize) const
{
    uint8_t outCount = 0;

    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH && outCount < bufferSize; i++) {
        if (m_faultStates[i].isActive) {
            out[outCount] = FAULT_CONFIGS[i].code;
            outCount++;
        }
    }

    return outCount;
}

Shared::FaultCode FaultManager::getLastFault() const
{
    return m_lastFault;
}

uint32_t FaultManager::getLastFaultMs() const
{
    return m_lastFaultMs;
}

uint16_t FaultManager::getFaultFlags() const{
    uint16_t flags = 0;
    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH; i++) {
        if (m_faultStates[i].isActive) {
            flags |= (1 << i);
        }
    }
    return flags;
}

bool FaultManager::hasActiveImmediateFault() const
{
    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH; i++) {
        if (m_faultStates[i].isActive && FAULT_CONFIGS[i].response == IMMEDIATE_SHUTDOWN && FAULT_CONFIGS[i].severity == FAULT) {
            return true;
        }
    }
    return false;
}

uint16_t FaultManager::getFaultCount(Shared::FaultCode faultCode) const
{
    if (faultCode >= Shared::FAULT_CODE_LENGTH)
        return 0;

    return m_faultStates[faultCode].count;
}

void FaultManager::evaluate(Shared::FaultCode faultCode, bool condition, uint32_t currentMs)
{
    FaultState& faultState = m_faultStates[faultCode];
    const FaultConfig& faultConfig = FAULT_CONFIGS[faultCode];

    if (!condition) {
        faultState.isPending = false;
        faultState.isActive = false;
        return;
    }

    if (!faultState.isPending) {
        faultState.isPending = true;
        faultState.startMs = currentMs;
    }

    if (!faultState.isActive && (currentMs - faultState.startMs) >= faultConfig.debounceMs) {
        faultState.isActive = true;
        faultState.count++;
    }
}

bool FaultManager::isBmsTooHot(const App::Logic::BmsData& bms)
{
    for (uint8_t i = 0; i < bms.tempCount; i++) {
        if (bms.tempC[i] > Calibration::BMS_MAX_TEMP_C)
            return true;
    }
    return false;
}

} // namespace App::Logic