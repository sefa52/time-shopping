extends Node

signal money_changed(new_amount: int)
signal time_changed(hour: int, minute: int, day_index: int)
signal week_ended
var crimes_count: int = 0

var money: int = 50
var current_hour: int = 9
var current_minute: int = 0
var current_day: int = 0 # 0 = Пн ... 5 = Сб, 6 = Вс
var time_timer: float = 0.0

@export var seconds_per_10_minutes: float = 3.0 # Каждые 3 сек прибавляется +10 игровых минут

const DAY_NAMES: Array[String] = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]

func _process(delta: float) -> void:
	time_timer += delta
	if time_timer >= seconds_per_10_minutes:
		time_timer = 0.0
		current_minute += 10
		
		if current_minute >= 60:
			current_minute = 0
			current_hour += 1
			
			if current_hour >= 24:
				current_hour = 8
				next_day()
				return # next_day сам отправит сигнал time_changed
				
		time_changed.emit(current_hour, current_minute, current_day)

func next_day() -> void:
	current_day += 1
	if current_day >= 7:
		current_day = 0
		week_ended.emit()
	time_changed.emit(current_hour, current_minute, current_day)

func get_day_name() -> String:
	return DAY_NAMES[current_day]

func is_weekend() -> bool:
	return current_day == 5 or current_day == 6

func add_money(amount: int) -> void:
	money += amount
	money_changed.emit(money)

func spend_money(amount: int) -> bool:
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		return true
	return false
