# dfk02

A monome norns background mod that turns a Dragonframe keypad into a virtual MIDI controller for mapping parameters and triggering scale notes.

## Highlights

* **Dual Modes:** Switch between parameter mapping and note playing without losing your custom button settings.
* **Per-Button Actions:** Configure each of the 17 buttons individually to behave as momentary, latching toggle, or alternating dual-CC triggers.
* **Scale Locking:** Quantize notes across 13 built-in musical scales with adjustable root note, octave, and velocity.
* **Bottom-to-Top Layout:** Orders buttons sequentially from the bottom-left key (`0`) up to the top-right key (`Backspace`).
* **Auto-Save Config:** Stores your preferences globally so they reload automatically across all scripts and reboots.

## Setup

1. Connect the keypad to a USB port on your norns and turn **NumLock ON** so all 17 keys register.
2. In Maiden's Project Manager, install using your [dfk02 GitHub repository](https://github.com "aktsom dfk02 repository").
3. On norns, open `SYSTEM > MODS`, enable **`DFK02`** (`+`), and run `SYSTEM > RESTART`.
4. Confirm a virtual device is assigned to your chosen MIDI port under `SYSTEM > DEVICES > MIDI`.

## Menu Controls (`SYSTEM > MODS > DFK02`)

* **`E2`:** Highlight a setting row.
* **`E3`:** Change the active setting.
* **`K3 + E3`:** Adjust secondary options (MIDI port, key index, octave, or reset all keys on the `Mode` row).
* **`K2`:** Close the mod menu.
