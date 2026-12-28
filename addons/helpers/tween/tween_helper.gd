class_name TweenHelper
extends Object
## Fonctions statiques autour des [Tween] et des [TweenProfile].
##
## [codeblock]
## @export var move: TweenProfile          # TweenHelperData ou TweenCurveData
## @export var spread: TweenHelperData     # répartit les délais
## @export var cards: Array[Control]
## var _tween: Tween
##
## func deal() -> void:
##     _tween = TweenHelper.kill_and_create(self, _tween)
##     TweenHelper.stagger(_tween, cards, ^"position:y", 0.0, move, spread)
## [/codeblock]


## Tue [param tween] s'il est encore valide et en crée un nouveau sur [param node].
## Si [param profile] est un [TweenHelperData], ses trans/ease deviennent les valeurs par défaut du tween.
static func kill_and_create(node: Node, tween: Tween = null, parallel: bool = false, profile: TweenProfile = null) -> Tween:
	if tween and tween.is_valid():
		tween.kill()
	var new_tween := node.create_tween().set_parallel(parallel)
	if profile is TweenHelperData:
		(profile as TweenHelperData).configure(new_tween)
	return new_tween


## Anime [param property] de [param node] vers [param to] selon [param profile].
static func tween_property(tween: Tween, node: Node, property: NodePath, to: Variant, profile: TweenProfile, delay: float = 0.0) -> Tweener:
	assert(profile != null, "TweenHelper.tween_property : profile est null")
	return profile.apply(tween, node, property, to, delay)


## Délai de l'élément [param index] sur [param count], réparti selon [param profile] :
## le dernier élément part à [code]profile.duration[/code].
## Avec [param as_coef], retourne la valeur normalisée au lieu de secondes.
## Avec un seul élément, retourne le délai du début de la courbe.
static func sample_interval(profile: TweenProfile, index: int, count: int, as_coef: bool = false) -> float:
	var x := 0.0 if count <= 1 else clampf(index / float(count - 1), 0.0, 1.0)
	var y := profile.sample(x)
	return y if as_coef else y * profile.duration


## Anime la même propriété sur plusieurs nœuds, en décalé et en parallèle.
## Les délais suivent [param interval] s'il est fourni, sinon [code]step * index[/code].
## Les tweeners sont ajoutés en parallèle entre eux mais à la suite de ce que [param tween] contient déjà.
static func stagger(tween: Tween, nodes: Array, property: NodePath, to: Variant, profile: TweenProfile, interval: TweenProfile = null, step: float = 0.05) -> Array[Tweener]:
	var tweeners: Array[Tweener] = []
	var count := nodes.size()
	for i in count:
		if not is_instance_valid(nodes[i]) or not nodes[i] is Node:
			continue
		var delay := sample_interval(interval, i, count) if interval else step * i
		if not tweeners.is_empty():
			tween.parallel()
		tweeners.append(profile.apply(tween, nodes[i], property, to, delay))
	return tweeners
