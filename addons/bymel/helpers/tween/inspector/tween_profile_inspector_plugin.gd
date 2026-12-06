@tool
extends EditorInspectorPlugin

const PREVIEW_SCENE := preload("res://addons/bymel/helpers/tween/inspector/tween_preview.tscn")


func _can_handle(object: Object) -> bool:
	return object is TweenHelperData or object is TweenCurveData


func _parse_begin(object: Object) -> void:
	var preview := PREVIEW_SCENE.instantiate()
	preview.profile = object as TweenProfile
	add_custom_control(preview)
