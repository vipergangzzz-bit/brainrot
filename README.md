# Brainrot police

Roblox script for place ID `106848769832476`.

## Loadstring

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/vipergangzzz-bit/brainrot/main/readable.lua?cb="..os.time()))()
```

The `?cb=` cache buster makes sure your executor always fetches the latest version instead of an old cached copy.

## Features

- **WalkSpeed** slider (16-800)
- **Instant Steal** toggle:
  - clones a glass ghost you can move freely
  - keeps your real character pinned in place
  - snaps your real character to the ghost when a `Delivered!` toast appears
  - checks your hotbar/backpack afterwards and notifies `stolen: <item>` or `failed: <item>`
  - never retries the same item name
- **Zones** tab: lists nearby guards and teleports to the selected one
- **Misc** tab: Remote Spy, Dex Explorer, Infinite Yield, and hide the "Gameplay Paused" popup
- **Settings** tab: Fluent config save/load via SaveManager and InterfaceManager
- Game detector notification on load; Instant Steal is disabled outside the supported place ID

## Controls

- `RightCtrl` minimizes the UI
- Click the Misc buttons to load the third-party scripts
- Toggle Instant Steal, then walk around as the ghost until the delivery text appears

## Files

- `readable.lua` - the main readable script (this is what the loadstring runs)
- `steal.a.dumpling.lua` - same script kept in sync
- `loader.lua` - one-line loader pointing at the pinned commit version
