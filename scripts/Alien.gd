extends Control

@onready var body_rect: TextureRect = $Body
@onready var eyes_rect: TextureRect = $Eyes
@onready var mouth_rect: TextureRect = $Mouth
@onready var accessory_rect: TextureRect = $Accessory

@export var body_textures: Array[Texture2D] = []
@export var eye_textures: Array[Texture2D] = []
@export var mouth_textures: Array[Texture2D] = []
@export var accessory_textures: Array[Texture2D] = []

# Bifează în Inspector cât timp testezi cu alien.png (care e deja verde)
# Debifează când desenezi corpuri albe/gri, ca să se coloreze curat
@export var disable_tint_for_testing: bool = true

var color_palette: Dictionary = {
	"GREEN": Color.GREEN,
	"PURPLE": Color.PURPLE,
	"BLUE": Color.BLUE,
	"YELLOW": Color.YELLOW,
	"RED": Color.RED,
	"ORANGE": Color.ORANGE,
}

var chosen_body_index: int = -1
var chosen_eyes_index: int = -1
var chosen_mouth_index: int = -1
var chosen_accessory_index: int = -1
var chosen_color_name: String = "GREEN"
var chosen_color: Color = Color.GREEN


func _ready() -> void:
	randomize_alien()


func randomize_alien() -> void:
	var color_names: Array = color_palette.keys()
	chosen_color_name = color_names.pick_random()
	chosen_color = color_palette[chosen_color_name]

	chosen_body_index = randi_range(0, body_textures.size() - 1) if not body_textures.is_empty() else -1
	chosen_eyes_index = randi_range(0, eye_textures.size() - 1) if not eye_textures.is_empty() else -1
	chosen_mouth_index = randi_range(0, mouth_textures.size() - 1) if not mouth_textures.is_empty() else -1
	chosen_accessory_index = randi_range(0, accessory_textures.size() - 1) if not accessory_textures.is_empty() else -1

	apply_current_traits()


func apply_current_traits() -> void:
	if disable_tint_for_testing:
		body_rect.modulate = Color.WHITE
	else:
		body_rect.modulate = chosen_color

	if chosen_body_index >= 0 and chosen_body_index < body_textures.size():
		body_rect.texture = body_textures[chosen_body_index]
	if chosen_eyes_index >= 0 and chosen_eyes_index < eye_textures.size():
		eyes_rect.texture = eye_textures[chosen_eyes_index]
	if chosen_mouth_index >= 0 and chosen_mouth_index < mouth_textures.size():
		mouth_rect.texture = mouth_textures[chosen_mouth_index]
	if chosen_accessory_index >= 0 and chosen_accessory_index < accessory_textures.size():
		accessory_rect.texture = accessory_textures[chosen_accessory_index]


func copy_traits_from(other_alien) -> void:
	body_textures = other_alien.body_textures
	eye_textures = other_alien.eye_textures
	mouth_textures = other_alien.mouth_textures
	accessory_textures = other_alien.accessory_textures
	disable_tint_for_testing = other_alien.disable_tint_for_testing

	chosen_color = other_alien.chosen_color
	chosen_color_name = other_alien.chosen_color_name
	chosen_body_index = other_alien.chosen_body_index
	chosen_eyes_index = other_alien.chosen_eyes_index
	chosen_mouth_index = other_alien.chosen_mouth_index
	chosen_accessory_index = other_alien.chosen_accessory_index
	apply_current_traits()
