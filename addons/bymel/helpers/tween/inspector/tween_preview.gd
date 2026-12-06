@tool
extends VBoxContainer
## Aperçu animé d'un [TweenProfile] dans l'inspecteur.
## Le nœud racine possède l'état de lecture et les échantillons ;
## CurveGraph, MotionTrack et VelocityBar ne font que dessiner à partir de lui.

const SAMPLE_COUNT := 160
const HOLD_START := 0.25 ## pause avant chaque boucle, en secondes réelles
const HOLD_END := 0.6 ## pause sur la valeur finale
const TRAIL_FADE := 0.25 ## disparition de la traînée pendant la pause finale
const SPEEDS: Array[float] = [0.25, 0.5, 1.0, 2.0]
const DEFAULT_SPEED_INDEX := 2

var profile: TweenProfile:
	set = set_profile

## Données lues par les vues.
var progress := 0.0
var samples := PackedFloat32Array()
var velocities := PackedFloat32Array()
var value_min := 0.0
var value_max := 1.0
var velocity_max := 1.0
var trail_strength := 0.0
var editor_scale := 1.0
var colors := {}
var font: Font
var font_size := 14

var playing := true
var speed := 1.0

var _clock := 0.0
var _rebuild_queued := false

@onready var _info: Label = %InfoLabel
@onready var _duration: Label = %DurationLabel
@onready var _speed_button: OptionButton = %SpeedButton
@onready var _play_button: Button = %PlayButton
@onready var _graph: Control = %CurveGraph
@onready var _track: Control = %MotionTrack
@onready var _velocity: Control = %VelocityBar


func _ready() -> void:
	editor_scale = EditorInterface.get_editor_scale() if Engine.is_editor_hint() else 1.0
	_graph.custom_minimum_size.y = 160.0 * editor_scale
	_track.custom_minimum_size.y = 30.0 * editor_scale
	_velocity.custom_minimum_size.y = 18.0 * editor_scale
	for view: Control in [_graph, _track, _velocity]:
		view.set(&"preview", self)

	_speed_button.clear()
	for s in SPEEDS:
		_speed_button.add_item("×%s" % str(s).trim_suffix(".0"))
	_speed_button.select(DEFAULT_SPEED_INDEX)
	speed = SPEEDS[DEFAULT_SPEED_INDEX]
	_speed_button.item_selected.connect(_on_speed_selected)
	_play_button.pressed.connect(toggle_playing)

	_update_theme()
	_rebuild()


func _enter_tree() -> void:
	_connect_profile()


func _exit_tree() -> void:
	_disconnect_profile()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_node_ready():
		_update_theme()


func _process(delta: float) -> void:
	if not playing or profile == null or not is_visible_in_tree():
		return
	var play_length := _play_length()
	var cycle := HOLD_START + play_length + HOLD_END
	_clock = fmod(_clock + delta, cycle)

	if _clock < HOLD_START:
		progress = 0.0
		trail_strength = 0.0
	elif _clock < HOLD_START + play_length:
		progress = (_clock - HOLD_START) / play_length
		trail_strength = 1.0
	else:
		progress = 1.0
		trail_strength = clampf(1.0 - (_clock - HOLD_START - play_length) / TRAIL_FADE, 0.0, 1.0)
	_redraw_views()


#region API
func set_profile(value: TweenProfile) -> void:
	if value == profile:
		return
	_disconnect_profile()
	profile = value
	if is_inside_tree():
		_connect_profile()
	if is_node_ready():
		_rebuild()


func toggle_playing() -> void:
	playing = not playing
	if playing:
		if progress >= 1.0:
			progress = 0.0
		_sync_clock()
	_update_play_icon()


## Place la lecture à [param t] et met en pause (utilisé par le glisser sur le graphe).
func scrub(t: float) -> void:
	progress = clampf(t, 0.0, 1.0)
	trail_strength = 0.0
	if playing:
		playing = false
		_update_play_icon()
	_sync_clock()
	_redraw_views()


func value_at(t: float) -> float:
	return profile.sample(t) if profile else t


## Vitesse relative à un tween linéaire (1.0 = même vitesse que linéaire).
func velocity_at(t: float) -> float:
	if velocities.is_empty():
		return 1.0
	var f := clampf(t, 0.0, 1.0) * SAMPLE_COUNT
	var i := mini(int(f), SAMPLE_COUNT - 1)
	return lerpf(velocities[i], velocities[i + 1], f - i)


## Position normalisée (0..1) d'une valeur dans la plage affichée.
func value_to_unit(value: float) -> float:
	return inverse_lerp(value_min, value_max, value)
#endregion


#region interne
func _connect_profile() -> void:
	if profile and not profile.changed.is_connected(_queue_rebuild):
		profile.changed.connect(_queue_rebuild)


func _disconnect_profile() -> void:
	if profile and profile.changed.is_connected(_queue_rebuild):
		profile.changed.disconnect(_queue_rebuild)


func _queue_rebuild() -> void:
	if _rebuild_queued:
		return
	_rebuild_queued = true
	_rebuild.call_deferred()


func _rebuild() -> void:
	_rebuild_queued = false
	if not is_node_ready():
		return
	if profile == null:
		_info.text = "—"
		_duration.text = ""
		samples.clear()
		velocities.clear()
		_redraw_views()
		return

	_info.text = profile.get_preview_label()
	_duration.text = "%.2f s" % profile.duration

	samples.resize(SAMPLE_COUNT + 1)
	value_min = 0.0
	value_max = 1.0
	for i in SAMPLE_COUNT + 1:
		var v := profile.sample(i / float(SAMPLE_COUNT))
		samples[i] = v
		value_min = minf(value_min, v)
		value_max = maxf(value_max, v)

	velocities.resize(SAMPLE_COUNT + 1)
	velocity_max = 1.0
	for i in SAMPLE_COUNT + 1:
		var a := maxi(i - 1, 0)
		var b := mini(i + 1, SAMPLE_COUNT)
		var v := (samples[b] - samples[a]) * SAMPLE_COUNT / float(b - a)
		velocities[i] = v
		velocity_max = maxf(velocity_max, absf(v))

	_redraw_views()


func _play_length() -> float:
	return maxf(profile.duration, 0.001) / speed if profile else 1.0


func _sync_clock() -> void:
	_clock = HOLD_START + progress * _play_length()


func _on_speed_selected(index: int) -> void:
	speed = SPEEDS[index]
	_sync_clock()


func _redraw_views() -> void:
	if not is_node_ready():
		return
	_graph.queue_redraw()
	_track.queue_redraw()
	_velocity.queue_redraw()


func _update_play_icon() -> void:
	var icon_name := &"Pause" if playing else &"Play"
	if has_theme_icon(icon_name, &"EditorIcons"):
		_play_button.icon = get_theme_icon(icon_name, &"EditorIcons")
		_play_button.text = ""
	else:
		_play_button.text = "❚❚" if playing else "▶"


func _editor_color(color_name: StringName, fallback: Color) -> Color:
	return get_theme_color(color_name, &"Editor") if has_theme_color(color_name, &"Editor") else fallback


func _update_theme() -> void:
	colors = {
		&"accent": _editor_color(&"accent_color", Color("70bafa")),
		&"font": _editor_color(&"font_color", Color(0.88, 0.88, 0.88)),
		&"font_dim": _editor_color(&"font_disabled_color", Color(0.6, 0.6, 0.6)),
		&"bg": _editor_color(&"dark_color_2", Color(0.11, 0.12, 0.14)),
		&"base": _editor_color(&"base_color", Color(0.17, 0.19, 0.23)),
		&"warning": _editor_color(&"warning_color", Color("ffde66")),
		&"error": _editor_color(&"error_color", Color("ff786b")),
	}
	font = get_theme_font(&"font", &"Label")
	font_size = get_theme_font_size(&"font_size", &"Label")
	_duration.add_theme_color_override(&"font_color", colors[&"font_dim"])
	_update_play_icon()
	_redraw_views()
#endregion
