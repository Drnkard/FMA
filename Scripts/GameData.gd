extends RefCounted
class_name GameData

# Element types
enum ElementType {
	FIRE,
	WATER,
	EARTH,
	AIR,
	METAL,
	ORGANIC,
	LIGHT,
	DARK,
	LIFE,
	DEATH,
	VOID,
	COPPER,
	TIN
}

# Item rarity
enum ItemRarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY
}

# Element class
class Element:
	var type: ElementType
	var name: String
	var color: Color
	var icon: Texture2D
	var description: String
	
	func _init(element_type: ElementType):
		type = element_type
		match type:
			ElementType.FIRE:
				name = "Fire"
				color = Color.RED
				description = "Burning energy of transformation"
			ElementType.WATER:
				name = "Water"
				color = Color.BLUE
				description = "Flowing force of change"
			ElementType.EARTH:
				name = "Earth"
				color = Color.BROWN
				description = "Solid foundation of creation"
			ElementType.AIR:
				name = "Air"
				color = Color.CYAN
				description = "Free spirit of movement"
			ElementType.METAL:
				name = "Metal"
				color = Color.SILVER
				description = "Unbreakable strength"
			ElementType.ORGANIC:
				name = "Organic"
				color = Color.GREEN
				description = "Growing life force"
			ElementType.LIGHT:
				name = "Light"
				color = Color.YELLOW
				description = "Pure illumination"
			ElementType.DARK:
				name = "Dark"
				color = Color.PURPLE
				description = "Mysterious power"
			ElementType.LIFE:
				name = "Life"
				color = Color.PINK
				description = "Vital essence"
			ElementType.DEATH:
				name = "Death"
				color = Color.BLACK
				description = "Ending transformation"
			ElementType.VOID:
				name = "Void"
				color = Color.DARK_GRAY
				description = "Absence of all things"
			ElementType.COPPER:
				name = "Copper"
				color = Color.ORANGE
				description = "Conductive metal of communication"
			ElementType.TIN:
				name = "Tin"
				color = Color.LIGHT_GRAY
				description = "Soft metal of flexibility"

# Item class
class Item:
	var name: String
	var description: String
	var rarity: ItemRarity
	var icon: Texture2D
	var stack_size: int = 1
	var max_stack: int = 99
	
	func _init(item_name: String, item_description: String, item_rarity: ItemRarity):
		name = item_name
		description = item_description
		rarity = item_rarity

# Recipe class
class Recipe:
	var name: String
	var description: String
	var required_elements: Array[ElementType]
	var result_item: Item
	var difficulty: int  # 1-10 scale
	var transmutation_time: float
	var success_rate: float
	
	func _init(recipe_name: String, recipe_description: String, elements: Array[ElementType], result: Item, diff: int, time: float, rate: float):
		name = recipe_name
		description = recipe_description
		required_elements = elements
		result_item = result
		difficulty = diff
		transmutation_time = time
		success_rate = rate

