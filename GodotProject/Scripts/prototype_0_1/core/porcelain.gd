extends RefCounted

# Explicit sheet positions keep dish art independent of unlock and display order.
const SHEETS := [
	preload("res://Assets/Ember/dishes1.png"),
	preload("res://Assets/Ember/dishes2.png"),
	preload("res://Assets/Ember/dishes3.png")
]
const RECIPES := [
	&"stir_fry_beef", &"tomahawk_steak", &"shabu_beef", &"white_rice", &"rice_porridge",
	&"crispy_rice", &"boiled_greens", &"stir_fry_greens", &"spicy_stir_fry_greens", &"flash_stir_fry_greens",
	&"plain_beef_porridge", &"greens_porridge", &"beef_porridge", &"greens_beef_porridge", &"beef_greens",
	&"beef_greens_rice_bowl", &"greens_fried_rice", &"beef_fried_rice", &"mixed_fried_rice", &"vegetable_rice",
	&"soaked_rice", &"greens_soaked_rice", &"beef_soaked_rice", &"greens_beef_soaked_rice", &"beef_greens_soup",
	&"mustard_greens", &"fried_white_rice", &"clear_stir_fry_beef", &"greens_soup", &"beef_soup",
	&"greens_rice_bowl", &"beef_rice_bowl", &"beef_braised_rice", &"greens_beef_braised_rice", &"crispy_rice_beef",
	&"spicy_fried_rice", &"spicy_beef_greens", &"spicy_beef_fried_rice", &"spicy_mixed_fried_rice", &"spicy_beef_soup",
	&"spicy_beef_greens_soup", &"pan_fried_rice_cake", &"greens_rice_cake", &"beef_rice_cake", &"greens_beef_rice_cake",
]
const COLUMNS := [16, 334, 651, 964, 1278, 1602]
const ROWS := [36, 350, 650, 950]
static var _textures: Dictionary = {}

static func dish(recipe: StringName) -> Texture2D:
	if _textures.has(recipe):
		return _textures[recipe]
	var slot := RECIPES.find(recipe)
	if slot < 0:
		return null
	@warning_ignore("integer_division")
	var sheet := slot / 15
	@warning_ignore("integer_division")
	var row := slot % 15 / 5
	var col := slot % 5
	var texture := AtlasTexture.new()
	texture.atlas = SHEETS[sheet]
	texture.region = Rect2(COLUMNS[col], ROWS[row], COLUMNS[col+1]-COLUMNS[col], ROWS[row+1]-ROWS[row])
	texture.filter_clip = true
	_textures[recipe] = texture
	return texture

const INGREDIENTS := [
	&"raw_beef_chunk", &"raw_steak", &"raw_beef_slices", &"marinated_beef_slices", &"raw_beef_dice",
	&"rice_bag_large", &"rice_bag_small", &"raw_rice", &"whole_greens", &"greens_leaf",
	&"cooking_oil_bottle", &"salt_bottle", &"chili_segment", &"marinade", &"mustard",
]
const INGREDIENT_COLUMNS := [16, 324, 651, 967, 1283, 1602]
const INGREDIENT_ROWS := [44, 325, 625, 945]
static var _ingredients: Dictionary = {}


static func ingredient(key: StringName) -> Texture2D:
	if _ingredients.has(key):
		return _ingredients[key]
	var slot := INGREDIENTS.find(key)
	if slot < 0:
		return null
	@warning_ignore("integer_division")
	var row := slot / 5
	var col := slot % 5
	var start := Vector2(INGREDIENT_COLUMNS[col], INGREDIENT_ROWS[row])
	var end := Vector2(INGREDIENT_COLUMNS[col + 1], INGREDIENT_ROWS[row + 1])
	var texture := AtlasTexture.new()
	texture.atlas = preload("res://Assets/Ember/ingredients.png")
	texture.region = Rect2(start, end - start)
	texture.filter_clip = true
	_ingredients[key] = texture
	return texture
