extends Node

var money: int = 0
signal money_changed(new_money: int)

func add_money(amount: int) -> void:
	if amount > 0:
		money += amount
		money_changed.emit()

func spend_money(amount: int) -> bool:
	if money >= amount and amount > 0:
		money -= amount
		money_changed.emit()
		return true
	else:
		return false
