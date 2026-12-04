extends Control

signal guide_requested
signal dusk_bell_pressed
signal pause_requested

@onready var mode_label: Label = $MarginContainer/PanelContainer/HBoxContainer/ModeBadge
@onready var threat_label: Label = $MarginContainer/PanelContainer/HBoxContainer/ThreatLabel
@onready var day_label: Label = $MarginContainer/PanelContainer/HBoxContainer/DayLabel
@onready var gold_label: Label = $MarginContainer/PanelContainer/HBoxContainer/GoldLabel
@onready var energy_label: Label = $MarginContainer/PanelContainer/HBoxContainer/EnergyLabel
@onready var help_button: Button = $MarginContainer/PanelContainer/HBoxContainer/HelpButton
@onready var dusk_bell_button: Button = $MarginContainer/PanelContainer/HBoxContainer/DuskBellButton
@onready var menu_button: Button = $MarginContainer/PanelContainer/HBoxContainer/MenuButton
@onready var wave_banner: PanelContainer = $WaveBanner
@onready var wave_label: Label = $WaveBanner/WaveLabel
@onready var workshop_prompt: PanelContainer = $WorkshopPrompt
@onready var boss_bar_panel: PanelContainer = $BossBarPanel
@onready var boss_title_label: Label = $BossBarPanel/VBoxContainer/BossTitleLabel
@onready var boss_progress_bar: ProgressBar = $BossBarPanel/VBoxContainer/BossProgressBar

var _banner_tween: Tween = null

func _ready() -> void:
	Data.day_changed.connect(_on_day_changed)
	Data.gold_changed.connect(_on_gold_changed)
	Data.energy_changed.connect(_on_energy_changed)
	Data.game_mode_changed.connect(_on_game_mode_changed)
	if help_button:
		help_button.pressed.connect(func(): guide_requested.emit())
	if dusk_bell_button:
		dusk_bell_button.pressed.connect(func(): dusk_bell_pressed.emit())
	if menu_button:
		menu_button.pressed.connect(func(): pause_requested.emit())
	update_display()


func update_display() -> void:
	if mode_label:
		if Data.game_mode == Enum.GameMode.ACTIVE_COMBAT:
			mode_label.text = "[ COMBAT ]"
			mode_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.2, 1))
		else:
			mode_label.text = "[ AUTOMATION ]"
			mode_label.add_theme_color_override("font_color", Color(0.3, 0.9, 0.45, 1))
	
	if day_label:
		day_label.text = "Day %d" % Data.day
	if gold_label:
		gold_label.text = "%d G" % Data.gold
	if energy_label:
		energy_label.text = "%d" % int(Data.energy)
		if Data.energy > 50.0:
			energy_label.add_theme_color_override("font_color", Color(0.2, 0.85, 0.3, 1))
		elif Data.energy > 20.0:
			energy_label.add_theme_color_override("font_color", Color(0.9, 0.75, 0.2, 1))
		else:
			energy_label.add_theme_color_override("font_color", Color(0.9, 0.25, 0.25, 1))


func set_threat_count(count: int, is_night: bool) -> void:
	if not threat_label:
		return
	if count > 0:
		threat_label.visible = true
		threat_label.text = "⚔️ Blobs: %d" % count
		threat_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3, 1.0))
	elif is_night:
		threat_label.visible = true
		threat_label.text = "🛡️ Safe"
		threat_label.add_theme_color_override("font_color", Color(0.4, 0.9, 0.5, 0.9))
	else:
		threat_label.visible = false


func show_wave_banner(banner_text: String, accent_color: Color = Color(1.0, 0.75, 0.25)) -> void:
	if not wave_banner or not wave_label:
		return
	wave_label.text = banner_text
	wave_label.add_theme_color_override("font_color", accent_color)
	wave_banner.visible = true
	wave_banner.modulate = Color(1, 1, 1, 1)
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	if is_inside_tree():
		_banner_tween = create_tween()
		_banner_tween.tween_interval(3.0)
		_banner_tween.tween_property(wave_banner, "modulate:a", 0.0, 0.8)
		_banner_tween.tween_callback(func(): wave_banner.visible = false)


func set_workshop_prompt_visible(show_prompt: bool) -> void:
	if workshop_prompt:
		workshop_prompt.visible = show_prompt


func set_dusk_bell_visible(can_skip: bool) -> void:
	if dusk_bell_button:
		dusk_bell_button.visible = can_skip


func update_boss_bar(boss_hp: int, boss_max_hp: int, active: bool) -> void:
	if not boss_bar_panel:
		return
	boss_bar_panel.visible = active
	if active:
		if boss_progress_bar:
			boss_progress_bar.max_value = max(1, boss_max_hp)
			boss_progress_bar.value = clampi(boss_hp, 0, boss_max_hp)
		if boss_title_label:
			boss_title_label.text = "GARGANTUAN BLOB (%d / %d)" % [maxi(0, boss_hp), boss_max_hp]


func _on_game_mode_changed(_new_mode: int) -> void:
	update_display()


func _on_day_changed(_new_day: int) -> void:
	update_display()


func _on_gold_changed(_new_gold: int) -> void:
	update_display()


func _on_energy_changed(_current: float, _max_val: float) -> void:
	update_display()
