extends Control

@onready var head_rect: TextureRect = $Head
@onready var eyes_rect: TextureRect = $Eyes
@onready var mouth_rect: TextureRect = $Mouth
@onready var accessory_rect: TextureRect = $Accessory

const HEAD_TEXTURES: = { 
	"oval": preload("res://assets/sprites/head_shapes/OvalShape.png"),
	"pear": preload("res://assets/sprites/head_shapes/PearShape.png"),
	"round": preload("res://assets/sprites/head_shapes/RoundHead.png"),
	"square": preload("res://assets/sprites/head_shapes/SquareHead.png"),
	"wide": preload("res://assets/sprites/head_shapes/WideShape.png"),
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
	"open": preload("res://assets/sprites/mouths/OpenMouth.png"),
	"smile": preload("res://assets/sprites/mouths/SmileMouth.png"),
	"wavy": preload("res://assets/sprites/mouths/WavyMouth.png"),
}

const ACCESSORY_TEXTURES:= {
	"antennae": preload("res://assets/sprites/accessories/Antennae.png"),
	"cres": preload("res://assets/sprites/accessories/Crest.png"),
	"horns": preload("res://assets/sprites/accessories/Horns.png"),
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

func apply_alien(head_name: String,eyes_count: int, colour_name: String,accessory_name: String,mouth_name: String = "neutral") -> void:
	var head_key := head_name.to_lower()
	head_rect.texture = HEAD_TEXTURES.get(head_key,HEAD_TEXTURES["oval"])
	var skin_colour: Color = COLOUR_MAP.get(colour_name.to_upper(),Color.WHITE)
	head_rect.modulate = skin_colour
	
	eyes_rect.texture = EYE_TEXTURES.get(eyes_count,EYE_TEXTURES[2])
	eyes_rect.modulate = Color.WHITE
	
	var mouth_key:= mouth_name.to_lower()
	mouth_rect.texture = MOUTH_TEXTURES.get(mouth_key, MOUTH_TEXTURES["neutral"])
	mouth_rect.modulate = Color.WHITE
	
	var accessory_key:= accessory_name.to_lower()
	if ACCESSORY_TEXTURES.has(accessory_key):
		accessory_rect.textures = ACCESSORY_TEXTURES[accessory_key]
		accessory_rect.modulate = Color.WHITE
		accessory_rect.show()
	else:
		accessory_rect.texture = null
		accessory_rect.hide()
