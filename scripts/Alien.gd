extends Control

@onready var head_rect: TextureRect = $Head
@onready var eyes_rect: TextureRect = $Eyes
@onready var mouth_rect: TextureRect = $Mouth
@onready var accessory_rect: TextureRect = $Accessory
@onready var cloth_rect: TextureRect = $Clothes
@onready var neck_rect: TextureRect = $Neck
@onready var accessory_shadow_rect: TextureRect = $AccessoryShadow
@onready var timer: Timer = $Timer

var closed_mouth_texture: Texture2D = null
var is_mouth_open:bool = false

const OPEN_MOUTH_TEXTURE:= preload("res://assets/sprites/mouths/OpenMouth.png")
const NECK:= preload("res://assets/sprites/clothes/Neck.png")

const HEAD_TEXTURES: = { 
	"oval": preload("res://assets/sprites/head_shapes/OvalHead.png"),
	"triangle": preload("res://assets/sprites/head_shapes/TriangleHead.png"),
	"round": preload("res://assets/sprites/head_shapes/RoundHead.png"),
	"square": preload("res://assets/sprites/head_shapes/SquareHead.png"),
	"wide": preload("res://assets/sprites/head_shapes/WideHead.png"),
}

const EYE_TEXTURES:= {
	1: preload("res://assets/sprites/eyes/OneEye.png"),
	2: preload("res://assets/sprites/eyes/TwoEyes.png"),
	4: preload("res://assets/sprites/eyes/FourEyes.png"),
	6: preload("res://assets/sprites/eyes/SixEyes.png"),
}

const MOUTH_TEXTURES:= {
	"fangs": preload("res://assets/sprites/mouths/FangsMouth.png"),
	"frown": preload("res://assets/sprites/mouths/FrownMouth.png"),
	"neutral": preload("res://assets/sprites/mouths/NeutralMouth.png"),
	"smile": preload("res://assets/sprites/mouths/SmileMouth.png"),
	"sad": preload("res://assets/sprites/mouths/SadMouth.png"),
}

const ACCESSORY_TEXTURES:= {
	"antennae": preload("res://assets/sprites/accessories/Antennae.png"),
	"antennae_shadow": preload("res://assets/sprites/accessories/AntennaeShadow.png"),
	"crest": preload("res://assets/sprites/accessories/Crest.png"),
	"crest_shadow": preload("res://assets/sprites/accessories/CrestShadow.png"),
	"horns": preload("res://assets/sprites/accessories/Horns.png"),
	"horns_shadow": preload("res://assets/sprites/accessories/HornsShadow.png")
}


const CLOTHES_TEXTURES:= {
	"green_shirt": preload("res://assets/sprites/clothes/GreenShirt.png"),
	"gray_hoodie": preload("res://assets/sprites/clothes/GreyHoodie.png"),
}

const COLOUR_MAP:= {
	"GREEN": Color("#5fd36f"),
	"PURPLE": Color("#a86be6"),
	"ORANGE": Color("#f08d3c"),
	"YELLOW": Color("#f2dc50"),
	"RED": Color("#e05252"),
	"BLUE": Color("#5ca4f0"),
	"PINK": Color("#f084c4"),
}

static func get_random_mouth() -> String:
	var keys: Array = MOUTH_TEXTURES.keys()
	return keys[randi() % keys.size()]

static func get_random_cloth() -> String:
	var keys: Array = CLOTHES_TEXTURES.keys()
	return keys[randi() % keys.size()]

func apply_alien(head_name: String,eyes_count: int, colour_name: String,accessory_name: String,mouth_name: String = "neutral",cloth_name:String = "grey_hoodie") -> void:
	var head_key := head_name.to_lower()
	head_rect.texture = HEAD_TEXTURES.get(head_key,HEAD_TEXTURES["oval"])
	var skin_colour: Color = COLOUR_MAP.get(colour_name.to_upper(),Color.WHITE)
	head_rect.modulate = skin_colour
	
	eyes_rect.texture = EYE_TEXTURES.get(eyes_count,EYE_TEXTURES[2])
	eyes_rect.modulate = Color.WHITE
	
	var mouth_key:= mouth_name.to_lower()
	mouth_rect.texture = MOUTH_TEXTURES.get(mouth_key, MOUTH_TEXTURES["neutral"])
	closed_mouth_texture = mouth_rect.texture
	stop_talking()
	mouth_rect.modulate = Color.WHITE
	
	
	var accessory_key:= accessory_name.to_lower()
	if ACCESSORY_TEXTURES.has(accessory_key + "_shadow"):
		accessory_rect.texture = ACCESSORY_TEXTURES[accessory_key]
		accessory_shadow_rect.texture = ACCESSORY_TEXTURES[accessory_key + "_shadow"]
		if accessory_rect.texture == ACCESSORY_TEXTURES["antennae"]:
			accessory_rect.modulate = skin_colour
		else:
			accessory_rect.modulate = Color.WHITE
			accessory_rect.show()
	else:
		accessory_rect.texture = null
		accessory_shadow_rect.texture = null
		accessory_rect.hide()
	
	var cloth_key:= cloth_name.to_lower()
	cloth_rect.texture = CLOTHES_TEXTURES.get(cloth_key, CLOTHES_TEXTURES["gray_hoodie"])
	cloth_rect.modulate = Color.WHITE
	
	neck_rect.texture = NECK
	neck_rect.modulate = skin_colour
	

func start_talking() -> void:
	is_mouth_open = false
	timer.start()
	
func stop_talking() -> void:
	timer.stop()
	is_mouth_open = false
	mouth_rect.texture = closed_mouth_texture

func _on_timer_timeout() -> void:
	is_mouth_open = not is_mouth_open
	if is_mouth_open:
		mouth_rect.texture = OPEN_MOUTH_TEXTURE
	else:
		mouth_rect.texture = closed_mouth_texture
