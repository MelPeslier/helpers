@tool
class_name TweenCurveData
extends TweenProfile
## Profil piloté par une [Curve] libre.
##
## La courbe est une ressource à part entière (composition) : l'éditeur de courbe
## natif s'affiche donc normalement dans l'inspecteur.
## Le bouton [b]Initialiser depuis le preset[/b] remplit la courbe à partir d'un
## couple transition / ease, pour partir d'une base avant de la retoucher à la main.
## [br][br]
## L'axe X de la courbe est le temps normalisé (son domaine est remappé sur [code][0, 1][/code]),
## l'axe Y la progression (0 = valeur de départ, 1 = valeur d'arrivée).

## Courbe de progression. Sans courbe, le profil est linéaire.
@export var curve: Curve:
	set(value):
		if curve == value:
			return
		if curve and curve.changed.is_connected(emit_changed):
			curve.changed.disconnect(emit_changed)
		curve = value
		if curve:
			curve.changed.connect(emit_changed)
		emit_changed()

@export_group("Preset")
@export var preset_trans: Tween.TransitionType = Tween.TRANS_SINE
@export var preset_ease: Tween.EaseType = Tween.EASE_OUT
## Nombre de points générés. Monter pour Elastic / Bounce.
@export_range(2, 128) var preset_points: int = 16
@export_tool_button("Initialiser depuis le preset", "Curve") var init_from_preset_action: Callable = init_from_preset


func sample(t: float) -> float:
	t = clampf(t, 0.0, 1.0)
	if curve == null:
		return t
	return curve.sample_baked(lerpf(curve.min_domain, curve.max_domain, t))


func apply(tween: Tween, node: Node, property: NodePath, to: Variant, delay: float = 0.0) -> Tweener:
	# La valeur de départ est lue au premier pas (après le délai), comme tween_property.
	var state := {}
	return tween.tween_method(_step.bind(node, property, to, state), 0.0, 1.0, duration) \
			.set_trans(Tween.TRANS_LINEAR).set_delay(delay)


## Remplit [member curve] (créée si besoin) à partir de [member preset_trans] et [member preset_ease].
## Les tangentes sont calculées à gauche et à droite de chaque point, ce qui garde les angles
## de Bounce et suit fidèlement les oscillations d'Elastic.
func init_from_preset() -> void:
	var target: Curve = curve if curve else Curve.new()
	var lo := 0.0
	var hi := 1.0
	for i in 257:
		var y := _preset_value(i / 256.0)
		lo = minf(lo, y)
		hi = maxf(hi, y)

	target.clear_points()
	target.min_domain = 0.0
	target.max_domain = 1.0
	target.max_value = hi
	target.min_value = lo

	var h := 0.0005
	var count := maxi(preset_points, 2)
	for i in count:
		var x := i / float(count - 1)
		var y := _preset_value(x)
		var left := (y - _preset_value(x - h)) / h if x > 0.0 else 0.0
		var right := (_preset_value(x + h) - y) / h if x < 1.0 else 0.0
		target.add_point(Vector2(x, y), left, right)

	curve = target
	emit_changed()


func get_preview_label() -> String:
	if curve == null:
		return "Courbe vide · linéaire"
	return "Courbe · %d pts" % curve.point_count


func _preset_value(x: float) -> float:
	return float(Tween.interpolate_value(0.0, 1.0, clampf(x, 0.0, 1.0), 1.0, preset_trans, preset_ease))


func _step(t: float, node: Node, property: NodePath, to: Variant, state: Dictionary) -> void:
	if not is_instance_valid(node):
		return
	if not state.has(&"from"):
		state[&"from"] = node.get_indexed(property)
	var from: Variant = state[&"from"]
	var weight := sample(t)
	if typeof(from) in [TYPE_INT, TYPE_FLOAT] and typeof(to) in [TYPE_INT, TYPE_FLOAT]:
		node.set_indexed(property, lerpf(float(from), float(to), weight))
	else:
		node.set_indexed(property, lerp(from, to, weight))
