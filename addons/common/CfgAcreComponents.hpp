class CfgAcreComponents {
    class ACRE_BaseRadio;
    class ACRE_BaseRack;

    // Intermediate class so Interfaces below can inherit ACRE_BaseRadio's fallback entries
    class GVAR(radioBase0): ACRE_BaseRadio {
        class Interfaces;
    };

    // Base of every TRS radio: wires ACRE2's interfaces to the common functions. A radio
    // inherits this and sets its name, receiver, connectors, default antenna and:
    //   trs_dialog          - its dialog class (see RscRadioDialog.hpp)
    //   trs_transmitPower   - transmit power in mW, for its presets
    //   trs_volumeIsPower   - 1 if turning the volume to zero switches the radio off
    //   trs_antenna         - its own antenna (item and ACRE2 antenna component of the same
    //                         name, also its default component on connector 0)
    //   trs_knobImages      - format string for its knob pictures, %1 knob, %2 position
    //   trs_battery         - its battery (CfgMagazines, round count = charge in percent)
    //   trs_batteryLife     - battery life in hours while on, default of its CBA setting
    //   trs_batteryTransmitFactor - how many times faster transmitting drains the battery
    class GVAR(radioBase): GVAR(radioBase0) {
        isAcre = 1;
        trs_isRadio = 1;
        trs_dialog = "";
        trs_transmitPower = 5000;
        trs_volumeIsPower = 0;
        trs_knobImages = "";
        trs_antenna = "";
        trs_battery = "";
        trs_batteryLife = 10;
        trs_batteryTransmitFactor = 1;

        class InterfaceClasses {
            CfgAcreDataInterface = "DefaultRadioInterface";
            CfgAcreInteractInterface = "DefaultRadioInterface";
            CfgAcreTransmissionInterface = "DefaultRadioInterface";
            CfgAcrePhysicalInterface = "DefaultRadioInterface";
        };

        class Interfaces: Interfaces {
            class CfgAcreDataInterface {
                initializeComponent = QFUNC(initializeRadio);

                getState = QFUNC(getState);
                setState = QFUNC(setState);
                setStateCritical = QFUNC(setState);
                getStates = QFUNC(getStates);

                getVolume = QFUNC(getVolume);
                setVolume = QFUNC(setVolume);
                getSpatial = QFUNC(getSpatial);
                setSpatial = QFUNC(setSpatial);
                getOnOffState = QFUNC(getOnOffState);
                setOnOffState = QFUNC(setOnOffState);

                getCurrentChannel = QFUNC(getCurrentChannel);
                setCurrentChannel = QFUNC(setCurrentChannel);
                getChannelData = QFUNC(getChannelData);
                getCurrentChannelData = QFUNC(getCurrentChannelData);
                setChannelData = QFUNC(setChannelData);

                getChannelDescription = QFUNC(getChannelDescription);
                getListInfo = QFUNC(getChannelDescription);

                isExternalAudio = QFUNC(isExternalAudio);
                getExternalAudioPosition = QFUNC(getExternalAudioPosition);
            };

            class CfgAcrePhysicalInterface {
                getExternalAudioPosition = QFUNC(getExternalAudioPosition);
            };

            class CfgAcreTransmissionInterface {
                handleBeginTransmission = QFUNC(handleBeginTransmission);
                handleEndTransmission = QFUNC(handleEndTransmission);
                handleSignalData = QFUNC(handleSignalData);
                handleMultipleTransmissions = QFUNC(handleMultipleTransmissions);
                handlePTTDown = QFUNC(handlePTTDown);
                handlePTTUp = QFUNC(handlePTTUp);
            };

            class CfgAcreInteractInterface {
                openGui = QFUNC(openGui);
                closeGui = QFUNC(closeGui);
            };
        };
    };

    // Base of every TRS vehicle rack. State, initialisation and antenna handling are ACRE2's own
    // rack functions (as its VRC racks use them); mounting is ours. A rack inherits this and sets
    // its name, connectors[] ({"Antenna", ...}, {"Radio", CONNECTOR_TRS_RACK}), default antenna and
    // a class trs_radios with one class per radio it takes, named after the radio, holding:
    //   transmitPower   - transmit power in mW of that radio while mounted
    //   trs_dialog      - optional window for that radio while mounted (default: its own)
    //   trs_knobImages  - knob pictures of that window, like the radios'
    class GVAR(rackBase0): ACRE_BaseRack {
        class Interfaces;
    };

    class GVAR(rackBase): GVAR(rackBase0) {
        trs_isRack = 1;
        class trs_radios {};

        class InterfaceClasses {
            CfgAcreDataInterface = "DefaultRackInterface";
            CfgAcreInteractInterface = "DefaultRadioInterface";
            CfgAcreTransmissionInterface = "DefaultRadioInterface";
            CfgAcrePhysicalInterface = "DefaultRadioInterface";
        };

        class Interfaces: Interfaces {
            class CfgAcreDataInterface {
                getState = "acre_sys_rack_fnc_getState";
                setState = "acre_sys_rack_fnc_setState";
                handleComponentMessage = "acre_sys_data_fnc_noApiSystemFunction";

                initializeComponent = "acre_sys_rack_fnc_initializeRack";

                attachComponent = "acre_sys_rack_fnc_attachComponent";
                // ACRE2's system handler does the detaching; an empty entry skips the rack-specific
                // call instead of logging a "not defined" warning on every unmount
                detachComponent = "";
                mountableRadio = QFUNC(rackMountableRadio);
                mountRadio = QFUNC(rackMountRadio);
                unmountRadio = QFUNC(rackUnmountRadio);
            };
        };
    };
};
