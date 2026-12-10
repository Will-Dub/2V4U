#pragma once
#include "ILogger.hpp"
#include "VcuStruct.hpp"

namespace App::Logic {

class VcuController;

class VcuState
{
  public:
    VcuState(VcuController* context, ILogger& logger) : m_logger(logger), m_context(context) {}
    virtual ~VcuState() {}

    void enter(const VcuInputs& inputs)
    {
        m_enterMs = inputs.tickMs;
        onEnter(inputs);
    }

    void exit()
    {
        onExit();
    }

    uint32_t getTimeInStateMs(uint32_t currentMs) const
    {
        return currentMs - m_enterMs;
    }

    virtual VcuStateId update(const VcuInputs& inputs, VcuOutputs& outputs) = 0;
    virtual VcuStateId getId() = 0;

  protected:
    ILogger& m_logger;
    VcuController* m_context;

    virtual void onEnter(const VcuInputs& inputs) {}
    virtual void onExit() {}

  private:
    uint32_t m_enterMs = 0;
};

} // namespace App::Logic