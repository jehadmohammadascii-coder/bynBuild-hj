extends Node
class_name ProceduralAudio

const MIX_RATE := 22050
const POOL_SIZE := 8

var _players: Array[AudioStreamPlayer] = []
var _next_idx := 0
var _rng := RandomNumberGenerator.new()
var ultra_visuals: bool = true

func _ready() -> void:
	_rng.randomize()
	for i in range(POOL_SIZE):
		var player := AudioStreamPlayer.new()
		var gen := AudioStreamGenerator.new()
		gen.mix_rate = MIX_RATE
		gen.buffer_length = 0.35
		player.stream = gen
		player.volume_db = -4.0
		add_child(player)
		_players.append(player)

func _get_player() -> AudioStreamPlayer:
	var p := _players[_next_idx]
	_next_idx = (_next_idx + 1) % POOL_SIZE
	return p

func play_gunshot(is_player: bool = true) -> void:
	var player := _get_player()
	player.volume_db = -3.0 if is_player else -7.0
	player.play()
	var pb := player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var duration := 0.14 if is_player else 0.12
	var total := mini(int(MIX_RATE * duration), pb.get_frames_available())
	var base_freq := 140.0 if is_player else 185.0
	var phase := 0.0
	for i in range(total):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 32.0)
		var freq := base_freq * exp(-t * 14.0) + 45.0
		phase += TAU * freq / float(MIX_RATE)
		var thump := sin(phase) * 0.65
		var crack := _rng.randf_range(-1.0, 1.0) * exp(-t * 45.0) * 0.85
		var sample := clampf((thump + crack) * env, -1.0, 1.0)
		pb.push_frame(Vector2(sample, sample))

func play_reload() -> void:
	var player := _get_player()
	player.volume_db = -5.0
	player.play()
	var pb := player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var duration := 0.28
	var total := mini(int(MIX_RATE * duration), pb.get_frames_available())
	var phase := 0.0
	for i in range(total):
		var t := float(i) / float(MIX_RATE)
		var sample := 0.0
		# Magazine click at t=0.02 and slide rack at t=0.16
		if t < 0.07:
			var env1 := exp(-absf(t - 0.02) * 90.0)
			phase += TAU * 920.0 / float(MIX_RATE)
			sample = (sin(phase) * 0.5 + _rng.randf_range(-0.4, 0.4)) * env1
		elif t > 0.14:
			var t2 := t - 0.14
			var env2 := exp(-t2 * 38.0)
			phase += TAU * (650.0 + t2 * 1800.0) / float(MIX_RATE)
			sample = (sin(phase) * 0.45 + _rng.randf_range(-0.5, 0.5)) * env2
		sample = clampf(sample, -1.0, 1.0)
		pb.push_frame(Vector2(sample, sample))

func play_dash() -> void:
	var player := _get_player()
	player.volume_db = -6.0
	player.play()
	var pb := player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var duration := 0.18
	var total := mini(int(MIX_RATE * duration), pb.get_frames_available())
	var lp := 0.0
	for i in range(total):
		var t := float(i) / float(MIX_RATE)
		var env := sin(PI * (t / duration))
		var noise := _rng.randf_range(-1.0, 1.0)
		var alpha := clampf(0.35 - t * 1.4, 0.05, 0.4)
		lp = lerpf(lp, noise, alpha)
		var sample := clampf(lp * env * 1.3, -1.0, 1.0)
		pb.push_frame(Vector2(sample, sample))

func play_hit(metallic: bool = true) -> void:
	var player := _get_player()
	player.volume_db = -7.0
	player.play()
	var pb := player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var duration := 0.10
	var total := mini(int(MIX_RATE * duration), pb.get_frames_available())
	var phase := 0.0
	var freq := 1450.0 if metallic else 220.0
	for i in range(total):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 48.0)
		phase += TAU * freq / float(MIX_RATE)
		var tone := sin(phase) * 0.55 + sin(phase * 1.73) * 0.25
		var noise := _rng.randf_range(-0.35, 0.35)
		var sample := clampf((tone + noise) * env, -1.0, 1.0)
		pb.push_frame(Vector2(sample, sample))

func play_empty_click() -> void:
	var player := _get_player()
	player.volume_db = -8.0
	player.play()
	var pb := player.get_stream_playback() as AudioStreamGeneratorPlayback
	if pb == null:
		return
	var total := mini(int(MIX_RATE * 0.05), pb.get_frames_available())
	var phase := 0.0
	for i in range(total):
		var t := float(i) / float(MIX_RATE)
		var env := exp(-t * 110.0)
		phase += TAU * 1800.0 / float(MIX_RATE)
		var sample := clampf(sin(phase) * env * 0.6, -1.0, 1.0)
		pb.push_frame(Vector2(sample, sample))

static func create_radial_texture(size: int = 128) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
	grad.offsets = PackedFloat32Array([0.0, 0.38, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = size
	tex.height = size
	return tex
