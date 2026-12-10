#pragma once
#include "VcuState.hpp"

namespace App::Logic {

class VcuStateFault : public VcuState
{
  public:
    VcuStateFault(VcuController* context, ILogger& logger) : VcuState(context, logger) {}
    virtual VcuStateId update(const VcuInputs& inputs, VcuOutputs& outputs) override;
    virtual VcuStateId getId() override;
  
  protected:
    void onEnter(const VcuInputs& inputs) override;

  private:
    bool m_isBoardLedOn;
};

} // namespace App::Logic