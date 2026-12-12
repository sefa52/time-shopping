extends Area2D

@export var puddle_color: Color = Color(0.85, 0.1, 0.1, 0.9) # Красный цвет «кетчупа»

func _ready() -> void:
	add_to_group("crime_evidence")

func _on_body_entered(body: Node2D) -> void:
	# Если по луже прошел игрок или NPC — пачкаем им обувь на 6 шагов
	if body.has_method("step_in_puddle"):
		body.step_in_puddle(puddle_color)
