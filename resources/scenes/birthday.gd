extends Node2D

func _on_food_container_child_exiting_tree(_node: Node) -> void:
	var nodes = $FoodContainer.get_child_count()
	print(nodes)
	if(nodes <= 1): queue_free()
