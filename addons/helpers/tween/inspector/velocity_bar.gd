@tool
extends Control
## Vitesse instantanée, relative à un tween linéaire (×1 = même vitesse).
## Teintée en avertissement quand le mouvement repart en arrière.

var preview: Node

var _back := StyleBoxFlat.new()
var _fill := StyleBoxFlat.new()


func _draw() -> void:
	if preview == null or preview.profile == null or preview.font == null:
		return
	var s: float = preview.editor_scale
	var c: Dictionary = preview.colors
	var font: Font = preview.font
	var font_color: Color = c[&"font"]
	var small_size := int(preview.font_size * 0.8)
	var baseline := (size.y + font.get_ascent(small_size) - font.get_descent(small_size)) * 0.5

	var caption := "vitesse"
	draw_string(font, Vector2(0.0, baseline), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, small_size, c[&"font_dim"])
	var caption_w := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, small_size).x + 8.0 * s

	var velocity: float = preview.velocity_at(preview.progress)
	var value_text := "×%.2f" % velocity
	var value_w := font.get_string_size("×-00.00", HORIZONTAL_ALIGNMENT_LEFT, -1, small_size).x
	var value_x := size.x - value_w
	draw_string(font, Vector2(value_x, baseline), value_text, HORIZONTAL_ALIGNMENT_RIGHT, value_w, small_size, Color(font_color, 0.7))

	var h := 6.0 * s
	var bar := Rect2(caption_w, (size.y - h) * 0.5, maxf(value_x - caption_w - 8.0 * s, 1.0), h)
	_back.bg_color = Color(font_color, 0.08)
	_back.set_corner_radius_all(int(h * 0.5))
	draw_style_box(_back, bar)

	var ratio := clampf(absf(velocity) / preview.velocity_max, 0.0, 1.0)
	if ratio > 0.002:
		_fill.bg_color = c[&"accent"] if velocity >= 0.0 else c[&"warning"]
		_fill.set_corner_radius_all(int(h * 0.5))
		draw_style_box(_fill, Rect2(bar.position, Vector2(maxf(bar.size.x * ratio, h), h)))

	# Repère de la vitesse linéaire
	var linear_x: float = bar.position.x + bar.size.x / preview.velocity_max
	draw_line(Vector2(linear_x, bar.position.y - 3.0 * s), Vector2(linear_x, bar.end.y + 3.0 * s), Color(font_color, 0.4), maxf(1.0, s))
