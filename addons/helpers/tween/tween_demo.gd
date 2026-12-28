extends Node2D
## Démo de TweenHelper.
## - S1 va et vient vers Target avec un TweenCurveData (courbe dessinée à la main).
## - S2 va et vient vers Target2 avec un TweenHelperData (trans / ease natifs).
## - Les éléments de Row sautent en décalé avec TweenHelper.stagger.

## S1 → Target.
@export var t_data: TweenProfile
## S2 → Target2.
@export var t_data_2: TweenProfile
## Pause sur chaque extrémité, en secondes.
@export var loop_pause: float = 0.4

@export_group("Stagger")
## Mouvement de chaque élément de Row.
@export var stagger_profile: TweenProfile
## Répartition des départs : le dernier élément part à stagger_interval.duration.
@export var stagger_interval: TweenProfile
## Hauteur du saut, en pixels.
@export var stagger_height: float = 120.0
## Décalage fixe entre deux départs, utilisé au retour (sans profil d'intervalle).
@export var stagger_step: float = 0.05

var tween_1: Tween
var tween_2: Tween
var tween_stagger: Tween

@onready var s_1: Sprite2D = %S1
@onready var target: Marker2D = %Target
@onready var s_2: Sprite2D = %S2
@onready var target_2: Marker2D = %Target2
@onready var row: Node2D = %Row


func _ready() -> void:
	_print_examples()
	tween_1 = _loop_between(s_1, target.position, t_data, tween_1)
	tween_2 = _loop_between(s_2, target_2.position, t_data_2, tween_2)
	_loop_stagger()


## Aller-retour infini entre la position actuelle du nœud et [param to].
func _loop_between(node: Node2D, to: Vector2, profile: TweenProfile, previous: Tween) -> Tween:
	var from := node.position
	# Tue l'ancien tween s'il tourne encore et en crée un neuf.
	# Avec un TweenHelperData, ses trans / ease deviennent aussi ceux du tween par défaut.
	var tween := TweenHelper.kill_and_create(node, previous, false, profile)
	tween.set_loops()
	# Même appel quel que soit le type de profil : THD passe par tween_property,
	# TCD par tween_method + la courbe.
	TweenHelper.tween_property(tween, node, ^"position", to, profile)
	tween.tween_interval(loop_pause)
	TweenHelper.tween_property(tween, node, ^"position", from, profile)
	tween.tween_interval(loop_pause)
	return tween


## Les éléments de Row montent en décalé, puis redescendent, en boucle.
func _loop_stagger() -> void:
	var items := row.get_children()
	tween_stagger = TweenHelper.kill_and_create(row, tween_stagger)
	tween_stagger.set_loops()
	# Montée : les délais suivent la courbe de stagger_interval.
	TweenHelper.stagger(tween_stagger, items, ^"position:y", -stagger_height, stagger_profile, stagger_interval)
	tween_stagger.tween_interval(loop_pause)
	# Descente : pas de profil d'intervalle, donc délai fixe = stagger_step * index.
	TweenHelper.stagger(tween_stagger, items, ^"position:y", 0.0, stagger_profile, null, stagger_step)
	tween_stagger.tween_interval(loop_pause)


func _print_examples() -> void:
	var count := row.get_child_count()

	# sample_interval : le délai de départ de chaque élément (ce que stagger utilise).
	print("--- sample_interval (%s, %.2f s) ---" % [stagger_interval.get_preview_label(), stagger_interval.duration])
	for i in count:
		print("élément %d : part à %.3f s" % [i, TweenHelper.sample_interval(stagger_interval, i, count)])
	# as_coef = true : la valeur normalisée au lieu de secondes.
	print("dernier élément, normalisé : %.2f" % TweenHelper.sample_interval(stagger_interval, count - 1, count, true))
	# Un seul élément : pas de division par zéro, il part au début de la courbe.
	print("un seul élément : %.3f s" % TweenHelper.sample_interval(stagger_interval, 0, 1))

	# sample : la progression à mi-parcours, utile pour piloter autre chose qu'une propriété.
	print("--- sample(0.5) ---")
	print("t_data   (%s) : %.3f" % [t_data.get_preview_label(), t_data.sample(0.5)])
	print("t_data_2 (%s) : %.3f" % [t_data_2.get_preview_label(), t_data_2.sample(0.5)])
