extends Node2D
class_name OverworldMap

signal tile_cleared(position: Vector2i, tile_type: String)
signal structure_built(position: Vector2i, structure: String)
signal villager_attracted(structure: String, villager_type: String)

# Map dimensions
@export var map_width: int = 20
@export var map_height: int = 15
@export var tile_size: int = 64

# Tile types
enum TileType {
	EMPTY,
	FOREST,
	MOUNTAIN,
	LAKE,
	RIVER,
	GRASSLAND,
	EXHAUSTED_FOREST,
	EXHAUSTED_MOUNTAIN,
	EXHAUSTED_LAKE,
	EXHAUSTED_RIVER,
	EXHAUSTED_GRASSLAND
}

# Structure types
enum StructureType {
	NONE,
	CAMPFIRE,
	WATER_WELL,
	WOODEN_HUT,
	BLACKSMITH_FORGE,
	FARM_PLOT,
	MARKETPLACE,
	ALCHEMY_LABORATORY,
	TOWN_HALL,
	WATCHTOWER
}

# Tile data structure
class Tile:
	var type: TileType
	var structure: StructureType
	var villagers: Array[String] = []
	var resources: Array[String] = []
	
	func _init(tile_type: TileType):
		type = tile_type
		structure = StructureType.NONE
		
		# Set resources based on tile type
		match type:
			TileType.FOREST:
				resources = ["Organic", "Organic", "Organic"]
			TileType.MOUNTAIN:
				resources = ["Earth", "Earth", "Earth", "Metal"]
			TileType.LAKE:
				resources = ["Water", "Water", "Water"]
			TileType.RIVER:
				resources = ["Water", "Water"]
			TileType.GRASSLAND:
				resources = ["Organic", "Earth"]

# Map data
var map_tiles: Array[Array] = []
var player_position: Vector2i = Vector2i(10, 7)  # Center of map

# Visual elements
var tile_sprites: Dictionary = {}
var structure_sprites: Dictionary = {}
var villager_sprites: Dictionary = {}

func _ready():
	_generate_map()
	_setup_visuals()
	_setup_map_view()
	_draw_map()

func _setup_map_view():
	"""Configure the map view for seamless rendering"""
	# Ensure the map view is properly configured
	# This helps prevent gaps between sprites
	pass

# Camera system removed to prevent UI scaling issues

func _generate_map():
	"""Generate a logical map with clustered features and connected rivers"""
	var rng = RandomNumberGenerator.new()
	
	# Use current time as seed for procedural generation
	var current_time = Time.get_unix_time_from_system()
	var random_seed = int(current_time) + randi()  # Combine time with random number
	rng.seed = random_seed
	
	print("Generated map with seed: ", random_seed)
	
	# Initialize map with grassland base
	map_tiles = []
	for y in range(map_height):
		var row: Array = []
		for x in range(map_width):
			row.append(Tile.new(TileType.GRASSLAND))
		map_tiles.append(row)
	
	# Generate mountain ranges
	_generate_mountain_ranges(rng)
	
	# Generate clustered lakes
	_generate_lake_clusters(rng)
	
	# Generate connected river systems
	_generate_river_systems(rng)
	
	# Generate forest areas
	_generate_forest_areas(rng)
	
	# Ensure player starting position is grassland
	map_tiles[player_position.y][player_position.x] = Tile.new(TileType.GRASSLAND)
	
	# Guarantee minimum resources for crafting
	_guarantee_minimum_resources(rng)

func _generate_mountain_ranges(rng: RandomNumberGenerator):
	"""Generate mountain ranges in logical locations"""
	var num_ranges = rng.randi_range(1, 5)  # More variation in number of ranges
	
	for i in range(num_ranges):
		var start_x = rng.randi_range(2, map_width - 3)
		var start_y = rng.randi_range(2, map_height - 3)
		var length = rng.randi_range(6, 18)  # More variation in mountain range length
		var direction = rng.randi_range(0, 3)  # 0=horizontal, 1=vertical, 2=diagonal1, 3=diagonal2
		
		# Create mountain range
		for j in range(length):
			var x = start_x
			var y = start_y
			
			match direction:
				0:  # Horizontal
					x = start_x + j
					y = start_y + rng.randi_range(-1, 1)
				1:  # Vertical
					x = start_x + rng.randi_range(-1, 1)
					y = start_y + j
				2:  # Diagonal 1
					x = start_x + j
					y = start_y + j
				3:  # Diagonal 2
					x = start_x + j
					y = start_y - j
			
			if _is_valid_position(Vector2i(x, y)):
				map_tiles[y][x] = Tile.new(TileType.MOUNTAIN)

func _generate_lake_clusters(rng: RandomNumberGenerator):
	"""Generate clusters of lakes in logical locations"""
	var num_clusters = rng.randi_range(2, 8)  # More variation in number of lake clusters
	
	for i in range(num_clusters):
		var center_x = rng.randi_range(3, map_width - 4)
		var center_y = rng.randi_range(3, map_height - 4)
		var cluster_size = rng.randi_range(1, 5)  # More variation in lake cluster size
		
		# Create lake cluster
		for dx in range(-cluster_size, cluster_size + 1):
			for dy in range(-cluster_size, cluster_size + 1):
				var x = center_x + dx
				var y = center_y + dy
				
				if _is_valid_position(Vector2i(x, y)):
					var distance = sqrt(dx * dx + dy * dy)
					var lake_chance = 1.0 - (distance / cluster_size)
					
					if rng.randf() < lake_chance * rng.randf_range(0.6, 1.0):  # Variable lake density
						map_tiles[y][x] = Tile.new(TileType.LAKE)

func _generate_river_systems(rng: RandomNumberGenerator):
	"""Generate connected river systems that flow from mountains to lakes"""
	var num_rivers = rng.randi_range(1, 6)  # More variation in number of rivers
	
	for i in range(num_rivers):
		# Find mountain source
		var source_pos = _find_mountain_source(rng)
		if source_pos == Vector2i(-1, -1):
			continue
		
		# Find lake destination
		var dest_pos = _find_lake_destination(rng)
		if dest_pos == Vector2i(-1, -1):
			continue
		
		# Create river path
		_create_river_path(source_pos, dest_pos, rng)

func _find_mountain_source(rng: RandomNumberGenerator) -> Vector2i:
	"""Find a mountain tile to serve as river source"""
	var attempts = 0
	while attempts < 50:
		var x = rng.randi_range(0, map_width - 1)
		var y = rng.randi_range(0, map_height - 1)
		
		if map_tiles[y][x].type == TileType.MOUNTAIN:
			return Vector2i(x, y)
		
		attempts += 1
	return Vector2i(-1, -1)

func _find_lake_destination(rng: RandomNumberGenerator) -> Vector2i:
	"""Find a lake tile to serve as river destination"""
	var attempts = 0
	while attempts < 50:
		var x = rng.randi_range(0, map_width - 1)
		var y = rng.randi_range(0, map_height - 1)
		
		if map_tiles[y][x].type == TileType.LAKE:
			return Vector2i(x, y)
		
		attempts += 1
	return Vector2i(-1, -1)

func _create_river_path(source: Vector2i, destination: Vector2i, rng: RandomNumberGenerator):
	"""Create a river path from source to destination"""
	var current = source
	var path = [current]
	
	while current != destination and path.size() < 50:
		var direction = _get_direction_to(current, destination)
		
		# Add some randomness to make rivers meander
		if rng.randf() < 0.4:  # Increased meandering chance
			direction = Vector2i(rng.randi_range(-1, 1), rng.randi_range(-1, 1))
		
		var next_pos = current + direction
		
		if _is_valid_position(next_pos):
			current = next_pos
			path.append(current)
			
			# Place river tile
			if map_tiles[current.y][current.x].type != TileType.LAKE:
				map_tiles[current.y][current.x] = Tile.new(TileType.RIVER)
		else:
			break

func _get_direction_to(from_pos: Vector2i, to_pos: Vector2i) -> Vector2i:
	"""Get the direction vector from one position to another"""
	var diff = to_pos - from_pos
	var direction = Vector2i(0, 0)
	
	if diff.x > 0:
		direction.x = 1
	elif diff.x < 0:
		direction.x = -1
	
	if diff.y > 0:
		direction.y = 1
	elif diff.y < 0:
		direction.y = -1
	
	return direction

func _generate_forest_areas(rng: RandomNumberGenerator):
	"""Generate forest areas in logical locations (near water, away from mountains)"""
	var num_forests = rng.randi_range(3, 10)  # More variation in number of forest areas
	
	for i in range(num_forests):
		var center_x = rng.randi_range(2, map_width - 3)
		var center_y = rng.randi_range(2, map_height - 3)
		var forest_size = rng.randi_range(2, 8)  # More variation in forest size
		
		# Create forest area
		for dx in range(-forest_size, forest_size + 1):
			for dy in range(-forest_size, forest_size + 1):
				var x = center_x + dx
				var y = center_y + dy
				
				if _is_valid_position(Vector2i(x, y)):
					var distance = sqrt(dx * dx + dy * dy)
					var forest_chance = 1.0 - (distance / forest_size)
					
					# Prefer forest near water, avoid mountains
					var near_water = _is_near_water(x, y)
					var near_mountain = _is_near_mountain(x, y)
					
					if near_water:
						forest_chance *= 1.5
					if near_mountain:
						forest_chance *= 0.3
					
					if rng.randf() < forest_chance * 0.7 and map_tiles[y][x].type == TileType.GRASSLAND:
						map_tiles[y][x] = Tile.new(TileType.FOREST)

func _is_near_water(x: int, y: int) -> bool:
	"""Check if a position is near water (lake or river)"""
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			var check_x = x + dx
			var check_y = y + dy
			
			if _is_valid_position(Vector2i(check_x, check_y)):
				var tile_type = map_tiles[check_y][check_x].type
				if tile_type == TileType.LAKE or tile_type == TileType.RIVER:
					return true
	return false

func _is_near_mountain(x: int, y: int) -> bool:
	"""Check if a position is near mountains"""
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var check_x = x + dx
			var check_y = y + dy
			
			if _is_valid_position(Vector2i(check_x, check_y)):
				if map_tiles[check_y][check_x].type == TileType.MOUNTAIN:
					return true
	return false

func _guarantee_minimum_resources(rng: RandomNumberGenerator):
	"""Ensure there are at least 2 of each tile type for crafting"""
	var tile_counts = {
		TileType.MOUNTAIN: 0,
		TileType.FOREST: 0,
		TileType.LAKE: 0,
		TileType.RIVER: 0,
		TileType.GRASSLAND: 0
	}
	
	# Count existing tiles
	for y in range(map_height):
		for x in range(map_width):
			var tile_type = map_tiles[y][x].type
			if tile_type in tile_counts:
				tile_counts[tile_type] += 1
	
	print("Tile counts before guarantee: ", tile_counts)
	
	# Guarantee minimum 2 of each type
	var min_count = 2
	for tile_type in tile_counts:
		var current_count = tile_counts[tile_type]
		var needed = max(0, min_count - current_count)
		
		if needed > 0:
			print("Adding ", needed, " ", _get_tile_type_name(tile_type), " tiles")
			_add_guaranteed_tiles(tile_type, needed, rng)
	
	# Recount and verify
	tile_counts = {
		TileType.MOUNTAIN: 0,
		TileType.FOREST: 0,
		TileType.LAKE: 0,
		TileType.RIVER: 0,
		TileType.GRASSLAND: 0
	}
	
	for y in range(map_height):
		for x in range(map_width):
			var tile_type = map_tiles[y][x].type
			if tile_type in tile_counts:
				tile_counts[tile_type] += 1
	
	print("Tile counts after guarantee: ", tile_counts)

func _add_guaranteed_tiles(tile_type: TileType, count: int, rng: RandomNumberGenerator):
	"""Add guaranteed tiles of a specific type"""
	var attempts = 0
	var added = 0
	
	while added < count and attempts < 100:
		var x = rng.randi_range(1, map_width - 2)
		var y = rng.randi_range(1, map_height - 2)
		
		# Don't place on player position
		if Vector2i(x, y) == player_position:
			attempts += 1
			continue
		
		# Prefer to place on grassland (to avoid overwriting other important features)
		if map_tiles[y][x].type == TileType.GRASSLAND:
			map_tiles[y][x] = Tile.new(tile_type)
			added += 1
		else:
			# If no grassland available, place anywhere except player position
			if Vector2i(x, y) != player_position:
				map_tiles[y][x] = Tile.new(tile_type)
				added += 1
		
		attempts += 1
	
	if added < count:
		print("Warning: Could only add ", added, " of ", count, " guaranteed ", _get_tile_type_name(tile_type), " tiles")

func _setup_visuals():
	# Load tile sprites from external images
	_load_tile_sprites()
	
	# Load structure sprites from external images
	_load_structure_sprites()
	
	# Fallback to generated textures if sprites fail to load
	_create_fallback_textures()

func _load_tile_sprites():
	"""Load tile sprites from external image files"""
	var sprite_paths = {
		TileType.EMPTY: "res://Assets/Sprites/Empty.png",
		TileType.FOREST: "res://Assets/Sprites/Forest.png", 
		TileType.MOUNTAIN: "res://Assets/Sprites/Mountain.png",
		TileType.LAKE: "res://Assets/Sprites/Lake.png",
		TileType.RIVER: "res://Assets/Sprites/River.png",
		TileType.GRASSLAND: "res://Assets/Sprites/Grassland.png",
		TileType.EXHAUSTED_FOREST: "res://Assets/Sprites/ExhaustedForest.png",
		TileType.EXHAUSTED_MOUNTAIN: "res://Assets/Sprites/ExhaustedMountain.png",
		TileType.EXHAUSTED_LAKE: "res://Assets/Sprites/ExhaustedLake.png",
		TileType.EXHAUSTED_RIVER: "res://Assets/Sprites/ExhaustedRiver.png",
		TileType.EXHAUSTED_GRASSLAND: "res://Assets/Sprites/ExhaustedGrassland.png"
	}
	
	for tile_type in sprite_paths:
		var texture = load(sprite_paths[tile_type])
		if texture:
			tile_sprites[tile_type] = texture
			print("Loaded sprite for tile type: ", tile_type, " - Size: ", texture.get_size())
		else:
			print("Failed to load sprite: ", sprite_paths[tile_type])
			# Create fallback texture
			tile_sprites[tile_type] = _create_tile_texture(_get_tile_color(tile_type))

func _load_structure_sprites():
	"""Load structure sprites from external image files"""
	var sprite_paths = {
		StructureType.CAMPFIRE: "res://Assets/Sprites/Campfire.png",
		StructureType.WATER_WELL: "res://Assets/Sprites/WaterWell.png",
		StructureType.WOODEN_HUT: "res://Assets/Sprites/WoodenHut.png",
		StructureType.BLACKSMITH_FORGE: "res://Assets/Sprites/BlacksmithForge.png",
		StructureType.FARM_PLOT: "res://Assets/Sprites/FarmPlot.png",
		StructureType.MARKETPLACE: "res://Assets/Sprites/Marketplace.png",
		StructureType.ALCHEMY_LABORATORY: "res://Assets/Sprites/AlchemyLab.png",
		StructureType.TOWN_HALL: "res://Assets/Sprites/TownHall.png",
		StructureType.WATCHTOWER: "res://Assets/Sprites/Watchtower.png"
	}
	
	for structure_type in sprite_paths:
		var texture = load(sprite_paths[structure_type])
		if texture:
			structure_sprites[structure_type] = texture
			print("Loaded sprite for structure: ", structure_type)
		else:
			print("Failed to load sprite: ", sprite_paths[structure_type])
			# Create fallback texture
			structure_sprites[structure_type] = _create_structure_texture(_get_structure_color(structure_type), _get_structure_symbol(structure_type))

func _create_fallback_textures():
	"""Create fallback textures for any missing sprites"""
	# This ensures we have textures for all tile and structure types
	# even if external sprites fail to load
	pass

func _get_tile_color(tile_type: TileType) -> Color:
	"""Get the fallback color for a tile type"""
	match tile_type:
		TileType.EMPTY: return Color.GRAY
		TileType.FOREST: return Color.DARK_GREEN
		TileType.MOUNTAIN: return Color.BROWN
		TileType.LAKE: return Color.BLUE
		TileType.RIVER: return Color.LIGHT_BLUE
		TileType.GRASSLAND: return Color.LIGHT_GREEN
		TileType.EXHAUSTED_FOREST: return Color.DARK_GRAY
		TileType.EXHAUSTED_MOUNTAIN: return Color(0.4, 0.2, 0.1)  # Brown
		TileType.EXHAUSTED_LAKE: return Color(0.0, 0.0, 0.5)      # Dark Blue
		TileType.EXHAUSTED_RIVER: return Color(0.4, 0.4, 0.6)     # Gray Blue
		TileType.EXHAUSTED_GRASSLAND: return Color(0.0, 0.3, 0.0) # Dark Green
		_: return Color.GRAY

func _get_structure_color(structure_type: StructureType) -> Color:
	"""Get the fallback color for a structure type"""
	match structure_type:
		StructureType.CAMPFIRE: return Color.ORANGE
		StructureType.WATER_WELL: return Color.CYAN
		StructureType.WOODEN_HUT: return Color.YELLOW
		StructureType.BLACKSMITH_FORGE: return Color.RED
		StructureType.FARM_PLOT: return Color.GREEN
		StructureType.MARKETPLACE: return Color.PURPLE
		StructureType.ALCHEMY_LABORATORY: return Color.MAGENTA
		StructureType.TOWN_HALL: return Color.GOLD
		StructureType.WATCHTOWER: return Color.SILVER
		_: return Color.WHITE

func _get_structure_symbol(structure_type: StructureType) -> String:
	"""Get the fallback symbol for a structure type"""
	match structure_type:
		StructureType.CAMPFIRE: return "🔥"
		StructureType.WATER_WELL: return "💧"
		StructureType.WOODEN_HUT: return "🏠"
		StructureType.BLACKSMITH_FORGE: return "⚒️"
		StructureType.FARM_PLOT: return "🌾"
		StructureType.MARKETPLACE: return "🏛️"
		StructureType.ALCHEMY_LABORATORY: return "⚗️"
		StructureType.TOWN_HALL: return "🏰"
		StructureType.WATCHTOWER: return "🗼"
		_: return "?"

func _get_structure_sprite_name(structure_name: String) -> String:
	"""Convert UI structure name to sprite file name"""
	match structure_name:
		"Campfire": return "Campfire"
		"Water Well": return "WaterWell"
		"Wooden Hut": return "WoodenHut"
		"Blacksmith Forge": return "BlacksmithForge"
		"Farm Plot": return "FarmPlot"
		"Marketplace": return "Marketplace"
		"Alchemy Laboratory": return "AlchemyLab"
		"Town Hall": return "TownHall"
		"Watchtower": return "Watchtower"
		_: return structure_name

func _get_player_texture() -> Texture2D:
	"""Get the player sprite texture"""
	var player_texture = load("res://Assets/Sprites/Player.png")
	if player_texture:
		return player_texture
	else:
		# Fallback to a red circle for the player
		return _create_tile_texture(Color.RED)

func _create_tile_texture(color: Color) -> Texture2D:
	var image = Image.create(tile_size, tile_size, false, Image.FORMAT_RGBA8)
	image.fill(color)
	return ImageTexture.create_from_image(image)

func _create_structure_texture(color: Color, symbol: String) -> Texture2D:
	var image = Image.create(tile_size, tile_size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Draw a simple structure icon
	for x in range(tile_size):
		for y in range(tile_size):
			var center = Vector2(tile_size/2, tile_size/2)
			var pos = Vector2(x, y)
			var distance = pos.distance_to(center)
			
			if distance < tile_size/3:
				image.set_pixel(x, y, color)
	
	return ImageTexture.create_from_image(image)

func _draw_map():
	# Clear existing children
	for child in get_children():
		child.queue_free()
	
	# Draw tiles
	for y in range(map_height):
		for x in range(map_width):
			var tile = map_tiles[y][x]
			var sprite = Sprite2D.new()
			
			# Debug: Check if we have the sprite for this tile type
			if tile.type in tile_sprites:
				sprite.texture = tile_sprites[tile.type]
				if tile.type in [TileType.EXHAUSTED_FOREST, TileType.EXHAUSTED_MOUNTAIN, TileType.EXHAUSTED_LAKE, TileType.EXHAUSTED_RIVER, TileType.EXHAUSTED_GRASSLAND]:
					print("DEBUG: Drawing exhausted tile at (", x, ", ", y, ") type: ", tile.type, " sprite: ", tile_sprites[tile.type])
			else:
				print("DEBUG: Missing sprite for tile type: ", tile.type)
				sprite.texture = _create_tile_texture(_get_tile_color(tile.type))
			
			# Position sprite to center of tile and ensure seamless tiling
			var tile_center = Vector2(
				x * tile_size + tile_size / 2,
				y * tile_size + tile_size / 2
			)
			sprite.position = tile_center
			
			# Configure sprite for seamless tiling
			sprite.centered = true
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			
			# Ensure sprite scales to fit tile exactly
			if sprite.texture:
				var texture_size = sprite.texture.get_size()
				if texture_size != Vector2(tile_size, tile_size):
					var scale_factor = Vector2(tile_size, tile_size) / texture_size
					sprite.scale = scale_factor
			
			add_child(sprite)
			
			# Add structure if present
			if tile.structure != StructureType.NONE:
				var structure_sprite = Sprite2D.new()
				structure_sprite.texture = structure_sprites[tile.structure]
				structure_sprite.position = tile_center
				structure_sprite.centered = true
				structure_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				
				# Ensure structure sprite scales to fit tile exactly
				if structure_sprite.texture:
					var texture_size = structure_sprite.texture.get_size()
					if texture_size != Vector2(tile_size, tile_size):
						var scale_factor = Vector2(tile_size, tile_size) / texture_size
						structure_sprite.scale = scale_factor
				add_child(structure_sprite)
	
	# Draw player
	var player_sprite = Sprite2D.new()
	player_sprite.texture = _get_player_texture()
	var player_center = Vector2(
		player_position.x * tile_size + tile_size / 2,
		player_position.y * tile_size + tile_size / 2
	)
	player_sprite.position = player_center
	player_sprite.centered = true
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Ensure player sprite scales to fit tile exactly
	if player_sprite.texture:
		var texture_size = player_sprite.texture.get_size()
		if texture_size != Vector2(tile_size, tile_size):
			var scale_factor = Vector2(tile_size, tile_size) / texture_size
			player_sprite.scale = scale_factor
	add_child(player_sprite)



func build_structure(position: Vector2i, structure_name: String) -> bool:
	if not _is_valid_position(position):
		return false
	
	var tile = map_tiles[position.y][position.x]
	if tile.type != TileType.EMPTY:
		print("Cannot build on non-empty tile")
		return false
	
	# Convert structure name to enum
	var structure_type = _get_structure_type_from_name(structure_name)
	if structure_type == StructureType.NONE:
		print("Unknown structure: ", structure_name)
		return false
	
	# Build the structure
	tile.structure = structure_type
	
	# Attract villagers based on structure
	_attract_villagers(position, structure_type)
	
	# Redraw the map
	_draw_map()
	
	structure_built.emit(position, structure_name)
	print("Built ", structure_name, " at ", position)
	return true

func _attract_villagers(position: Vector2i, structure_type: StructureType):
	var tile = map_tiles[position.y][position.x]
	var villager_type = ""
	
	match structure_type:
		StructureType.CAMPFIRE:
			villager_type = "Traveler"
		StructureType.WATER_WELL:
			villager_type = "Settler"
		StructureType.WOODEN_HUT:
			villager_type = "Villager"
		StructureType.BLACKSMITH_FORGE:
			villager_type = "Blacksmith"
		StructureType.FARM_PLOT:
			villager_type = "Farmer"
		StructureType.MARKETPLACE:
			villager_type = "Merchant"
		StructureType.ALCHEMY_LABORATORY:
			villager_type = "Alchemist"
		StructureType.TOWN_HALL:
			villager_type = "Mayor"
		StructureType.WATCHTOWER:
			villager_type = "Guard"
	
	if villager_type != "":
		tile.villagers.append(villager_type)
		villager_attracted.emit(_get_structure_name(structure_type), villager_type)
		print("Attracted ", villager_type, " to ", _get_structure_name(structure_type))

func get_tile_resources(position: Vector2i) -> Array[String]:
	if not _is_valid_position(position):
		return []
	
	return map_tiles[position.y][position.x].resources

func clear_tile(position: Vector2i) -> bool:
	if not _is_valid_position(position):
		print("Invalid position for tile clearing: ", position)
		return false
	
	var tile = map_tiles[position.y][position.x]
	
	# Can only clear tiles that have natural features (not empty or already exhausted)
	if tile.type == TileType.EMPTY or tile.type in [TileType.EXHAUSTED_FOREST, TileType.EXHAUSTED_MOUNTAIN, TileType.EXHAUSTED_LAKE, TileType.EXHAUSTED_RIVER, TileType.EXHAUSTED_GRASSLAND]:
		print("Cannot clear empty or exhausted tile")
		return false
	
	# Store the tile type for the signal
	var tile_type_name = _get_tile_type_name(tile.type)
	
	# Convert to exhausted version instead of making it empty
	var exhausted_type = _get_exhausted_tile_type(tile.type)
	print("DEBUG: Converting tile from ", tile_type_name, " (", tile.type, ") to exhausted type ", exhausted_type)
	tile.type = exhausted_type
	
	# Clear structure, villagers, and resources (but keep the exhausted tile)
	tile.structure = StructureType.NONE
	tile.villagers.clear()
	tile.resources.clear()
	
	# Redraw the map
	_draw_map()
	
	# Emit signal
	tile_cleared.emit(position, tile_type_name)
	print("Exhausted tile at ", position, " - was ", tile_type_name, " now ", _get_tile_type_name(exhausted_type))
	return true

func _is_valid_position(position: Vector2i) -> bool:
	return position.x >= 0 and position.x < map_width and position.y >= 0 and position.y < map_height

func _get_tile_type_name(tile_type: TileType) -> String:
	match tile_type:
		TileType.EMPTY: return "Empty"
		TileType.FOREST: return "Forest"
		TileType.MOUNTAIN: return "Mountain"
		TileType.LAKE: return "Lake"
		TileType.RIVER: return "River"
		TileType.GRASSLAND: return "Grassland"
		TileType.EXHAUSTED_FOREST: return "Exhausted Forest"
		TileType.EXHAUSTED_MOUNTAIN: return "Exhausted Mountain"
		TileType.EXHAUSTED_LAKE: return "Exhausted Lake"
		TileType.EXHAUSTED_RIVER: return "Exhausted River"
		TileType.EXHAUSTED_GRASSLAND: return "Exhausted Grassland"
		_: return "Unknown"

func _get_exhausted_tile_type(original_type: TileType) -> TileType:
	"""Get the exhausted version of a tile type"""
	match original_type:
		TileType.FOREST: return TileType.EXHAUSTED_FOREST
		TileType.MOUNTAIN: return TileType.EXHAUSTED_MOUNTAIN
		TileType.LAKE: return TileType.EXHAUSTED_LAKE
		TileType.RIVER: return TileType.EXHAUSTED_RIVER
		TileType.GRASSLAND: return TileType.EXHAUSTED_GRASSLAND
		_: return TileType.EMPTY  # Default to empty for unknown types

func _get_structure_type_from_name(name: String) -> StructureType:
	match name:
		"Campfire": return StructureType.CAMPFIRE
		"Water Well": return StructureType.WATER_WELL
		"Wooden Hut": return StructureType.WOODEN_HUT
		"Blacksmith Forge": return StructureType.BLACKSMITH_FORGE
		"Farm Plot": return StructureType.FARM_PLOT
		"Marketplace": return StructureType.MARKETPLACE
		"Alchemy Laboratory": return StructureType.ALCHEMY_LABORATORY
		"Town Hall": return StructureType.TOWN_HALL
		"Watchtower": return StructureType.WATCHTOWER
		_: return StructureType.NONE

func _get_structure_name(structure_type: StructureType) -> String:
	match structure_type:
		StructureType.CAMPFIRE: return "Campfire"
		StructureType.WATER_WELL: return "Water Well"
		StructureType.WOODEN_HUT: return "Wooden Hut"
		StructureType.BLACKSMITH_FORGE: return "Blacksmith Forge"
		StructureType.FARM_PLOT: return "Farm Plot"
		StructureType.MARKETPLACE: return "Marketplace"
		StructureType.ALCHEMY_LABORATORY: return "Alchemy Laboratory"
		StructureType.TOWN_HALL: return "Town Hall"
		StructureType.WATCHTOWER: return "Watchtower"
		_: return "Unknown"

func get_map_info() -> Dictionary:
	var info = {
		"width": map_width,
		"height": map_height,
		"player_position": player_position,
		"tiles": []
	}
	
	for y in range(map_height):
		var row = []
		for x in range(map_width):
			var tile = map_tiles[y][x]
			row.append({
				"type": _get_tile_type_name(tile.type),
				"structure": _get_structure_name(tile.structure),
				"villagers": tile.villagers,
				"resources": tile.resources
			})
		info.tiles.append(row)
	
	return info
