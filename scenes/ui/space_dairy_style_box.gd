@tool
class_name SpaceDairyStyleBox
extends StyleBox

enum Kind {
	PANEL_HULL,
	BTN_PRIMARY,
	BTN_SECONDARY,
	BTN_QUIET,
	COUNTER_VIAL,
	TAB_ACTIVE,
	TAB_INACTIVE,
	CARD_PLATE,
}

const INK: Color = Color("#12162A")
const CREAM: Color = Color("#FFF7E8")
const SHADOW_SOFT: Color = Color(0.02, 0.03, 0.08, 0.48)
const RIVET_STEEL: Color = Color("#61739B")
const RIVET_GLINT: Color = Color(1.0, 0.98, 0.93, 0.85)

@export var kind: Kind = Kind.PANEL_HULL:
	set(value):
		kind = value
		emit_changed()

@export var fill_color: Color = Color("#141B35"):
	set(value):
		fill_color = value
		emit_changed()

@export var lip_color: Color = Color("#0B0F20"):
	set(value):
		lip_color = value
		emit_changed()

@export var border_color: Color = INK:
	set(value):
		border_color = value
		emit_changed()

@export var accent_color: Color = Color("#2EC4B6"):
	set(value):
		accent_color = value
		emit_changed()

@export var is_pressed: bool = false:
	set(value):
		is_pressed = value
		emit_changed()

@export var is_disabled: bool = false:
	set(value):
		is_disabled = value
		emit_changed()

@export var show_cow_spots: bool = true:
	set(value):
		show_cow_spots = value
		emit_changed()


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if rect.size.x <= 4.0 or rect.size.y <= 4.0:
		return
	match kind:
		Kind.PANEL_HULL:
			_draw_panel_hull(to_canvas_item, rect)
		Kind.BTN_PRIMARY:
			_draw_btn_primary(to_canvas_item, rect)
		Kind.BTN_SECONDARY:
			_draw_btn_secondary(to_canvas_item, rect)
		Kind.BTN_QUIET:
			_draw_btn_quiet(to_canvas_item, rect)
		Kind.COUNTER_VIAL:
			_draw_counter_vial(to_canvas_item, rect)
		Kind.TAB_ACTIVE:
			_draw_tab_active(to_canvas_item, rect)
		Kind.TAB_INACTIVE:
			_draw_tab_inactive(to_canvas_item, rect)
		Kind.CARD_PLATE:
			_draw_card_plate(to_canvas_item, rect)


func _draw_panel_hull(item: RID, rect: Rect2) -> void:
	var chamfer: float = minf(18.0, minf(rect.size.x, rect.size.y) * 0.22)
	var shadow_rect: Rect2 = Rect2(rect.position + Vector2(0.0, 7.0), rect.size)
	_add_poly(item, _chamfer_rect_pts(shadow_rect, chamfer), SHADOW_SOFT)
	_add_poly(item, _chamfer_rect_pts(rect, chamfer), border_color)

	var lip_rect: Rect2 = _inset_rect(rect, 4.0, 4.0, 4.0, 4.0)
	var inner_chamfer: float = maxf(chamfer - 2.0, 4.0)
	_add_poly(item, _chamfer_rect_pts(lip_rect, inner_chamfer), lip_color)

	var body_rect: Rect2 = _inset_rect(rect, 4.0, 4.0, 4.0, 8.0)
	if body_rect.size.x <= 4.0 or body_rect.size.y <= 4.0:
		return
	_add_poly(item, _chamfer_rect_pts(body_rect, inner_chamfer), fill_color)

	# Subtle lower cockpit bulkhead cel shading
	var lower_h: float = minf(body_rect.size.y * 0.28, 42.0)
	if lower_h > 8.0 and body_rect.size.x > inner_chamfer * 2.0 + 8.0:
		var lower_y: float = body_rect.end.y - lower_h
		var lower_pts: PackedVector2Array = PackedVector2Array([
			Vector2(body_rect.position.x, lower_y),
			Vector2(body_rect.end.x, lower_y),
			Vector2(body_rect.end.x, body_rect.end.y - inner_chamfer),
			Vector2(body_rect.end.x - inner_chamfer, body_rect.end.y),
			Vector2(body_rect.position.x + inner_chamfer, body_rect.end.y),
			Vector2(body_rect.position.x, body_rect.end.y - inner_chamfer),
		])
		_add_poly(item, lower_pts, fill_color.darkened(0.18))
		var seam: Rect2 = Rect2(body_rect.position.x + 12.0, lower_y, body_rect.size.x - 24.0, 1.5)
		_add_rect(item, seam, Color(0.55, 0.68, 0.90, 0.12))

	# Fixed-height cow-spot cream-enamel trim band across the top (tiled, never stretched)
	if show_cow_spots and body_rect.size.y >= 80.0 and body_rect.size.x >= 120.0:
		_draw_cow_spot_band(item, body_rect, inner_chamfer)

	# Crisp top enamel edge glint
	if body_rect.size.x > inner_chamfer * 2.0 + 16.0:
		var top_glint: Rect2 = Rect2(
			body_rect.position.x + inner_chamfer + 2.0,
			body_rect.position.y + 1.0,
			body_rect.size.x - (inner_chamfer + 2.0) * 2.0,
			2.0
		)
		_add_rect(item, top_glint, Color(1.0, 0.97, 0.91, 0.22))

	# 4 fixed-pixel metallic corner rivets (never stretched)
	if rect.size.x >= 96.0 and rect.size.y >= 72.0:
		var inset_x: float = 17.0
		var inset_top: float = 17.0
		var inset_bot: float = 21.0
		_draw_rivet(item, Vector2(rect.position.x + inset_x, rect.position.y + inset_top), 3.4, RIVET_STEEL, INK)
		_draw_rivet(item, Vector2(rect.end.x - inset_x, rect.position.y + inset_top), 3.4, RIVET_STEEL, INK)
		_draw_rivet(item, Vector2(rect.position.x + inset_x, rect.end.y - inset_bot), 3.4, RIVET_STEEL, INK)
		_draw_rivet(item, Vector2(rect.end.x - inset_x, rect.end.y - inset_bot), 3.4, RIVET_STEEL, INK)


func _draw_btn_primary(item: RID, rect: Rect2) -> void:
	var radius: float = minf(rect.size.y * 0.48, 28.0)
	if is_disabled:
		_add_poly(item, _pill_rect_pts(rect, radius, 8), border_color)
		var dis_inner: Rect2 = _inset_rect(rect, 3.0, 3.0, 3.0, 3.0)
		_add_poly(item, _pill_rect_pts(dis_inner, maxf(radius - 2.0, 4.0), 8), fill_color)
		return

	var y_shift: float = 3.0 if is_pressed else 0.0
	var body_full: Rect2 = Rect2(rect.position + Vector2(0.0, y_shift), Vector2(rect.size.x, rect.size.y - y_shift))
	var active_radius: float = minf(body_full.size.y * 0.48, 28.0)

	if not is_pressed:
		var shadow_rect: Rect2 = Rect2(body_full.position + Vector2(0.0, 5.0), body_full.size)
		_add_poly(item, _pill_rect_pts(shadow_rect, active_radius, 8), SHADOW_SOFT)

	# Thick midnight-ink cartoon outline
	_add_poly(item, _pill_rect_pts(body_full, active_radius, 8), border_color)

	# Extruded cel-shaded lower lip
	var lip_rect: Rect2 = _inset_rect(body_full, 3.5, 3.5, 3.5, 3.5)
	var lip_radius: float = maxf(active_radius - 2.5, 4.0)
	_add_poly(item, _pill_rect_pts(lip_rect, lip_radius, 8), lip_color)

	# Glossy enamel top face
	var lip_height: float = 1.5 if is_pressed else 5.5
	var face_rect: Rect2 = _inset_rect(body_full, 3.5, 3.5, 3.5, 3.5 + lip_height)
	if face_rect.size.x <= 6.0 or face_rect.size.y <= 6.0:
		return
	var face_radius: float = minf(face_rect.size.y * 0.48, lip_radius)
	_add_poly(item, _pill_rect_pts(face_rect, face_radius, 8), fill_color)

	# Lower subtle warm cel bounce rim inside face
	var bounce_h: float = minf(face_rect.size.y * 0.24, 9.0)
	var bounce_rect: Rect2 = Rect2(
		face_rect.position.x + face_radius * 0.5,
		face_rect.end.y - bounce_h,
		maxf(face_rect.size.x - face_radius, 4.0),
		bounce_h
	)
	_add_poly(item, _pill_rect_pts(bounce_rect, bounce_h * 0.48, 5), fill_color.darkened(0.08))

	# Curved milk-drop glossy specular highlight across upper cap
	var gloss_inset_x: float = maxf(face_radius * 0.85, 16.0)
	var gloss_w: float = face_rect.size.x - gloss_inset_x * 2.0
	if gloss_w > 16.0 and face_rect.size.y >= 20.0:
		var gloss_h: float = clampf(face_rect.size.y * 0.17, 4.0, 7.0)
		var gloss_rect: Rect2 = Rect2(
			face_rect.position.x + gloss_inset_x,
			face_rect.position.y + 3.0,
			gloss_w,
			gloss_h
		)
		_add_poly(item, _pill_rect_pts(gloss_rect, gloss_h * 0.5, 5), Color(1.0, 0.99, 0.95, 0.54))
		# Small specular milk droplet near left curve
		var drop_center: Vector2 = Vector2(face_rect.position.x + gloss_inset_x - 6.0, face_rect.position.y + 3.0 + gloss_h * 0.55)
		_add_poly(item, _ellipse_pts(drop_center, 3.2, 2.2, 8), Color(1.0, 0.99, 0.95, 0.62))

	# Fluted bottle-cap / thruster grip notches anchored at fixed pixel offsets (never stretched)
	if face_rect.size.x >= 116.0 and face_rect.size.y >= 24.0:
		var notch_h: float = clampf(face_rect.size.y * 0.34, 8.0, 14.0)
		var notch_w: float = 2.6
		var notch_y: float = face_rect.position.y + (face_rect.size.y - notch_h) * 0.5
		var base_inset: float = maxf(face_radius * 0.55, 12.0)
		var groove_col: Color = Color(lip_color.r, lip_color.g, lip_color.b, 0.52)
		var glint_col: Color = Color(1.0, 0.99, 0.94, 0.45)
		for side: int in [-1, 1]:
			for idx: int in range(2):
				var offset: float = base_inset + float(idx) * 6.0
				var nx: float = (face_rect.position.x + offset) if side < 0 else (face_rect.end.x - offset - notch_w)
				_add_poly(item, _pill_rect_pts(Rect2(nx, notch_y, notch_w, notch_h), 1.2, 4), groove_col)
				_add_poly(item, _pill_rect_pts(Rect2(nx + 1.6, notch_y + 1.0, 1.2, notch_h - 2.0), 0.6, 3), glint_col)


func _draw_btn_secondary(item: RID, rect: Rect2) -> void:
	var chamfer: float = minf(10.0, minf(rect.size.x, rect.size.y) * 0.28)
	if is_disabled:
		_add_poly(item, _chamfer_rect_pts(rect, chamfer), border_color)
		var dis_inner: Rect2 = _inset_rect(rect, 2.5, 2.5, 2.5, 2.5)
		_add_poly(item, _chamfer_rect_pts(dis_inner, maxf(chamfer - 1.5, 3.0)), fill_color)
		return

	var y_shift: float = 2.5 if is_pressed else 0.0
	var body_full: Rect2 = Rect2(rect.position + Vector2(0.0, y_shift), Vector2(rect.size.x, rect.size.y - y_shift))
	var active_chamfer: float = minf(10.0, minf(body_full.size.x, body_full.size.y) * 0.28)

	if not is_pressed:
		var shadow_rect: Rect2 = Rect2(body_full.position + Vector2(0.0, 4.0), body_full.size)
		_add_poly(item, _chamfer_rect_pts(shadow_rect, active_chamfer), SHADOW_SOFT)

	# Crisp 45-degree cut-corner spacecraft hull plate
	_add_poly(item, _chamfer_rect_pts(body_full, active_chamfer), border_color)

	var lip_rect: Rect2 = _inset_rect(body_full, 3.0, 3.0, 3.0, 3.0)
	var inner_chamfer: float = maxf(active_chamfer - 2.0, 3.0)
	_add_poly(item, _chamfer_rect_pts(lip_rect, inner_chamfer), lip_color)

	var lip_h: float = 1.5 if is_pressed else 4.5
	var face_rect: Rect2 = _inset_rect(body_full, 3.0, 3.0, 3.0, 3.0 + lip_h)
	if face_rect.size.x <= 6.0 or face_rect.size.y <= 6.0:
		return
	_add_poly(item, _chamfer_rect_pts(face_rect, inner_chamfer), fill_color)

	# Matte 2-tone brushed hardware cel split
	var split_y: float = face_rect.position.y + face_rect.size.y * 0.54
	var lower_pts: PackedVector2Array = PackedVector2Array([
		Vector2(face_rect.position.x, split_y),
		Vector2(face_rect.end.x, split_y),
		Vector2(face_rect.end.x, face_rect.end.y - inner_chamfer),
		Vector2(face_rect.end.x - inner_chamfer, face_rect.end.y),
		Vector2(face_rect.position.x + inner_chamfer, face_rect.end.y),
		Vector2(face_rect.position.x, face_rect.end.y - inner_chamfer),
	])
	_add_poly(item, lower_pts, fill_color.darkened(0.09))

	# Thin flat top edge catchlight (matte metallic feel, distinct from glossy Primary)
	if face_rect.size.x > inner_chamfer * 2.0 + 8.0:
		_add_rect(
			item,
			Rect2(face_rect.position.x + inner_chamfer + 1.0, face_rect.position.y + 1.0, face_rect.size.x - (inner_chamfer + 1.0) * 2.0, 2.0),
			Color(1.0, 0.99, 0.95, 0.34)
		)

	# 2 fixed-size side rivets anchored strictly inside left & right edges (never stretched)
	if face_rect.size.x >= 94.0 and face_rect.size.y >= 24.0:
		var ry: float = face_rect.position.y + face_rect.size.y * 0.5
		var rivet_fill: Color = lip_color.lightened(0.22)
		_draw_rivet(item, Vector2(face_rect.position.x + 10.5, ry), 2.3, rivet_fill, INK)
		_draw_rivet(item, Vector2(face_rect.end.x - 10.5, ry), 2.3, rivet_fill, INK)


func _draw_btn_quiet(item: RID, rect: Rect2) -> void:
	var chamfer: float = minf(7.0, minf(rect.size.x, rect.size.y) * 0.25)
	# Sunken cockpit switch: zero drop shadow, recessed top shadow inside bezel
	_add_poly(item, _chamfer_rect_pts(rect, chamfer), border_color)

	var inner: Rect2 = _inset_rect(rect, 2.0, 2.0, 2.0, 2.0)
	var inner_c: float = maxf(chamfer - 1.5, 2.0)
	if inner.size.x <= 4.0 or inner.size.y <= 4.0:
		return
	var bg: Color = fill_color.darkened(0.16) if is_pressed else fill_color
	_add_poly(item, _chamfer_rect_pts(inner, inner_c), bg)

	# Inner sunken top shadow band (reads physically recessed into the dashboard)
	if not is_disabled and inner.size.x > inner_c * 2.0 + 4.0:
		var recess_h: float = 5.0 if is_pressed else 3.5
		var top_shadow: PackedVector2Array = PackedVector2Array([
			Vector2(inner.position.x + inner_c, inner.position.y),
			Vector2(inner.end.x - inner_c, inner.position.y),
			Vector2(inner.end.x, inner.position.y + minf(inner_c, recess_h)),
			Vector2(inner.end.x, inner.position.y + recess_h),
			Vector2(inner.position.x, inner.position.y + recess_h),
			Vector2(inner.position.x, inner.position.y + minf(inner_c, recess_h)),
		])
		_add_poly(item, top_shadow, Color(0.02, 0.03, 0.08, 0.52))
		# Subtle lower rim catchlight
		_add_rect(
			item,
			Rect2(inner.position.x + inner_c, inner.end.y - 1.5, inner.size.x - inner_c * 2.0, 1.5),
			Color(0.62, 0.74, 0.94, 0.16)
		)


func _draw_counter_vial(item: RID, rect: Rect2) -> void:
	var chamfer: float = minf(9.0, minf(rect.size.x, rect.size.y) * 0.28)
	# Crisp cartoon midnight-ink outer frame
	_add_poly(item, _chamfer_rect_pts(rect, chamfer), INK)

	# Clean colored metallic rim
	var rim: Rect2 = _inset_rect(rect, 2.5, 2.5, 2.5, 2.5)
	var rim_c: float = maxf(chamfer - 1.5, 3.0)
	_add_poly(item, _chamfer_rect_pts(rim, rim_c), border_color)

	# Uncluttered recessed dark cockpit readout face
	var face: Rect2 = _inset_rect(rect, 4.0, 4.0, 4.0, 4.0)
	if face.size.x <= 8.0 or face.size.y <= 6.0:
		return
	var face_c: float = maxf(chamfer - 2.5, 2.5)
	_add_poly(item, _chamfer_rect_pts(face, face_c), fill_color)

	# Subtle recessed inner-top shadow for instrument-window depth
	if face.size.x > face_c * 2.0 + 4.0:
		var top_depth: PackedVector2Array = PackedVector2Array([
			Vector2(face.position.x + face_c, face.position.y),
			Vector2(face.end.x - face_c, face.position.y),
			Vector2(face.end.x, face.position.y + minf(face_c, 3.5)),
			Vector2(face.end.x, face.position.y + 3.5),
			Vector2(face.position.x, face.position.y + 3.5),
			Vector2(face.position.x, face.position.y + minf(face_c, 3.5)),
		])
		_add_poly(item, top_depth, Color(0.02, 0.03, 0.08, 0.50))

		# Clean subtle bottom accent strip (zero diagonal clutter or end-brackets)
		var bar_inset: float = face_c + 4.0
		if face.size.x > bar_inset * 2.0 + 8.0:
			_add_rect(
				item,
				Rect2(face.position.x + bar_inset, face.end.y - 2.5, face.size.x - bar_inset * 2.0, 2.0),
				Color(accent_color.r, accent_color.g, accent_color.b, 0.55)
			)


func _draw_tab_active(item: RID, rect: Rect2) -> void:
	var radius: float = minf(14.0, rect.size.y * 0.42)
	# Top-only rounded Milk-Bottle Cap seated flush on cockpit rail
	_add_poly(item, _top_rounded_rect_pts(rect, radius, 7), border_color)

	var inner: Rect2 = _inset_rect(rect, 3.0, 3.0, 3.0, 0.0)
	if inner.size.x <= 6.0 or inner.size.y <= 8.0:
		return
	var inner_r: float = maxf(radius - 2.0, 4.0)
	_add_poly(item, _top_rounded_rect_pts(inner, inner_r, 7), fill_color)

	# Glossy enamel top reflection strip
	if inner.size.x > inner_r * 2.0 + 12.0:
		var gloss: Rect2 = Rect2(inner.position.x + inner_r, inner.position.y + 2.5, inner.size.x - inner_r * 2.0, 4.5)
		_add_poly(item, _pill_rect_pts(gloss, 2.2, 4), Color(1.0, 1.0, 1.0, 0.55))

	# Crisp colored base lock bar seated on the rail (Dairy-Teal by default — not gold)
	var bar_h: float = 4.5
	_add_rect(item, Rect2(inner.position.x, inner.end.y - bar_h, inner.size.x, bar_h), accent_color)


func _draw_tab_inactive(item: RID, rect: Rect2) -> void:
	# Physically sits 4px lower behind the cockpit rail
	var tab_rect: Rect2 = Rect2(rect.position + Vector2(0.0, 4.0), Vector2(rect.size.x, maxf(rect.size.y - 4.0, 6.0)))
	var radius: float = minf(11.0, tab_rect.size.y * 0.36)
	_add_poly(item, _top_rounded_rect_pts(tab_rect, radius, 6), border_color)

	var inner: Rect2 = _inset_rect(tab_rect, 2.0, 2.0, 2.0, 0.0)
	if inner.size.x <= 6.0 or inner.size.y <= 6.0:
		return
	_add_poly(item, _top_rounded_rect_pts(inner, maxf(radius - 1.5, 3.0), 6), fill_color)

	# Recessed shadow along the bottom rail edge
	_add_rect(item, Rect2(inner.position.x, inner.end.y - 4.0, inner.size.x, 4.0), Color(0.02, 0.03, 0.08, 0.50))


func _draw_card_plate(item: RID, rect: Rect2) -> void:
	var chamfer: float = minf(12.0, minf(rect.size.x, rect.size.y) * 0.20)
	var shadow_rect: Rect2 = Rect2(rect.position + Vector2(0.0, 4.0), rect.size)
	_add_poly(item, _chamfer_rect_pts(shadow_rect, chamfer), Color(0.02, 0.03, 0.08, 0.36))
	_add_poly(item, _chamfer_rect_pts(rect, chamfer), border_color)

	var inner: Rect2 = _inset_rect(rect, 2.5, 2.5, 2.5, 4.5)
	if inner.size.x <= 6.0 or inner.size.y <= 6.0:
		return
	var inner_c: float = maxf(chamfer - 2.0, 3.0)
	_add_poly(item, _chamfer_rect_pts(inner, inner_c), fill_color)

	if inner.size.x > inner_c * 2.0 + 10.0:
		_add_rect(
			item,
			Rect2(inner.position.x + inner_c + 1.0, inner.position.y + 1.0, inner.size.x - (inner_c + 1.0) * 2.0, 1.5),
			Color(1.0, 0.98, 0.94, 0.14)
		)

	# 2 tiny fixed-size top-corner rivets (never stretched)
	if rect.size.x >= 130.0 and rect.size.y >= 64.0:
		var r_col: Color = border_color.lightened(0.28) if border_color != INK else RIVET_STEEL
		_draw_rivet(item, Vector2(rect.position.x + 12.0, rect.position.y + 12.0), 2.1, r_col, INK)
		_draw_rivet(item, Vector2(rect.end.x - 12.0, rect.position.y + 12.0), 2.1, r_col, INK)


func _draw_cow_spot_band(item: RID, body_rect: Rect2, inner_chamfer: float) -> void:
	var band_h: float = 24.0
	var strip_x0: float = body_rect.position.x + inner_chamfer + 10.0
	var strip_x1: float = body_rect.end.x - inner_chamfer - 10.0
	var strip_w: float = strip_x1 - strip_x0
	if strip_w < 56.0:
		return

	var band_rect: Rect2 = Rect2(strip_x0, body_rect.position.y + 3.0, strip_w, band_h)
	# Subtle cream-enamel top trim rail
	_add_poly(item, _pill_rect_pts(band_rect, 7.0, 5), Color(1.0, 0.97, 0.91, 0.085))
	_add_rect(item, Rect2(strip_x0 + 6.0, band_rect.end.y, strip_w - 12.0, 1.5), Color(0.18, 0.769, 0.714, 0.22))

	# Tile deterministic fixed-size cow-spot clusters horizontally (zero stretch at any width!)
	var step: float = 84.0
	var cursor_x: float = strip_x0 + 26.0
	var pattern_idx: int = 0
	var spot_dark: Color = Color(0.04, 0.05, 0.12, 0.44)
	var spot_cream: Color = Color(1.0, 0.97, 0.91, 0.12)
	while cursor_x + 24.0 <= strip_x1 - 8.0:
		var cy: float = band_rect.position.y + (9.5 if pattern_idx % 2 == 0 else 14.5)
		var main_rx: float = 12.0 if pattern_idx % 2 == 0 else 10.0
		var main_ry: float = 6.2 if pattern_idx % 2 == 0 else 5.5
		_add_poly(item, _cow_spot_pts(Vector2(cursor_x, cy), main_rx, main_ry, pattern_idx), spot_dark)
		# Companion smaller spot nearby
		var sub_x: float = cursor_x + 17.0
		var sub_y: float = band_rect.position.y + (16.5 if pattern_idx % 2 == 0 else 7.5)
		if sub_x + 7.0 <= strip_x1 - 8.0:
			_add_poly(item, _ellipse_pts(Vector2(sub_x, sub_y), 5.2, 3.6, 8), spot_dark)
		# Subtle cream-milk highlight patch in the gap
		var cream_x: float = cursor_x + 42.0
		if cream_x + 10.0 <= strip_x1 - 8.0:
			_add_poly(item, _ellipse_pts(Vector2(cream_x, band_rect.position.y + 12.0), 8.5, 4.5, 8), spot_cream)
		cursor_x += step
		pattern_idx += 1


func _draw_rivet(item: RID, center: Vector2, radius: float, metallic: Color, rim: Color) -> void:
	_add_poly(item, _ellipse_pts(center, radius + 1.0, radius + 1.0, 10), rim)
	_add_poly(item, _ellipse_pts(center, radius, radius, 10), metallic)
	_add_poly(
		item,
		_ellipse_pts(center + Vector2(-radius * 0.28, -radius * 0.28), maxf(radius * 0.38, 0.8), maxf(radius * 0.38, 0.8), 7),
		RIVET_GLINT
	)


static func _cow_spot_pts(center: Vector2, rx: float, ry: float, seed_idx: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	var count: int = 10
	var phase: float = float(seed_idx) * 1.15
	for i: int in range(count):
		var angle: float = TAU * (float(i) / float(count))
		var wobble: float = 1.0 + 0.16 * sin(angle * 2.0 + phase) + 0.08 * cos(angle * 3.0 - phase)
		pts.append(center + Vector2(cos(angle) * rx * wobble, sin(angle) * ry * wobble))
	return pts


static func _inset_rect(r: Rect2, left: float, top: float, right: float, bottom: float) -> Rect2:
	return Rect2(
		r.position.x + left,
		r.position.y + top,
		maxf(r.size.x - left - right, 0.0),
		maxf(r.size.y - top - bottom, 0.0)
	)


static func _chamfer_rect_pts(r: Rect2, c: float) -> PackedVector2Array:
	var cl: float = clampf(c, 0.0, minf(r.size.x, r.size.y) * 0.45)
	var x0: float = r.position.x
	var y0: float = r.position.y
	var x1: float = r.end.x
	var y1: float = r.end.y
	return PackedVector2Array([
		Vector2(x0 + cl, y0),
		Vector2(x1 - cl, y0),
		Vector2(x1, y0 + cl),
		Vector2(x1, y1 - cl),
		Vector2(x1 - cl, y1),
		Vector2(x0 + cl, y1),
		Vector2(x0, y1 - cl),
		Vector2(x0, y0 + cl),
	])


static func _pill_rect_pts(r: Rect2, radius: float, segs: int = 7) -> PackedVector2Array:
	var rad: float = clampf(radius, 0.0, minf(r.size.x, r.size.y) * 0.49)
	if rad <= 0.5:
		return PackedVector2Array([
			r.position,
			Vector2(r.end.x, r.position.y),
			r.end,
			Vector2(r.position.x, r.end.y),
		])
	var pts: PackedVector2Array = PackedVector2Array()
	var corners: Array[Vector2] = [
		Vector2(r.end.x - rad, r.position.y + rad),
		Vector2(r.end.x - rad, r.end.y - rad),
		Vector2(r.position.x + rad, r.end.y - rad),
		Vector2(r.position.x + rad, r.position.y + rad),
	]
	var start_angles: Array[float] = [-PI * 0.5, 0.0, PI * 0.5, PI]
	for corner_idx: int in range(4):
		var c: Vector2 = corners[corner_idx]
		var a0: float = start_angles[corner_idx]
		for step: int in range(segs + 1):
			var a: float = a0 + (PI * 0.5) * (float(step) / float(segs))
			pts.append(c + Vector2(cos(a) * rad, sin(a) * rad))
	return pts


static func _top_rounded_rect_pts(r: Rect2, radius: float, segs: int = 6) -> PackedVector2Array:
	var rad: float = clampf(radius, 0.0, minf(r.size.x * 0.48, r.size.y * 0.9))
	var pts: PackedVector2Array = PackedVector2Array()
	var tl: Vector2 = Vector2(r.position.x + rad, r.position.y + rad)
	var tr: Vector2 = Vector2(r.end.x - rad, r.position.y + rad)
	for step: int in range(segs + 1):
		var a: float = PI + (PI * 0.5) * (float(step) / float(segs))
		pts.append(tl + Vector2(cos(a) * rad, sin(a) * rad))
	for step: int in range(segs + 1):
		var a: float = -PI * 0.5 + (PI * 0.5) * (float(step) / float(segs))
		pts.append(tr + Vector2(cos(a) * rad, sin(a) * rad))
	pts.append(Vector2(r.end.x, r.end.y))
	pts.append(Vector2(r.position.x, r.end.y))
	return pts


static func _ellipse_pts(center: Vector2, rx: float, ry: float, segs: int = 10) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(segs):
		var a: float = TAU * (float(i) / float(segs))
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


static func _add_rect(item: RID, r: Rect2, col: Color) -> void:
	if r.size.x <= 0.1 or r.size.y <= 0.1 or col.a <= 0.001:
		return
	RenderingServer.canvas_item_add_rect(item, r, col)


static func _add_poly(item: RID, pts: PackedVector2Array, col: Color) -> void:
	if pts.size() < 3 or col.a <= 0.001:
		return
	RenderingServer.canvas_item_add_polygon(item, pts, PackedColorArray([col]))
