#include "../../App/Inc/Logic/VcuStateShutdown.hpp"
#include "Calibration.hpp"
#include "FakeLogger.hpp"
#include "VcuController.hpp"

#include <gtest/gtest.h>

using namespace App::Logic;

class VcuStateShutdownTest : public ::testing::Test
{
  protected:
    static constexpr uint32_t ENTER_MS = 60000;

    FakeLogger logger;
    FaultManager faultManager{logger};
    VcuController controller{logger, faultManager};
    VcuStateShutdown state{&controller, logger};
    VcuInputs in{};
    VcuOutputs out{};

    void SetUp() override
    {
        in.vesc.isOk = true;
        in.bms.isOk = true;
        in.bms.packVoltageV = 50.0f;
        in.tickMs = ENTER_MS;
        state.enter(in);
    }

    VcuStateId updateAt(uint32_t msAfterEnter)
    {
        in.tickMs = ENTER_MS + msAfterEnter;
        return state.update(in, out);
    }
};

TEST_F(VcuStateShutdownTest, GivenShutdownState_WhenGetId_ThenReturnsShutdown)
{
    EXPECT_EQ(state.getId(), VcuStateId::SHUTDOWN);
}

TEST_F(VcuStateShutdownTest, GivenTargetCurrent_WhenUpdate_ThenTargetCurrentZero)
{
    out.vesc.targetAmp = 12.0f;
    updateAt(0);
    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
}

TEST_F(VcuStateShutdownTest, GivenCurrentFlowing_WhenBeforeTimeout_ThenContactorStaysClosed)
{
    in.vesc.motorCurrent = Calibration::SHUTDOWN_CURRENT_A + 0.5f;
    EXPECT_EQ(updateAt(100), VcuStateId::SAME);
    EXPECT_TRUE(out.power.contactor);
    EXPECT_EQ(updateAt(Calibration::SHUTDOWN_TIMEOUT_MS - 1), VcuStateId::SAME);
    EXPECT_TRUE(out.power.contactor);
    EXPECT_FALSE(out.power.prechargeRelay);
}

TEST_F(VcuStateShutdownTest, GivenCurrentFlowing_WhenTimeout_ThenContactorOpensAndFault)
{
    in.vesc.motorCurrent = 5.0f;
    EXPECT_EQ(updateAt(Calibration::SHUTDOWN_TIMEOUT_MS), VcuStateId::FAULT);
    EXPECT_FALSE(out.power.contactor);
    EXPECT_EQ(faultManager.getFaultCount(Shared::FAULT_CODE_VESC_CURRENT_STUCK), 1);
}

TEST_F(VcuStateShutdownTest, GivenRegenCurrentFlowing_WhenUpdate_ThenContactorStaysClosed)
{
    in.vesc.motorCurrent = -5.0f;
    updateAt(100);
    EXPECT_TRUE(out.power.contactor);
}

TEST_F(VcuStateShutdownTest, GivenMotorCurrentExactlyAtThreshold_WhenUpdate_ThenContactorOpens)
{
    in.vesc.motorCurrent = Calibration::SHUTDOWN_CURRENT_A;
    updateAt(0);
    EXPECT_FALSE(out.power.contactor);
}

TEST_F(VcuStateShutdownTest, GivenContactorOpened_WhenVescVoltageDrops_ThenGoesToStandby)
{
    in.vesc.inputVoltage = 50.0f;
    EXPECT_EQ(updateAt(0), VcuStateId::SAME);
    in.vesc.inputVoltage = 5.0f;
    EXPECT_EQ(updateAt(Calibration::SHUTDOWN_OPEN_TIME_MS - 1), VcuStateId::SAME);
    EXPECT_EQ(updateAt(Calibration::SHUTDOWN_OPEN_TIME_MS), VcuStateId::STANDBY);
}

TEST_F(VcuStateShutdownTest, GivenContactorOpened_WhenVescStaysPowered_ThenContactorStuckFault)
{
    in.vesc.inputVoltage = 50.0f;
    updateAt(0);
    EXPECT_EQ(updateAt(Calibration::SHUTDOWN_OPEN_TIME_MS), VcuStateId::FAULT);
    EXPECT_EQ(faultManager.getFaultCount(Shared::FAULT_CODE_CONTACTOR_STUCK), 1);
}

TEST_F(VcuStateShutdownTest, GivenVescNotOk_WhenCurrentWasFlowing_ThenContactorOpens)
{
    in.vesc.motorCurrent = 5.0f;
    in.vesc.isOk = false;
    updateAt(0);
    EXPECT_FALSE(out.power.contactor);
    EXPECT_EQ(updateAt(Calibration::SHUTDOWN_OPEN_TIME_MS), VcuStateId::STANDBY);
}
