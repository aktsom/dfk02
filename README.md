# dfk02
norns mod for dragonframe numlock pad

# dfk02

A lightweight, set-and-forget **monome norns** mod that turns a **Dragonframe USB Keypad Controller (model DFK02)** into a virtual MIDI controller for parameter mapping and scale-quantized note triggering.

## Features

* **Universal MIDI Mapping:** Converts all 17 physical keypad buttons into virtual MIDI CC messages (`0`/`127`) so any button can be mapped natively via norns' `PARAMETERS > MAP` learn mode.
* **Scale-Quantized Note Mode:** Play melodies or trigger drum/sample racks across 13 built-in scales (`Chromatic`, `Major`, `Natural Minor`, `Dorian`, `Phrygian`, `Lydian`, `Mixolydian`, `Locrian`, `Major Pentatonic`, `Minor Pentatonic`, `Harmonic Minor`, `Melodic Minor`, `Whole Tone`).
* **Bottom-to-Top Grid Layout:** Ordered from lowest note/CC at the bottom-left (`0`) up to highest at the top-right (`Backspace`).
* **Momentary & Toggle Modes:** Use buttons as momentary triggers or latching toggles.
* **Persistent Global Config:** Settings save automatically to `dust/data/dfk02/config.lua` and reload on every boot across all scripts.

## Hardware Setup

1. Plug the **DFK02** into any USB port on your norns.
2. Ensure **NumLock is ON** on the keypad so all 17 buttons (including the center `5` key) transmit events.
3. *(Optional)* Verify it appears under `SYSTEM > DEVICES > HID`.

## Installation

1. Open **Maiden** in your browser (`http://norns.local`).
2. Open the **Project Manager** (plug/book icon in the left sidebar) and paste this repository's GitHub URL to install.
3. On norns, navigate to `SYSTEM > MODS`, highlight **`DFK02`**, and turn `E3` to enable (`+`).
4. Select `SYSTEM > RESTART`.

## Mod Menu Controls (`SYSTEM > MODS > DFK02`)

* **`E2`:** Select parameter row (`Preset`, `Ch / Port`, `Action`, `Range` / `Root & Oct`, `Scale`, `Velocity`)
* **`E3`:** Adjust selected value
* **`K3 + E3`:** Adjust secondary value (`Port` on `Ch / Port`, or `Octave` on `Root / Oct`)
* **`K2`:** Exit mod menu
