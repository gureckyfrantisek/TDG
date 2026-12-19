extends Label

func _on_budget_changed(new_value):
	text = str(int(roundf(new_value)))
