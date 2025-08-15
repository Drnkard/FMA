# Scene Switching System

This document describes how to switch between different scenes in the game.

## Overview

The game supports switching between two main scenes:
- **Transmutation Scene**: For alchemy and crafting
- **Overworld Scene**: For map exploration and resource gathering

## How to Switch Scenes

### Method 1: HUD Buttons
The HUD contains a clean, functional interface with:
- **⚗️ Transmutation**: Switch to the transmutation scene
- **🗺️ Overworld**: Switch to the overworld scene

### Method 2: Keyboard Shortcuts
- **Key 1**: Switch to transmutation scene
- **Key 2**: Switch to overworld scene

## New HUD Design

The HUD has been completely redesigned with a clean, functional layout:

### Top Bar
- **Scene Switching**: Clear buttons to switch between scenes
- **Current Scene Status**: Shows which scene is currently active
- **Inventory Count**: Displays the number of items in inventory

### Bottom Bar
- **🎒 Inventory**: Open/close inventory (Key: I)
- **💾 Save**: Save the current game state (Key: S)
- **❌ Quit**: Quit the game (Key: Q)

### Features
- **Full Width Layout**: Uses the full screen width for better organization
- **Clear Visual Hierarchy**: Separates scene switching from quick actions
- **Status Information**: Always shows current scene and inventory count
- **Tooltips**: Hover over buttons to see keyboard shortcuts
- **Notifications**: Visual feedback for all actions

## Scene Features

### Transmutation Scene
- Alchemy circle for combining elements
- Element drag and drop system
- Recipe book and crafting interface
- Inventory management

### Overworld Scene
- Procedurally generated map
- Tile breakdown system
- Structure building
- Resource gathering
- Village management

## Technical Implementation

### Scene Files
- `Scenes/TransmutationGame.tscn`: Transmutation scene
- `Scenes/OverworldGame.tscn`: Overworld scene

### Key Components
- `GameManager.gd`: Handles scene switching logic and HUD interactions
- `HUDUI.gd`: Provides clean, functional interface
- `UIManager.gd`: Simplified UI state management

### Scene State Persistence
The game state (inventory, recipes, etc.) is preserved when switching between scenes using the singleton `GameState` class.

## Usage Tips

1. **Resource Gathering**: Use the overworld scene to gather resources by breaking down tiles
2. **Crafting**: Switch to the transmutation scene to combine resources into new items
3. **Quick Switching**: Use keyboard shortcuts (1 and 2) for fast scene switching
4. **Visual Feedback**: The HUD shows which scene is currently active through button highlighting
5. **Quick Actions**: Use I, S, Q keys for inventory, save, and quit functions

## Improvements Made

- **Removed Complex Menu System**: Eliminated the confusing menu stack and mode switching
- **Direct Action Buttons**: All important functions are now directly accessible
- **Better Layout**: Full-width design with clear visual separation
- **Simplified Code**: Removed unnecessary complexity from UI management
- **Improved Usability**: All functions are now one click away

## Future Enhancements

- Smooth transition animations between scenes
- Scene-specific UI layouts
- Save/load functionality for scene state
- Additional scenes (dungeons, shops, etc.)
- Customizable HUD layout
