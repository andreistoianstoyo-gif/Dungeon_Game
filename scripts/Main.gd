extends Control

const CURRENT_YEAR: int = 2026
const MAX_STRIKES: int = 3
const MAX_DAYS: int = 7
const MIN_ALIENS_PER_DAY: int = 5
const MAX_ALIENS_PER_DAY: int = 10
const SPECIES_PER_PAGE: int = 2

const STAMP_APPROVED_TEXTURE := preload("res://assets/sprites/Approved.png")
const STAMP_DENIED_TEXTURE := preload("res://assets/sprites/Denied.png")

#NODES REFERENCES
@onready var booth = $Booth
@onready var booth_alien = $Booth/Alien
@onready var passport_button: TextureButton = $PassportButton
@onready var passport_popup: Control = $PassportPopup
@onready var passport_layout: TextureRect = $PassportPopup/PassportLayout
@onready var id_card_layout: TextureRect = $PassportPopup/IdCardLayout
@onready var rules_popup: Control = $RulesPopup
@onready var rules_label: Label = $RulesPopup/RulesLabel
@onready var bestiary_popup: Control = $BestiaryPopup
@onready var left_page_label: Label = $BestiaryPopup/LeftPageLabel
@onready var right_page_label: Label = $BestiaryPopup/RightPageLabel
@onready var page_label: Label = $BestiaryPopup/PageLabel
@onready var hud_label: Label = $HudLabel
@onready var feedback_label: Label = $FeedbackLabel
@onready var game_over_popup: Panel = $GameOverPopup
@onready var game_over_label: Label = $GameOverPopup/GameOverLabel
@onready var dialogue_label:Label = $DialogueLabel
@onready var stamp_mark: TextureRect = $StampMark

#GENERATION DATAS
const BESTIARY_DATA: Dictionary = {
	"Mars": {"eyes": 2, "colour": "GREEN", "limbs": 4, "head": "round", "accessory": "antennae"},
	"Zorgon": {"eyes": 2, "colour": "PURPLE", "limbs": 6, "head": "square", "accessory": "horns"},
	"Volor": {"eyes": 1, "colour": "ORANGE", "limbs": 2, "head": "pear", "accessory": "crest"},
	"Darolan": {"eyes": 6, "colour": "YELLOW", "limbs": 2, "head": "wide", "accessory": "horns"},
	"Titan": {"eyes": 2, "colour": "RED", "limbs": 8, "head": "oval", "accessory": "horns"},
	"Pluto": {"eyes": 4, "colour": "ORANGE", "limbs": 4, "head": "pear", "accessory": "antennae"},
	"Alpha-Qent": {"eyes": 4, "colour": "BLUE", "limbs": 6, "head": "round", "accessory": "antennae"},
	"Pandora": {"eyes": 2, "colour": "BLUE", "limbs": 4, "head": "oval", "accessory": "crest"},
	"Kira": {"eyes": 4, "colour": "PINK", "limbs": 6, "head": "wide", "accessory": "crest"},
}

var species_names: Array[String] = []
var safe_purposes: Array[String] = ["Just passing by","Work","Travel"]
var bad_purposes: Array[String] = ["Steal...uh your heart","Bombing... the pool","Killing... the vibe"]
var first_names: Array[String] = ["Zyx", "Pip", "Bloop", "Gorgon", "Vela", "Beene","Krag", "Vex", "Nyx", "Nory","Zorp", "Quix", "Tlop", "Tali", "Morb", "Florp", "Drax", "Styla", "Rix", "Kale", "Lavi","Olo", "Mori", "Kael", "Klarp", "Bris", "Plip", "Tke", "Xeno", "Vornak", "Luma", "Plorb","Jole", "Gar"]
var last_names: Array[String] = ["Kor","Xenox","De Lerak","Nueva","Busi", "Vorn", "Zyrax", "Durla","Kroll", "Naschkov","Prax","Jonie", "Splik", "Torak", "Krix", "Daro","Bendu", "Dalv", "Qir", "Lap",]
var possible_limbs: Array[int] = [2,4,6,8]

#GAME STATE
var score: int = 0
var strikes: int = 0
var day: int = 1
var aliens_today: int = 0
var aliens_per_day: int = 5
var bestiary_page: int = 0
var is_game_over: bool = false
var is_transitioning: bool = false
var feedback_timer: float = 0.0

var is_passport_open: bool = false
var passport_tween: Tween
var passport_slide_tween: Tween
var active_doc_layout: TextureRect = null

#ANIMATION STATE
var main_home_pos: Vector2 = Vector2.ZERO
var alien_home_pos: Vector2 = Vector2.ZERO
var passport_home_pos: Vector2 = Vector2.ZERO
var alien_idle_tween: Tween
var alien_move_tween: Tween
var dialogue_tween: Tween
var stamp_tween: Tween
var shake_tween: Tween
var bestiary_flip_tween: Tween

#CURRENT ALIEN DATA
var current_name: String = ""
var current_planet: String = ""
var current_mouth: String = "neutral"
var current_doc_type: String = "PASSPORT"
var current_doc_id: int = 10000
var current_expire_date: int = 2030
var current_limbs: int = 4
var current_purpose: String = ""
var spoken_planet: String = ""
var spoken_limbs: int = 4
var is_lying:bool = false
var consecutive_anomalies: int = 0


func _ready() -> void:
	main_home_pos = position
	alien_home_pos = booth_alien.position
	passport_home_pos = passport_button.position
	stamp_mark.hide()
	
	for button_path in ["ApproveButton","DenyButton","RulesButton","BestiaryButton","PassportButton","PurposeButton","OriginButton","LimbsButton"]:
		if has_node(button_path):
			setup_button_juice(get_node(button_path))
			
	species_names.clear()
	for planet_key in BESTIARY_DATA.keys():
		species_names.append(str(planet_key))
	aliens_today = 0
	consecutive_anomalies = 0
	aliens_per_day = randi_range(MIN_ALIENS_PER_DAY, MAX_ALIENS_PER_DAY)
	reset_game()
	
	
func _process(delta: float) -> void:
	if feedback_timer > 0.0:
		feedback_timer -= delta
		if feedback_timer <= 0.0:
			feedback_label.text = ""


func reset_game() -> void:
	score = 0
	strikes = 0
	day = 1
	aliens_today = 0
	bestiary_page = 0
	is_game_over = false
	is_transitioning = false
	feedback_label.text = ""
	feedback_timer = 0.0
	close_passport_instant()
	bestiary_popup.hide()
	rules_popup.show()
	game_over_popup.hide()
	update_rules_text()
	update_bestiary_ui()
	update_hud()
	spawn_next_alien()


func update_rules_text() -> void:
	var txt: String = (
		"DAY " + str(day) + " RULES:\n\n"
		+ "1. Only PASSPORT is allowed.\n"
		+ "2. Document must expire AFTER " + str(CURRENT_YEAR) + "."
	)
	if day >= 2:
		txt += "\n3. Ask [1] PURPOSE? Deny if suspicious!"
	if day >= 3:
		txt += "\n4. Ask [2] ORIGIN? and [3] LIMBS? Deny if lying!"
		txt += "\n5. Check [B] BESTIARY! Limbs must match the planet."
	rules_label.text = txt

func update_bestiary_ui() ->void:
	var total_pages: int = maxi(1, int(ceil(float(species_names.size()) / float(SPECIES_PER_PAGE))))
	var start_index:int = bestiary_page * SPECIES_PER_PAGE
	left_page_label.text = format_species_entry(start_index)
	right_page_label.text = format_species_entry(start_index + 1)
	page_label.text = "PAGE " + str(bestiary_page + 1) + "/" + str(total_pages)


func format_species_entry(index: int) -> String:
	if index >= species_names.size():
		return ""
	var planet_name: String = species_names[index]
	var traits: Dictionary = BESTIARY_DATA[planet_name]
	return (planet_name.to_upper() + "\n\n" + "LIMBS: " + str(traits["limbs"]) + "\n" + "EYES: " + str(traits["eyes"]) + "\n" + "COLOR " + str(traits["colour"]) + "\n" + "HEAD: " + str(traits["head"]) + "\n" + "TRAIT: " + str(traits["accessory"]).to_upper())


func change_bestiary_page(direction: int) -> void:
	var total_pages: int = maxi(1, int(ceil(float(species_names.size()) / float(SPECIES_PER_PAGE))))
	bestiary_page = posmod(bestiary_page + direction, total_pages)
	
	if bestiary_flip_tween and bestiary_flip_tween.is_valid():
		bestiary_flip_tween.kill()
	left_page_label.pivot_offset = left_page_label.size / 2.0
	right_page_label.pivot_offset = right_page_label.size / 2.0
	
	bestiary_flip_tween = create_tween()
	bestiary_flip_tween.set_parallel(true)
	bestiary_flip_tween.tween_property(left_page_label, "scale:x", 0.0, 0.007)
	bestiary_flip_tween.tween_property(right_page_label, "scale:x", 0.0, 0.007)
	bestiary_flip_tween.chain().tween_callback(update_bestiary_ui)
	bestiary_flip_tween.chain().set_parallel(true)
	bestiary_flip_tween.tween_property(left_page_label, "scale:x", 1.0, 0.09)
	bestiary_flip_tween.tween_property(right_page_label, "scale:x", 1.0, 0.09)


func spawn_next_alien() -> void:
	set_dialogue("")
	
	current_name = first_names.pick_random() + " " + last_names.pick_random()
	current_planet = species_names.pick_random()
	current_mouth = booth_alien.get_random_mouth()
	current_doc_id = randi_range(10000,99999)
	current_doc_type = "PASSPORT"
	current_expire_date = randi_range(2027,2040)
	current_limbs = int(BESTIARY_DATA[current_planet]["limbs"])
	current_purpose = safe_purposes.pick_random()
	
	spoken_planet = current_planet
	spoken_limbs = current_limbs
	is_lying = false
	
	var traits: Dictionary = BESTIARY_DATA[current_planet]
	booth_alien.apply_alien(traits["head"], traits["eyes"], traits["colour"], traits["accessory"], current_mouth)
	
	var anomaly_chance: float = 0.25 + (day - 1) * 0.05
	var is_first_alien: bool = (day == 1 and aliens_today == 0)
	var should_have_anomaly: bool = (not is_first_alien) and (consecutive_anomalies < 2) and (randf() < anomaly_chance)
	
	if should_have_anomaly:
		consecutive_anomalies += 1
		var possible_anomalies: Array[String] = ["expired", "wrong_doc"]
		if day >= 2:
			possible_anomalies.append("bad_purposes")
		if day >= 3:
			possible_anomalies.append("lie_origin")
			possible_anomalies.append("lie_limbs")
			possible_anomalies.append("wrong_limbs")
			
		var anomaly: String = possible_anomalies.pick_random()
		if anomaly == "expired":
			current_expire_date = randi_range(2022, CURRENT_YEAR)
		elif anomaly == "wrong_doc":
			var bad_docs: Array[String] = ["ID CARD", "STUDENT ID"]
			current_doc_type = bad_docs.pick_random()
		elif anomaly == "bad_purpose":
			current_purpose = bad_purposes.pick_random()
		elif anomaly == "lie_origin":
			var other_planets: Array[String] = []
			for p in species_names:
				if p != current_planet:
					other_planets.append(p)
			spoken_planet = other_planets.pick_random()
			is_lying = true
		elif anomaly == "lie_limbs":
			var other_limbs: Array[int] = []
			for n in possible_limbs:
				if n != current_limbs:
					other_limbs.append(n)
			spoken_limbs = other_limbs.pick_random()
			is_lying = true
		elif anomaly == "wrong_limbs":
			var fake_limbs: Array[int] = []
			for n in possible_limbs:
				if n != current_limbs:
					fake_limbs.append(n)
			current_limbs = fake_limbs.pick_random()
			spoken_limbs = current_limbs
	else:
		consecutive_anomalies = 0

	update_passport_ui()
	animate_alien_in()
	animate_passport_in()
	
func update_passport_ui() -> void:
	var doc_title: String = "Galactic Passport"
	var id_prefix: String = "DOC. ID: #"

	if current_doc_type == "ID CARD":
		passport_layout.hide()
		id_card_layout.show()
		active_doc_layout = id_card_layout
		doc_title = "PLANETARY ID"
		id_prefix = "ID: #"
	else:
		id_card_layout.hide()
		passport_layout.show()
		active_doc_layout = passport_layout

		if current_doc_type == "STUDENT ID":
			passport_layout.self_modulate = Color(1.0, 0.78, 0.78)
			passport_layout.get_node("TitleLabel").add_theme_color_override("font_color", Color("#9e1c2b"))
			doc_title = "Student ID Card"
		else:
			passport_layout.self_modulate = Color.WHITE
			passport_layout.get_node("TitleLabel").add_theme_color_override("font_color", Color("#1a1f29"))
			doc_title = "Galactic Passport"

	passport_popup.size = active_doc_layout.size

	active_doc_layout.get_node("Photo").copy_traits_from(booth_alien)
	active_doc_layout.get_node("TitleLabel").text = doc_title
	active_doc_layout.get_node("ClassLabel").text = "Class: Transit"
	active_doc_layout.get_node("IdLabel").text = id_prefix + str(current_doc_id)
	active_doc_layout.get_node("SectorLabel").text = "Sector: Outer"
	active_doc_layout.get_node("NameLabel").text = "Name: " + current_name
	active_doc_layout.get_node("PlanetLabel").text = "Planet: " + current_planet
	active_doc_layout.get_node("ExpiresLabel").text = "Expires: " + str(current_expiry)
	active_doc_layout.get_node("LimbsLabel").text = "Limbs: " + str(current_limbs)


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


func toggle_rules() -> void:
	if is_game_over:
		return
	rules_popup.visible = not rules_popup.visible
	if rules_popup.visible:
		bestiary_popup.hide()


func toggle_bestiary() -> void:
	if is_game_over:
		return
	bestiary_popup.visible = not bestiary_popup.visible
	if bestiary_popup.visible:
		rules_popup.hide()


func evaluate_current_alien() -> Dictionary:
	if current_doc_type != "PASSPORT":
		return {"valid": false, "reason": "Wrong doc type: " + current_doc_type}
	if current_expiry <= CURRENT_YEAR:
		return {"valid": false, "reason": "Passport expired in " + str(current_expiry) + "!"}
	if day >= 2 and current_purpose in bad_purposes:
		return {"valid": false, "reason": "Suspicious purpose!"}
	if day >= 3:
		if is_lying or spoken_planet != current_planet or spoken_limbs != current_limbs:
			return {"valid": false, "reason": "The alien lied to you!"}
		var expected_limbs: int = int(BESTIARY_DATA[current_planet]["limbs"])
		if current_limbs != expected_limbs:
			return {"valid": false, "reason": current_planet + " aliens have " + str(expected_limbs) + " limbs!"}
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

	aliens_today += 1
	close_passport_instant()

	if strikes >= MAX_STRIKES:
		update_hud()
		trigger_end_screen(false)
		return

	if aliens_today >= aliens_per_day:
		day += 1
		aliens_today = 0
		if day > MAX_DAYS:
			update_hud()
			trigger_end_screen(true)
			return
		aliens_per_day = randi_range(MIN_ALIENS_PER_DAY,MAX_ALIENS_PER_DAY)
		update_rules_text()
		rules_popup.show()
		bestiary_popup.hide()
		show_feedback("Day " + str(day) + " started! Check new rules!", Color.YELLOW)

	update_hud()
	spawn_next_alien()


func show_feedback(message: String, color: Color) -> void:
	feedback_label.text = message
	feedback_label.add_theme_color_override("font_color", color)
	feedback_timer = 2.8


func update_hud() -> void:
	hud_label.text = (
		"DAY: " + str(day) + "/" + str(MAX_DAYS)
		+ " (" + str(aliens_today) + "/" + str(aliens_per_day) + ")"
		+ " | SCORE: " + str(score)
		+ " | STRIKES: " + str(strikes) + "/" + str(MAX_STRIKES)
	)


func trigger_end_screen(won: bool) -> void:
	is_game_over = true
	rules_popup.hide()
	bestiary_popup.hide()
	close_passport_instant()

	if won:
		game_over_label.text = "SHIFT COMPLETE!\nYou survived all " + str(MAX_DAYS) + " days!\n\nFinal Score: " + str(score)
	else:
		game_over_label.text = "GAME OVER\nReached " + str(MAX_STRIKES) + " strikes on Day " + str(day) + ".\n\nFinal Score: " + str(score)
	game_over_popup.show()


#BUTTONS SIGNALS
func _on_passport_button_pressed() -> void:
	if not is_game_over:
		set_passport_open(not is_passport_open)


func _on_close_passport_btn_pressed() -> void:
	set_passport_open(false)


func _on_rules_button_pressed() -> void:
	toggle_rules()


func _on_bestiary_button_pressed() -> void:
	toggle_bestiary()


func _on_prev_page_btn_pressed() -> void:
	change_bestiary_page(-1)


func _on_next_page_btn_pressed() -> void:
	change_bestiary_page(1)


func _on_approve_button_pressed() -> void:
	submit_decision(true)


func _on_deny_button_pressed() -> void:
	submit_decision(false)


func _on_restart_button_pressed() -> void:
	reset_game()


func _on_purpose_button_pressed() -> void:
	if is_game_over:
		return
	dialogue_label.text = current_purpose


func _on_origin_button_pressed() -> void:
	if is_game_over:
		return
	dialogue_label.text = "I traveled from " + spoken_planet + "."


func _on_limbs_button_pressed() -> void:
	if is_game_over:
		return
	dialogue_label.text = "I have " + str(spoken_limbs) + " limbs, officer."


func _input(event: InputEvent) -> void:
	if is_game_over:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			spawn_next_alien()
		elif event.keycode == KEY_R:
			toggle_rules()
		elif event.keycode == KEY_B:
			toggle_bestiary()
		elif event.keycode == KEY_P:
			set_passport_open(not is_passport_open)
		elif event.keycode == KEY_ESCAPE:
			set_passport_open(false)
			rules_popup.hide()
			bestiary_popup.hide()
		elif event.keycode == KEY_1:
			_on_purpose_button_pressed()
		elif event.keycode == KEY_2:
			_on_origin_button_pressed()
		elif event.keycode == KEY_3:
			_on_limbs_button_pressed()
		elif bestiary_popup.visible:
			if event.keycode == KEY_LEFT:
				change_bestiary_page(-1)
			elif event.keycode == KEY_RIGHT:
				change_bestiary_page(1)
