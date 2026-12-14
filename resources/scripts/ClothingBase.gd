class_name CosmeticBase
extends Resource

@export_enum("Hats","Glasses","Body","Pants") var Type = "Body"
@export var name : String = ""
@export var texture : Texture
@export var offset : Vector2
@export var scale : Vector2 = Vector2(1,1)
@export_range(-360, 360) var rotation : float = 0.0
