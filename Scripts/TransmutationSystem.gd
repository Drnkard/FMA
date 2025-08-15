extends Node2D
class_name TransmutationSystem

signal transmutation_completed(recipe: GameData.Recipe, result: GameData.Item)
signal element_added(element: GameData.Element)
signal inventory_updated()

# Recipe database
var recipes: Array[GameData.Recipe] = []
var active_recipe: GameData.Recipe = null
var transmutation_in_progress: bool = false
var added_elements: Array[GameData.ElementType] = []  # Track which elements have been added

# Inventory system
var inventory: Array[GameData.Item] = []
var max_inventory_size: int = 20

# Using shared classes from GameData.gd

func _ready():
	_setup_recipes()

func _setup_recipes():
	print("Setting up recipes...")
	# Create basic items from the recipe table
	var stone_block = GameData.Item.new("Stone Block", "Stone remembers every step.", GameData.ItemRarity.COMMON)
	var iron_ingot = GameData.Item.new("Iron Ingot", "Iron is the blood of the earth.", GameData.ItemRarity.COMMON)
	var glass_shard = GameData.Item.new("Glass Shard", "Heat turns stone into frozen light.", GameData.ItemRarity.UNCOMMON)
	var steam_jet = GameData.Item.new("Steam Jet", "The breath of boiling rivers can power machines.", GameData.ItemRarity.UNCOMMON)
	var wood_plank = GameData.Item.new("Wood Plank", "Trees are nature's architecture.", GameData.ItemRarity.COMMON)
	var bronze_alloy = GameData.Item.new("Bronze Alloy", "Blend of strength and flexibility.", GameData.ItemRarity.UNCOMMON)
	var living_seed = GameData.Item.new("Living Seed", "Life begets life.", GameData.ItemRarity.RARE)
	var healing_salve = GameData.Item.new("Healing Salve", "Water carries the memory of healing.", GameData.ItemRarity.RARE)
	var energy_crystal = GameData.Item.new("Energy Crystal", "The void drinks fire, and crystallizes it.", GameData.ItemRarity.EPIC)
	var wind_turbine = GameData.Item.new("Wind Turbine", "Harness the sky's restless motion.", GameData.ItemRarity.EPIC)
	
	# Create structure items
	var campfire = GameData.Item.new("Campfire", "Every flame is a beacon in the dark. Attracts first traveler; allows cooking.", GameData.ItemRarity.UNCOMMON)
	var water_well = GameData.Item.new("Water Well", "Dig deep and you find the lifeblood of the land. Attracts settlers; improves health.", GameData.ItemRarity.UNCOMMON)
	var wooden_hut = GameData.Item.new("Wooden Hut", "Shelter is the first step to belonging. Houses one villager; starts population growth.", GameData.ItemRarity.RARE)
	var blacksmith_forge = GameData.Item.new("Blacksmith Forge", "Fire and metal sing in harmony here. Unlocks advanced metal crafting.", GameData.ItemRarity.RARE)
	var farm_plot = GameData.Item.new("Farm Plot", "The earth is patient, if you feed her. Produces Organic every turn; draws farmers.", GameData.ItemRarity.RARE)
	var marketplace = GameData.Item.new("Marketplace", "Where strangers meet, ideas flow. Enables trading rare materials with travelers.", GameData.ItemRarity.EPIC)
	var alchemy_laboratory = GameData.Item.new("Alchemy Laboratory", "The circle grows more intricate. Unlocks high-tier alchemy recipes.", GameData.ItemRarity.EPIC)
	var town_hall = GameData.Item.new("Town Hall", "Here, the village's heart beats. Doubles village capacity; attracts skilled NPCs.", GameData.ItemRarity.LEGENDARY)
	var watchtower = GameData.Item.new("Watchtower", "Eyes that see beyond the horizon. Improves defense; reveals events sooner.", GameData.ItemRarity.EPIC)
	
	# Add recipes from the table
	recipes.append(GameData.Recipe.new("Stone Block", "Combine earth twice for solid foundation", 
		[GameData.ElementType.EARTH, GameData.ElementType.EARTH], stone_block, 1, 1.0, 0.9))
	
	recipes.append(GameData.Recipe.new("Iron Ingot", "Refine metal twice for pure strength", 
		[GameData.ElementType.METAL, GameData.ElementType.METAL], iron_ingot, 2, 1.5, 0.8))
	
	# Add structure recipes first (these should be prioritized)
	recipes.append(GameData.Recipe.new("Campfire", "Combine fire twice with organic for warmth", 
		[GameData.ElementType.FIRE, GameData.ElementType.FIRE, GameData.ElementType.ORGANIC], campfire, 4, 2.5, 0.8))
	
	recipes.append(GameData.Recipe.new("Water Well", "Combine earth twice with water twice for sustenance", 
		[GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.WATER, GameData.ElementType.WATER], water_well, 5, 3.0, 0.7))
	
	recipes.append(GameData.Recipe.new("Wooden Hut", "Combine organic three times with life for shelter", 
		[GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.LIFE], wooden_hut, 6, 3.5, 0.6))
	
	recipes.append(GameData.Recipe.new("Blacksmith Forge", "Combine earth four times with fire and metal twice", 
		[GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.FIRE, GameData.ElementType.METAL, GameData.ElementType.METAL], blacksmith_forge, 8, 4.0, 0.5))
	
	recipes.append(GameData.Recipe.new("Farm Plot", "Combine organic three times with water twice and life", 
		[GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.WATER, GameData.ElementType.WATER, GameData.ElementType.LIFE], farm_plot, 7, 3.5, 0.6))
	
	recipes.append(GameData.Recipe.new("Marketplace", "Combine organic three times with earth three times and air", 
		[GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.AIR], marketplace, 9, 4.5, 0.4))
	
	recipes.append(GameData.Recipe.new("Alchemy Laboratory", "Combine earth six times with fire and void", 
		[GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.FIRE, GameData.ElementType.VOID], alchemy_laboratory, 10, 5.0, 0.3))
	
	recipes.append(GameData.Recipe.new("Town Hall", "Combine earth ten times with metal four times and life three times", 
		[GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.METAL, GameData.ElementType.METAL, GameData.ElementType.METAL, GameData.ElementType.METAL, GameData.ElementType.LIFE, GameData.ElementType.LIFE, GameData.ElementType.LIFE], town_hall, 12, 6.0, 0.2))
	
	recipes.append(GameData.Recipe.new("Watchtower", "Combine organic five times with metal twice and air", 
		[GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.METAL, GameData.ElementType.METAL, GameData.ElementType.AIR], watchtower, 8, 4.0, 0.5))
	
	# Now add basic item recipes
	recipes.append(GameData.Recipe.new("Glass Shard", "Heat earth with fire to create transparency", 
		[GameData.ElementType.EARTH, GameData.ElementType.FIRE], glass_shard, 3, 2.0, 0.7))
	
	recipes.append(GameData.Recipe.new("Steam Jet", "Combine water and fire for power", 
		[GameData.ElementType.WATER, GameData.ElementType.FIRE], steam_jet, 3, 2.0, 0.8))
	
	recipes.append(GameData.Recipe.new("Wood Plank", "Organic material shaped by nature", 
		[GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC], wood_plank, 1, 1.0, 0.9))
	
	recipes.append(GameData.Recipe.new("Bronze Alloy", "Blend copper and tin for flexibility", 
		[GameData.ElementType.COPPER, GameData.ElementType.TIN], bronze_alloy, 4, 2.5, 0.7))
	
	recipes.append(GameData.Recipe.new("Living Seed", "Infuse organic matter with life essence", 
		[GameData.ElementType.ORGANIC, GameData.ElementType.LIFE], living_seed, 5, 3.0, 0.6))
	
	recipes.append(GameData.Recipe.new("Healing Salve", "Combine organic, water, and life for healing", 
		[GameData.ElementType.ORGANIC, GameData.ElementType.WATER, GameData.ElementType.LIFE], healing_salve, 6, 3.5, 0.5))
	
	recipes.append(GameData.Recipe.new("Energy Crystal", "Void consumes fire to create energy", 
		[GameData.ElementType.FIRE, GameData.ElementType.VOID], energy_crystal, 7, 4.0, 0.4))
	
	# Note: Wind Turbine requires Energy Crystal item, which would need special handling
	# For now, let's make it a simpler recipe
	recipes.append(GameData.Recipe.new("Wind Turbine", "Combine metal and air for wind power", 
		[GameData.ElementType.METAL, GameData.ElementType.AIR], wind_turbine, 5, 3.0, 0.6))
	
	# Structure recipes are now added at the beginning for priority
	
	print("Created ", recipes.size(), " recipes:")
	for recipe in recipes:
		print("  - ", recipe.name, " (", recipe.required_elements.size(), " elements)")

func add_element_to_circle(element: GameData.Element, circle_center: Vector2):
	print("Adding element: ", element.name, " (", element.type, ")")
	print("Current state - Active recipe: ", active_recipe.name if active_recipe else "None", ", Added elements: ", added_elements, ", In progress: ", transmutation_in_progress)
	print("Active recipe object: ", active_recipe)
	
	# If no active recipe, find one that matches this element
	if active_recipe == null:
		print("No active recipe, searching for matching recipe...")
		
		# First, look for recipes that require multiple instances of this element
		var best_recipe = null
		var max_element_count = 0
		
		print("Searching for recipes with multiple instances of ", element.name, "...")
		for recipe in recipes:
			if element.type in recipe.required_elements:
				var element_count = recipe.required_elements.count(element.type)
				print("  Found recipe: ", recipe.name, " with ", element_count, "x ", element.name)
				if element_count > max_element_count:
					max_element_count = element_count
					best_recipe = recipe
					print("    -> New best recipe: ", best_recipe.name, " (", max_element_count, "x ", element.name, ")")
		
		# If we found a recipe with multiple instances, use it
		if best_recipe and max_element_count > 1:
			print("Found recipe requiring multiple instances: ", best_recipe.name, " (", max_element_count, "x ", element.name, ")")
			active_recipe = best_recipe
			added_elements.clear()
			added_elements.append(element.type)
			element_added.emit(element)
			_start_transmutation_animation(circle_center, element)
			return true
		else:
			print("No recipe found with multiple instances of ", element.name, " (max found: ", max_element_count, ")")
		
		# Otherwise, use the first matching recipe (original behavior)
		for recipe in recipes:
			if element.type in recipe.required_elements:
				print("Found matching recipe: ", recipe.name)
				active_recipe = recipe
				added_elements.clear()
				added_elements.append(element.type)
				element_added.emit(element)
				_start_transmutation_animation(circle_center, element)
				return true
		print("No matching recipe found for element: ", element.name)
		return false
	
	# If we have an active recipe, check if this element is needed
	if element.type in active_recipe.required_elements:
		# Check if we can add more of this element type
		var current_count = added_elements.count(element.type)
		var required_count = active_recipe.required_elements.count(element.type)
		
		if current_count >= required_count:
			print("Element already added maximum times: ", element.name, " (", current_count, "/", required_count, ")")
			return false  # Element already added maximum times
		
		# Add the element
		added_elements.append(element.type)
		print("Added element: ", element.name, ". Total elements: ", added_elements.size(), "/", active_recipe.required_elements.size(), " (", element.name, ": ", current_count + 1, "/", required_count, ")")
		element_added.emit(element)
		_continue_transmutation_animation(circle_center, element)
		
		# Check if we have all required elements
		if _check_recipe_completion():
			print("Recipe complete! Completing transmutation...")
			_complete_transmutation(circle_center)
		
		return true
	
	print("Element not needed for current recipe: ", element.name)
	return false

func _check_recipe_completion() -> bool:
	if active_recipe == null:
		return false
	
	# Check if we have all required elements
	for required_element in active_recipe.required_elements:
		if required_element not in added_elements:
			return false
	
	return true

func _start_transmutation_animation(center: Vector2, element: GameData.Element):
	print("Starting transmutation animation for: ", element.name)
	
	# Create element particle effect
	var element_particles = _create_element_particles(element, center)
	add_child(element_particles)
	print("Element particles created and added")

func _continue_transmutation_animation(center: Vector2, element: GameData.Element):
	print("Continuing transmutation animation for: ", element.name)
	# Add more particles for additional elements
	var element_particles = _create_element_particles(element, center)
	add_child(element_particles)
	print("Additional element particles created and added")

func _create_element_particles(element: GameData.Element, position: Vector2) -> GPUParticles2D:
	var particles = GPUParticles2D.new()
	
	var material = ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	material.initial_velocity_min = 30.0
	material.initial_velocity_max = 80.0
	material.angular_velocity_min = -360.0
	material.angular_velocity_max = 360.0
	material.gravity = Vector3(0, -20.0, 0)
	material.lifetime_randomness = 0.2
	
	# Scale
	material.scale_min = 0.8
	material.scale_max = 2.0
	
	# Color over lifetime
	material.color_ramp = GradientTexture1D.new()
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(element.color.r, element.color.g, element.color.b, 1.0))
	gradient.add_point(0.7, Color(element.color.r, element.color.g, element.color.b, 0.6))
	gradient.add_point(1.0, Color(element.color.r, element.color.g, element.color.b, 0.0))
	material.color_ramp.gradient = gradient
	
	particles.process_material = material
	particles.amount = 50
	particles.lifetime = 2.0
	particles.one_shot = true
	particles.explosiveness = 0.3
	particles.position = position
	
	# Create element texture
	var element_texture = _create_element_texture(element.color)
	particles.texture = element_texture
	
	return particles

func _create_element_texture(color: Color) -> Texture2D:
	var image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Draw a glowing circle
	for x in range(16):
		for y in range(16):
			var distance = Vector2(x - 8, y - 8).length()
			if distance <= 7:
				var alpha = 1.0 - (distance / 7.0)
				alpha = alpha * alpha  # Square for better glow effect
				image.set_pixel(x, y, Color(color.r, color.g, color.b, alpha))
	
	return ImageTexture.create_from_image(image)

func _complete_transmutation(center: Vector2):
	print("Completing transmutation...")
	transmutation_in_progress = true  # Set to true to prevent further additions during completion
	
	# Calculate success based on recipe difficulty and random chance
	var success = randf() <= active_recipe.success_rate
	print("Transmutation success: ", success, " (rate: ", active_recipe.success_rate, ")")
	
	if success:
		# Create result item
		var result_item = active_recipe.result_item
		print("Creating item: ", result_item.name)
		add_item_to_inventory(result_item)
		
		# Show success animation
		_show_success_animation(center, result_item)
		
		transmutation_completed.emit(active_recipe, result_item)
		print("Transmutation completed successfully!")
	else:
		# Show failure animation
		_show_failure_animation(center)
		print("Transmutation failed!")
	
	# Reset active recipe and elements
	active_recipe = null
	added_elements.clear()
	transmutation_in_progress = false  # Reset for next transmutation

func _show_success_animation(center: Vector2, item: GameData.Item):
	# Create golden particle burst
	var success_particles = GPUParticles2D.new()
	
	var material = ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	material.emission_sphere_radius = 50.0
	material.initial_velocity_min = 100.0
	material.initial_velocity_max = 200.0
	material.angular_velocity_min = -720.0
	material.angular_velocity_max = 720.0
	material.gravity = Vector3(0, -50.0, 0)
	material.lifetime_randomness = 0.3
	
	# Scale
	material.scale_min = 1.0
	material.scale_max = 3.0
	
	# Golden color
	material.color_ramp = GradientTexture1D.new()
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color.GOLD)
	gradient.add_point(0.5, Color.YELLOW)
	gradient.add_point(1.0, Color.TRANSPARENT)
	material.color_ramp.gradient = gradient
	
	success_particles.process_material = material
	success_particles.amount = 100
	success_particles.lifetime = 3.0
	success_particles.one_shot = true
	success_particles.explosiveness = 1.0
	success_particles.position = center
	
	add_child(success_particles)
	
	# Remove particles after animation
	var timer = get_tree().create_timer(3.0)
	timer.timeout.connect(func(): success_particles.queue_free())

func _show_failure_animation(center: Vector2):
	# Create dark smoke effect
	var failure_particles = GPUParticles2D.new()
	
	var material = ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
	material.initial_velocity_min = 20.0
	material.initial_velocity_max = 60.0
	material.angular_velocity_min = -180.0
	material.angular_velocity_max = 180.0
	material.gravity = Vector3(0, -10.0, 0)
	material.lifetime_randomness = 0.4
	
	# Scale
	material.scale_min = 2.0
	material.scale_max = 5.0
	
	# Dark smoke color
	material.color_ramp = GradientTexture1D.new()
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color.DARK_GRAY)
	gradient.add_point(0.5, Color.GRAY)
	gradient.add_point(1.0, Color.TRANSPARENT)
	material.color_ramp.gradient = gradient
	
	failure_particles.process_material = material
	failure_particles.amount = 80
	failure_particles.lifetime = 2.0
	failure_particles.one_shot = true
	failure_particles.explosiveness = 0.5
	failure_particles.position = center
	
	add_child(failure_particles)
	
	# Remove particles after animation
	var timer = get_tree().create_timer(2.0)
	timer.timeout.connect(func(): failure_particles.queue_free())

func add_item_to_inventory(item: GameData.Item):
	print("Adding item to inventory: ", item.name)
	if inventory.size() < max_inventory_size:
		inventory.append(item)
		print("Item added successfully. Inventory size: ", inventory.size())
		inventory_updated.emit()
		return true
	print("Inventory full! Cannot add item: ", item.name)
	return false

func remove_item_from_inventory(index: int):
	if index >= 0 and index < inventory.size():
		inventory.remove_at(index)
		inventory_updated.emit()
		return true
	return false

func get_inventory() -> Array[GameData.Item]:
	return inventory

func get_recipes() -> Array[GameData.Recipe]:
	return recipes

func get_active_recipe() -> GameData.Recipe:
	return active_recipe

func is_transmutation_in_progress() -> bool:
	return transmutation_in_progress

func get_element_by_type(type: GameData.ElementType) -> GameData.Element:
	return GameData.Element.new(type)

func reset_transmutation():
	print("Resetting transmutation system...")
	print("Before reset - Active recipe: ", active_recipe, ", Added elements: ", added_elements)
	# Reset the transmutation system for a new circle
	active_recipe = null
	added_elements = []  # Recreate the array instead of just clearing
	transmutation_in_progress = false
	print("After reset - Active recipe: ", active_recipe, ", Added elements: ", added_elements)
	print("Transmutation system reset complete - Active recipe: ", active_recipe, ", Added elements: ", added_elements)
