extends Node

# Utility script to generate placeholder sprite images for testing
# Run this script to create basic sprite images in the Assets/Sprites folder

func generate_placeholder_sprites():
	"""Generate placeholder sprite images for all tile and structure types"""
	print("Generating placeholder sprites...")
	
	# Create directory if it doesn't exist
	var dir = DirAccess.open("res://")
	if not dir.dir_exists("Assets/Sprites"):
		dir.make_dir_recursive("Assets/Sprites")
	
	# Generate tile sprites
	_generate_tile_sprite("Empty", Color.GRAY)
	_generate_tile_sprite("Forest", Color.DARK_GREEN)
	_generate_tile_sprite("Mountain", Color.BROWN)
	_generate_tile_sprite("Lake", Color.BLUE)
	_generate_tile_sprite("River", Color.LIGHT_BLUE)
	_generate_tile_sprite("Grassland", Color.LIGHT_GREEN)
	
	# Generate exhausted tile sprites
	_generate_tile_sprite("ExhaustedForest", Color.DARK_GRAY)
	_generate_tile_sprite("ExhaustedMountain", Color(0.4, 0.2, 0.1))  # Brown
	_generate_tile_sprite("ExhaustedLake", Color(0.0, 0.0, 0.5))      # Dark Blue
	_generate_tile_sprite("ExhaustedRiver", Color(0.4, 0.4, 0.6))     # Gray Blue
	_generate_tile_sprite("ExhaustedGrassland", Color(0.0, 0.3, 0.0)) # Dark Green
	
	# Generate structure sprites
	_generate_structure_sprite("Campfire", Color.ORANGE, "🔥")
	_generate_structure_sprite("WaterWell", Color.CYAN, "💧")
	_generate_structure_sprite("WoodenHut", Color.YELLOW, "🏠")
	_generate_structure_sprite("BlacksmithForge", Color.RED, "⚒️")
	_generate_structure_sprite("FarmPlot", Color.GREEN, "🌾")
	_generate_structure_sprite("Marketplace", Color.PURPLE, "🏛️")
	_generate_structure_sprite("AlchemyLab", Color.MAGENTA, "⚗️")
	_generate_structure_sprite("TownHall", Color.GOLD, "🏰")
	_generate_structure_sprite("Watchtower", Color.SILVER, "🗼")
	
	# Generate player sprite
	_generate_player_sprite()
	
	print("Placeholder sprites generated successfully!")

func _generate_tile_sprite(name: String, color: Color):
	"""Generate a simple tile sprite that tiles seamlessly"""
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(color)
	
	# Add some texture variation that tiles seamlessly
	var rng = RandomNumberGenerator.new()
	rng.seed = name.hash()
	
	# Special handling for water tiles to make them more distinctive
	if name == "Lake" or name == "River":
		# Create wave patterns for water
		for x in range(64):
			for y in range(64):
				var pixel = image.get_pixel(x, y)
				
				# Create wave patterns
				var wave1 = sin(x * 0.3 + y * 0.1) * 0.1
				var wave2 = sin(x * 0.1 + y * 0.4) * 0.08
				var wave3 = sin(x * 0.2 + y * 0.2) * 0.06
				
				var total_wave = wave1 + wave2 + wave3
				
				# Add some depth variation
				var depth = sin(x * 0.15) * cos(y * 0.15) * 0.05
				
				pixel.r = clamp(pixel.r + total_wave + depth, 0.0, 1.0)
				pixel.g = clamp(pixel.g + total_wave + depth, 0.0, 1.0)
				pixel.b = clamp(pixel.b + total_wave + depth, 0.0, 1.0)
				
				image.set_pixel(x, y, pixel)
	elif name.begins_with("Exhausted"):
		# Create exhausted/worn out appearance for depleted tiles
		for x in range(64):
			for y in range(64):
				var pixel = image.get_pixel(x, y)
				
				# Darken the base color significantly
				pixel.r *= 0.4
				pixel.g *= 0.4
				pixel.b *= 0.4
				
				# Add some "cracked" or "worn" patterns
				var crack1 = sin(x * 0.5 + y * 0.3) * 0.1
				var crack2 = sin(x * 0.2 + y * 0.7) * 0.08
				var wear = sin(x * 0.1 + y * 0.1) * 0.05
				
				var total_wear = crack1 + crack2 + wear
				
				# Add some gray/brown tint to show exhaustion
				pixel.r = clamp(pixel.r + total_wear * 0.3, 0.0, 1.0)
				pixel.g = clamp(pixel.g + total_wear * 0.2, 0.0, 1.0)
				pixel.b = clamp(pixel.b + total_wear * 0.1, 0.0, 1.0)
				
				image.set_pixel(x, y, pixel)
	else:
		# Create seamless noise pattern for other tiles
		for x in range(64):
			for y in range(64):
				var pixel = image.get_pixel(x, y)
				
				# Use sine waves for seamless tiling
				var noise_x = sin(x * 0.2) * 0.05
				var noise_y = sin(y * 0.2) * 0.05
				var noise_xy = sin(x * 0.1 + y * 0.1) * 0.03
				
				var total_noise = noise_x + noise_y + noise_xy
				
				pixel.r = clamp(pixel.r + total_noise, 0.0, 1.0)
				pixel.g = clamp(pixel.g + total_noise, 0.0, 1.0)
				pixel.b = clamp(pixel.b + total_noise, 0.0, 1.0)
				
				image.set_pixel(x, y, pixel)
	
	_save_image(image, "Assets/Sprites/" + name + ".png")

func _generate_structure_sprite(name: String, color: Color, symbol: String):
	"""Generate a simple structure sprite that's properly centered"""
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Draw a simple structure icon centered in the tile
	var center = Vector2(32, 32)
	for x in range(64):
		for y in range(64):
			var pos = Vector2(x, y)
			var distance = pos.distance_to(center)
			
			# Create a more defined structure shape
			if distance < 18:
				image.set_pixel(x, y, color)
			elif distance < 22:
				image.set_pixel(x, y, color.darkened(0.2))
			elif distance < 26:
				image.set_pixel(x, y, color.darkened(0.4))
	
	_save_image(image, "Assets/Sprites/" + name + ".png")

func _generate_player_sprite():
	"""Generate a simple player sprite"""
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Draw a simple player icon (red circle with white center)
	var center = Vector2(32, 32)
	for x in range(64):
		for y in range(64):
			var pos = Vector2(x, y)
			var distance = pos.distance_to(center)
			
			if distance < 15:
				image.set_pixel(x, y, Color.WHITE)
			elif distance < 25:
				image.set_pixel(x, y, Color.RED)
	
	_save_image(image, "Assets/Sprites/Player.png")

func _save_image(image: Image, path: String):
	"""Save an image to a file"""
	var error = image.save_png(path)
	if error == OK:
		print("Saved: " + path)
	else:
		print("Failed to save: " + path + " (Error: " + str(error) + ")")

# Call this function to generate all sprites
func _ready():
	# Uncomment the line below to generate placeholder sprites
	# generate_placeholder_sprites()
	pass
