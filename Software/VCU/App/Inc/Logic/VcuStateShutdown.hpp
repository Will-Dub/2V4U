#pragma once
#include "VcuState.hpp"

namespace App::Logic {

class VcuStateShutdown : public VcuState
{
  public:
    VcuStateShutdown(VcuController* context, ILogger& logger) : VcuState(context, logger) {}
    virtual VcuStateId update(const VcuInputs& inputs, VcuOutputs& outputs) override;
    virtual VcuStateId getId() override;

  protected:
    void onEnter(const VcuInputs& inputs) override;

  private:
    uint32_t m_enterMs = 0;
    uint32_t m_openStartMs = 0;
    bool m_isOpening = false;
};

} // namespace App::Logic