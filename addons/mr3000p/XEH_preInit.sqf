#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// Every machine needs the presets: ACRE2 initialises radios from them.
call FUNC(registerPresets);

if (hasInterface) then {
    GVAR(currentRadioId) = "";
};

ADDON = true;
