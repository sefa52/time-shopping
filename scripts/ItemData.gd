class_name ItemData
extends Resource
@export_group("Магазин")
@export var price: int = 10 # Цена товара в монетах
@export var can_go_on_shelf: bool = true
@export var item_name: String = "Предмет"
@export var icon: Texture2D
@export var weight: float = 2.0
@export_group("Инструменты и действия")
@export var tool_type: String = "" # Впишем "knife" для ножа
@export_group("Холодильник и порча")
@export var can_go_in_fridge: bool = false
@export var max_fridge_count: int = 6     # Лимит этого предмета в холодильнике (6 для молока, 3 для сыра и т.д.)
@export var is_perishable: bool = false   # Может ли портиться
@export var spoil_time: float = 60.0      # За сколько секунд испортится в тепле
