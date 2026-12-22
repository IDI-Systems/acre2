#pragma once

#include "IRpcFunction.h"
#include "Log.h"
#include "TextMessage.h"
#include "Engine.h"

#include <sstream>

RPC_FUNCTION(setTs3ChannelDetails) {
    const  std::vector<std::string> details = {
        vMessage->getParameterAsString(0),
        vMessage->getParameterAsString(1),
        vMessage->getParameterAsString(2)
    };

    CEngine::getInstance()->getClient()->updateTs3ChannelDetails(details);
    return acre::Result::ok;
}
public:
    inline void setName(const char *const value) final { m_Name = value; }
    inline const char* getName() const final { return m_Name; }

protected:
    const char* m_Name;
};
