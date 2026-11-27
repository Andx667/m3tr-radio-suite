// Shared by the radio addons (config) and the common functions.

// ACRE2 component connector types (CfgAcreComponents connectors[])
#define CONNECTOR_TNC 1
#define CONNECTOR_BNC 2
#define CONNECTOR_U_283 3
// Our own type for the radio-to-rack connection. ACRE2 only connects matching types, so our
// radios and racks never mix with ACRE2's (whose types go up to 10).
#define CONNECTOR_M3TRS_RACK 100
// Connector indexes: the rack's "Radio" connector and the radio's "Vehicle" connector
#define RACK_CONNECTOR_RADIO 1
#define RADIO_CONNECTOR_RACK 2

// Every radio dialog uses the same IDD and IDCs, so one set of functions drives them all.

#define IDD_RADIO 17300
#define IDC_DISPLAY_CHANNEL 101
#define IDC_DISPLAY_FREQUENCY 102
#define IDC_CHANNEL 201
#define IDC_VOLUME 202
#define IDC_POWER 203
// Knob pictures, drawn under the buttons above
#define IDC_CHANNEL_PICTURE 301
#define IDC_VOLUME_PICTURE 302
#define IDC_POWER_PICTURE 303

// The radio picture is a square box, 85 % of the screen height, centred. pixelW / pixelH keeps
// it square on every aspect ratio. Regions from a radio's gui_layout.hpp are fractions of it.
#define BOX_H (0.85 * safeZoneH)
#define BOX_W (BOX_H * pixelW / pixelH)
#define BOX_X (0.5 - BOX_W / 2)
#define BOX_Y (0.5 - BOX_H / 2)
