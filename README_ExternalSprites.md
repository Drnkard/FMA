# External Sprite System

This document explains how to use external sprite images for the overworld map tiles and structures.

## Overview

The overworld map now supports loading external sprite images from the `Assets/Sprites/` folder instead of using generated colored rectangles. This provides better visual quality and allows for custom artwork.

## Required Sprite Files

Place the following sprite images in the `Assets/Sprites/` folder:

### Tile Sprites (64x64 pixels recommended)
- `Empty.png` - Empty/cleared tiles
- `Forest.png` - Forest tiles
- `Mountain.png` - Mountain tiles
- `Lake.png` - Lake tiles
- `River.png` - River tiles
- `Grassland.png` - Grassland tiles

### Structure Sprites (64x64 pixels recommended)
- `Campfire.png` - Campfire structure
- `WaterWell.png` - Water well structure
- `WoodenHut.png` - Wooden hut structure
- `BlacksmithForge.png` - Blacksmith forge structure
- `FarmPlot.png` - Farm plot structure
- `Marketplace.png` - Marketplace structure
- `AlchemyLab.png` - Alchemy laboratory structure
- `TownHall.png` - Town hall structure
- `Watchtower.png` - Watchtower structure

### Player Sprite (64x64 pixels recommended)
- `Player.png` - Player character sprite

## Generating Placeholder Sprites

If you don't have custom artwork yet, you can generate placeholder sprites for testing:

1. Open the `SpriteGenerator.tscn` scene in Godot
2. Edit the `SpriteGenerator.gd` script
3. Uncomment the line `generate_placeholder_sprites()` in the `_ready()` function
4. Run the scene to generate basic placeholder sprites

## Fallback System

The system includes a robust fallback mechanism:

1. **Primary**: Load external sprite images from `Assets/Sprites/`
2. **Fallback**: If a sprite fails to load, generate a colored rectangle with the appropriate color
3. **Error Handling**: Console messages indicate which sprites loaded successfully and which failed

## Sprite Requirements

- **Format**: PNG (recommended for transparency support)
- **Size**: 64x64 pixels (matches the tile_size in OverworldMap)
- **Transparency**: Supported for structures and player sprite
- **Color Space**: RGB/RGBA

## Customization

### Adding New Tile Types
1. Add the new tile type to the `TileType` enum in `OverworldMap.gd`
2. Add the sprite path to the `sprite_paths` dictionary in `_load_tile_sprites()`
3. Add a fallback color in `_get_tile_color()`

### Adding New Structure Types
1. Add the new structure type to the `StructureType` enum in `OverworldMap.gd`
2. Add the sprite path to the `sprite_paths` dictionary in `_load_structure_sprites()`
3. Add fallback color and symbol in `_get_structure_color()` and `_get_structure_symbol()`

## Performance Considerations

- Sprites are loaded once when the map is initialized
- All sprites are cached in memory for fast rendering
- Failed sprite loads fall back to generated textures automatically
- No performance impact during gameplay

## Troubleshooting

### Sprites Not Loading
- Check that the file paths are correct
- Ensure sprite files are in the `Assets/Sprites/` folder
- Verify file names match exactly (case-sensitive)
- Check console output for error messages

### Visual Issues
- Ensure sprites are 64x64 pixels for best results
- Check that PNG files are not corrupted
- Verify transparency is working correctly

### Performance Issues
- Optimize sprite file sizes
- Consider using texture atlases for many sprites
- Ensure sprites are power-of-2 dimensions if possible

## Example Usage

```gdscript
# The system automatically loads sprites when OverworldMap is ready
var map = OverworldMap.new()
add_child(map)
# Sprites will be loaded automatically in _setup_visuals()
```

## Migration from Old System

The old system that generated colored rectangles is still available as fallback. The new system:

1. Attempts to load external sprites first
2. Falls back to generated textures if loading fails
3. Maintains the same API and functionality
4. Provides better visual quality when sprites are available

No changes to existing code are required - the system is backward compatible.
