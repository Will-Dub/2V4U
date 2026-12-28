#include "../../App/Inc/Logic/VcuStateStandby.hpp"
#include "Calibration.hpp"
#include "FakeLogger.hpp"

#include <gtest/gtest.h>

using namespace App::Logic;

class VcuStateStandbyTest : public ::testing::Test
{
  protected:
    FakeLogger logger;
    VcuStateStandby state{nullptr, logger};
    VcuInputs inputs{};
    VcuOutputs outputs{};

    void SetUp() override
    {
        inputs = VcuInputs{};
        outputs = VcuOutputs{};
        inputs.tickMs = 5000;
        inputs.pilot.isKeyOn = true;
        state.enter(inputs);
    }

    VcuStateId updateAfter(uint32_t ms)
    {
        inputs.tickMs += ms;
        return state.update(inputs, outputs);
    }
};

TEST_F(VcuStateStandbyTest, GivenStandbyState_WhenGetId_ThenReturnsStandby)
{
    EXPECT_EQ(state.getId(), VcuStateId::STANDBY);
}

TEST_F(VcuStateStandbyTest, GivenStartNotPressed_WhenUpdate_ThenStateSame)
{
    inputs.pilot.isStartPressed = false;
    EXPECT_EQ(state.update(inputs, outputs), VcuStateId::SAME);
}

TEST_F(VcuStateStandbyTest, GivenStartReleasedLongEnough_WhenStartPressed_ThenGoesToPrecharge)
{
    updateAfter(Calibration::START_CAN_START_TIME_MS);
    inputs.pilot.isStartPressed = true;
    EXPECT_EQ(updateAfter(10), VcuStateId::PRECHARGE);
}

TEST_F(VcuStateStandbyTest, GivenStartAlreadyOnAtBoot_WhenUpdated100Times_ThenStateSame)
{
    updateAfter(10);
    updateAfter(10);
    updateAfter(10);

    inputs.pilot.isStartPressed = true;
    for (int i = 0; i < 100; i++)
        EXPECT_EQ(updateAfter(10), VcuStateId::SAME);
}

TEST_F(VcuStateStandbyTest, GivenStartOnAtBoot_WhenReleasedThenPressed_ThenGoesToPrecharge)
{
    inputs.pilot.isStartPressed = true;
    EXPECT_EQ(updateAfter(500), VcuStateId::SAME);

    inputs.pilot.isStartPressed = false;
    updateAfter(10);
    updateAfter(Calibration::START_CAN_START_TIME_MS);

    inputs.pilot.isStartPressed = true;
    EXPECT_EQ(updateAfter(10), VcuStateId::PRECHARGE);
}

TEST_F(VcuStateStandbyTest, GivenReenteredStandby_WhenStartStillPressed_ThenStateSame)
{
    updateAfter(Calibration::START_CAN_START_TIME_MS);
    inputs.pilot.isStartPressed = true;
    state.enter(inputs);
    EXPECT_EQ(updateAfter(500), VcuStateId::SAME);
}

TEST_F(VcuStateStandbyTest, GivenFullThrottle_WhenUpdate_ThenNoTorqueAndRelaysOpen)
{
    inputs.pilot.throttleRatio = 1.0f;
    state.update(inputs, outputs);

    EXPECT_FLOAT_EQ(outputs.vesc.targetAmp, 0.0f);
    EXPECT_FALSE(outputs.power.contactor);
    EXPECT_FALSE(outputs.power.prechargeRelay);
}

TEST_F(VcuStateStandbyTest, GivenKeyOff_WhenUpdate_ThenGoesToSleep)
{
    inputs.pilot.isKeyOn = false;
    EXPECT_EQ(state.update(inputs, outputs), VcuStateId::SLEEP);
}
