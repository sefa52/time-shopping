extends CanvasLayer

@onready var money_label: Label = $TopPanel/HBoxContainer/MoneyLabel
@onready var time_label: Label = $TopPanel/HBoxContainer/TimeLabel

@onready var pause_menu: PanelContainer = $PauseMenu
@onready var resume_btn: Button = $PauseMenu/VBoxContainer/ResumeButton
@onready var quit_btn: Button = $PauseMenu/VBoxContainer/QuitButton

func _ready() -> void:
	pause_menu.visible = false
	
	# Подписываемся на сигналы из GameManager
	GameManager.money_changed.connect(update_money)
	GameManager.time_changed.connect(update_time)
	
	# Подключаем кнопки паузы
	resume_btn.pressed.connect(toggle_pause)
	quit_btn.pressed.connect(func(): get_tree().quit())
	
	# Рисуем начальные значения при старте игры
	update_money(GameManager.money)
	update_time(GameManager.current_hour, GameManager.current_minute, GameManager.current_day)

func _unhandled_input(event: InputEvent) -> void:
	# Пауза по нажатию Esc (но не срабатывает, если открыто окно холодильника)
	if event.is_action_pressed("ui_cancel"):
		var fridge_ui = get_tree().get_first_node_in_group("fridge_ui")
		if fridge_ui != null and fridge_ui.panel.visible:
			return
		toggle_pause()

func toggle_pause() -> void:
	var new_pause_state = not get_tree().paused
	get_tree().paused = new_pause_state
	pause_menu.visible = new_pause_state

func update_money(amount: int) -> void:
	money_label.text = "%d ₽" % amount

func update_time(hour: int, minute: int, _day_index: int) -> void:
	var day_str = GameManager.get_day_name()
	if GameManager.is_weekend():
		day_str += " (Вых)"
	time_label.text = "%s | %02d:%02d" % [day_str, hour, minute]
