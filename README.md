# Digipixel

**Digipixel** is a Luanti mod that adds programmable pixel nodes compatible with Digilines. Each node can display one of 16 binary states (`0000`–`1111`). It also includes an **Auto Learner** node to automatically assign addresses to a chain of adjacent pixels.

## Installation

Place the `digipixel` folder in your `minetest/mods/` directory and enable it for your world.

## Crafting

**Digipixel Node (0000)**

```text
default:glass default:glass
default:glass default:glass
```

**Auto Learner Node**

```text
digipixel:pixel digipixel:pixel
digipixel:pixel digipixel:pixel
```

*(or use any 2×2 block of Digipixels as input for simplicity)*

## Usage Example (LuaController)

Control a single pixel using Digilines and a LuaController:

```lua
local channel = "pixel"

-- Set pixel at address "1" to "1010"
digiline_send(channel, {{address = "1", value = "1010"}})

-- Update multiple pixels at once
digiline_send(channel, {
    {address = "0", value = "1010"},
    {address = "1", value = "0110"},
    {address = "2", value = "1111"},
})
```

**Auto Learner**

* Place the **Auto Learner** next to a chain / screen of Digipixels to automatically assign sequential addresses.

## License

[MIT License](LICENSE)