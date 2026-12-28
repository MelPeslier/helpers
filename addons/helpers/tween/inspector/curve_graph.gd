@tool
extends Control
## Graphe de la courbe : grille, diagonale linéaire en fantôme, zones d'overshoot,
## portion jouée en surbrillance et tête de lecture. Glisser pour parcourir.

var preview: Node

var _panel := StyleBoxFlat.new()


func _gui_input(event: InputEvent) -> void:
	if preview == null:
		return
	var drag: bool = event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT)
	var click: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	if drag or click:
		var area := _plot_area()
		preview.scrub(inverse_lerp(area.position.x, area.end.x, event.position.x))
		accept_event()


func _draw() -> void:
	if preview == null or preview.profile == null or preview.samples.is_empty():
		return
	var s: float = preview.editor_scale
	var c: Dictionary = preview.colors
	var font_color: Color = c[&"font"]
	var accent: Color = c[&"accent"]
	var warning: Color = c[&"warning"]
	var area := _plot_area()

	# Fond
	_panel.bg_color = c[&"bg"]
	_panel.set_corner_radius_all(int(4.0 * s))
	_panel.border_color = Color(font_color, 0.08)
	_panel.set_border_width_all(maxi(1, int(s)))
	draw_style_box(_panel, Rect2(Vector2.ZERO, size))

	# Zones d'overshoot / undershoot
	var vmin: float = preview.value_min
	var vmax: float = preview.value_max
	var small_size := int(preview.font_size * 0.8)
	if vmax > 1.0:
		var top := _point(area, 0.0, vmax).y
		var one := _point(area, 0.0, 1.0).y
		draw_rect(Rect2(area.position.x, top, area.size.x, one - top), Color(warning, 0.07))
	if vmin < 0.0:
		var zero := _point(area, 0.0, 0.0).y
		var bottom := _point(area, 0.0, vmin).y
		draw_rect(Rect2(area.position.x, zero, area.size.x, bottom - zero), Color(warning, 0.07))
	var excess := PackedStringArray()
	if vmax > 1.0:
		excess.append("+%d %%" % roundi((vmax - 1.0) * 100.0))
	if vmin < 0.0:
		excess.append("−%d %%" % roundi(-vmin * 100.0))
	if not excess.is_empty():
		_draw_text("   ".join(excess), Vector2(area.end.x, area.position.y - 5.0 * s), Color(warning, 0.85), small_size, HORIZONTAL_ALIGNMENT_RIGHT)

	# Grille
	var grid := Color(font_color, 0.06)
	var grid_strong := Color(font_color, 0.18)
	for i in 5:
		var t := i / 4.0
		var x := lerpf(area.position.x, area.end.x, t)
		draw_line(Vector2(x, area.position.y), Vector2(x, area.end.y), grid_strong if i == 0 or i == 4 else grid, 1.0)
		var y := _point(area, 0.0, t).y
		draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), grid_strong if i == 0 or i == 4 else grid, 1.0)

	# Diagonale linéaire en fantôme
	draw_dashed_line(_point(area, 0.0, 0.0), _point(area, 1.0, 1.0), Color(font_color, 0.22), maxf(1.0, s), 4.0 * s, true, true)

	# Courbe : lueur, courbe complète atténuée, portion jouée pleine
	var samples: PackedFloat32Array = preview.samples
	var count := samples.size() - 1
	var points := PackedVector2Array()
	points.resize(count + 1)
	for i in count + 1:
		points[i] = _point(area, i / float(count), samples[i])
	draw_polyline(points, Color(accent, 0.12), 6.0 * s, true)
	draw_polyline(points, Color(accent, 0.45), 2.0 * s, true)

	var progress: float = preview.progress
	var head := _point(area, progress, preview.value_at(progress))
	var played_count := int(progress * count)
	if played_count >= 1:
		var played := points.slice(0, played_count + 1)
		played.append(head)
		draw_polyline(played, accent, 2.0 * s, true)

	# Tête de lecture
	draw_line(Vector2(head.x, area.position.y), Vector2(head.x, area.end.y), Color(font_color, 0.25), maxf(1.0, s))
	draw_dashed_line(Vector2(area.position.x, head.y), head, Color(accent, 0.35), maxf(1.0, s), 3.0 * s, true, true)
	draw_circle(head, 5.5 * s, c[&"bg"], true, -1.0, true)
	draw_circle(head, 3.5 * s, accent, true, -1.0, true)

	# Lecture des valeurs
	var readout := "t %.2f   →   %.2f" % [progress, preview.value_at(progress)]
	_draw_text(readout, Vector2(area.position.x, area.position.y - 5.0 * s), Color(font_color, 0.55), small_size)


func _plot_area() -> Rect2:
	var s: float = preview.editor_scale if preview else 1.0
	return Rect2(Vector2.ZERO, size).grow_individual(-12.0 * s, -22.0 * s, -12.0 * s, -12.0 * s)


func _point(area: Rect2, t: float, value: float) -> Vector2:
	return Vector2(
		lerpf(area.position.x, area.end.x, t),
		lerpf(area.end.y, area.position.y, preview.value_to_unit(value)))


func _draw_text(text: String, pos: Vector2, color: Color, font_size: int, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var font: Font = preview.font
	if font == null:
		return
	if align == HORIZONTAL_ALIGNMENT_RIGHT:
		pos.x -= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
