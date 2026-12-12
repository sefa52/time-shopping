class_name ItemInstance
extends RefCounted

var data: ItemData
var time_left: float = 0.0

func _init(p_data: ItemData) -> void:
	data = p_data
	if data != null:
		time_left = data.spoil_time

# Обновляем таймер порчи (speed_mult = 1.0 в тепле, 0.3 в холодильнике)
func tick(delta: float, speed_mult: float = 1.0) -> void:
	if data != null and data.is_perishable and time_left > 0.0:
		time_left = max(0.0, time_left - delta * speed_mult)
