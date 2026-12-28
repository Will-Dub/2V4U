#include "../../App/Inc/Logic/VcuStateFault.hpp"
#include "Calibration.hpp"
#include "FakeLogger.hpp"

#include <gtest/gtest.h>

using namespace App::Logic;

class VcuStateFaultTest : public ::testing::Test
{
  protected:
    FakeLogger logger;
    VcuStateFault state{nullptr, logger};
    VcuInputs in{};
    VcuOutputs out{};

    void SetUp() override
    {
        in.pilot.isKeyOn = true;
        state.enter(in);
    }
};

TEST_F(VcuStateFaultTest, GivenFaultState_WhenGetId_ThenReturnsFault)
{
    EXPECT_EQ(state.getId(), VcuStateId::FAULT);
}

TEST_F(VcuStateFaultTest, GivenUnsafeOutputs_WhenUpdate_ThenAllOutputsForcedSafe)
{
    out.vesc.targetAmp = 15.0f;
    out.power.contactor = true;
    out.power.prechargeRelay = true;

    state.update(in, out);

    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
    EXPECT_FALSE(out.power.contactor);
    EXPECT_FALSE(out.power.prechargeRelay);
    EXPECT_TRUE(out.lights.errorLed);
}

TEST_F(VcuStateFaultTest, GivenAllInputsHealthy_WhenUpdated100Times_ThenStateStaysSame)
{
    in.pilot.isEStopPressed = false;
    in.pilot.isThrottleValid = true;
    in.vesc.inputVoltage = 50.0f;
    for (int i = 0; i < 100; i++) {
        EXPECT_EQ(state.update(in, out), VcuStateId::SAME);
    }
}

TEST_F(VcuStateFaultTest, GivenFaultState_WhenUpdate_ThenBuzzerAlarmLoops)
{
    state.update(in, out);
    EXPECT_EQ(out.buzzer.mode, BuzzerMode::BEEP_LOOP);
    EXPECT_EQ(out.buzzer.beepMs, Calibration::FAULT_BEEP_MS);
    EXPECT_EQ(out.buzzer.pauseMs, Calibration::FAULT_BEEP_PAUSE_MS);
}

TEST_F(VcuStateFaultTest, GivenTimeZero_WhenUpdate_ThenBoardAndStartLedOn)
{
    in.tickMs = 0;
    state.update(in, out);
    EXPECT_TRUE(out.lights.boardLed);
    EXPECT_TRUE(out.lights.startLed);
}

TEST_F(VcuStateFaultTest, GivenOneBlinkPeriodElapsed_WhenUpdate_ThenLedsOff)
{
    in.tickMs = Calibration::FAULT_BLINK_MS;
    state.update(in, out);
    EXPECT_FALSE(out.lights.boardLed);
    EXPECT_FALSE(out.lights.startLed);
}

TEST_F(VcuStateFaultTest, GivenTwoBlinkPeriodsElapsed_WhenUpdate_ThenLedsOnAgain)
{
    in.tickMs = 2 * Calibration::FAULT_BLINK_MS;
    state.update(in, out);
    EXPECT_TRUE(out.lights.boardLed);
}

TEST_F(VcuStateFaultTest, GivenKeyOff_WhenUpdate_ThenGoesToSleepWithContactorOpen)
{
    in.pilot.isKeyOn = false;
    EXPECT_EQ(state.update(in, out), VcuStateId::SLEEP);
    EXPECT_FALSE(out.power.contactor);
}
