# No More Pointless Quests

A small **Battle Brothers** mod that removes the low-value contracts from the contract pool and makes caravan escorts worth taking.

---

## Features

- **Deliver Item** contracts are no longer offered (northern settlements and southern city states)
- **Discover Location** contracts are no longer offered (northern settlements)
- With **Crock Pot**: its southern villages no longer offer **Deliver Item** or **Discover Location** either
- **Escort Caravan** contracts always get an **extra ambush**: the attackers are spawned as soon as the caravan sets out, on top of vanilla's usual encounter

Removed contracts are not swapped one for one. A town draws its next contract from the ones it can still offer, so its board fills up with those instead.
Contracts that are already active, or already on a notice board, are not affected.

---

## Requirements

- Modern Hooks
- Modding Standards and Utilities (MSU)
- Made for Reforged (loads after it)
- Optional: Crock Pot (supported, not required)

## Installation

Download the zip from the latest [release](../../releases) and put it (unextracted) into the game's `data` folder.
The mod is **safe to add to or remove from an existing savegame**.

---

## Changelog

**0.3.0**
- Crock Pot support: its southern villages no longer offer Deliver Item or Discover Location

**0.2.0**
- Fixed: the mod loaded *before* Reforged/MSU instead of after them
- Only requires MSU and Reforged
- In-game update notifications via MSU
- Code cleanup and comments

**0.1.0**
- First version
