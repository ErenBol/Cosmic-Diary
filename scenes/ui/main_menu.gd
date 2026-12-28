extends Node2D

const LEVEL_SELECT_PATH: String = "res://scenes/ui/level_select.tscn"
const MAIN_MENU_SHIP_BOB: float = 12.0
const MAIN_MENU_BOB_SECONDS: float = 2.4

@onready var _player_preview: Sprite2D = $PlayerPreview
@onready var _play_button: Button = $UI/Panel/Margin/Content/Play
@onready var _shop_button: Button = $UI/Panel/Margin/Content/Shop
@onready var _audio_button: Button = $UI/Panel/Margin/Content/Audio
@onready var _upgrade_shop: UpgradeShop = $UpgradeShop


func _ready() -> void:
	_play_button.pressed.connect(_open_level_select)
	_shop_button.pressed.connect(_open_shop)
	_audio_button.pressed.connect(_toggle_audio)
	_refresh_audio_button()
	var bob: Tween = create_tween().set_loops()
	bob.tween_property(_player_preview, "position:y", 360.0 - MAIN_MENU_SHIP_BOB, MAIN_MENU_BOB_SECONDS * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(_player_preview, "position:y", 360.0 + MAIN_MENU_SHIP_BOB, MAIN_MENU_BOB_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(_player_preview, "position:y", 360.0, MAIN_MENU_BOB_SECONDS * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _open_level_select() -> void:
	AudioManager.play_sfx("ui_click")
	var result: Error = get_tree().change_scene_to_file(LEVEL_SELECT_PATH)
	if result != OK:
		push_error("Could not open level select (%s)." % error_string(result))


func _open_shop() -> void:
	AudioManager.play_sfx("ui_click")
	_upgrade_shop.open_menu()


func _toggle_audio() -> void:
	AudioManager.play_sfx("ui_click")
	AudioManager.toggle_mute()
	_refresh_audio_button()


func _refresh_audio_button() -> void:
	_audio_button.text = "Audio: Off" if AudioManager.is_muted else "Audio: On"
