@tool
extends Node2D

func _ready() -> void:
	$SubViewport.world_2d = get_world_2d()
	$SubViewport2.world_2d = get_world_2d()
	$SubViewport.canvas_transform = $SubViewport.canvas_transform.scaled_local(Vector2.ONE * 5.0)
