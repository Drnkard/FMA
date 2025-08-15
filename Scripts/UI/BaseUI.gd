extends Control
class_name BaseUI

# Common UI properties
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

# UI state
var is_visible: bool = true
var is_interactive: bool = true
var animation_speed: float = 0.3

# Signals
signal ui_visibility_changed(visible: bool)
signal ui_interaction_changed(interactive: bool)

func _ready():
	_setup_ui()
	_connect_signals()

func _setup_ui():
	"""Override this method to set up UI components"""
	pass

func _connect_signals():
	"""Override this method to connect signals"""
	pass

func show_ui():
	"""Show the UI with animation"""
	if not is_visible:
		is_visible = true
		modulate.a = 0.0
		show()
		
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 1.0, animation_speed)
		
		ui_visibility_changed.emit(true)

func hide_ui():
	"""Hide the UI with animation"""
	if is_visible:
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 0.0, animation_speed)
		tween.tween_callback(func(): 
			hide()
			is_visible = false
			ui_visibility_changed.emit(false)
		)

func toggle_visibility():
	"""Toggle UI visibility"""
	if is_visible:
		hide_ui()
	else:
		show_ui()

func set_interactive(interactive: bool):
	"""Set UI interactivity"""
	is_interactive = interactive
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	ui_interaction_changed.emit(interactive)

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
	print("BaseUI: Created label with text: '", text, "' - label: ", label)
	return label

func create_scroll_container(size: Vector2) -> ScrollContainer:
	"""Create a scroll container"""
	var scroll = ScrollContainer.new()
	scroll.size = size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	return scroll

func create_vbox_container() -> VBoxContainer:
	"""Create a vertical box container"""
	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return vbox

func create_hbox_container() -> HBoxContainer:
	"""Create a horizontal box container"""
	var hbox = HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return hbox

func add_spacer(container: Control, custom_minimum_size: Vector2 = Vector2(0, 10)):
	"""Add a spacer to a container"""
	var spacer = Control.new()
	spacer.custom_minimum_size = custom_minimum_size
	container.add_child(spacer)

func play_button_click_animation(button: Button):
	"""Play a click animation on a button"""
	var original_scale = button.scale
	var tween = create_tween()
	tween.tween_property(button, "scale", original_scale * 0.95, 0.1)
	tween.tween_property(button, "scale", original_scale, 0.1)

func show_notification(message: String, duration: float = 3.0, color: Color = theme_colors.success):
	"""Show a temporary notification"""
	var notification = Label.new()
	notification.text = message
	notification.add_theme_font_size_override("font_size", font_sizes.medium)
	notification.modulate = color
	notification.position = Vector2(10, 10)
	notification.size = Vector2(300, 50)
	
	add_child(notification)
	
	var tween = create_tween()
	tween.tween_property(notification, "modulate:a", 0.0, 0.5).set_delay(duration)
	tween.tween_callback(notification.queue_free)
