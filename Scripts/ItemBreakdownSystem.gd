extends RefCounted
class_name ItemBreakdownSystem

signal item_broken_down(item: GameData.Item, elements: Array[GameData.Element])
signal breakdown_failed(item: GameData.Item, reason: String)

# Breakdown recipes - what items can be broken down into
var breakdown_recipes: Dictionary = {}

func _init():
	_setup_breakdown_recipes()

func _setup_breakdown_recipes():
	# Basic items can be broken down into their component elements
	breakdown_recipes["Stone Block"] = [GameData.ElementType.EARTH, GameData.ElementType.EARTH]
	breakdown_recipes["Iron Ingot"] = [GameData.ElementType.METAL, GameData.ElementType.METAL]
	breakdown_recipes["Glass Shard"] = [GameData.ElementType.EARTH, GameData.ElementType.FIRE]
	breakdown_recipes["Steam Jet"] = [GameData.ElementType.WATER, GameData.ElementType.FIRE]
	breakdown_recipes["Wood Plank"] = [GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC]
	breakdown_recipes["Bronze Alloy"] = [GameData.ElementType.METAL, GameData.ElementType.COPPER]
	breakdown_recipes["Living Seed"] = [GameData.ElementType.ORGANIC, GameData.ElementType.LIFE]
	breakdown_recipes["Healing Salve"] = [GameData.ElementType.WATER, GameData.ElementType.LIFE, GameData.ElementType.ORGANIC]
	breakdown_recipes["Energy Crystal"] = [GameData.ElementType.FIRE, GameData.ElementType.VOID]
	breakdown_recipes["Wind Turbine"] = [GameData.ElementType.METAL, GameData.ElementType.AIR]
	
	# Structures can be broken down into more basic components
	breakdown_recipes["Campfire"] = [GameData.ElementType.FIRE, GameData.ElementType.FIRE, GameData.ElementType.ORGANIC]
	breakdown_recipes["Water Well"] = [GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.WATER, GameData.ElementType.WATER]
	breakdown_recipes["Wooden Hut"] = [GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.LIFE]
	breakdown_recipes["Blacksmith Forge"] = [GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.FIRE, GameData.ElementType.METAL, GameData.ElementType.METAL]
	breakdown_recipes["Farm Plot"] = [GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.WATER, GameData.ElementType.WATER, GameData.ElementType.LIFE]
	breakdown_recipes["Marketplace"] = [GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.AIR]
	breakdown_recipes["Alchemy Laboratory"] = [GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.FIRE, GameData.ElementType.VOID]
	breakdown_recipes["Town Hall"] = [GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.EARTH, GameData.ElementType.METAL, GameData.ElementType.METAL, GameData.ElementType.METAL, GameData.ElementType.METAL, GameData.ElementType.LIFE, GameData.ElementType.LIFE, GameData.ElementType.LIFE]
	breakdown_recipes["Watchtower"] = [GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.ORGANIC, GameData.ElementType.METAL, GameData.ElementType.METAL, GameData.ElementType.AIR]

func can_break_down(item: GameData.Item) -> bool:
	return breakdown_recipes.has(item.name)

func get_breakdown_elements(item: GameData.Item) -> Array[GameData.ElementType]:
	if can_break_down(item):
		return breakdown_recipes[item.name]
	return []

func break_down_item(item: GameData.Item) -> Array[GameData.Element]:
	if not can_break_down(item):
		breakdown_failed.emit(item, "Item cannot be broken down")
		return []
	
	var element_types = get_breakdown_elements(item)
	var elements: Array[GameData.Element] = []
	
	for element_type in element_types:
		var element = GameData.Element.new(element_type)
		elements.append(element)
	
	item_broken_down.emit(item, elements)
	print("Broke down ", item.name, " into ", elements.size(), " elements")
	return elements
