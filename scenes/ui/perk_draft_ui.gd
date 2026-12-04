extends Control

signal perk_chosen(perk_id: String)

@onready var cards_container: HBoxContainer = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/CardsContainer
@onready var skip_button: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/SkipButton

var current_choices: Array = []


func _ready() -> void:
	hide()
	if skip_button:
		skip_button.pressed.connect(func():
			hide()
			perk_chosen.emit("")
		)


func display_choices(day_num: int) -> void:
	if not cards_container:
		return
	for child in cards_container.get_children():
		child.queue_free()
	
	current_choices = Data.get_random_perk_choices(3)
	for perk in current_choices:
		var card = PanelContainer.new()
		card.custom_minimum_size = Vector2(210, 170)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		var vbox = VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 10)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(vbox)
		
		var title_lbl = Label.new()
		title_lbl.text = str(perk.get("title", "Perk"))
		title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_lbl.add_theme_font_size_override("font_size", 18)
		title_lbl.add_theme_color_override("font_color", perk.get("accent", Color(0.15, 0.25, 0.35)))
		vbox.add_child(title_lbl)
		
		var desc_lbl = Label.new()
		desc_lbl.text = str(perk.get("desc", ""))
		desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 14)
		vbox.add_child(desc_lbl)
		
		var pick_btn = Button.new()
		var p_id = str(perk.get("id", ""))
		var stacks = int(Data.active_perks.get(p_id, 0))
		pick_btn.text = "Draft (Lv.%d)" % (stacks + 1)
		pick_btn.pressed.connect(_on_perk_picked.bind(p_id))
		vbox.add_child(pick_btn)
		
		cards_container.add_child(card)
	
	var title_node = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/TitleLabel
	if title_node:
		title_node.text = "DAWN PERK DRAFT (DAY %d)" % day_num
	show()


func _on_perk_picked(perk_id: String) -> void:
	if perk_id != "":
		Data.apply_perk(perk_id)
	hide()
	perk_chosen.emit(perk_id)
