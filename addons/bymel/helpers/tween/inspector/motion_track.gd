@tool
extends Control
## Piste de mouvement : un point se déplace à la vraie durée du tween.
## L'onion skin montre la position à intervalles de temps égaux (serré = lent),
## la traînée montre le mouvement récent.

const ONION_STEPS := 10
const TRAIL_POINTS := 16
const TRAIL_SECONDS := 0.15 ## durée de tween couverte par la traînée

var preview: Node


func _draw() -> void:
	if preview == null or preview.profile == null:
		return
	var s: float = preview.editor_scale
	var c: Dictionary = preview.colors
	var font_color: Color = c[&"font"]
	var accent: Color = c[&"accent"]
	var warning: Color = c[&"warning"]
	var cy := size.y * 0.5
	var left := 12.0 * s
	var right := size.x - 12.0 * s

	# Rail, avec les parties hors [0, 1] teintées
	var x0 := _x(0.0, left, right)
	var x1 := _x(1.0, left, right)
	var rail := 3.0 * s
	draw_line(Vector2(x0, cy), Vector2(x1, cy), Color(font_color, 0.12), rail, true)
	if x1 < right - 0.5:
		draw_line(Vector2(x1, cy), Vector2(right, cy), Color(warning, 0.3), rail, true)
	if x0 > left + 0.5:
		draw_line(Vector2(left, cy), Vector2(x0, cy), Color(warning, 0.3), rail, true)
	for x in [x0, x1]:
		draw_line(Vector2(x, cy - 7.0 * s), Vector2(x, cy + 7.0 * s), Color(font_color, 0.3), maxf(1.0, s), true)

	# Onion skin : positions à intervalles de temps égaux
	for i in ONION_STEPS + 1:
		var p := Vector2(_x(preview.value_at(i / float(ONION_STEPS)), left, right), cy)
		draw_circle(p, 3.5 * s, Color(font_color, 0.28), false, maxf(1.0, s), true)

	# Traînée
	var progress: float = preview.progress
	var strength: float = preview.trail_strength
	if strength > 0.0 and progress > 0.0:
		var span := TRAIL_SECONDS / maxf(preview.profile.duration, 0.001)
		var points := PackedVector2Array()
		var trail_colors := PackedColorArray()
		for k in range(TRAIL_POINTS, -1, -1):
			var w := k / float(TRAIL_POINTS)
			var t := progress - span * w
			if t < 0.0:
				continue
			points.append(Vector2(_x(preview.value_at(t), left, right), cy))
			trail_colors.append(Color(accent, 0.55 * strength * (1.0 - w)))
		if points.size() >= 2:
			draw_polyline_colors(points, trail_colors, 5.0 * s, true)

	# Point
	var head := Vector2(_x(preview.value_at(progress), left, right), cy)
	draw_circle(head, 7.5 * s, c[&"bg"], true, -1.0, true)
	draw_circle(head, 5.5 * s, accent, true, -1.0, true)


func _x(value: float, left: float, right: float) -> float:
	return lerpf(left, right, preview.value_to_unit(value))
