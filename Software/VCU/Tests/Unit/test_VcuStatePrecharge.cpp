#include "../../App/Inc/Logic/VcuStatePrecharge.hpp"
#include "Calibration.hpp"
#include "FakeLogger.hpp"
#include "VcuController.hpp"

#include <gtest/gtest.h>

using namespace App::Logic;

class VcuStatePrechargeTest : public ::testing::Test
{
  protected:
    static constexpr uint32_t ENTER_MS = 10000;
    static constexpr float PACK_V = 50.0f;
    static constexpr float DONE_V = PACK_V * Calibration::PRECHARGE_DONE_RATIO;

    FakeLogger logger;
    FaultManager faultManager{logger};
    VcuController controller{logger, faultManager};
    VcuStatePrecharge state{&controller, logger};
    VcuInputs in{};
    VcuOutputs out{};

    void SetUp() override
    {
        in.pilot.isKeyOn = true;
        in.bms.isOk = true;
        in.bms.packVoltageV = PACK_V;
        in.vesc.isOk = true;
        in.tickMs = ENTER_MS;
        state.enter(in);
    }
};

TEST_F(VcuStatePrechargeTest, GivenPrechargeState_WhenGetId_ThenReturnsPrecharge)
{
    EXPECT_EQ(state.getId(), VcuStateId::PRECHARGE);
}

TEST_F(VcuStatePrechargeTest,
       GivenPrechargeStarted_WhenUpdate_ThenPrechargeRelayClosedAndContactorOpen)
{
    state.update(in, out);
    EXPECT_TRUE(out.power.prechargeRelay);
    EXPECT_FALSE(out.power.contactor);
}

TEST_F(VcuStatePrechargeTest, GivenBusVoltageAboveRatio_WhenUpdate_ThenGoesToDrive)
{
    in.vesc.inputVoltage = DONE_V + 0.1f;
    EXPECT_EQ(state.update(in, out), VcuStateId::DRIVE);
}

TEST_F(VcuStatePrechargeTest, GivenBusVoltageBelowRatio_WhenUpdate_ThenStateSame)
{
    in.vesc.inputVoltage = DONE_V - 0.1f;
    EXPECT_EQ(state.update(in, out), VcuStateId::SAME);
}

TEST_F(VcuStatePrechargeTest, GivenBmsNotOk_WhenBusVoltageReached_ThenStateSame)
{
    in.bms.isOk = false;
    in.vesc.inputVoltage = PACK_V;
    EXPECT_EQ(state.update(in, out), VcuStateId::SAME);
}

TEST_F(VcuStatePrechargeTest, GivenLowVoltageBeforeTimeout_WhenUpdate_ThenStateSame)
{
    in.vesc.inputVoltage = 20.0f;
    in.tickMs = ENTER_MS + Calibration::PRECHARGE_TIMEOUT_MS - 1;
    EXPECT_EQ(state.update(in, out), VcuStateId::SAME);
}

TEST_F(VcuStatePrechargeTest, GivenLowVoltageAtTimeout_WhenUpdate_ThenFaultAndRelayOpen)
{
    in.vesc.inputVoltage = 20.0f;
    in.tickMs = ENTER_MS + Calibration::PRECHARGE_TIMEOUT_MS;
    EXPECT_EQ(state.update(in, out), VcuStateId::FAULT);
    EXPECT_FALSE(out.power.prechargeRelay);
    EXPECT_EQ(faultManager.getFaultCount(Shared::FAULT_CODE_PRECHARGE_TIMEOUT), 1);
}

TEST_F(VcuStatePrechargeTest, GivenVoltageReachedOnTimeoutTick_WhenUpdate_ThenGoesToDrive)
{
    in.vesc.inputVoltage = PACK_V;
    in.tickMs = ENTER_MS + Calibration::PRECHARGE_TIMEOUT_MS;
    EXPECT_EQ(state.update(in, out), VcuStateId::DRIVE);
}

TEST_F(VcuStatePrechargeTest, GivenReenteredPrecharge_WhenUpdate_ThenTimeoutRestartsFromEntry)
{
    in.tickMs = 50000;
    state.enter(in);
    in.tickMs = 50000 + Calibration::PRECHARGE_TIMEOUT_MS - 1;
    EXPECT_EQ(state.update(in, out), VcuStateId::SAME);
}

TEST_F(VcuStatePrechargeTest, GivenKeyOff_WhenUpdate_ThenGoesToShutdownWithRelaysOff)
{
    in.pilot.isKeyOn = false;
    EXPECT_EQ(state.update(in, out), VcuStateId::SHUTDOWN);
    EXPECT_FALSE(out.power.prechargeRelay);
    EXPECT_FALSE(out.power.contactor);
}
