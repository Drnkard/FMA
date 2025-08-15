extends Node2D
class_name GameManager

# Core systems
var game_state: GameState
var ui_manager: UIManager

# Game systems
var transmutation_system: TransmutationSystem
var breakdown_system: ItemBreakdownSystem

# Scene management
var current_scene: String = "overworld"  # "transmutation" or "overworld"
var scene_paths: Dictionary = {
	"transmutation": "res://Scenes/TransmutationGame.tscn",
	"overworld": "res://Scenes/OverworldGame.tscn"
}

# UI references
var hud_ui: HUDUI
var transmutation_ui: TransmutationUI
var inventory_ui: InventoryUI
var overworld_ui: OverworldUI

# Debug and status
var debug_mode: bool = true
var status_label: Label

func _ready():
	"""Initialize the game"""
	print("Initializing GameManager...")
	
	# Set up error handling
	_setup_error_handling()
	
	# Initialize game state
	game_state = GameState.get_instance()
	
	# Initialize UI manager
	ui_manager = UIManager.new()
	add_child(ui_manager)
	
	# Initialize game systems
	_setup_game_systems()
	
	# Connect signals
	_connect_signals()
	
	# Set up debug display
	_setup_debug_display()
	
	# Initialize scene button states
	if hud_ui:
		hud_ui.update_scene_button_states(current_scene)
	
	print("GameManager initialization complete!")

func _setup_error_handling():
	"""Set up error handling to catch null reference errors"""
	# Connect to the error signal
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(node: Node):
	"""Handle when a new node is added to catch potential null reference issues"""
	if node is Label:
		print("GameManager: Label added - ", node.name, " text: ", node.text if node.text else "null")
	elif node is Button:
		print("GameManager: Button added - ", node.name, " text: ", node.text if node.text else "null")

func _input(event):
	"""Handle input for scene switching and quick actions"""
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:  # Number 1 key
				show_notification("Switching to transmutation scene...", 2.0, Color.CYAN)
				switch_to_transmutation()
			KEY_2:  # Number 2 key
				show_notification("Switching to overworld scene...", 2.0, Color.CYAN)
				switch_to_overworld()
			KEY_I:  # I key for inventory
				_on_inventory_requested()
			KEY_S:  # S key for save
				_on_save_requested()
			KEY_Q:  # Q key for quit
				_on_quit_requested()

func _setup_game_systems():
	"""Set up all game systems"""
	
	# Create transmutation system
	transmutation_system = TransmutationSystem.new()
	add_child(transmutation_system)
	
	# Create breakdown system
	breakdown_system = ItemBreakdownSystem.new()
	
	# Get UI references from UI manager
	hud_ui = ui_manager.get_ui_component("hud") as HUDUI
	transmutation_ui = ui_manager.get_ui_component("transmutation") as TransmutationUI
	inventory_ui = ui_manager.get_ui_component("inventory") as InventoryUI
	overworld_ui = ui_manager.get_ui_component("overworld") as OverworldUI
	
	# Debug print for UI components
	print("GameManager: UI components loaded:")
	print("  hud_ui: ", hud_ui != null)
	print("  transmutation_ui: ", transmutation_ui != null)
	print("  inventory_ui: ", inventory_ui != null)
	print("  overworld_ui: ", overworld_ui != null)

func _connect_signals():
	"""Connect all game signals"""
	
	# Connect UI manager signals
	ui_manager.ui_mode_changed.connect(_on_ui_mode_changed)
	ui_manager.ui_component_created.connect(_on_ui_component_created)
	
	# Connect game state signals
	game_state.inventory_changed.connect(_on_inventory_changed)
	game_state.recipe_changed.connect(_on_recipe_changed)
	game_state.tile_selected.connect(_on_tile_selected)
	
	# Connect transmutation system signals
	transmutation_system.element_added.connect(_on_element_added)
	transmutation_system.transmutation_completed.connect(_on_transmutation_completed)
	
	# Connect breakdown system signals
	breakdown_system.item_broken_down.connect(_on_item_broken_down)
	breakdown_system.breakdown_failed.connect(_on_breakdown_failed)
	
	# Connect UI component signals
	if transmutation_ui != null:
		print("GameManager: Connecting TransmutationUI signals")
		transmutation_ui.element_dropped.connect(_on_element_dropped)
		transmutation_ui.circle_completed.connect(_on_circle_completed)
	else:
		print("GameManager: TransmutationUI is null, skipping signal connections")
	
	if inventory_ui:
		inventory_ui.item_selected.connect(_on_item_selected)
		inventory_ui.item_breakdown_requested.connect(_on_item_breakdown_requested)
	
	if overworld_ui:
		overworld_ui.tile_selected.connect(_on_overworld_tile_selected)
		overworld_ui.structure_built.connect(_on_structure_built)
	
	# Menu UI removed - functionality moved to HUD buttons
	
	# Connect HUD signals
	if hud_ui:
		hud_ui.scene_switch_requested.connect(_on_scene_switch_requested)
		hud_ui.inventory_requested.connect(_on_inventory_requested)
		hud_ui.save_requested.connect(_on_save_requested)
		hud_ui.quit_requested.connect(_on_quit_requested)

func _setup_debug_display():
	"""Set up debug information display"""
	if not debug_mode:
		return
	
	status_label = Label.new()
	status_label.text = "Game initialized successfully!"
	status_label.position = Vector2(10, 580)
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.modulate = Color.YELLOW
	add_child(status_label)

func _update_debug_info():
	"""Update debug information"""
	if not debug_mode or not status_label:
		return
	
	var info = "Mode: " + game_state.get_ui_mode()
	info += " | Inventory: " + str(game_state.get_inventory().size())
	info += " | Elements: " + str(game_state.get_active_elements().size())
	
	status_label.text = info

# Signal handlers
func _on_ui_mode_changed(new_mode: String):
	"""Handle UI mode changes"""
	print("UI mode changed to: ", new_mode)
	_update_debug_info()

func _on_ui_component_created(component_name: String, component: BaseUI):
	"""Handle UI component creation"""
	print("UI component created: ", component_name)

func _on_inventory_changed():
	"""Handle inventory changes"""
	print("Inventory changed - items: ", game_state.get_inventory().size())
	
	# Update HUD inventory count
	if hud_ui:
		hud_ui.update_inventory_count(game_state.get_inventory().size())
	
	_update_debug_info()

func _on_recipe_changed():
	"""Handle recipe changes"""
	print("Recipe changed")
	
	# Update HUD recipe status
	if hud_ui:
		hud_ui.update_recipe_status(game_state.get_current_recipe() != null)

func _on_tile_selected(position: Vector2i):
	"""Handle tile selection"""
	print("Tile selected: ", position)

func _on_element_added(element: GameData.Element):
	"""Handle element addition to transmutation"""
	print("Element added to transmutation: ", element.name)

func _on_transmutation_completed(success: bool, item: GameData.Item):
	"""Handle transmutation completion"""
	if success:
		print("Transmutation successful! Created: ", item.name)
		ui_manager.show_notification("Created " + item.name + "!", 3.0, Color.GREEN)
	else:
		print("Transmutation failed!")
		ui_manager.show_notification("Transmutation failed!", 3.0, Color.RED)

func _on_item_broken_down(item: GameData.Item, elements: Array[GameData.Element]):
	"""Handle successful item breakdown"""
	print("Item broken down: ", item.name, " into ", elements.size(), " elements")
	ui_manager.show_notification("Broke down " + item.name, 2.0, Color.GREEN)

func _on_breakdown_failed(item: GameData.Item, reason: String):
	"""Handle failed item breakdown"""
	print("Breakdown failed: ", reason)
	ui_manager.show_notification("Breakdown failed: " + reason, 3.0, Color.RED)

func _on_element_dropped(element: GameData.Element):
	"""Handle element drop on circle"""
	print("Element dropped: ", element.name)

func _on_circle_completed():
	"""Handle circle completion"""
	print("Circle completed!")
	ui_manager.show_notification("Circle completed! Add elements to begin transmutation.", 2.0, Color.GREEN)

func _on_item_selected(item: GameData.Item):
	"""Handle item selection in inventory"""
	print("Item selected: ", item.name)

func _on_item_breakdown_requested(item: GameData.Item):
	"""Handle item breakdown request"""
	print("Breakdown requested for: ", item.name)

func _on_overworld_tile_selected(position: Vector2i):
	"""Handle overworld tile selection"""
	print("Overworld tile selected: ", position)

func _on_structure_built(structure_name: String):
	"""Handle structure building"""
	print("Structure built: ", structure_name)

func _on_resume_game():
	"""Handle resume game from menu"""
	print("Resuming game...")
	ui_manager.pop_ui_mode()

func _on_save_game():
	"""Handle save game from menu"""
	print("Saving game...")
	game_state.save_game_state()

func _on_load_game():
	"""Handle load game from menu"""
	print("Loading game...")
	game_state.load_game_state()

func _on_quit_game():
	"""Handle quit game from menu"""
	print("Quitting game...")
	get_tree().quit()

func _on_inventory_requested():
	"""Handle inventory request from HUD"""
	print("Inventory requested from HUD")
	# Toggle inventory UI visibility or switch to inventory mode
	if inventory_ui:
		print("Inventory UI found, toggling visibility from: ", inventory_ui.visible)
		inventory_ui.visible = !inventory_ui.visible
		print("Inventory UI visibility now: ", inventory_ui.visible)
		show_notification("Inventory " + ("opened" if inventory_ui.visible else "closed"), 1.0, Color.GREEN)
	else:
		print("ERROR: Inventory UI not found!")

func _on_save_requested():
	"""Handle save request from HUD"""
	print("Save requested from HUD")
	game_state.save_game_state()
	show_notification("Game saved!", 2.0, Color.GREEN)

func _on_quit_requested():
	"""Handle quit request from HUD"""
	print("Quit requested from HUD")
	show_notification("Quitting game...", 2.0, Color.RED)
	get_tree().quit()

func _on_scene_switch_requested(scene_name: String):
	"""Handle scene switch request from HUD"""
	print("Scene switch requested: ", scene_name)
	print("Current scene: ", current_scene)
	print("Available scenes: ", scene_paths.keys())
	show_notification("Switching to " + scene_name + " scene...", 2.0, Color.CYAN)
	switch_scene(scene_name)

# Public API
func get_game_state() -> GameState:
	"""Get the game state instance"""
	return game_state

func get_ui_manager() -> UIManager:
	"""Get the UI manager instance"""
	return ui_manager

func show_notification(message: String, duration: float = 3.0, color: Color = Color.WHITE):
	"""Show a notification"""
	ui_manager.show_notification(message, duration, color)

func switch_ui_mode(mode: String):
	"""Switch to a different UI mode"""
	ui_manager.switch_ui_mode(mode)

func get_current_ui_mode() -> String:
	"""Get the current UI mode"""
	return game_state.get_ui_mode()

func switch_scene(scene_name: String):
	"""Switch to a different scene (UI mode)"""
	if scene_name not in scene_paths:
		print("Unknown scene: ", scene_name)
		return
	
	if current_scene == scene_name:
		print("Already in scene: ", scene_name)
		return
	
	print("Switching from ", current_scene, " to ", scene_name)
	
	# Update current scene
	current_scene = scene_name
	
	# Update HUD scene button states
	if hud_ui:
		hud_ui.update_scene_button_states(current_scene)
	
	# Switch UI mode instead of changing scenes
	print("Calling ui_manager.switch_ui_mode with: ", scene_name)
	ui_manager.switch_ui_mode(scene_name)
	
	print("Switched to UI mode: ", scene_name)

func switch_to_transmutation():
	"""Switch to the transmutation scene"""
	switch_scene("transmutation")

func switch_to_overworld():
	"""Switch to the overworld scene"""
	switch_scene("overworld")

func get_current_scene() -> String:
	"""Get the current scene name"""
	return current_scene
