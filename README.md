# Placement System

Grid-based building placement for Roblox with a live preview and server checks.

<!-- TODO: add a GIF or video here -->

## Features

- Ghost preview that snaps to a grid and centers odd-sized objects.
- Collision checks with `GetPartBoundsInBox` in a `PlacementValidator` shared by client and server.
- Every placement is checked again on the server before the object is created.
- Hitboxes are taken from the model or generated from its bounding box.
- Placeable objects listed in a single data module.
- Small custom module loader, no framework needed.

## Structure

```
src/
  server/Services/   PlacementService
  client/            PlacementController, Ghost, PlacementGui
  shared/            PlaceablesData, GridUtils, ModelUtils, PlacementValidator
```

## Tech

- Typed Luau
- [Rojo](https://rojo.space) for the project

## Running it

You need [Rokit](https://github.com/rojo-rbx/rokit) to install Rojo.

```bash
rokit install
rojo build -o PlacementSystem.rbxl
rojo serve
```

Open `PlacementSystem.rbxl` in Roblox Studio and connect the Rojo plugin.
