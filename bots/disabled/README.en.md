[Русский](README.md) | [English](README.en.md)

# Disabled modes

This folder holds mode scripts that the project author keeps disabled.
In the original archive they had a `--` prefix in the filename (e.g. `--mode_item_generic.lua`) — Dota 2 loads modes only by exact filenames in the root of the `bots/` folder, so such files were never executed. Here they are stored without the prefix, in a separate folder.

| File | What it does |
| --- | --- |
| `mode_evasive_maneuvers_generic.lua` | Disables the evasion mode (`BOT_MODE_EVASIVE_MANEUVERS`) when Shadow Shaman wards are nearby |
| `mode_item_generic.lua` | Fully disables the standard item pickup mode (`BOT_MODE_ITEM`) |
| `mode_wisdom_shrine_generic.lua` | Restricts trips to the Shrine of Wisdom (don't go alone, at low HP, while taking damage, etc.) |

## How to enable a mode

Move (or copy) the desired file from `bots/disabled/` into the root of `bots/` — next to the other `mode_*_generic.lua` files. The game will pick it up on the next lobby launch.

## How to disable it again

Return the file to this folder (or add the `--` prefix to the filename while keeping it in the root of `bots/`).