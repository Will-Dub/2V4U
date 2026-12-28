#include "../../App/Inc/Logic/VcuStateSleep.hpp"
#include "FakeLogger.hpp"
#include "VcuController.hpp"

#include <gtest/gtest.h>

using namespace App::Logic;

class VcuStateSleepTest : public ::testing::Test
{
  protected:
    FakeLogger logger;
    FaultManager faultManager{logger};
    VcuController controller{logger, faultManager};
    VcuStateSleep state{&controller, logger};
    VcuInputs in{};
    VcuOutputs out{};

    void SetUp() override
    {
        in.pilot.isKeyOn = false;
        state.enter(in);
    }
};

TEST_F(VcuStateSleepTest, GivenSleepState_WhenGetId_ThenReturnsSleep)
{
    EXPECT_EQ(state.getId(), VcuStateId::SLEEP);
}

TEST_F(VcuStateSleepTest, GivenKeyOff_WhenUpdate_ThenStaysAsleep)
{
    EXPECT_EQ(state.update(in, out), VcuStateId::SAME);
}

TEST_F(VcuStateSleepTest, GivenKeyOn_WhenUpdate_ThenGoesToStandby)
{
    in.pilot.isKeyOn = true;
    EXPECT_EQ(state.update(in, out), VcuStateId::STANDBY);
}

TEST_F(VcuStateSleepTest, GivenKeyOffAndPilotInputs_WhenUpdate_ThenStaysAsleep)
{
    in.pilot.isStartPressed = true;
    in.pilot.isBrakePressed = true;
    in.pilot.throttleRatio = 1.0f;
    EXPECT_EQ(state.update(in, out), VcuStateId::SAME);
}

TEST_F(VcuStateSleepTest, GivenKeyOff_WhenUpdate_ThenOutputsStayOff)
{
    in.pilot.isStartPressed = true;
    in.pilot.throttleRatio = 1.0f;
    state.update(in, out);
    EXPECT_FALSE(out.power.contactor);
    EXPECT_FALSE(out.power.prechargeRelay);
    EXPECT_FALSE(out.vesc.isMotorEnabled);
    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
    EXPECT_FALSE(out.lights.startLed);
}

TEST_F(VcuStateSleepTest, GivenActiveFault_WhenEnterSleep_ThenFaultCleared)
{
    faultManager.raise(Shared::FAULT_CODE_ESTOP, 0);
    ASSERT_TRUE(faultManager.hasActive(Shared::SEVERITY_FAULT));
    state.enter(in);
    EXPECT_FALSE(faultManager.hasActive(Shared::SEVERITY_FAULT));
}