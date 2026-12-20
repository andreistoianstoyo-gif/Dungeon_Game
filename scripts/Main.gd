extends Control

const CURRENT_YEAR: int = 2026
const MAX_STRIKES: int = 3

@onready var booth_alien = $Booth/Alien
@onready var passport_popup: TextureRect = $PassportPopup
@onready var close_passport_btn: Button = $PassportPopup/ClosePassportBtn # [NOU]
@onready var passport_photo = $PassportPopup/PassportPhoto
@onready var doc_title_label: Label = $PassportPopup/DocTitleLabel
@onready var doc_info_label: Label = $PassportPopup/DocInfoLabel
@onready var doc_details_label: Label = $PassportPopup/DocDetailsLabel
@onready var rules_popup: Panel = $RulesPopup
@onready var rules_label: Label = $RulesPopup/RulesLabel
@onready var hud_label: Label = $HudLabel
@onready var feedback_label: Label = $FeedbackLabel
@onready var game_over_popup: Panel = $GameOverPopup
@onready var game_over_label: Label = $GameOverPopup/GameOverLabel
@onready var dialogue_label:Label = $DialogueLabel

@export var passport_texture: Texture2D
@export var id_card_texture: Texture2D

var purposes: Array[String] = ["Just passing by","Work","Travel","Steal...uh visit"]

var first_names: Array[String] = ["Zyx", "Pip", "Bloop", "Krag", "Vex", "Nyx", "Zorp", "Tali", "Drax", "Luma"]
var last_names: Array[String] = ["Kor", "Xenox", "Vorn", "Zyrax", "Kroll", "Prax", "Torak", "Krix", "Daro", "Bendu"]
var planets: Array[String] = ["Mars", "Zorgon", "Volor", "Darolan", "Titan", "Pluto", "Alpha-Qent", "Pandora", "Kira"]

var score: int = 0
var strikes: int = 0
var is_game_over: bool = false
var feedback_timer: float = 0.0

var is_passport_open: bool = false
var passport_tween: Tween

var current_name: String = ""
var current_planet: String = ""
var current_doc_type: String = "PASSPORT"
var current_doc_id: int = 10000
var current_expiry: int = 2030
var current_passport_color: String = "GREEN"
var current_purpose:String = ""


func _ready() -> void:
	rules_label.text = (
		"DAILY RULES:\n\n"
		+ "1. Only PASSPORT is allowed.\n"
		+ "2. Document must expire AFTER 2026.\n"
		+ "3. Color on passport must match the alien.\n"
		+ "4. Ask about purpose of the visit. Deny if suspicious!"
	)
	reset_game()


func _process(delta: float) -> void:
	if feedback_timer > 0.0:
		feedback_timer -= delta
		if feedback_timer <= 0.0:
			feedback_label.text = ""


func reset_game() -> void:
	score = 0
	strikes = 0
	is_game_over = false
	feedback_label.text = ""
	feedback_timer = 0.0
	close_passport_instant() 
	rules_popup.hide()
	game_over_popup.hide()
	update_hud()
	spawn_next_alien()


func spawn_next_alien() -> void:
	current_purpose = purposes.pick_random()
	dialogue_label.text = ""
	booth_alien.randomize_alien()
	passport_photo.copy_traits_from(booth_alien)

	current_name = first_names.pick_random() + " " + last_names.pick_random()
	current_planet = planets.pick_random()
	current_doc_id = randi_range(10000, 999999)
	current_doc_type = "PASSPORT"
	current_expiry = randi_range(2027, 2040)
	current_passport_color = booth_alien.chosen_color_name

	if randf() < 0.45:
		var possible_anomalies: Array[String] = ["expired", "wrong_doc"]
		if not booth_alien.disable_tint_for_testing:
			possible_anomalies.append("wrong_color")

		var anomaly: String = possible_anomalies.pick_random()
		if anomaly == "expired":
			current_expiry = randi_range(2022, CURRENT_YEAR)
		elif anomaly == "wrong_doc":
			var bad_docs: Array[String] = ["ID CARD", "STUDENT ID"]
			current_doc_type = bad_docs.pick_random()
		elif anomaly == "wrong_color":
			var other_colors: Array[String] = []
			for c_name in booth_alien.color_palette.keys():
				if c_name != booth_alien.chosen_color_name:
					other_colors.append(c_name)
			if not other_colors.is_empty():
				current_passport_color = other_colors.pick_random()

	update_passport_ui()

#images document
func update_passport_ui() -> void:
	doc_title_label.text = current_doc_type

	if current_doc_type == "ID CARD":
		if id_card_texture != null:
			passport_popup.texture = id_card_texture
		passport_popup.self_modulate = Color.WHITE
		passport_popup.size = Vector2(432, 288)
		close_passport_btn.position = Vector2(passport_popup.size.x - 40, 8)

		passport_photo.position = Vector2(22, 62)
		passport_photo.size = Vector2(90, 90)

		doc_title_label.position = Vector2(76, 8)
		doc_title_label.size = Vector2(270, 28)
		doc_title_label.add_theme_font_size_override("font_size", 20)
		doc_title_label.add_theme_color_override("font_color", Color("#78c8ff"))

		doc_info_label.position = Vector2(246, 62)
		doc_info_label.size = Vector2(170, 56)
		doc_info_label.add_theme_font_size_override("font_size", 14)
		doc_info_label.add_theme_constant_override("line_spacing", 6)
		doc_info_label.text = "ID: #" + str(current_doc_id) + "\nSECTOR: OUTER"

		doc_details_label.position = Vector2(140, 132)
		doc_details_label.size = Vector2(274, 132)
		doc_details_label.add_theme_font_size_override("font_size", 14)
		doc_details_label.add_theme_constant_override("line_spacing", 12)
		doc_details_label.text = (
			"NAME: " + current_name + "\n"
			+ "PLANET: " + current_planet + "\n"
			+ "EXPIRES: " + str(current_expiry) + "\n"
			+ "COLOR: " + current_passport_color
		)
	else:
		if passport_texture != null:
			passport_popup.texture = passport_texture

		if current_doc_type == "STUDENT ID":
			passport_popup.self_modulate = Color(1.0, 0.78, 0.78)
			doc_title_label.add_theme_color_override("font_color", Color("#9e1c2b"))
		else:
			passport_popup.self_modulate = Color.WHITE
			doc_title_label.add_theme_color_override("font_color", Color("#1a1f29"))

		passport_popup.size = Vector2(360, 480)
		close_passport_btn.position = Vector2(passport_popup.size.x - 42, 10)

		passport_photo.position = Vector2(38, 66)
		passport_photo.size = Vector2(90, 108)

		doc_title_label.position = Vector2(75, 22)
		doc_title_label.size = Vector2(210, 28)
		doc_title_label.add_theme_font_size_override("font_size", 16)

		doc_info_label.position = Vector2(154, 68)
		doc_info_label.size = Vector2(168, 105)
		doc_info_label.add_theme_font_size_override("font_size", 14)
		doc_info_label.add_theme_constant_override("line_spacing", 18)
		doc_info_label.text = (
			"ID: #" + str(current_doc_id) + "\n"
			+ "SECTOR: OUTER\n"
			+ "COLOR: " + current_passport_color
		)

		doc_details_label.position = Vector2(48, 206)
		doc_details_label.size = Vector2(270, 130)
		doc_details_label.add_theme_font_size_override("font_size", 15)
		doc_details_label.add_theme_constant_override("line_spacing", 26)
		doc_details_label.text = (
			"NAME: " + current_name + "\n"
			+ "PLANET: " + current_planet + "\n"
			+ "EXPIRES: " + str(current_expiry)
		)


func set_passport_open(should_open: bool) -> void:
	is_passport_open = should_open
	if passport_tween:
		passport_tween.kill()

	passport_popup.pivot_offset = passport_popup.size / 2.0
	passport_tween = create_tween()

	if should_open:
		passport_popup.scale = Vector2(0.85, 0.85)
		passport_popup.modulate.a = 0.0
		passport_popup.show()
		passport_tween.set_parallel(true)
		passport_tween.tween_property(passport_popup, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		passport_tween.tween_property(passport_popup, "modulate:a", 1.0, 0.12)
	else:
		passport_tween.set_parallel(true)
		passport_tween.tween_property(passport_popup, "scale", Vector2(0.85, 0.85), 0.12)
		passport_tween.tween_property(passport_popup, "modulate:a", 0.0, 0.12)
		passport_tween.chain().tween_callback(passport_popup.hide)


func close_passport_instant() -> void:
	is_passport_open = false
	if passport_tween:
		passport_tween.kill()
	passport_popup.scale = Vector2.ONE
	passport_popup.modulate.a = 1.0
	passport_popup.hide()


func evaluate_current_alien() -> Dictionary:
	if current_doc_type != "PASSPORT":
		return {"valid": false, "reason": "Wrong doc type: " + current_doc_type}
	if current_expiry <= CURRENT_YEAR:
		return {"valid": false, "reason": "Passport expired in " + str(current_expiry) + "!"}
	if current_passport_color != booth_alien.chosen_color_name:
		return {"valid": false, "reason": "Color mismatch (" + current_passport_color + " vs " + booth_alien.chosen_color_name + ")!"}
	if current_purpose == "Steal...uh visit":
		return {"valid":false,"reason":"Suspicious purpose!"}
	return {"valid": true, "reason": ""}


func submit_decision(player_approved: bool) -> void:
	if is_game_over:
		return

	var result: Dictionary = evaluate_current_alien()
	var is_correct: bool = (player_approved == result["valid"])

	if is_correct:
		score += 1
		show_feedback("CORRECT! +1", Color.GREEN)
	else:
		strikes += 1
		var reason: String = result["reason"]
		if reason.is_empty():
			reason = "That alien was valid!"
		show_feedback("WRONG! " + reason, Color.RED)

	update_hud()
	close_passport_instant() # [NOU]

	if strikes >= MAX_STRIKES:
		trigger_game_over()
	else:
		spawn_next_alien()


func show_feedback(message: String, color: Color) -> void:
	feedback_label.text = message
	feedback_label.add_theme_color_override("font_color", color)
	feedback_timer = 2.5


func update_hud() -> void:
	hud_label.text = "SCORE: " + str(score) + " | STRIKES: " + str(strikes) + "/" + str(MAX_STRIKES)


func trigger_game_over() -> void:
	is_game_over = true
	game_over_label.text = "GAME OVER\n\nFinal Score: " + str(score) + "\nReached " + str(MAX_STRIKES) + " strikes."
	game_over_popup.show()


func _on_passport_button_pressed() -> void:
	if not is_game_over:
		set_passport_open(not is_passport_open)


func _on_close_passport_btn_pressed() -> void:
	set_passport_open(false)


func _on_rules_button_pressed() -> void:
	if not is_game_over:
		rules_popup.visible = not rules_popup.visible


func _on_approve_button_pressed() -> void:
	submit_decision(true)


func _on_deny_button_pressed() -> void:
	submit_decision(false)


func _on_restart_button_pressed() -> void:
	reset_game()


func _input(event: InputEvent) -> void:
	if is_game_over:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			spawn_next_alien()
		elif event.keycode == KEY_R:
			rules_popup.visible = not rules_popup.visible
		elif event.keycode == KEY_P:
			set_passport_open(not is_passport_open)
		elif event.keycode == KEY_ESCAPE:
			set_passport_open(false)
			rules_popup.hide()
		elif event.keycode == KEY_1:
			_on_purpose_button_pressed()
 

func _on_purpose_button_pressed() -> void:
	if is_game_over:
		return
	dialogue_label.text = current_purpose
