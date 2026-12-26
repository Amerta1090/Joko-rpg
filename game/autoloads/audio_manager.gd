extends Node

## Audio bus controller with 16-bit WAV SFX pool and looping BGM.

const BUS_BGM: StringName = &"BGM"
const BUS_SFX: StringName = &"SFX"
const BUS_UI: StringName = &"UI"

const SFX_PATHS: Dictionary = {
	"hit": "res://assets/audio/sfx/sfx_hit.wav",
	"weak": "res://assets/audio/sfx/sfx_weak.wav",
	"keroyokan": "res://assets/audio/sfx/sfx_keroyokan.wav",
	"bell_sayur": "res://assets/audio/sfx/sfx_bell_sayur.wav",
	"blip": "res://assets/audio/sfx/sfx_blip.wav",
	"ui": "res://assets/audio/sfx/sfx_ui.wav",
}

const BGM_PATHS: Dictionary = {
	"kontrakan": "res://assets/audio/bgm/bgm_kontrakan.wav",
	"battle": "res://assets/audio/bgm/bgm_battle.wav",
}

var _bgm_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _current_bgm: String = ""


func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = BUS_BGM
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)

	for i in range(4):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = BUS_SFX
		add_child(p)
		_sfx_players.append(p)


func play_sfx(sfx_id: String, pitch_jitter: float = 0.0) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var path: String = String(SFX_PATHS.get(sfx_id, ""))
	if path == "" or not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	if stream == null:
		return
	for p: AudioStreamPlayer in _sfx_players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter) if pitch_jitter > 0.0 else 1.0
			p.play()
			return
	_sfx_players[0].stream = stream
	_sfx_players[0].play()


func play_bgm(bgm_id: String) -> void:
	if DisplayServer.get_name() == "headless" or _current_bgm == bgm_id:
		return
	var path: String = String(BGM_PATHS.get(bgm_id, ""))
	if path == "" or not ResourceLoader.exists(path):
		return
	var stream: AudioStream = load(path)
	if stream == null:
		return
	_current_bgm = bgm_id
	_bgm_player.stream = stream
	_bgm_player.play()


func _on_bgm_finished() -> void:
	if _current_bgm != "" and _bgm_player.stream != null:
		_bgm_player.play()


func set_bus_volume_linear(bus_name: StringName, linear: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var clamped: float = clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.001)
	if clamped > 0.001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(clamped))
