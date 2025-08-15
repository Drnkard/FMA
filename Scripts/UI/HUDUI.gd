extends Node2D
class_name HUDUI

# HUD Components
var main_container: Panel
var top_bar: HBoxContainer
var bottom_bar: HBoxContainer
var notification_container: VBoxContainer

# Scene switching buttons
var transmutation_scene_button: Button
var overworld_scene_button: Button

# Quick action buttons
var inventory_button: Button
var save_button: Button
var quit_button: Button

# Status displays
var inventory_count_label: Label
var current_scene_label: Label

# Game state reference
var game_state: GameState

# UI theme properties (from BaseUI)
var theme_colors: Dictionary = {
	"primary": Color(0.2, 0.6, 1.0, 0.9),
	"secondary": Color(0.8, 0.8, 0.8, 0.9),
	"success": Color(0.2, 0.8, 0.2, 0.9),
	"warning": Color(1.0, 0.8, 0.2, 0.9),
	"error": Color(1.0, 0.2, 0.2, 0.9),
	"background": Color(0.1, 0.1, 0.1, 0.8),
	"panel": Color(0.2, 0.2, 0.2, 0.9)
}

var font_sizes: Dictionary = {
	"small": 12,
	"medium": 16,
	"large": 20,
	"title": 24
}

# Signals
signal scene_switch_requested(scene_name: String)
signal inventory_requested
signal save_requested
signal quit_requested

func _ready():
	"""Initialize the HUD when the node is ready"""
	print("HUD UI _ready() called")
	_setup_ui()
	_connect_signals()
	print("HUD UI _ready() complete - visible: ", visible)

func _setup_ui():
	"""Set up HUD components with a clean, functional design"""
	print("Setting up HUD UI...")
	game_state = GameState.get_instance()
	
	# Force HUD to be rendered on top
	z_index = 1000
	modulate.a = 1.0
	visible = true
	
	# Create main container - full width, compact height
	main_container = create_panel(Vector2(1920, 100), Color(0.1, 0.1, 0.1, 0.8))  # Dark, semi-transparent
	main_container.position = Vector2(0, 0)  # Top-left corner
	add_child(main_container)
	
	# Create top bar for scene switching and status
	_create_top_bar()
	
	# Create bottom bar for quick actions
	_create_bottom_bar()
	
	# Create notification area
	_create_notification_area()
	
	print("HUD UI setup complete!")

func _create_top_bar():
	"""Create the top bar with scene switching and status info"""
	top_bar = create_hbox_container()
	top_bar.position = Vector2(10, 10)
	top_bar.size = Vector2(1180, 30)
	main_container.add_child(top_bar)
	
	# Scene switching section
	var scene_section = create_hbox_container()
	scene_section.size = Vector2(200, 30)
	top_bar.add_child(scene_section)
	
	# Scene label
	var scene_label = create_label("Scene:", Vector2(50, 30), font_sizes.small)
	scene_label.modulate = Color.WHITE
	scene_section.add_child(scene_label)
	
	# Scene switching buttons - made larger and more visible
	transmutation_scene_button = create_button("⚗️ Transmutation", Vector2(120, 30), Color(0.2, 0.6, 1.0, 1.0))
	transmutation_scene_button.pressed.connect(func(): _on_scene_switch_requested("transmutation"))
	transmutation_scene_button.tooltip_text = "Switch to Transmutation Scene (Key: 1, ESC to clear circle)"
	transmutation_scene_button.add_theme_color_override("font_color", Color.WHITE)
	scene_section.add_child(transmutation_scene_button)
	
	overworld_scene_button = create_button("🗺️ Overworld", Vector2(120, 30), Color(0.8, 0.8, 0.8, 1.0))
	overworld_scene_button.pressed.connect(func(): _on_scene_switch_requested("overworld"))
	overworld_scene_button.tooltip_text = "Switch to Overworld Scene (Key: 2)"
	overworld_scene_button.add_theme_color_override("font_color", Color.BLACK)
	scene_section.add_child(overworld_scene_button)
	
	# Spacer
	var spacer = create_hbox_container()
	spacer.size = Vector2(20, 30)
	top_bar.add_child(spacer)
	
	# Current scene status
	current_scene_label = create_label("Current: Overworld", Vector2(200, 30), font_sizes.small)
	current_scene_label.modulate = Color.WHITE
	top_bar.add_child(current_scene_label)
	
	# Flexible spacer
	var flex_spacer = create_hbox_container()
	flex_spacer.size = Vector2(400, 30)
	top_bar.add_child(flex_spacer)
	
	# Inventory count
	inventory_count_label = create_label("Inventory: 0 items", Vector2(150, 30), font_sizes.small)
	inventory_count_label.modulate = Color.WHITE
	top_bar.add_child(inventory_count_label)

func _create_bottom_bar():
	"""Create the bottom bar with quick action buttons"""
	bottom_bar = create_hbox_container()
	bottom_bar.position = Vector2(10, 45)
	bottom_bar.size = Vector2(1180, 25)
	main_container.add_child(bottom_bar)
	
	# Quick action buttons
	inventory_button = create_button("🎒 Inventory", Vector2(100, 25), theme_colors.secondary)
	inventory_button.pressed.connect(_on_inventory_requested)
	inventory_button.tooltip_text = "Open Inventory (Key: I)"
	bottom_bar.add_child(inventory_button)
	
	var spacer1 = create_hbox_container()
	spacer1.size = Vector2(20, 25)
	bottom_bar.add_child(spacer1)
	
	save_button = create_button("💾 Save", Vector2(80, 25), theme_colors.success)
	save_button.pressed.connect(_on_save_requested)
	save_button.tooltip_text = "Save Game (Key: S)"
	bottom_bar.add_child(save_button)
	
	var spacer2 = create_hbox_container()
	spacer2.size = Vector2(20, 25)
	bottom_bar.add_child(spacer2)
	
	quit_button = create_button("❌ Quit", Vector2(80, 25), theme_colors.error)
	quit_button.pressed.connect(_on_quit_requested)
	quit_button.tooltip_text = "Quit Game (Key: Q)"
	bottom_bar.add_child(quit_button)
	
	# Flexible spacer
	var flex_spacer = create_hbox_container()
	flex_spacer.size = Vector2(800, 25)
	bottom_bar.add_child(flex_spacer)

func _create_notification_area():
	"""Create the notification display area"""
	notification_container = create_vbox_container()
	notification_container.position = Vector2(10, 100)  # Below the main HUD
	notification_container.size = Vector2(400, 200)
	add_child(notification_container)

func _connect_signals():
	"""Connect HUD signals"""
	game_state.ui_mode_changed.connect(_on_ui_mode_changed)
	
	# Ensure HUD is always visible
	visible = true
	modulate.a = 1.0

func _on_scene_switch_requested(scene_name: String):
	"""Handle scene switch request"""
	print("HUDUI: Scene switch requested for: ", scene_name)
	play_button_click_animation(get_scene_button(scene_name))
	scene_switch_requested.emit(scene_name)
	print("HUDUI: Scene switch signal emitted")

func _on_inventory_requested():
	"""Handle inventory button press"""
	play_button_click_animation(inventory_button)
	inventory_requested.emit()

func _on_save_requested():
	"""Handle save button press"""
	play_button_click_animation(save_button)
	save_requested.emit()

func _on_quit_requested():
	"""Handle quit button press"""
	play_button_click_animation(quit_button)
	quit_requested.emit()

func update_scene_button_states(current_scene: String):
	"""Update scene button visual states based on current scene"""
	if transmutation_scene_button and overworld_scene_button:
		if current_scene == "transmutation":
			transmutation_scene_button.modulate = theme_colors.primary
			overworld_scene_button.modulate = theme_colors.secondary
			current_scene_label.text = "Current: Transmutation"
		elif current_scene == "overworld":
			transmutation_scene_button.modulate = theme_colors.secondary
			overworld_scene_button.modulate = theme_colors.primary
			current_scene_label.text = "Current: Overworld"

func _on_ui_mode_changed(new_mode: String):
	"""Handle UI mode changes"""
	# This is now simplified since we removed the complex mode system
	pass

func get_scene_button(scene_name: String) -> Button:
	"""Get a specific scene button"""
	match scene_name:
		"transmutation": return transmutation_scene_button
		"overworld": return overworld_scene_button
		_: return null

func show_notification(message: String, duration: float = 3.0, color: Color = theme_colors.success):
	"""Show a notification on the HUD"""
	var notification = create_label(message, Vector2(380, 30), font_sizes.small)
	notification.modulate = color
	notification_container.add_child(notification)
	
	var tween = create_tween()
	tween.tween_property(notification, "modulate:a", 0.0, 0.5).set_delay(duration)
	tween.tween_callback(notification.queue_free)

func update_inventory_count(count: int):
	"""Update inventory count display"""
	inventory_count_label.text = "Inventory: " + str(count) + " items"

func update_recipe_status(has_recipe: bool):
	"""Update recipe status display - simplified for new design"""
	# This could be used to show active recipes in the future
	pass

func hide_ui():
	"""Override to prevent HUD from being hidden"""
	print("HUD hide_ui() called - ignoring to keep HUD visible")
	# Do nothing - HUD should never be hidden

# Helper methods from BaseUI
func create_panel(size: Vector2, color: Color = theme_colors.panel) -> Panel:
	"""Create a styled panel"""
	var panel = Panel.new()
	panel.size = size
	panel.modulate = color
	return panel

func create_button(text: String, size: Vector2, color: Color = theme_colors.primary) -> Button:
	"""Create a styled button"""
	var button = Button.new()
	button.text = text
	button.size = size
	button.modulate = color
	button.add_theme_font_size_override("font_size", font_sizes.medium)
	return button

func create_label(text: String, size: Vector2, font_size: int = font_sizes.medium) -> Label:
	"""Create a styled label"""
	var label = Label.new()
	label.text = text
	label.size = size
	label.add_theme_font_size_override("font_size", font_size)
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return label

func create_hbox_container() -> HBoxContainer:
	"""Create a horizontal box container"""
	var hbox = HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return hbox

func create_vbox_container() -> VBoxContainer:
	"""Create a vertical box container"""
	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return vbox

func play_button_click_animation(button: Button):
	"""Play a simple button click animation"""
	if button:
		var original_modulate = button.modulate
		button.modulate = Color.WHITE
		var tween = create_tween()
		tween.tween_property(button, "modulate", original_modulate, 0.1)
