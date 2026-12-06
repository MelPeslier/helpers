@tool
extends EditorPlugin


const CURVE_DISPLAY_PLUGIN_PATH : String = "res://addons/bymel/plugin_display/curve/curve_display_plugin.gd"
var curve_display_plugin : EditorInspectorPlugin = null

const PROPERTY_DISPLAY_PLUGIN_PATH : String = "res://addons/bymel/plugin_display/property/property_display_plugin.gd"
var property_display_plugin : EditorInspectorPlugin = null

const TWEEN_PROFILE_PLUGIN_PATH : String = "res://addons/bymel/helpers/tween/inspector/tween_profile_inspector_plugin.gd"
var tween_profile_plugin : EditorInspectorPlugin = null


func _enter_tree() -> void:
	# Initialization of the plugin goes here.
	curve_display_plugin = preload(CURVE_DISPLAY_PLUGIN_PATH).new()
	add_inspector_plugin(curve_display_plugin)
	property_display_plugin = preload(PROPERTY_DISPLAY_PLUGIN_PATH).new()
	add_inspector_plugin(property_display_plugin)
	tween_profile_plugin = preload(TWEEN_PROFILE_PLUGIN_PATH).new()
	add_inspector_plugin(tween_profile_plugin)


func _exit_tree() -> void:
	remove_inspector_plugin(curve_display_plugin)
	remove_inspector_plugin(property_display_plugin)
	remove_inspector_plugin(tween_profile_plugin)
