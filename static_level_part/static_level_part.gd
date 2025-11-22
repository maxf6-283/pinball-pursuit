extends StaticBody2D

@export var color: Color

@onready var shape := $Polygon2D
@onready var collider := $Collider
@onready var line_node := $Line2D

func _ready():
	_sync_polygon()

	# Update collider automatically when editing in the editor
	if Engine.is_editor_hint():
		shape.connect("changed", Callable(self, "_sync_polygon"))

func _sync_polygon():
	if not is_inside_tree():
		return
	
	if shape.polygon.size() > 0:
		collider.polygon = shape.polygon
		line_node.points = shape.polygon
		line_node.default_color = color
