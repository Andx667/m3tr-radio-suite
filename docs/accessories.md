# Accessories

Radio accessories to dress a command post, a vehicle or a radio desk. They are decoration only: they have no function and aren't ACRE2 accessories.

| Prop | Classname |
|---|---|
| Radio Handset | `m3trs_accessories_handset` |
| Speaker Microphone | `m3trs_accessories_speakerMic` |
| Radio Headset | `m3trs_accessories_headset` |
| Headset Stand | `m3trs_accessories_headsetStand` |

Find them in Eden and Zeus under *Things > Electronics*, or create them by script:

```sqf
private _handset = createVehicle ["m3trs_accessories_handset", getPosATL player, [], 0, "CAN_COLLIDE"];
```

They are physics items like the radio props: they fall and tumble like other small vanilla items. The handset and the speaker microphone are modelled as they hang on a radio, with the coiled cord running sideways to its connector, so on the ground they tip over. To hang one, switch off its simulation in Eden or attach it to an object. Its position is its bottom centre (cord included), so attaching takes some trying; these offsets hang them on the sides of the M3TR radio station:

```sqf
// Handset flush on the station's left side (seen from the front), cord down to the back
_handset attachTo [_station, [0.411, 0, 0.014]];

// Speaker microphone turned round, flush on the right side, cord on the ground
_mic attachTo [_station, [-0.439, 0, -0.06]];
_mic setDir 180;
```

The headset and the stand are separate props; place the headset next to its stand.
