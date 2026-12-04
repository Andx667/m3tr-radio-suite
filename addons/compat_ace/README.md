# m3trs_compat_ace

Adds an optional ACE Arsenal category for M3TRS inventory items. The category is registered on
clients after CBA settings initialize, and only when its setting is enabled. ACE's public
`ace_arsenal_fnc_addRightPanelButton` API places the category in the right panel for container
items; ACE does not expose a public API for adding a main left-panel category.

The item list is collected from visible M3TRS classes in `CfgWeapons` and `CfgMagazines`.
