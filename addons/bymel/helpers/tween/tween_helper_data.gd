@tool
class_name TweenHelperData
extends TweenProfile
## Profil basé sur les transitions natives de [Tween].
##
## [method apply] utilise directement [method Tween.tween_property] :
## c'est le profil le plus léger, à préférer quand un preset suffit.
## [codeblock]
## @export var profile: TweenHelperData
##
## func show_panel() -> void:
##     var tween := create_tween()
##     profile.apply(tween, $Panel, ^"modulate:a", 1.0)
## [/codeblock]

@export var trans_type: Tween.TransitionType = Tween.TRANS_SINE:
	set(value):
		trans_type = value
		emit_changed()

@export var ease_type: Tween.EaseType = Tween.EASE_OUT:
	set(value):
		ease_type = value
		emit_changed()


func sample(t: float) -> float:
	return float(Tween.interpolate_value(0.0, 1.0, clampf(t, 0.0, 1.0), 1.0, trans_type, ease_type))


func apply(tween: Tween, node: Node, property: NodePath, to: Variant, delay: float = 0.0) -> Tweener:
	return tween.tween_property(node, property, to, duration) \
			.set_trans(trans_type).set_ease(ease_type).set_delay(delay)


## Applique [member trans_type] et [member ease_type] comme valeurs par défaut du [param tween].
func configure(tween: Tween) -> Tween:
	return tween.set_trans(trans_type).set_ease(ease_type)


func get_preview_label() -> String:
	return "%s · %s" % [trans_name(trans_type), ease_name(ease_type)]
