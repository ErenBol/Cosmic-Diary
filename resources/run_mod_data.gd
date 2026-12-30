class_name RunModData
extends Resource

enum Tag { STRIKE, GUARD, CHAOS }

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var tag: Tag = Tag.STRIKE
@export var accent_color: Color = Color("#FF5C77")
@export var icon_texture: Texture2D


func get_tag_label() -> String:
	match tag:
		Tag.STRIKE:
			return "STRIKE"
		Tag.GUARD:
			return "GUARD"
		Tag.CHAOS:
			return "CHAOS"
	return "STRIKE"
