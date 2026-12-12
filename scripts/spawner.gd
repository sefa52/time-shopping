extends Marker2D

@export var npc_scene: PackedScene
var spawn_timer: float = 5.0

func _ready() -> void:
	add_to_group("spawner")

func _process(delta: float) -> void:
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_npc()
		spawn_timer = get_spawn_interval_by_hour()

func spawn_npc() -> void:
	if npc_scene == null:
		return
	var npc = npc_scene.instantiate()
	npc.global_position = global_position
	get_parent().add_child(npc)

# Задаем частоту прихода покупателей в зависимости от игрового часа
func get_spawn_interval_by_hour() -> float:
	var h = GameManager.current_hour
	if h >= 12 and h <= 14:
		return randf_range(8.0, 14.0)  # Обеденный час-пик (приходят чаще)
	elif h >= 17 and h <= 20:
		return randf_range(6.0, 12.0)  # Вечерний наплыв после работы
	elif h >= 9 and h <= 21:
		return randf_range(15.0, 25.0) # Обычное рабочее время
	else:
		return 60.0 # Ночью почти никого нет
