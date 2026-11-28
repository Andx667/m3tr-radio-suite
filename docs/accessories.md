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

They are physics items like the radio props: they fall and tumble like other small vanilla items. The handset and the speaker microphone are modelled hanging, with their coiled cord dangling, so on the ground they tip over. To hang one, switch off its simulation in Eden or attach it to an object:

```sqf
// Hang the speaker microphone on the radio station
_mic attachTo [_station, [0.2, 0.1, 0.3]];
```

The headset and the stand are separate props; place the headset next to its stand.
