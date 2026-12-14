# No More Pointless Quests

A small **Battle Brothers** mod that removes the low-value contracts from the contract pool and makes caravan escorts worth taking.

---

## Features

- **Deliver Item** contracts are no longer offered (northern settlements and southern city states)
- **Discover Location** contracts are no longer offered (northern settlements)
- With **Crock Pot**: its southern villages no longer offer **Deliver Item** or **Discover Location** either
- **Escort Caravan** contracts get **one ambush per skull**: 1 skull 1 ambush, 2 skulls 2, 3 skulls 3, and a 4th on trips of 6 days or more
  - The first ambush sets out with the caravan, the others come along the road, each one ahead of the caravan and only once the last one is dealt with
  - All at full strength. A noble patrol (stolen goods) or vampires on the way count as one of them
  - The ambushers come from the nearest enemy camp. Fixes a vanilla bug that sent goblins and orcs from anywhere on the map
  - No goblin or orc ambushes in the first 20 days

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

**0.4.0**
- Escort Caravan: one ambush per skull (a 4th on 6+ day trips), spread along the road, at full strength
- Escort Caravan: ambushers come from the nearest enemy camp (vanilla bug fix: goblins and orcs came from anywhere), and no goblins or orcs in the first 20 days
- Escort Caravan: no more doubled ambush at the start of the trip

**0.3.0**
- Crock Pot support: its southern villages no longer offer Deliver Item or Discover Location

**0.2.0**
- Fixed: the mod loaded *before* Reforged/MSU instead of after them
- Only requires MSU and Reforged
- In-game update notifications via MSU
- Code cleanup and comments

**0.1.0**
- First version
