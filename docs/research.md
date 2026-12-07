# Research

What the real radios can do, as the basis for their ACRE2 values. Where the mod differs from the real radio, the reason is written here. Values marked *Estimate* have no source yet.

## MR3000P (handheld)

| | Real radio | In the mod |
| --- | --- | --- |
| Band | VHF 25-146 MHz (the brochure rounds to full MHz) | 25-146 MHz |
| Transmit power | not in the brochure | 5 W (*Estimate*: usual for VHF handhelds) |
| Modes | open and secure (encrypted) voice and data | FM voice, unencrypted |
| Channels | | 16 channels, 0.5 MHz apart (gameplay: one channel plan for all three radios) |
| Antenna | | 0.42 m whip with the gain of ACRE2's SEM 52 short antenna; swappable (see Antennas) |
| Battery | | 10 hours receiving, a CBA setting (*Estimate*) |
| Receiver | | SINAD -117 dBm, sensitivity -117 to -50 dBm (gameplay: like ACRE2's handhelds) |
| In a vehicle adapter | | 10 W (*Estimate*) |

## MR3000U and MR3000H (manpacks, MR300xU and MR300xH)

| | Real radio | In the mod |
| --- | --- | --- |
| Band | MR300xU VHF/UHF 25-512 MHz (receives from 100 kHz); MR300xH HF/VHF 1.5-108 MHz | same |
| Transmit power | MR300xU up to 10 W PEP; MR300xH up to 20 W PEP on HF and 10 W PEP on VHF | 10 W on both |
| HF | skywave beyond line of sight | below 30 MHz the MR3000H behaves like VHF: ACRE2 doesn't model HF propagation |
| Modes | open and secure voice and data, frequency hopping | FM voice, unencrypted, no hopping |
| Look | the U and H models look the same | one model for both |
| Antenna | | 1.23 m whip with the gain of ACRE2's Harris whip (30-514 MHz); swappable (see Antennas) |
| Battery | | 12 hours receiving, a CBA setting (*Estimate*) |
| Receiver | | SINAD -117 dBm, sensitivity -117 to -50 dBm (gameplay: like ACRE2's manpacks) |
| Vehicle installation | shock-mounted vehicle mount with amplifier and filter unit | rack with ACRE2's vehicle whip; the mounted manpack transmits 50 W (*Estimate*) |

Sources: [R&S M3TR brochure (5213.9228.12)](https://scdn.rohde-schwarz.com/ur/pws/dl_downloads/dl_common_library/dl_brochures_and_datasheets/pdf_1/M3TR_bro_en_5213-9228-12_v0700_120dpi.pdf), [R&S M3TR product page](https://www.rohde-schwarz.com/us/product/m3tr-productstartpage_63493-10287.html), [R&S M3TR product page (Korean, H model power and ranges)](https://www.rohde-schwarz.com/kr/product/m3tr-productstartpage_63493-10287.html).
