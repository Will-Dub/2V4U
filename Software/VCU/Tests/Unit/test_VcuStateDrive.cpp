#include "../../App/Inc/Logic/VcuController.hpp"
#include "FakeLogger.hpp"

#include <gtest/gtest.h>

using namespace App::Logic;

class VcuStateDriveTest : public ::testing::Test
{
  protected:
    FakeLogger logger;
    FaultManager faultManager{logger};
    VcuController controller{logger, faultManager};
    VcuStateDrive state{&controller, logger};
    VcuInputs in{};
    VcuOutputs out{};

    void SetUp() override
    {
        in.pilot.isKeyOn = true;
        in.vesc.inputVoltage = 50.0f;
        in.pilot.isStartPressed = true;
    }
};

TEST_F(VcuStateDriveTest, GivenDriveState_WhenGetId_ThenReturnsDrive)
{
    EXPECT_EQ(state.getId(), VcuStateId::DRIVE);
}

TEST_F(VcuStateDriveTest, GivenHealthyBus_WhenUpdate_ThenContactorClosedAndPrechargeOpen)
{
    state.update(in, out);
    EXPECT_TRUE(out.power.contactor);
    EXPECT_FALSE(out.power.prechargeRelay);
}

TEST_F(VcuStateDriveTest, GivenStartReleasedAtStandstill_WhenUpdate_ThenGoesToShutdown)
{
    in.pilot.isStartPressed = false;
    in.vesc.rpm = 0.0f;
    EXPECT_EQ(state.update(in, out), VcuStateId::SHUTDOWN);
}

TEST_F(VcuStateDriveTest, GivenStartReleasedWhileMoving_WhenUpdate_ThenGoesToShutdown)
{
    in.pilot.isStartPressed = false;
    in.vesc.rpm = 500.0f;
    EXPECT_EQ(state.update(in, out), VcuStateId::SHUTDOWN);
}

TEST_F(VcuStateDriveTest, GivenKeyOff_WhenUpdate_ThenGoesToShutdownWithMotorOff)
{
    in.pilot.isKeyOn = false;
    EXPECT_EQ(state.update(in, out), VcuStateId::SHUTDOWN);
    EXPECT_FALSE(out.vesc.isMotorEnabled);
    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
}
