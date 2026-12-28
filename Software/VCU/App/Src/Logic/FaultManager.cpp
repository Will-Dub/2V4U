#include "FaultManager.hpp"

#include <cmath>

namespace App::Logic {

void FaultManager::update(const VcuInputs& inputs, VcuStateId stateId, uint32_t timeInStateMs)
{
    const uint32_t now = inputs.tickMs;
    const bool isInDrive = stateId == VcuStateId::DRIVE;
    const bool isBmsOk = inputs.bms.isOk;

    // Vehicle
    evaluate(Shared::FAULT_CODE_ESTOP, inputs.pilot.isEStopPressed, now);
    evaluate(Shared::FAULT_CODE_THROTTLE_INVALID, !inputs.pilot.isThrottleValid, now);

    // VESC
    evaluate(Shared::FAULT_CODE_VESC_LOST, isInDrive && !inputs.vesc.isOk, now);
    evaluate(Shared::FAULT_CODE_VESC_LOW_VOLTAGE,
             isInDrive && inputs.vesc.inputVoltage < Calibration::VESC_MIN_VOLTAGE_V, now);
    evaluate(Shared::FAULT_CODE_VESC_HIGH_CURRENT,
             isInDrive && inputs.vesc.inputCurrent > Calibration::VESC_MAX_CURRENT_A, now);
    evaluate(Shared::FAULT_CODE_VESC_HIGH_TEMPERATURE,
             isInDrive && (inputs.vesc.mosfetTemp > Calibration::VESC_MAX_MOSFET_TEMP_C ||
                           inputs.vesc.motorTemp > Calibration::VESC_MAX_MOTOR_TEMP_C),
             now);

    // BMS
    evaluate(Shared::FAULT_CODE_BMS_LOST, !isBmsOk, now);
    evaluate(Shared::FAULT_CODE_BMS_HIGH_CELL_DELTA,
             isBmsOk &&
                 (inputs.bms.cellMaxV - inputs.bms.cellMinV) > Calibration::BMS_MAX_CELL_DELTA_V,
             now);
    evaluate(Shared::FAULT_CODE_BMS_HIGH_CURRENT,
             isBmsOk && std::abs(inputs.bms.packCurrentA) > Calibration::BMS_MAX_CURRENT_A, now);
    evaluate(Shared::FAULT_CODE_BMS_PROTECTION, isBmsOk && inputs.bms.protectionFlags != 0, now);
    evaluate(Shared::FAULT_CODE_BMS_LOW_VOLTAGE,
             isBmsOk && inputs.bms.packVoltageV < Calibration::BMS_MIN_VOLTAGE_V, now);
    evaluate(Shared::FAULT_CODE_BMS_HIGH_TEMPERATURE, isBmsOk && isBmsTooHot(inputs.bms), now);
}

void FaultManager::raise(Shared::FaultCode faultCode, uint32_t currentMs)
{
    evaluate(faultCode, true, currentMs);
}

bool FaultManager::hasActive(Shared::FaultSeverity severity) const
{
    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH; i++) {
        if (m_faultStates[i].isActive && Shared::FAULT_TABLE[i].severity >= severity)
            return true;
    }
    return false;
}

bool FaultManager::hasActiveImmediateFault() const
{
    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH; i++) {
        const Shared::FaultInfo& info = Shared::FAULT_TABLE[i];
        if (m_faultStates[i].isActive && info.severity == Shared::SEVERITY_FAULT &&
            info.response == Shared::RESPONSE_IMMEDIATE_SHUTDOWN)
            return true;
    }
    return false;
}

uint8_t FaultManager::getActive(Shared::FaultCode* out, uint8_t bufferSize) const
{
    uint8_t count = 0;

    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH && count < bufferSize; i++) {
        if (m_faultStates[i].isActive)
            out[count++] = Shared::FAULT_TABLE[i].code;
    }
    return count;
}

uint16_t FaultManager::getFaultFlags() const
{
    uint16_t flags = 0;

    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH; i++) {
        if (m_faultStates[i].isActive)
            flags |= static_cast<uint16_t>(1u << i);
    }
    return flags;
}

uint16_t FaultManager::getFaultCount(Shared::FaultCode faultCode) const
{
    if (faultCode >= Shared::FAULT_CODE_LENGTH)
        return 0;

    return m_faultStates[faultCode].count;
}

bool FaultManager::tryReset()
{
    // Refuse while cause still on
    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH; i++) {
        if (Shared::FAULT_TABLE[i].isLatched && m_faultStates[i].isActive &&
            m_faultStates[i].isPending)
            return false;
    }

    for (uint8_t i = 1; i < Shared::FAULT_CODE_LENGTH; i++) {
        if (Shared::FAULT_TABLE[i].isLatched)
            m_faultStates[i].isActive = false;
    }
    return true;
}

void FaultManager::clear()
{
    for (FaultState& state : m_faultStates) {
        state.isActive = false;
        state.isPending = false;
    }
}

void FaultManager::evaluate(Shared::FaultCode faultCode, bool condition, uint32_t currentMs)
{
    FaultState& state = m_faultStates[faultCode];
    const Shared::FaultInfo& info = Shared::FAULT_TABLE[faultCode];

    if (!condition) {
        state.isPending = false;
        if (!info.isLatched)
            state.isActive = false;
        return;
    }

    if (!state.isPending) {
        state.isPending = true;
        state.startMs = currentMs;
    }

    if (!state.isActive && (currentMs - state.startMs) >= info.debounceMs) {
        state.isActive = true;
        state.count++;
    }
}

bool FaultManager::isBmsTooHot(const BmsData& bms)
{
    for (uint8_t i = 0; i < bms.tempCount; i++) {
        if (bms.tempC[i] > Calibration::BMS_MAX_TEMP_C)
            return true;
    }
    return false;
}

} // namespace App::Logic