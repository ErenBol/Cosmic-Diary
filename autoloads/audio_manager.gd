extends Node

const SFX_POOL_SIZE: int = 10
const PITCH_JITTER_MAX: float = 0.5
const BGM_SLOW_PITCH: float = 0.85
const BGM_NORMAL_PITCH: float = 1.0
const BGM_PITCH_RESPONSE: float = 1.8
const BGM_SILENT_DB: float = -48.0

const SFX_PATHS: Dictionary[String, String] = {
	"shoot": "res://assets/audio/sfx/shoot.wav",
	"enemy_hit": "res://assets/audio/sfx/enemy_hit.wav",
	"enemy_pop": "res://assets/audio/sfx/enemy_pop.wav",
	"coin": "res://assets/audio/sfx/coin.wav",
	"powerup": "res://assets/audio/sfx/powerup.wav",
	"player_hit": "res://assets/audio/sfx/player_hit.wav",
	"boss_beam": "res://assets/audio/sfx/boss_beam.wav",
	"ui_click": "res://assets/audio/sfx/ui_click.wav",
	"ui_denied": "res://assets/audio/sfx/ui_denied.wav",
	"shield_pop": "res://assets/audio/sfx/shield_pop.wav",
	"level_clear": "res://assets/audio/sfx/level_clear.wav",
	"spell_nova": "res://assets/audio/sfx/spell_nova.wav",
	"spell_emp": "res://assets/audio/sfx/spell_emp.wav",
	"spell_wingman": "res://assets/audio/sfx/spell_wingman.wav",
	"spell_aegis": "res://assets/audio/sfx/spell_aegis.wav",
	"spell_vortex": "res://assets/audio/sfx/spell_vortex.wav",
	"spell_beam": "res://assets/audio/sfx/spell_beam.wav",
}

const BGM_PATHS: Dictionary[String, String] = {
	"menu": "res://assets/audio/music/bgm_menu.ogg",
	"stage_1": "res://assets/audio/music/bgm_stage_1.ogg",
	"stage_2": "res://assets/audio/music/bgm_stage_2.ogg",
	"boss": "res://assets/audio/music/bgm_boss.ogg",
	"victory": "res://assets/audio/music/bgm_victory.ogg",
}

var is_muted: bool = false

var _sfx_players: Array[AudioStreamPlayer] = []
var _next_player_index: int = 0
var _last_coin_total: int = 0
var _last_player_hit_frame: int = -1
var _current_combo_multiplier: int = 1
var _sfx_streams: Dictionary[String, AudioStream] = {}
var _bgm_streams: Dictionary[String, AudioStream] = {}

var _bgm_active: AudioStreamPlayer
var _bgm_standby: AudioStreamPlayer
var _bgm_fade_tween: Tween
var _current_bgm_key: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for index: int in range(SFX_POOL_SIZE):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "SFX_%02d" % index
		add_child(player)
		_sfx_players.append(player)

	_bgm_active = AudioStreamPlayer.new()
	_bgm_active.name = "BGM_A"
	_bgm_active.process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_active.finished.connect(_on_bgm_finished.bind(_bgm_active))
	add_child(_bgm_active)

	_bgm_standby = AudioStreamPlayer.new()
	_bgm_standby.name = "BGM_B"
	_bgm_standby.process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_standby.finished.connect(_on_bgm_finished.bind(_bgm_standby))
	add_child(_bgm_standby)

	for key: String in SFX_PATHS:
		_sfx_streams[key] = load(SFX_PATHS[key]) as AudioStream
	for bgm_key: String in BGM_PATHS:
		var stream: AudioStream = load(BGM_PATHS[bgm_key]) as AudioStream
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		_bgm_streams[bgm_key] = stream

	_last_coin_total = GameState.coins
	apply_volume_settings()
	play_bgm("menu", 0.0)

	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.coins_changed.connect(_on_coins_changed)
	EventBus.powerup_activated.connect(_on_powerup_activated)
	EventBus.weapon_changed.connect(_on_weapon_changed)
	EventBus.player_hit.connect(_on_player_hit)
	EventBus.player_died.connect(_on_player_died)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.boss_spawned.connect(_on_boss_spawned)
	EventBus.boss_beam_fired.connect(_on_boss_beam_fired)
	EventBus.spell_cast.connect(_on_spell_cast)
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.player_grazed.connect(_on_player_grazed)


func _process(delta: float) -> void:
	var target_pitch: float = BGM_SLOW_PITCH if TimeManager.world_scale < 0.99 else BGM_NORMAL_PITCH
	if _bgm_active != null:
		_bgm_active.pitch_scale = move_toward(_bgm_active.pitch_scale, target_pitch, BGM_PITCH_RESPONSE * delta)
	if _bgm_standby != null:
		_bgm_standby.pitch_scale = move_toward(_bgm_standby.pitch_scale, target_pitch, BGM_PITCH_RESPONSE * delta)


func _exit_tree() -> void:
	if _bgm_fade_tween != null and _bgm_fade_tween.is_running():
		_bgm_fade_tween.kill()
	_bgm_fade_tween = null
	if _bgm_active != null:
		_bgm_active.stop()
		_bgm_active.stream = null
	if _bgm_standby != null:
		_bgm_standby.stop()
		_bgm_standby.stream = null
	for player: AudioStreamPlayer in _sfx_players:
		player.stop()
		player.stream = null
	_sfx_players.clear()
	_sfx_streams.clear()
	_bgm_streams.clear()
	_bgm_active = null
	_bgm_standby = null


func play_stage_bgm(sector_theme: int, fade_seconds: float = 0.55) -> void:
	var track_key: String = "stage_1" if (maxi(sector_theme, 1) % 2 == 1) else "stage_2"
	play_bgm(track_key, fade_seconds)


func play_bgm(track_key: String, fade_seconds: float = 0.55) -> void:
	if not _bgm_streams.has(track_key):
		return
	var stream: AudioStream = _bgm_streams[track_key]
	if stream == null:
		return
	if _current_bgm_key == track_key and _bgm_active != null and _bgm_active.playing:
		return
	_current_bgm_key = track_key
	if DisplayServer.get_name() == "headless":
		return
	if _bgm_active == null or _bgm_standby == null:
		return

	if _bgm_fade_tween != null and _bgm_fade_tween.is_running():
		_bgm_fade_tween.kill()

	var target_db: float = _get_target_bgm_db()
	if fade_seconds <= 0.01 or not _bgm_active.playing:
		_bgm_standby.stop()
		_bgm_active.stream = stream
		_bgm_active.volume_db = target_db
		_bgm_active.play()
		return

	var outgoing: AudioStreamPlayer = _bgm_active
	var incoming: AudioStreamPlayer = _bgm_standby
	_bgm_active = incoming
	_bgm_standby = outgoing

	incoming.stop()
	incoming.stream = stream
	incoming.volume_db = BGM_SILENT_DB
	incoming.play()

	_bgm_fade_tween = create_tween()
	_bgm_fade_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_bgm_fade_tween.tween_property(incoming, "volume_db", target_db, fade_seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_bgm_fade_tween.parallel().tween_property(outgoing, "volume_db", BGM_SILENT_DB, fade_seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_bgm_fade_tween.tween_callback(func() -> void:
		if is_instance_valid(outgoing) and outgoing != _bgm_active:
			outgoing.stop()
	)


func play_sfx(key: String, pitch_jitter: float = 0.08, volume_db: float = 0.0, pitch_override: float = -1.0) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var sfx_vol: float = GameState.get_sfx_volume()
	if sfx_vol <= 0.001:
		return
	var stream: AudioStream = _get_stream(key)
	if stream == null:
		return
	var player: AudioStreamPlayer = _get_available_player()
	player.stream = stream
	player.volume_db = volume_db + linear_to_db(sfx_vol)
	var jitter: float = clampf(pitch_jitter, 0.0, PITCH_JITTER_MAX)
	player.pitch_scale = randf_range(1.0 - jitter, 1.0 + jitter) if pitch_override <= 0.0 else clampf(pitch_override + randf_range(-jitter, jitter), 0.5, 2.2)
	player.play()


func apply_volume_settings() -> void:
	var target_db: float = _get_target_bgm_db()
	if _bgm_fade_tween != null and _bgm_fade_tween.is_running():
		_bgm_fade_tween.kill()
		if _bgm_standby != null:
			_bgm_standby.stop()
	if _bgm_active != null:
		_bgm_active.volume_db = target_db


func toggle_mute() -> bool:
	is_muted = not is_muted
	AudioServer.set_bus_mute(0, is_muted)
	return is_muted


func bind_disabled_sfx(button: BaseButton) -> void:
	if button == null:
		return
	button.gui_input.connect(_on_disabled_button_gui_input.bind(button))


func _get_target_bgm_db() -> float:
	var bgm_vol: float = GameState.get_bgm_volume()
	return linear_to_db(bgm_vol) if bgm_vol > 0.001 else -80.0


func _on_disabled_button_gui_input(event: InputEvent, button: BaseButton) -> void:
	if not is_instance_valid(button) or not button.disabled:
		return
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button != null and not mouse_button.pressed and mouse_button.button_index == MOUSE_BUTTON_LEFT:
		if Rect2(Vector2.ZERO, button.size).has_point(mouse_button.position):
			play_sfx("ui_denied", 0.04, -3.0)


func _get_stream(key: String) -> AudioStream:
	return _sfx_streams.get(key)


func _get_available_player() -> AudioStreamPlayer:
	for offset: int in range(SFX_POOL_SIZE):
		var index: int = (_next_player_index + offset) % SFX_POOL_SIZE
		if not _sfx_players[index].playing:
			_next_player_index = (index + 1) % SFX_POOL_SIZE
			return _sfx_players[index]
	var recycled: AudioStreamPlayer = _sfx_players[_next_player_index]
	_next_player_index = (_next_player_index + 1) % SFX_POOL_SIZE
	return recycled


func _on_bgm_finished(player: AudioStreamPlayer) -> void:
	if player == _bgm_active and DisplayServer.get_name() != "headless":
		player.play()


func _on_enemy_killed(_enemy_data: EnemyData, _world_position: Vector2) -> void:
	var combo_pitch: float = 1.0 + float(clampi(_current_combo_multiplier - 1, 0, 4)) * 0.065
	play_sfx("enemy_pop", 0.08, 0.0, combo_pitch)


func _on_score_changed(_score: int, _combo: int, multiplier: int) -> void:
	_current_combo_multiplier = multiplier


func _on_player_grazed(_world_position: Vector2, _graze_count: int) -> void:
	var graze_pitch: float = 1.48 + float(_current_combo_multiplier - 1) * 0.06
	play_sfx("ui_click", 0.03, -4.0, graze_pitch)


func _on_coins_changed(total: int) -> void:
	if total > _last_coin_total:
		play_sfx("coin")
	_last_coin_total = total


func _on_powerup_activated(_powerup_id: StringName, duration: float) -> void:
	if duration > 0.0:
		play_sfx("powerup")


func _on_weapon_changed(weapon_name: String, _accent_color: Color, duration: float) -> void:
	if weapon_name != "Base Blaster" and duration > 0.0:
		play_sfx("powerup")


func _on_player_hit(_damage: float) -> void:
	_last_player_hit_frame = Engine.get_process_frames()
	play_sfx("player_hit")


func _on_player_died() -> void:
	if _last_player_hit_frame != Engine.get_process_frames():
		play_sfx("player_hit")


func _on_level_completed(_level_number: int) -> void:
	play_sfx("level_clear")


func _on_boss_spawned(_boss_name: String, _max_hp: float) -> void:
	play_bgm("boss", 0.35)


func _on_boss_beam_fired() -> void:
	play_sfx("boss_beam")


func _on_spell_cast(spell_id: String) -> void:
	match spell_id:
		"nova_bomb":
			play_sfx("spell_nova", 0.04)
		"emp_zap":
			play_sfx("spell_emp", 0.04)
		"orbital_wingman":
			play_sfx("spell_wingman", 0.04)
		"mirror_aegis":
			play_sfx("spell_aegis", 0.04)
		"cream_vortex":
			play_sfx("spell_vortex", 0.04)
		"hyper_beam":
			play_sfx("spell_beam", 0.04)
