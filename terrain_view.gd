@tool
extends SubViewport
class_name TerrainMapView

@export var zoom:float :
	set(v):
		zoom = v
		if not is_node_ready():
			return
		update_transform()


@export var position:Vector2i :
	set(v):
		position = v
		if not is_node_ready():
			return
		update_transform()


func update_transform() -> void:
	var t := Transform2D.IDENTITY
	t = t.scaled(Vector2.ONE * zoom)
	t = t.translated(-position)
	canvas_transform = t


func _ready() -> void:
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world_2d = get_parent().get_world_2d()
	update_transform()
