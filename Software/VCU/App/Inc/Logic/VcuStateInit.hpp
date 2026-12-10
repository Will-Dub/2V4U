#pragma once
#include "VcuState.hpp"

namespace App::Logic {

class VcuStateInit : public VcuState
{
  public:
    VcuStateInit(VcuController* context, ILogger& logger) : VcuState(context, logger) {}
    virtual VcuStateId update(const VcuInputs& inputs, VcuOutputs& outputs) override;
    virtual VcuStateId getId() override;

  protected:
    void onEnter(const VcuInputs& inputs) override;
};

} // namespace App::Logic