extends Sprite2D

func _ready() -> void:
	# Через 5 секунд след плавно растворяется за 3 секунды и удаляется
	var tween = create_tween()
	tween.tween_interval(5.0)
	tween.tween_property(self, "modulate:a", 0.0, 3.0)
	tween.tween_callback(queue_free)
