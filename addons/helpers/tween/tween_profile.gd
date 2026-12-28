@tool
@abstract
class_name TweenProfile
extends Resource
## Base commune des profils de tween.
##
## Un profil connaît sa [member duration], sait s'échantillonner ([method sample])
## et sait s'appliquer à un [Tween] ([method apply]).
## Voir [TweenHelperData] (transitions natives) et [TweenCurveData] (courbe libre).

const TRANS_NAMES: PackedStringArray = [
	"Linear", "Sine", "Quint", "Quart", "Quad", "Expo",
	"Elastic", "Cubic", "Circ", "Bounce", "Back", "Spring",
]
const EASE_NAMES: PackedStringArray = ["In", "Out", "In Out", "Out In"]

## Durée du tween, en secondes.
@export_range(0.0, 3.0, 0.001, "or_greater", "suffix:s") var duration: float = 1.0:
	set(value):
		duration = maxf(value, 0.0)
		emit_changed()


## Progression pour [param t] normalisé dans [code][0, 1][/code].
## Vaut 0 au début et 1 à la fin, mais peut sortir de [code][0, 1][/code] (overshoot).
@abstract func sample(t: float) -> float


## Ajoute au [param tween] un tweener qui anime [param property] de [param node]
## jusqu'à [param to] sur [member duration], après [param delay] secondes.
@abstract func apply(tween: Tween, node: Node, property: NodePath, to: Variant, delay: float = 0.0) -> Tweener


## Libellé court affiché dans l'aperçu de l'inspecteur.
func get_preview_label() -> String:
	return ""


static func trans_name(value: Tween.TransitionType) -> String:
	return TRANS_NAMES[value] if value >= 0 and value < TRANS_NAMES.size() else str(value)


static func ease_name(value: Tween.EaseType) -> String:
	return EASE_NAMES[value] if value >= 0 and value < EASE_NAMES.size() else str(value)
