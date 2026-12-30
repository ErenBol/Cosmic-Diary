class_name PickupData
extends Resource

enum PickupType { HP_RESTORE, WEAPON_CRATE, DOUBLE_ATTACK, TIME_SLOW, SPELL_CHARGE, JACKPOT_CHEST }

@export var pickup_type: PickupType = PickupType.HP_RESTORE
@export var duration: float
@export var color: Color = Color.WHITE
@export var label: String
@export_range(0.01, 100.0, 0.01, "or_greater") var weight: float = 1.0
@export var shape: PackedVector2Array
@export var weapon_data: WeaponData
@export var icon_texture: Texture2D
@export var spell_id: String = ""
