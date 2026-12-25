extends CanvasLayer

@onready var money_label: Label = $Control/MoneyLabel

func _ready() -> void:
	money_label.text = "Money: $" + str(Economy.money)
	Economy.money_changed.connect(func():
		money_label.text = "Money: $" + str(Economy.money)
	)
