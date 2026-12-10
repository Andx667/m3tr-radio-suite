// ACRE2 data interface
PREP(initializeRadio);
PREP(getState);
PREP(setState);
PREP(getStates);
PREP(getVolume);
PREP(setVolume);
PREP(getSpatial);
PREP(setSpatial);
PREP(getOnOffState);
PREP(setOnOffState);
PREP(getCurrentChannel);
PREP(setCurrentChannel);
PREP(getChannelData);
PREP(getCurrentChannelData);
PREP(setChannelData);
PREP(getChannelDescription);
PREP(isExternalAudio);
PREP(getExternalAudioPosition);

// ACRE2 transmission interface
PREP(handleBeginTransmission);
PREP(handleEndTransmission);
PREP(handleSignalData);
PREP(handleMultipleTransmissions);
PREP(handlePTTDown);
PREP(handlePTTUp);

// ACRE2 rack interface
PREP(rackInitialize);
PREP(rackMountableRadio);
PREP(rackMountRadio);
PREP(rackShowRadio);
PREP(rackUnmountRadio);

// ACRE2 interact interface
PREP(openGui);
PREP(closeGui);

// Internal
PREP(applyTransmitPower);
PREP(attachAntenna);
PREP(attachGpsAntenna);
PREP(changeBattery);
PREP(checkBatteries);
PREP(getBatteryCharge);
PREP(getBatteryLife);
PREP(getCarriedRadios);
PREP(getGpsPosition);
PREP(giveItem);
PREP(initDisplay);
PREP(initStation);
PREP(insertBattery);
PREP(menuAntenna);
PREP(menuAudio);
PREP(menuBattery);
PREP(menuChannel);
PREP(menuFrequency);
PREP(menuGps);
PREP(menuHome);
PREP(menuKey);
PREP(menuLink);
PREP(menuTone);
PREP(onKey);
PREP(removeAntenna);
PREP(removeBattery);
PREP(removeGpsAntenna);
PREP(replaceDeprecatedItems);
PREP(startBoot);
PREP(updateBattery);
PREP(updateDisplay);
PREP(getRadioConfig);
PREP(registerPresets);
PREP(setReceiving);
PREP(renderGui);
PREP(onKnob);
PREP(onBattery);
PREP(onConnector);
PREP(onGroundSpike);
