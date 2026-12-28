#include "../../App/Inc/Logic/Calibration.hpp"
#include "../../App/Inc/Logic/VcuController.hpp"
#include "FakeLogger.hpp"

#include <gtest/gtest.h>

using namespace App::Logic;

class VcuControllerTest : public ::testing::Test
{
  protected:
    FakeLogger logger;
    FaultManager faultManager{logger};
    VcuController vcu{logger, faultManager};
    VcuInputs in{};
    VcuOutputs out{};

    void SetUp() override
    {
        in.pilot.isKeyOn = true;
        in.pilot.isEStopPressed = false;
        in.pilot.isThrottleValid = true;
        in.pilot.isForwardDirection = true;
        in.vesc.isOk = true;
        in.bms.isOk = true;
        in.bms.packVoltageV = 50.0f;
        vcu.init(in);
    }

    void tick(uint32_t dtMs = 10)
    {
        in.tickMs += dtMs;
        out = VcuOutputs{};
        vcu.run(in, out);
    }

    void runFor(uint32_t ms)
    {
        for (uint32_t t = 0; t < ms; t += 10)
            tick();
    }

    // Leave start released long enough for the kart to accept it
    void armStart()
    {
        in.pilot.isStartPressed = false;
        runFor(Calibration::START_CAN_START_TIME_MS + 20);
    }

    void holdThrottle(float throttle, int ticks = 150)
    {
        in.pilot.throttleRatio = throttle;
        for (int i = 0; i < ticks; i++)
            tick();
    }

    VcuStateId state() const
    {
        return vcu.getCurrentVcuStateId();
    }

    void goToDrive()
    {
        armStart();
        in.pilot.isStartPressed = true;
        tick();
        in.vesc.inputVoltage = 50.0f;
        tick();
        ASSERT_EQ(state(), VcuStateId::DRIVE);
    }
};

TEST_F(VcuControllerTest, GivenJustInitialized_WhenNoTickYet_ThenStateIsInit)
{
    EXPECT_EQ(state(), VcuStateId::INIT);
}

TEST_F(VcuControllerTest, GivenInitState_WhenFirstTick_ThenMovesToStandby)
{
    tick();
    EXPECT_EQ(state(), VcuStateId::STANDBY);
}

TEST_F(VcuControllerTest, GivenStandby_WhenStartPressed_ThenMovesToPrecharge)
{
    armStart();
    in.pilot.isStartPressed = true;
    tick();
    EXPECT_EQ(state(), VcuStateId::PRECHARGE);
}

TEST_F(VcuControllerTest, GivenStartOnAtBoot_WhenRunning_ThenStaysInStandby)
{
    in.pilot.isStartPressed = true;
    runFor(2000);
    EXPECT_EQ(state(), VcuStateId::STANDBY);
    EXPECT_FALSE(out.power.prechargeRelay);
    EXPECT_FALSE(out.power.contactor);
}

TEST_F(VcuControllerTest, GivenPrecharge_WhenBusVoltageReached_ThenEntersDrive)
{
    goToDrive();
}

TEST_F(VcuControllerTest, GivenDriveState_WhenTick_ThenMotorEnabled)
{
    goToDrive();
    in.pilot.throttleRatio = 0.5f;
    tick();
    EXPECT_TRUE(out.vesc.isMotorEnabled);
}

TEST_F(VcuControllerTest, GivenStandby_WhenEStopPressed_ThenGoesToFault)
{
    tick();
    in.pilot.isEStopPressed = true;
    tick();
    EXPECT_EQ(state(), VcuStateId::FAULT);
}

TEST_F(VcuControllerTest, GivenDrivingWithThrottle_WhenEStopPressed_ThenCurrentZeroAndContactorOpen)
{
    goToDrive();
    in.pilot.throttleRatio = 0.5f;
    tick();

    in.pilot.isEStopPressed = true;
    tick();

    EXPECT_EQ(state(), VcuStateId::FAULT);
    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
    EXPECT_FALSE(out.power.contactor);
}

TEST_F(VcuControllerTest, GivenFault_WhenEStopReleased_ThenStaysInFault)
{
    tick();
    in.pilot.isEStopPressed = true;
    tick();
    in.pilot.isEStopPressed = false;
    tick();
    EXPECT_EQ(state(), VcuStateId::FAULT);
}

TEST_F(VcuControllerTest, GivenStandby_WhenThrottleInvalid_ThenShutdownThenFault)
{
    tick();
    in.pilot.isThrottleValid = false;
    runFor(200);
    EXPECT_EQ(state(), VcuStateId::SHUTDOWN);
    runFor(Calibration::SHUTDOWN_OPEN_TIME_MS);
    EXPECT_EQ(state(), VcuStateId::FAULT);
}

TEST_F(VcuControllerTest, GivenDrive_WhenVescLost_ThenShutdownThenFault)
{
    goToDrive();
    in.vesc.isOk = false;
    runFor(400);
    EXPECT_EQ(state(), VcuStateId::DRIVE);
    runFor(200);
    EXPECT_EQ(state(), VcuStateId::SHUTDOWN);
    EXPECT_FALSE(out.power.contactor);
    runFor(Calibration::SHUTDOWN_OPEN_TIME_MS);
    EXPECT_EQ(state(), VcuStateId::FAULT);
}

TEST_F(VcuControllerTest, GivenDrive_WhenBusVoltageLow_ThenGoesToShutdown)
{
    goToDrive();
    in.vesc.inputVoltage = Calibration::VESC_MIN_VOLTAGE_V - 0.1f;
    runFor(1200);
    EXPECT_EQ(state(), VcuStateId::SHUTDOWN);
}

TEST_F(VcuControllerTest, GivenDrive_WhenBmsProtection_ThenGoesToShutdown)
{
    goToDrive();
    in.bms.protectionFlags = 1;
    tick();
    EXPECT_EQ(state(), VcuStateId::SHUTDOWN);
}

TEST_F(VcuControllerTest, GivenStandby_WhenVescNotOk_ThenStaysInStandby)
{
    tick();
    in.vesc.isOk = false;
    tick(300);
    EXPECT_EQ(state(), VcuStateId::STANDBY);
}

TEST_F(VcuControllerTest, GivenDrive_WhenBmsLost_ThenWarningAndStaysInDrive)
{
    goToDrive();
    in.bms.isOk = false;
    runFor(1500);
    EXPECT_EQ(state(), VcuStateId::DRIVE);
    EXPECT_TRUE(faultManager.hasActive(Shared::SEVERITY_WARNING));
    EXPECT_FALSE(faultManager.hasActive(Shared::SEVERITY_FAULT));
}

TEST_F(VcuControllerTest, GivenStandby_WhenBmsNotOk_ThenStaysInStandby)
{
    tick();
    in.bms.isOk = false;
    tick();
    EXPECT_EQ(state(), VcuStateId::STANDBY);
}

TEST_F(VcuControllerTest, GivenDrive_WhenBmsOkAndVescOk_ThenStaysInDrive)
{
    goToDrive();
    tick();
    EXPECT_EQ(state(), VcuStateId::DRIVE);
}

TEST_F(VcuControllerTest, GivenDriveWithThrottle_WhenThrottleInvalid_ThenCurrentZero)
{
    goToDrive();
    in.pilot.throttleRatio = 0.5f;
    tick();

    in.pilot.isThrottleValid = false;
    runFor(200);

    EXPECT_EQ(state(), VcuStateId::SHUTDOWN);
    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
}

TEST_F(VcuControllerTest, GivenDrive_WhenFullThrottleHeld_ThenCurrentReachesMax)
{
    goToDrive();
    in.pilot.throttleRatio = 0.0f;
    tick();
    holdThrottle(1.0f);
    EXPECT_NEAR(out.vesc.targetAmp, Calibration::MAX_AMPS, 0.1f);
}

TEST_F(VcuControllerTest, GivenDrive_WhenThrottleHalfHeld_ThenCurrentIsPositiveAndBelowMax)
{
    goToDrive();
    in.pilot.throttleRatio = 0.0f;
    tick();
    holdThrottle(0.5f);
    EXPECT_GT(out.vesc.targetAmp, 0.0f);
    EXPECT_LT(out.vesc.targetAmp, Calibration::MAX_AMPS);
}

TEST_F(VcuControllerTest, GivenDrive_WhenThrottleJumpsToFull_ThenCurrentRisesGradually)
{
    goToDrive();
    in.pilot.throttleRatio = 0.0f;
    tick();
    in.pilot.throttleRatio = 1.0f;
    tick();
    EXPECT_LT(out.vesc.targetAmp, Calibration::MAX_AMPS * 0.1f);
}

TEST_F(VcuControllerTest,
       GivenShutdownWithCurrentFlowing_WhenVescLinkDies_ThenContactorOpensAndStandby)
{
    goToDrive();
    in.vesc.motorCurrent = 5.0f;
    in.pilot.isStartPressed = false;
    tick();
    EXPECT_EQ(state(), VcuStateId::SHUTDOWN);
    EXPECT_TRUE(out.power.contactor);

    in.vesc.isOk = false;
    tick();
    EXPECT_FALSE(out.power.contactor);
    runFor(Calibration::SHUTDOWN_OPEN_TIME_MS);
    EXPECT_EQ(state(), VcuStateId::STANDBY);
}

TEST_F(VcuControllerTest, GivenDrive_WhenBrakeAndThrottleTogether_ThenCurrentZero)
{
    goToDrive();
    in.pilot.throttleRatio = 0.5f;
    in.pilot.isBrakePressed = true;
    tick();
    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
}

TEST_F(VcuControllerTest, GivenBrakeLatched_WhenBrakeReleasedButThrottleHeld_ThenCurrentStaysZero)
{
    goToDrive();
    in.pilot.throttleRatio = 0.5f;
    in.pilot.isBrakePressed = true;
    tick();

    in.pilot.isBrakePressed = false;
    tick();
    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
}

TEST_F(VcuControllerTest, GivenThrottleHeldSincePowerOn_WhenEnteringDrive_ThenCurrentZero)
{
    in.pilot.throttleRatio = 0.8f;
    goToDrive();
    tick();
    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
}

TEST_F(VcuControllerTest, GivenStopped_WhenDirectionSwitchedBackward_ThenReverseSelected)
{
    tick();
    in.vesc.rpm = 0.0f;
    in.pilot.isForwardDirection = false;
    tick();
    EXPECT_TRUE(vcu.getIsInReverse());
}

TEST_F(VcuControllerTest, GivenVehicleMoving_WhenDirectionSwitchedBackward_ThenReverseNotSelected)
{
    tick();
    in.vesc.rpm = 500.0f;
    in.pilot.isForwardDirection = false;
    tick();
    EXPECT_FALSE(vcu.getIsInReverse());
}

TEST_F(VcuControllerTest, GivenReverseSelectedInDrive_WhenThrottlePressed_ThenCurrentIsNegative)
{
    tick();
    in.pilot.isBrakePressed = true;
    in.pilot.isForwardDirection = false;
    tick();
    goToDrive();
    EXPECT_TRUE(vcu.getIsInReverse());

    in.pilot.isBrakePressed = false;
    in.pilot.throttleRatio = 0.0f;
    tick();

    holdThrottle(0.5f);
    EXPECT_LT(out.vesc.targetAmp, 0.0f);
    EXPECT_GE(out.vesc.targetAmp, -Calibration::MAX_AMPS * 0.5f);
}

TEST_F(
    VcuControllerTest,
    GivenDriveAtStandstill_WhenStartReleasedAndVescPowersOff_ThenShutdownThenStandbyWithContactorOpen)
{
    goToDrive();

    in.pilot.isStartPressed = false;
    tick();
    EXPECT_EQ(state(), VcuStateId::SHUTDOWN);

    in.vesc.isOk = false;
    tick();
    EXPECT_FALSE(out.power.contactor);
    runFor(Calibration::SHUTDOWN_OPEN_TIME_MS);
    EXPECT_EQ(state(), VcuStateId::STANDBY);
}

TEST_F(VcuControllerTest, GivenStandby_WhenKeyOff_ThenSleepsAndWakesUp)
{
    tick();
    in.pilot.isKeyOn = false;
    tick();
    EXPECT_EQ(state(), VcuStateId::SLEEP);
    in.pilot.isKeyOn = true;
    tick();
    EXPECT_EQ(state(), VcuStateId::STANDBY);
}

TEST_F(VcuControllerTest, GivenDriving_WhenKeyOff_ThenShutsDownThenSleeps)
{
    goToDrive();
    in.vesc.motorCurrent = 20.0f;
    in.pilot.isKeyOn = false;
    tick();
    EXPECT_EQ(state(), VcuStateId::SHUTDOWN);
    tick();
    EXPECT_FLOAT_EQ(out.vesc.targetAmp, 0.0f);
    EXPECT_TRUE(out.power.contactor); // current still flowing
    in.vesc.motorCurrent = 0.0f;
    tick();
    EXPECT_FALSE(out.power.contactor);
    in.vesc.inputVoltage = 0.0f;
    runFor(Calibration::SHUTDOWN_OPEN_TIME_MS + 50);
    EXPECT_EQ(state(), VcuStateId::SLEEP);
    EXPECT_FALSE(out.power.contactor);
}

TEST_F(VcuControllerTest, GivenPrecharge_WhenKeyOff_ThenContactorNeverCloses)
{
    armStart();
    in.pilot.isStartPressed = true;
    tick();
    in.pilot.isKeyOn = false;
    in.vesc.inputVoltage = 50.0f;
    tick();
    EXPECT_EQ(state(), VcuStateId::SHUTDOWN);
    in.vesc.inputVoltage = 0.0f;
    for (int i = 0; i < 600; i++) {
        tick();
        ASSERT_FALSE(out.power.contactor);
        ASSERT_FALSE(out.power.prechargeRelay);
    }
    EXPECT_EQ(state(), VcuStateId::SLEEP);
}

TEST_F(VcuControllerTest, GivenSleepWithStartOn_WhenKeyOn_ThenStaysInStandby)
{
    tick();
    in.pilot.isKeyOn = false;
    in.pilot.isStartPressed = true;
    runFor(500);
    in.pilot.isKeyOn = true;
    runFor(2000);
    EXPECT_EQ(state(), VcuStateId::STANDBY);
}

TEST_F(VcuControllerTest, GivenEStopFault_WhenKeyCycled_ThenClearedOnlyIfReleased)
{
    tick();
    in.pilot.isEStopPressed = true;
    runFor(100);
    ASSERT_EQ(state(), VcuStateId::FAULT);

    in.pilot.isKeyOn = false;
    runFor(100);
    EXPECT_EQ(state(), VcuStateId::SLEEP);
    in.pilot.isKeyOn = true;
    runFor(100);
    EXPECT_EQ(state(), VcuStateId::FAULT); // still pressed

    in.pilot.isKeyOn = false;
    runFor(100);
    in.pilot.isEStopPressed = false;
    in.pilot.isKeyOn = true;
    runFor(100);
    EXPECT_EQ(state(), VcuStateId::STANDBY);
}
