extends RefCounted
class_name GameState

# Singleton pattern for global game state
static var instance: GameState

# Game data
var player_inventory: Array[GameData.Item] = []
var current_recipe: GameData.Recipe = null
var active_elements: Array[GameData.Element] = []
var village_data: Dictionary = {}
var map_data: Dictionary = {}

# UI state
var current_ui_mode: String = "transmutation"  # "transmutation", "overworld", "inventory"
var ui_minimized: bool = false
var selected_tile: Vector2i = Vector2i(-1, -1)

# Game settings
var debug_mode: bool = true
var auto_save_interval: float = 30.0

# Signals
signal inventory_changed
signal recipe_changed
signal ui_mode_changed
signal tile_selected(position: Vector2i)
signal game_state_loaded
signal game_state_saved

static func get_instance() -> GameState:
	if not instance:
		instance = GameState.new()
	return instance

func _init():
	instance = self
	_load_default_state()

func _load_default_state():
	"""Initialize default game state"""
	player_inventory.clear()
	active_elements.clear()
	village_data = {
		"structures": {},
		"villagers": {},
		"resources": {}
	}
	map_data = {
		"width": 20,
		"height": 15,
		"tiles": []
	}

func add_item_to_inventory(item: GameData.Item):
	"""Add item to player inventory"""
	player_inventory.append(item)
	inventory_changed.emit()
	print("Added item to inventory: ", item.name)

func remove_item_from_inventory(item: GameData.Item) -> bool:
	"""Remove item from player inventory"""
	var index = player_inventory.find(item)
	if index >= 0:
		player_inventory.remove_at(index)
		inventory_changed.emit()
		print("Removed item from inventory: ", item.name)
		return true
	return false

func get_inventory() -> Array[GameData.Item]:
	"""Get current inventory"""
	return player_inventory

func set_current_recipe(recipe: GameData.Recipe):
	"""Set the currently active recipe"""
	current_recipe = recipe
	recipe_changed.emit()
	print("Current recipe set to: ", recipe.name if recipe else "None")

func get_current_recipe() -> GameData.Recipe:
	"""Get current recipe"""
	return current_recipe

func add_element(element: GameData.Element):
	"""Add element to active elements"""
	active_elements.append(element)
	print("Added element: ", element.name)

func clear_elements():
	"""Clear all active elements"""
	active_elements.clear()
	print("Cleared all active elements")

func get_active_elements() -> Array[GameData.Element]:
	"""Get active elements"""
	return active_elements

func set_ui_mode(mode: String):
	"""Change UI mode"""
	if current_ui_mode != mode:
		current_ui_mode = mode
		ui_mode_changed.emit()
		print("UI mode changed to: ", mode)

func get_ui_mode() -> String:
	"""Get current UI mode"""
	return current_ui_mode

func set_selected_tile(position: Vector2i):
	"""Set selected tile position"""
	selected_tile = position
	tile_selected.emit(position)
	print("Selected tile: ", position)

func get_selected_tile() -> Vector2i:
	"""Get selected tile position"""
	return selected_tile

func toggle_ui_minimize():
	"""Toggle UI minimized state"""
	ui_minimized = !ui_minimized
	print("UI minimized: ", ui_minimized)

func is_ui_minimized() -> bool:
	"""Check if UI is minimized"""
	return ui_minimized

func save_game_state():
	"""Save current game state"""
	var save_data = {
		"inventory": _serialize_inventory(),
		"village_data": village_data,
		"map_data": map_data,
		"ui_mode": current_ui_mode,
		"selected_tile": selected_tile
	}
	
	# Save to file (simplified for now)
	print("Game state saved")
	game_state_saved.emit()

func load_game_state():
	"""Load game state"""
	# Load from file (simplified for now)
	print("Game state loaded")
	game_state_loaded.emit()

func _serialize_inventory() -> Array:
	"""Convert inventory to serializable format"""
	var serialized = []
	for item in player_inventory:
		serialized.append({
			"name": item.name,
			"description": item.description,
			"rarity": item.rarity
		})
	return serialized

