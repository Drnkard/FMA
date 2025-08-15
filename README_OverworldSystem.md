# 🗺️ Overworld Map & Item Breakdown System

## Overview

This system adds a complete overworld map where players can break down natural features, gather resources, and build structures that attract villagers. It integrates seamlessly with the existing transmutation circle system.

## 🧪 Item Breakdown System

### Purpose
Allows players to break down crafted items and structures back into their component elements using the transmutation circle.

### How It Works
1. **Breakdown Recipes**: Each item has a predefined breakdown recipe
2. **Circle Integration**: Use the transmutation circle to break down items
3. **Element Recovery**: Get back the base elements used to create the item

### Breakdown Recipes

#### Basic Items
- **Stone Block** → Earth + Earth
- **Iron Ingot** → Metal + Metal  
- **Glass Shard** → Earth + Fire
- **Steam Jet** → Water + Fire
- **Wood Plank** → Organic + Organic
- **Bronze Alloy** → Metal + Copper
- **Living Seed** → Organic + Life
- **Healing Salve** → Water + Life + Organic
- **Energy Crystal** → Fire + Void
- **Wind Turbine** → Metal + Air

#### Structures
- **Campfire** → Fire + Fire + Organic
- **Water Well** → Earth + Earth + Water + Water
- **Wooden Hut** → Organic + Organic + Organic + Life
- **Blacksmith Forge** → Earth ×4 + Fire + Metal ×2
- **Farm Plot** → Organic ×3 + Water ×2 + Life
- **Marketplace** → Organic ×3 + Earth ×3 + Air
- **Alchemy Laboratory** → Earth ×6 + Fire + Void
- **Town Hall** → Earth ×10 + Metal ×4 + Life ×3
- **Watchtower** → Organic ×5 + Metal ×2 + Air

### Usage
1. Complete a transmutation circle
2. Drag an item from inventory onto the circle
3. The item breaks down into its component elements
4. Elements are added to your inventory

## 🗺️ Overworld Map System

### Map Features
- **20×15 tile grid** with procedurally generated terrain
- **6 tile types**: Forest, Mountain, Lake, River, Grassland, Empty
- **Resource gathering** from natural features
- **Structure building** on cleared tiles
- **Villager attraction** based on structures

### Tile Types & Resources

#### Forest 🌲
- **Resources**: Organic ×3
- **Color**: Dark Green
- **Villager Attraction**: None (must be cleared)

#### Mountain ⛰️
- **Resources**: Earth ×3 + Metal
- **Color**: Brown
- **Villager Attraction**: None (must be cleared)

#### Lake 🌊
- **Resources**: Water ×3
- **Color**: Blue
- **Villager Attraction**: None (must be cleared)

#### River 🌊
- **Resources**: Water ×2
- **Color**: Light Blue
- **Villager Attraction**: None (must be cleared)

#### Grassland 🌱
- **Resources**: Organic + Earth
- **Color**: Light Green
- **Villager Attraction**: None (starting area)

#### Empty 🟦
- **Resources**: None
- **Color**: Gray
- **Villager Attraction**: Structures can be built here

### Structure Building

#### Available Structures
1. **Campfire** 🔥
   - **Requirements**: Fire + Fire + Organic
   - **Attracts**: Traveler
   - **Purpose**: Basic shelter and warmth

2. **Water Well** 💧
   - **Requirements**: Earth + Earth + Water + Water
   - **Attracts**: Settler
   - **Purpose**: Water supply for villagers

3. **Wooden Hut** 🏠
   - **Requirements**: Organic ×3 + Life
   - **Attracts**: Villager
   - **Purpose**: Basic housing

4. **Blacksmith Forge** ⚒️
   - **Requirements**: Earth ×4 + Fire + Metal ×2
   - **Attracts**: Blacksmith
   - **Purpose**: Metalworking and tools

5. **Farm Plot** 🌾
   - **Requirements**: Organic ×3 + Water ×2 + Life
   - **Attracts**: Farmer
   - **Purpose**: Food production

6. **Marketplace** 🏛️
   - **Requirements**: Organic ×3 + Earth ×3 + Air
   - **Attracts**: Merchant
   - **Purpose**: Trade and commerce

7. **Alchemy Laboratory** ⚗️
   - **Requirements**: Earth ×6 + Fire + Void
   - **Attracts**: Alchemist
   - **Purpose**: Advanced transmutation research

8. **Town Hall** 🏰
   - **Requirements**: Earth ×10 + Metal ×4 + Life ×3
   - **Attracts**: Mayor
   - **Purpose**: Village governance and planning

9. **Watchtower** 🗼
   - **Requirements**: Organic ×5 + Metal ×2 + Air
   - **Attracts**: Guard
   - **Purpose**: Village defense and surveillance

### Villager Types

#### Traveler 🚶
- **Attracted by**: Campfire
- **Role**: Basic villager, can help with simple tasks

#### Settler 🏘️
- **Attracted by**: Water Well
- **Role**: Establishes permanent residence

#### Villager 👥
- **Attracted by**: Wooden Hut
- **Role**: Basic community member

#### Blacksmith 🔨
- **Attracted by**: Blacksmith Forge
- **Role**: Crafts tools and metal items

#### Farmer 🌾
- **Attracted by**: Farm Plot
- **Role**: Grows food and manages agriculture

#### Merchant 💰
- **Attracted by**: Marketplace
- **Role**: Handles trade and commerce

#### Alchemist 🧪
- **Attracted by**: Alchemy Laboratory
- **Role**: Advanced transmutation research

#### Mayor 👑
- **Attracted by**: Town Hall
- **Role**: Village leadership and governance

#### Guard 🛡️
- **Attracted by**: Watchtower
- **Role**: Village defense and security

## 🎮 Gameplay Loop

### 1. Resource Gathering
1. **Explore the map** to find natural features
2. **Gather resources** from forests, mountains, lakes, etc.
3. **Use transmutation circles** to create basic elements

### 2. Crafting & Building
1. **Craft items** using the transmutation system
2. **Break down items** to recover elements when needed
3. **Clear map tiles** to make space for structures
4. **Build structures** using gathered resources

### 3. Village Development
1. **Attract villagers** by building appropriate structures
2. **Expand your village** with more buildings
3. **Manage resources** between crafting and building
4. **Create a thriving community**

## 🖥️ UI System

### Overworld UI Components

#### Tile Info Panel
- Shows selected tile information
- Displays tile type, structure, villagers, and resources
- Appears when clicking on map tiles

#### Structure Panel
- Lists available structures for building
- Only appears when selecting empty tiles
- Shows structure requirements and costs

#### Breakdown Panel
- Lists items that can be broken down
- Shows breakdown results
- Integrates with inventory system

#### Village Info Panel
- Displays village statistics
- Shows structure counts and villager populations
- Tracks village development progress

### Controls
- **Left Click**: Select map tiles
- **Structure Buttons**: Build structures on empty tiles
- **Breakdown Buttons**: Break down items into elements
- **Drag & Drop**: Move items between systems

## 🔧 Technical Implementation

### Key Scripts
- **`ItemBreakdownSystem.gd`**: Handles item breakdown logic
- **`OverworldMap.gd`**: Manages map generation and tile interactions
- **`OverworldUI.gd`**: Controls user interface for map interactions
- **`GameManager.gd`**: Integrates all systems together

### Data Structures
- **Tile Class**: Stores tile type, structure, villagers, and resources
- **Breakdown Recipes**: Dictionary mapping items to element arrays
- **Structure Types**: Enum defining all available structures
- **Villager Types**: Enum defining all villager roles

### Signals & Events
- **`item_broken_down`**: Emitted when item breakdown succeeds
- **`breakdown_failed`**: Emitted when breakdown cannot be performed
- **`tile_cleared`**: Emitted when natural feature is cleared
- **`structure_built`**: Emitted when structure is successfully built
- **`villager_attracted`**: Emitted when villager is attracted to structure

## 🎯 Game Balance

### Resource Economy
- **Natural features** provide limited resources
- **Structures** require significant resource investment
- **Breakdown system** allows resource recovery
- **Villager attraction** provides long-term benefits

### Progression Path
1. **Early Game**: Gather basic resources, craft simple items
2. **Mid Game**: Build basic structures, attract first villagers
3. **Late Game**: Construct advanced buildings, manage large village
4. **End Game**: Complete village with all structure types

### Strategic Considerations
- **Resource management** between crafting and building
- **Tile clearing** prioritization based on needed resources
- **Structure placement** for optimal villager attraction
- **Breakdown timing** for resource recovery

## 🚀 Future Enhancements

### Potential Additions
- **Villager AI**: Villagers perform tasks and contribute to village
- **Resource Regeneration**: Natural features slowly regrow resources
- **Weather System**: Affects resource availability and villager behavior
- **Trade System**: Villagers trade resources and items
- **Quest System**: Villagers request specific items or structures
- **Combat System**: Defend village from threats
- **Technology Tree**: Unlock new structures and capabilities

### Advanced Features
- **Multiplayer Support**: Collaborative village building
- **Save/Load System**: Persistent village state
- **Modding Support**: Custom structures and villagers
- **Achievement System**: Goals and milestones
- **Statistics Tracking**: Detailed village analytics

## 📝 Usage Examples

### Basic Workflow
```
1. Draw transmutation circle
2. Add Fire + Fire + Organic → Create Campfire
3. Click on map tile → Select empty space
4. Click "Campfire" button → Build structure
5. Traveler villager arrives at campfire
6. Break down Campfire → Recover Fire + Fire + Organic
```

### Advanced Strategy
```
1. Clear forest tiles for Organic resources
2. Clear mountain tiles for Earth and Metal
3. Craft multiple basic items
4. Build Water Well to attract Settler
5. Build Wooden Hut to attract Villager
6. Expand village with more structures
7. Manage resource flow between systems
```

This system creates a rich, interconnected gameplay experience that combines resource management, crafting, building, and village development into a cohesive whole! 🏰✨

