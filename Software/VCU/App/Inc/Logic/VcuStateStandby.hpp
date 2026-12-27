#pragma once
#include "VcuState.hpp"

namespace App::Logic {

class VcuStateStandby : public VcuState
{
  public:
    VcuStateStandby(VcuController* context, ILogger& logger) : VcuState(context, logger) {}
    virtual VcuStateId update(const VcuInputs& inputs, VcuOutputs& outputs) override;
    virtual VcuStateId getId() override;

  protected:
    void onEnter(const VcuInputs& inputs) override;

  private:
    bool m_canStart = false;
    uint32_t m_releasedSinceMs = 0;
};

} // namespace App::Logic