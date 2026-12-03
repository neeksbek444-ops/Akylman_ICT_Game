@tool
extends Node3D

# Builds the 1st-floor architectural design, doors, room signs/labels, stairs,
# foyer, and photo-matched props for Akylman Presidential Lyceum.

const FLOOR_Y := 0.25
const CEIL_Y := 4.14
const WAINSCOT_TOP := 1.46
const SKIRT_TOP := 0.37

var _mat_cache: Dictionary = {}
var _door_script: Script


func _ready() -> void:
	for child in get_children():
		child.queue_free()
	_door_script = load("res://scripts/door.gd")
	_build_materials()
	_build_ceilings_and_lights()
	_build_wall_finishes_and_murals()
	_build_windows_and_blinds()
	_build_doors_and_plaques()
	_build_staircases()
	_build_foyer()
	_build_corridor_props()
	_build_room_interiors_and_labels()


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return null


func _make_mat(key: String, color: Color, tex_path: String = "", roughness: float = 0.75, metallic: float = 0.0, triplanar: bool = false, uv_scale: Vector3 = Vector3.ONE, alpha: bool = false, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	if tex_path != "":
		var tex := _load_tex(tex_path)
		if tex:
			m.albedo_texture = tex
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
	m.uv1_scale = uv_scale
	if alpha:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	_mat_cache[key] = m
	return m


func _build_materials() -> void:
	_make_mat("white_wall", Color(0.96, 0.96, 0.95), "", 0.85)
	_make_mat("beige_wainscot", Color(0.90, 0.825, 0.70), "", 0.72)
	_make_mat("skirt_gray", Color(0.72, 0.74, 0.77), "", 0.45)
	_make_mat("marble_floor", Color(1, 1, 1), "res://assets/textures/marble_floor.png", 0.25, 0.0, true, Vector3(0.83, 0.83, 0.83))
	_make_mat("ceiling_grid", Color(1, 1, 1), "res://assets/textures/ceiling_grid.png", 0.85, 0.0, true, Vector3(0.83, 0.83, 0.83))
	_make_mat("led_light", Color(1, 1, 1), "", 0.2, 0.0, false, Vector3.ONE, false, Color(0.98, 0.99, 1.0), 2.4)
	_make_mat("wood_slats", Color(1, 1, 1), "res://assets/textures/wood_slats.png", 0.65, 0.0, true, Vector3(0.55, 0.55, 0.55))
	_make_mat("oak_wood", Color(1, 1, 1), "res://assets/textures/oak_wood.png", 0.55, 0.0, true, Vector3(0.7, 0.7, 0.7))
	_make_mat("white_stone", Color(1, 1, 1), "res://assets/textures/white_stone.png", 0.9, 0.0, true, Vector3(0.8, 0.8, 0.8))
	_make_mat("zebra_blinds", Color(1, 1, 1), "res://assets/textures/zebra_blinds.png", 0.8, 0.0, false, Vector3(1.5, 2.0, 1), true)
	_make_mat("kyrgyz_rug", Color(1, 1, 1), "res://assets/textures/kyrgyz_rug.png", 0.9)
	_make_mat("wall_mural", Color(1, 1, 1), "res://assets/textures/wall_mural.png", 0.82)
	_make_mat("door_swing", Color(1, 1, 1), "res://assets/textures/door_swing.png", 0.6, 0.0, false, Vector3.ONE, true)
	_make_mat("door_white", Color(0.97, 0.97, 0.97), "", 0.42)
	_make_mat("door_panel_inner", Color(0.92, 0.92, 0.93), "", 0.5)
	_make_mat("dark_frame", Color(0.16, 0.17, 0.19), "", 0.4, 0.4)
	_make_mat("silver_metal", Color(0.78, 0.80, 0.83), "", 0.22, 0.88)
	_make_mat("gold_metal", Color(0.86, 0.70, 0.26), "", 0.22, 0.9)
	_make_mat("glass_clear", Color(0.78, 0.88, 0.94, 0.28), "", 0.08, 0.1, false, Vector3.ONE, true)
	_make_mat("glass_frosted", Color(0.82, 0.86, 0.88, 0.72), "", 0.35, 0.0, false, Vector3.ONE, true)
	_make_mat("akylman_red", Color(0.74, 0.08, 0.12), "", 0.4)
	_make_mat("akylman_blue", Color(0.12, 0.28, 0.62), "", 0.45)
	_make_mat("fire_red", Color(0.78, 0.07, 0.09), "", 0.35, 0.2)
	_make_mat("stair_tread", Color(0.84, 0.78, 0.70), "", 0.45)
	_make_mat("plant_green", Color(0.16, 0.45, 0.20), "", 0.7)
	_make_mat("plant_dark", Color(0.10, 0.34, 0.14), "", 0.75)
	_make_mat("pot_white", Color(0.95, 0.95, 0.94), "", 0.4)
	_make_mat("sofa_cream", Color(0.86, 0.83, 0.78), "", 0.88)
	_make_mat("curtain_gray", Color(0.68, 0.70, 0.72), "", 0.85)
	_make_mat("board_blue", Color(0.14, 0.42, 0.68), "", 0.75)
	_make_mat("velvet_red", Color(0.62, 0.06, 0.10), "", 0.85)
	_make_mat("duct_white", Color(0.93, 0.94, 0.95), "", 0.45, 0.15)
	_make_mat("accent_yellow", Color(0.84, 0.65, 0.18), "", 0.65)
	_make_mat("accent_blue", Color(0.14, 0.43, 0.74), "", 0.65)
	_make_mat("accent_teal", Color(0.12, 0.54, 0.60), "", 0.65)
	_make_mat("accent_green", Color(0.48, 0.60, 0.22), "", 0.65)


func _add_box(parent: Node, node_name: String, pos: Vector3, size: Vector3, mat_key: String, rot_y: float = 0.0, with_collision: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = _mat_cache[mat_key]
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)
	if with_collision:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		sb.add_child(cs)
		mi.add_child(sb)
	return mi


func _add_cyl(parent: Node, node_name: String, pos: Vector3, radius: float, height: float, mat_key: String, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 12
	mi.mesh = cm
	mi.material_override = _mat_cache[mat_key]
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _add_label(parent: Node, txt: String, pos: Vector3, rot_y: float = 0.0, px_size: float = 0.005, font_size: int = 44, color: Color = Color(0.12, 0.14, 0.18), outline_size: int = 0, outline_col: Color = Color.WHITE, billboard: bool = false, width: float = 0.0) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.position = pos
	lbl.rotation.y = rot_y
	lbl.pixel_size = px_size
	lbl.font_size = font_size
	lbl.modulate = color
	lbl.outline_size = outline_size
	lbl.outline_modulate = outline_col
	if billboard:
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	if width > 0.0:
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.width = width
	parent.add_child(lbl)
	return lbl


# ==============================================================================
# 1. CEILINGS, LIGHTING & VENTILATION DUCTS
# ==============================================================================
func _build_ceilings_and_lights() -> void:
	var root := Node3D.new()
	root.name = "CeilingsAndLights"
	add_child(root)

	# Drop ceiling planes (y = 4.14) covering main spine, conference hall, labs wing, minus stair openings
	# Main spine north of stairs (z: 3.4..36.0)
	_add_box(root, "Ceil_Spine_North", Vector3(16.7, CEIL_Y, 19.7), Vector3(17.9, 0.04, 32.5), "ceiling_grid")
	# Main spine central foyer + exit passage (x: 15.1..25.6, z: -3.2..3.4) and (x: 7.8..15.1, z: 0.6..3.4)
	_add_box(root, "Ceil_Foyer_Center", Vector3(20.4, CEIL_Y, 0.1), Vector3(10.5, 0.04, 6.6), "ceiling_grid")
	_add_box(root, "Ceil_Exit_Pass", Vector3(11.4, CEIL_Y, 2.0), Vector3(7.2, 0.04, 2.8), "ceiling_grid")
	# Main spine south of central stairs down to right stairs (z: -16.9..-3.0)
	_add_box(root, "Ceil_Spine_MidSouth", Vector3(16.7, CEIL_Y, -9.95), Vector3(17.9, 0.04, 13.9), "ceiling_grid")
	# Around right stairs (x: 7.8..18.3, z: -23.1..-16.9) + botanical (x: 21.6..25.6, z: -23.1..-16.9)
	_add_box(root, "Ceil_RightHall", Vector3(13.0, CEIL_Y, -20.0), Vector3(10.5, 0.04, 6.2), "ceiling_grid")
	_add_box(root, "Ceil_Botanical", Vector3(23.6, CEIL_Y, -20.0), Vector3(4.0, 0.04, 6.2), "ceiling_grid")
	# Art studio (z: -37.2..-23.1)
	_add_box(root, "Ceil_ArtStudio", Vector3(16.7, CEIL_Y, -30.15), Vector3(17.9, 0.04, 14.1), "ceiling_grid")
	# Conference hall wing
	_add_box(root, "Ceil_ConfHall", Vector3(-8.0, CEIL_Y, 21.5), Vector3(31.2, 0.04, 15.8), "ceiling_grid")
	# Labs wing
	_add_box(root, "Ceil_LabsWing", Vector3(-8.4, CEIL_Y, -17.0), Vector3(32.0, 0.04, 15.8), "ceiling_grid")

	# Foyer structural ceiling beams (white soffits seen in IMG_7018, 7019, 7020)
	_add_box(root, "Beam_Foyer_1", Vector3(18.35, 3.88, 3.3), Vector3(0.42, 0.48, 13.1), "white_wall")
	_add_box(root, "Beam_Foyer_2", Vector3(21.7, 3.88, 3.3), Vector3(0.42, 0.48, 13.1), "white_wall")
	_add_box(root, "Beam_Foyer_Z1", Vector3(22.0, 3.88, -2.9), Vector3(7.2, 0.48, 0.36), "white_wall")
	_add_box(root, "Beam_Foyer_Z2", Vector3(22.0, 3.88, 9.6), Vector3(7.2, 0.48, 0.36), "white_wall")

	# Ventilation ducts along main corridor & labs corridor (IMG_6996, 7024, 7032)
	for z in [-14.0, -7.0, 10.5, 19.5, 29.0]:
		_add_box(root, "Duct_Main_%d" % int(z), Vector3(16.72, 3.92, z), Vector3(3.0, 0.28, 0.45), "duct_white")
	for x in [-19.5, -11.5, -3.5, 4.5]:
		_add_box(root, "Duct_Labs_%d" % int(x), Vector3(x, 3.92, -17.25), Vector3(0.42, 0.26, 2.3), "duct_white")

	# Square recessed LED ceiling lights + interior fill OmniLight3D
	var light_spots: Array[Vector3] = []
	# Main corridor lights
	for z in range(-22, 34, 4):
		light_spots.append(Vector3(16.72, CEIL_Y - 0.03, float(z)))
	# Foyer lights
	for lx in [20.0, 23.8]:
		for lz in [-1.0, 3.2, 7.2]:
			light_spots.append(Vector3(lx, CEIL_Y - 0.03, lz))
	# Labs corridor lights
	for x in range(-22, 14, 4):
		light_spots.append(Vector3(float(x), CEIL_Y - 0.03, -17.25))
	# Room ceiling lights
	var room_lights: Array[Vector3] = [
		Vector3(11.4, CEIL_Y - 0.03, 32.8), Vector3(22.0, CEIL_Y - 0.03, 32.8),
		Vector3(11.4, CEIL_Y - 0.03, 27.2), Vector3(11.4, CEIL_Y - 0.03, 21.0),
		Vector3(11.4, CEIL_Y - 0.03, 8.5), Vector3(22.0, CEIL_Y - 0.03, 18.0),
		Vector3(22.0, CEIL_Y - 0.03, 11.5), Vector3(22.0, CEIL_Y - 0.03, -5.2),
		Vector3(22.0, CEIL_Y - 0.03, -12.0), Vector3(11.4, CEIL_Y - 0.03, -7.8),
		Vector3(11.4, CEIL_Y - 0.03, -14.2), Vector3(11.4, CEIL_Y - 0.03, -20.8),
		Vector3(12.5, CEIL_Y - 0.03, -30.0), Vector3(20.5, CEIL_Y - 0.03, -30.0),
		Vector3(-19.0, CEIL_Y - 0.03, -12.5), Vector3(-11.0, CEIL_Y - 0.03, -12.5),
		Vector3(-3.0, CEIL_Y - 0.03, -12.5), Vector3(5.2, CEIL_Y - 0.03, -12.5),
		Vector3(-19.0, CEIL_Y - 0.03, -21.8), Vector3(-11.0, CEIL_Y - 0.03, -21.8),
		Vector3(-3.0, CEIL_Y - 0.03, -21.8), Vector3(5.6, CEIL_Y - 0.03, -21.8),
		Vector3(-2.0, CEIL_Y - 0.03, 21.5), Vector3(-14.0, CEIL_Y - 0.03, 21.5),
	]
	light_spots.append_array(room_lights)

	var idx := 0
	for p in light_spots:
		_add_box(root, "LED_%d" % idx, p, Vector3(0.62, 0.03, 0.62), "led_light")
		# Add an OmniLight3D every ~2nd fixture / inside every room to brighten interior cleanly
		if idx % 2 == 0 or idx >= 20:
			var l := OmniLight3D.new()
			l.name = "RoomLight_%d" % idx
			l.position = p - Vector3(0, 0.28, 0)
			l.light_color = Color(0.98, 0.98, 0.96)
			l.light_energy = 1.45
			l.omni_range = 10.5
			l.omni_attenuation = 1.15
			l.shadow_enabled = false
			root.add_child(l)
		idx += 1


# ==============================================================================
# 2. TWO-TONE WAINSCOT, GRAY BASEBOARD & KYRGYZ WALL MURALS
# ==============================================================================
func _add_wainscot_segment(parent: Node, p0: Vector3, p1: Vector3, normal_axis: String, normal_dir: float) -> void:
	# Places a thin flush baseboard + beige wainscot panel along a wall segment.
	var length := p0.distance_to(p1)
	if length < 0.15:
		return
	var mid := (p0 + p1) * 0.5
	var off := 0.115 * normal_dir
	var pos_skirt := mid + (Vector3(off, 0, 0) if normal_axis == "x" else Vector3(0, 0, off))
	var pos_wain := mid + (Vector3(off, 0, 0) if normal_axis == "x" else Vector3(0, 0, off))
	pos_skirt.y = (FLOOR_Y + SKIRT_TOP) * 0.5
	pos_wain.y = (SKIRT_TOP + WAINSCOT_TOP) * 0.5
	var sz_skirt := Vector3(0.02, SKIRT_TOP - FLOOR_Y, length) if normal_axis == "x" else Vector3(length, SKIRT_TOP - FLOOR_Y, 0.02)
	var sz_wain := Vector3(0.02, WAINSCOT_TOP - SKIRT_TOP, length) if normal_axis == "x" else Vector3(length, WAINSCOT_TOP - SKIRT_TOP, 0.02)
	_add_box(parent, "Skirt", pos_skirt, sz_skirt, "skirt_gray")
	_add_box(parent, "Wainscot", pos_wain, sz_wain, "beige_wainscot")


func _add_segmented_wall_trim(parent: Node, axis: String, fixed_coord: float, start_c: float, end_c: float, normal_dir: float, gaps: Array) -> void:
	# Gaps is an array of [center, width] openings to skip.
	var sorted_gaps := gaps.duplicate()
	sorted_gaps.sort_custom(func(a, b): return a[0] < b[0])
	var cursor := start_c
	for g in sorted_gaps:
		var g0: float = g[0] - g[1] * 0.5
		var g1: float = g[0] + g[1] * 0.5
		if g0 > cursor + 0.05:
			if axis == "z":
				_add_wainscot_segment(parent, Vector3(fixed_coord, 0, cursor), Vector3(fixed_coord, 0, g0), "x", normal_dir)
			else:
				_add_wainscot_segment(parent, Vector3(cursor, 0, fixed_coord), Vector3(g0, 0, fixed_coord), "z", normal_dir)
		cursor = max(cursor, g1)
	if end_c > cursor + 0.05:
		if axis == "z":
			_add_wainscot_segment(parent, Vector3(fixed_coord, 0, cursor), Vector3(fixed_coord, 0, end_c), "x", normal_dir)
		else:
			_add_wainscot_segment(parent, Vector3(cursor, 0, fixed_coord), Vector3(end_c, 0, fixed_coord), "z", normal_dir)


func _add_mural_panel(parent: Node, pos: Vector3, rot_y: float, width: float = 4.6) -> void:
	# Decorative beige mountain & diamond mural panel mounted slightly proud of white wall
	var mi := MeshInstance3D.new()
	mi.name = "WallMural"
	var qm := QuadMesh.new()
	qm.size = Vector2(width, 2.4)
	mi.mesh = qm
	mi.material_override = _mat_cache["wall_mural"]
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)


func _build_wall_finishes_and_murals() -> void:
	var root := Node3D.new()
	root.name = "WallFinishes"
	add_child(root)

	# Main corridor back wall (x = 15.10, facing +X into corridor)
	var gaps_x15_corr := [
		[-21.9, 1.2], [-19.7, 1.2], [-17.25, 2.5], [-14.2, 3.1], [-11.0, 1.2],
		[0.22, 6.2], [5.2, 1.2], [15.2, 2.0], [17.8, 1.2], [21.8, 1.2],
		[27.0, 1.2], [28.4, 1.2], [32.5, 2.0]
	]
	_add_segmented_wall_trim(root, "z", 15.10, -22.9, 35.85, 1.0, gaps_x15_corr)

	# Main corridor front wall (x = 18.34, facing -X into corridor)
	var gaps_x18_corr := [
		[-19.95, 6.0], [-14.8, 1.2], [-5.2, 3.6], [3.32, 12.8],
		[11.5, 1.2], [21.2, 1.2], [26.4, 6.4], [30.8, 1.2]
	]
	_add_segmented_wall_trim(root, "z", 18.34, -22.9, 35.85, -1.0, gaps_x18_corr)

	# Labs wing corridor walls (z = -16.0 facing -Z, z = -18.5 facing +Z)
	_add_segmented_wall_trim(root, "x", -16.0, -24.2, 15.0, -1.0, [
		[-15.5, 1.2], [-11.0, 1.2], [1.0, 1.2], [5.2, 3.2], [8.5, 1.0]
	])
	_add_segmented_wall_trim(root, "x", -18.5, -24.2, 15.0, 1.0, [
		[-15.5, 2.0], [-11.0, 3.6], [1.8, 1.2], [5.6, 1.2], [8.5, 1.0]
	])
	# Labs dead end wall (x = -24.3, facing +X)
	_add_wainscot_segment(root, Vector3(-24.38, 0, -18.4), Vector3(-24.38, 0, -16.1), "x", 1.0)

	# Art studio back wall (z = -23.07 facing +Z into hall)
	_add_segmented_wall_trim(root, "x", -23.07, 15.1, 25.6, 1.0, [[16.72, 2.1], [19.8, 3.0]])

	# Kyrgyz mountain & diamond murals along corridors (matching photos!)
	_add_mural_panel(root, Vector3(15.22, 1.46, -6.5), PI * 0.5, 5.2)
	_add_mural_panel(root, Vector3(15.22, 1.46, 10.2), PI * 0.5, 5.0)
	_add_mural_panel(root, Vector3(18.22, 1.46, -10.5), -PI * 0.5, 5.2)
	_add_mural_panel(root, Vector3(18.22, 1.46, 16.5), -PI * 0.5, 5.2)
	_add_mural_panel(root, Vector3(18.22, 1.46, -18.0), -PI * 0.5, 4.0)
	_add_mural_panel(root, Vector3(-6.2, 1.46, -16.12), PI, 5.0)
	_add_mural_panel(root, Vector3(-19.8, 1.46, -16.12), PI, 5.2)
	_add_mural_panel(root, Vector3(-6.2, 1.46, -18.38), 0.0, 5.0)
	_add_mural_panel(root, Vector3(-20.2, 1.46, -18.38), 0.0, 4.8)


# ==============================================================================
# 3. WINDOWS & ZEBRA BLINDS
# ==============================================================================
func _add_window(parent: Node, pos: Vector3, rot_y: float, width: float, height: float, bottom_y: float, with_blinds: bool = true, with_rail: bool = false) -> void:
	var w := Node3D.new()
	w.position = Vector3(pos.x, bottom_y + height * 0.5, pos.z)
	w.rotation.y = rot_y
	parent.add_child(w)

	# Outer dark/white aluminum frame bars
	var t := 0.08
	_add_box(w, "Top", Vector3(0, height * 0.5 - t * 0.5, 0), Vector3(width, t, 0.14), "dark_frame")
	_add_box(w, "Bot", Vector3(0, -height * 0.5 + t * 0.5, 0), Vector3(width, t, 0.14), "dark_frame")
	_add_box(w, "Left", Vector3(-width * 0.5 + t * 0.5, 0, 0), Vector3(t, height, 0.14), "dark_frame")
	_add_box(w, "Right", Vector3(width * 0.5 - t * 0.5, 0, 0), Vector3(t, height, 0.14), "dark_frame")
	if width > 2.2:
		_add_box(w, "Mullion", Vector3(0, 0, 0), Vector3(0.06, height, 0.12), "dark_frame")
	# Glass pane
	_add_box(w, "Glass", Vector3.ZERO, Vector3(width - t * 2, height - t * 2, 0.02), "glass_clear")
	if with_blinds:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(width - t * 2, height * 0.72)
		q.mesh = qm
		q.material_override = _mat_cache["zebra_blinds"]
		q.position = Vector3(0, height * 0.12, -0.09)
		w.add_child(q)
	if with_rail:
		for ry in [-height * 0.25, -height * 0.08]:
			_add_cyl(w, "Rail", Vector3(0, ry, -0.18), 0.018, width - 0.15, "silver_metal", Vector3(0, 0, PI * 0.5))


func _build_windows_and_blinds() -> void:
	var root := Node3D.new()
	root.name = "Windows"
	add_child(root)

	# Front facade (x = 25.81, facing -X inward -> rot_y = -PI/2)
	# Foyer flanking full-height windows
	_add_window(root, Vector3(25.81, 0, -1.2), -PI * 0.5, 3.6, 3.1, 0.45, false, false)
	_add_window(root, Vector3(25.81, 0, 7.4), -PI * 0.5, 3.6, 3.1, 0.45, false, false)
	# Parrot corner flanking window & Botanical corner flanking window
	_add_window(root, Vector3(25.81, 0, 25.8), -PI * 0.5, 1.8, 3.1, 0.45, false, true)
	_add_window(root, Vector3(25.81, 0, -20.5), -PI * 0.5, 2.2, 3.1, 0.45, false, true)
	# Front classroom windows
	for z in [32.8, 20.5, 16.5, -10.0, -14.2, -26.5, -30.5, -34.2]:
		_add_window(root, Vector3(25.81, 0, z), -PI * 0.5, 2.4, 2.4, 1.0, true, false)

	# Side walls: Wardrobe/Podsobka (z = 36.07) & Art Studio (z = -37.29)
	for x in [11.5, 21.5]:
		_add_window(root, Vector3(x, 0, 36.07), PI, 2.6, 2.4, 1.0, true, false)
	for x in [11.5, 16.7, 21.5]:
		_add_window(root, Vector3(x, 0, -37.29), 0.0, 2.6, 2.4, 1.0, true, false)

	# Labs wing exterior windows
	for x in [-20.0, -15.5, -11.0, -5.0, -0.5]:
		_add_window(root, Vector3(x, 0, -9.0), PI, 2.4, 2.4, 1.0, true, false)
		_add_window(root, Vector3(x, 0, -24.98), 0.0, 2.4, 2.4, 1.0, true, false)

	# Conference hall windows
	for x in [-19.0, -11.0, -3.0]:
		_add_window(root, Vector3(x, 0, 13.56), 0.0, 3.0, 2.4, 1.0, true, false)
		_add_window(root, Vector3(x, 0, 29.50), PI, 3.0, 2.4, 1.0, true, false)


# ==============================================================================
# 4. DOORS, GLASS PARTITIONS & AKYLMAN ROOM PLAQUES
# ==============================================================================
func _create_single_leaf(parent: Node3D, w: float, h: float, style: String, hinge_left: bool) -> Node3D:
	var pivot := Node3D.new()
	var hx := -w * 0.5 if hinge_left else w * 0.5
	pivot.position = Vector3(hx, 0, 0)
	parent.add_child(pivot)

	var cx := w * 0.5 if hinge_left else -w * 0.5
	var handle_x := w - 0.11 if hinge_left else -(w - 0.11)

	if style == "frameless_glass":
		_add_box(pivot, "GlassLeaf", Vector3(cx, h * 0.5, 0), Vector3(w - 0.02, h - 0.02, 0.025), "glass_clear", 0.0, true)
		_add_box(pivot, "PatchTop", Vector3(cx * 0.15, h - 0.06, 0), Vector3(0.14, 0.08, 0.05), "silver_metal")
		_add_box(pivot, "Handle", Vector3(handle_x, 1.0, 0), Vector3(0.14, 0.04, 0.10), "silver_metal")
		return pivot

	if style == "dark_entrance":
		var st := 0.08
		_add_box(pivot, "StileL", Vector3(cx - w * 0.5 + st * 0.5, h * 0.5, 0), Vector3(st, h, 0.055), "dark_frame", 0.0, true)
		_add_box(pivot, "StileR", Vector3(cx + w * 0.5 - st * 0.5, h * 0.5, 0), Vector3(st, h, 0.055), "dark_frame", 0.0, true)
		_add_box(pivot, "TopRail", Vector3(cx, h - st * 0.5, 0), Vector3(w, st, 0.055), "dark_frame")
		_add_box(pivot, "BotRail", Vector3(cx, st, 0), Vector3(w, st * 2.0, 0.055), "dark_frame")
		_add_box(pivot, "Glass", Vector3(cx, h * 0.52, 0), Vector3(w - st * 2, h - st * 3, 0.02), "glass_clear", 0.0, true)
		_add_box(pivot, "Handle", Vector3(handle_x, 1.0, 0), Vector3(0.04, 0.35, 0.12), "silver_metal")
		return pivot

	# Standard Akylman White Paneled Door (solid, glass_pane, or frosted)
	var stile := 0.12
	if style == "white_solid":
		_add_box(pivot, "Leaf", Vector3(cx, h * 0.5, 0), Vector3(w, h, 0.048), "door_white", 0.0, true)
		_add_box(pivot, "PanelTop", Vector3(cx, h * 0.62, 0), Vector3(w - 0.24, h * 0.45, 0.056), "door_panel_inner")
		_add_box(pivot, "PanelBot", Vector3(cx, h * 0.20, 0), Vector3(w - 0.24, h * 0.24, 0.056), "door_panel_inner")
	else:
		# Lower solid panel + upper glass (clear or frosted diamond)
		_add_box(pivot, "BotPanel", Vector3(cx, 0.42, 0), Vector3(w, 0.84, 0.048), "door_white", 0.0, true)
		_add_box(pivot, "TopRail", Vector3(cx, h - 0.09, 0), Vector3(w, 0.18, 0.048), "door_white", 0.0, true)
		_add_box(pivot, "StileA", Vector3(cx - w * 0.5 + stile * 0.5, h * 0.5, 0), Vector3(stile, h, 0.048), "door_white", 0.0, true)
		_add_box(pivot, "StileB", Vector3(cx + w * 0.5 - stile * 0.5, h * 0.5, 0), Vector3(stile, h, 0.048), "door_white", 0.0, true)
		var gmat := "glass_frosted" if style == "white_frosted" else "glass_clear"
		_add_box(pivot, "Glass", Vector3(cx, 1.48, 0), Vector3(w - stile * 2, h - 1.02, 0.02), gmat, 0.0, true)
	# White/silver lever handle
	_add_box(pivot, "HandlePlate", Vector3(handle_x, 0.98, 0), Vector3(0.05, 0.16, 0.07), "door_white")
	_add_box(pivot, "HandleLever", Vector3(handle_x + (-0.05 if hinge_left else 0.05), 1.02, 0), Vector3(0.12, 0.028, 0.11), "silver_metal")
	return pivot


func _add_door(parent: Node, pos: Vector3, rot_y: float, width: float, style: String, label_text: String, is_double: bool = false, open_sign: float = 1.0, add_swing_mat: bool = false, with_transom: bool = true) -> void:
	var d := Node3D.new()
	d.name = "Door_" + label_text.replace(" ", "_").replace("#", "")
	d.position = Vector3(pos.x, FLOOR_Y, pos.z)
	d.rotation.y = rot_y
	d.set_script(_door_script)
	d.set("door_label", label_text)
	parent.add_child(d)

	var door_h := 2.15
	var total_h := 2.95 if with_transom else 2.22
	var frame_mat := "dark_frame" if style == "dark_entrance" else "door_white"

	# Door frame & transom
	if style != "frameless_glass":
		_add_box(d, "FrameL", Vector3(-width * 0.5 - 0.03, total_h * 0.5, 0), Vector3(0.07, total_h, 0.24), frame_mat)
		_add_box(d, "FrameR", Vector3(width * 0.5 + 0.03, total_h * 0.5, 0), Vector3(0.07, total_h, 0.24), frame_mat)
		_add_box(d, "FrameTop", Vector3(0, total_h - 0.035, 0), Vector3(width + 0.12, 0.07, 0.24), frame_mat)
		if with_transom:
			_add_box(d, "TransomBar", Vector3(0, door_h + 0.035, 0), Vector3(width + 0.04, 0.07, 0.22), frame_mat)
			_add_box(d, "TransomGlass", Vector3(0, (door_h + total_h) * 0.5, 0), Vector3(width - 0.04, total_h - door_h - 0.12, 0.02), "glass_clear")

	var pivots: Array[Node3D] = []
	var signs: Array[float] = []
	if is_double:
		var lw := width * 0.5 - 0.01
		var p_l := _create_single_leaf(d, lw, door_h, style, true)
		p_l.position.x = -width * 0.5
		var p_r := _create_single_leaf(d, lw, door_h, style, false)
		p_r.position.x = width * 0.5
		pivots = [p_l, p_r]
		signs = [-open_sign, open_sign]
	else:
		var p := _create_single_leaf(d, width, door_h, style, true)
		pivots = [p]
		signs = [open_sign]

	d.call("setup_pivots", pivots, signs)

	if add_swing_mat:
		var q := MeshInstance3D.new()
		var qm := PlaneMesh.new()
		qm.size = Vector2(width * 1.6, width * 0.9)
		q.mesh = qm
		q.material_override = _mat_cache["door_swing"]
		q.position = Vector3(0, 0.008, width * 0.45 * open_sign)
		if open_sign < 0:
			q.rotation.y = PI
		d.add_child(q)


func _add_glass_wall_bay(parent: Node, pos: Vector3, rot_y: float, total_w: float, door_w: float, label_text: String) -> void:
	# Frameless glass partition wall with an interactive frameless glass door in the middle
	var g := Node3D.new()
	g.position = Vector3(pos.x, FLOOR_Y, pos.z)
	g.rotation.y = rot_y
	parent.add_child(g)

	var h := 3.15
	var side_w := (total_w - door_w) * 0.5
	if side_w > 0.15:
		_add_box(g, "GlassL", Vector3(-total_w * 0.5 + side_w * 0.5, h * 0.5, 0), Vector3(side_w, h, 0.025), "glass_clear", 0.0, true)
		_add_box(g, "GlassR", Vector3(total_w * 0.5 - side_w * 0.5, h * 0.5, 0), Vector3(side_w, h, 0.025), "glass_clear", 0.0, true)
	# Top glass transom over door
	_add_box(g, "GlassTop", Vector3(0, (2.15 + h) * 0.5, 0), Vector3(door_w, h - 2.15, 0.025), "glass_clear")
	_add_box(g, "TopChannel", Vector3(0, h, 0), Vector3(total_w, 0.05, 0.06), "silver_metal")
	_add_door(g, Vector3(0, -FLOOR_Y, 0), 0.0, door_w, "frameless_glass", label_text, false, 1.0, false, false)


func _add_room_plaque(parent: Node, pos: Vector3, rot_y: float, num_txt: String, title_txt: String, color_type: String = "red") -> void:
	# Authentic Akylman rounded-arrow wall plaque (red/white on 1st floor)
	var p := Node3D.new()
	p.position = pos
	p.rotation.y = rot_y
	parent.add_child(p)

	var bg_key := "akylman_red" if color_type == "red" else "akylman_blue"
	_add_box(p, "Back", Vector3(0, 0, 0.01), Vector3(0.74, 0.22, 0.018), bg_key)
	_add_box(p, "NumBadge", Vector3(-0.24, 0.01, 0.024), Vector3(0.18, 0.19, 0.018), bg_key)
	_add_box(p, "WhiteFace", Vector3(0.12, 0, 0.022), Vector3(0.46, 0.17, 0.014), "door_white")
	if num_txt != "":
		_add_label(p, num_txt, Vector3(-0.24, 0.01, 0.036), 0.0, 0.0022, 34, Color.WHITE)
	_add_label(p, title_txt, Vector3(0.12, 0, 0.032), 0.0, 0.0017, 26, Color(0.12, 0.12, 0.14), 0, Color.WHITE, false, 240.0)


func _add_wc_plaque(parent: Node, pos: Vector3, rot_y: float, symbol: String, caption: String, is_female: bool) -> void:
	var p := Node3D.new()
	p.position = pos
	p.rotation.y = rot_y
	parent.add_child(p)
	_add_box(p, "RedBack", Vector3(0, 0, 0.01), Vector3(0.22, 0.34, 0.016), "akylman_red")
	_add_box(p, "WhiteFace", Vector3(0, 0, 0.022), Vector3(0.17, 0.28, 0.012), "door_white")
	var col := Color(0.75, 0.10, 0.15) if is_female else Color(0.10, 0.32, 0.65)
	_add_label(p, symbol, Vector3(0, 0.05, 0.032), 0.0, 0.0026, 44, col)
	_add_label(p, caption, Vector3(0, -0.09, 0.032), 0.0, 0.0016, 26, Color(0.1, 0.1, 0.1))


func _build_doors_and_plaques() -> void:
	var root := Node3D.new()
	root.name = "DoorsAndPlaques"
	add_child(root)

	# --- EXTERIOR ENTRANCE / EXIT DOORS ---
	# Main Foyer Double Entrance (x = 25.81, z = 3.2)
	_add_door(root, Vector3(25.81, 0, 3.2), -PI * 0.5, 2.2, "dark_entrance", "Главный вход (Main Entrance)", true, 1.0, false, true)
	# Central Stairs Rear Exit (x = 7.66, z = 2.0)
	_add_door(root, Vector3(7.66, 0, 2.0), PI * 0.5, 1.5, "dark_entrance", "Запасной выход", false, 1.0, false, true)
	# Right Botanical Corner Exit (x = 25.81, z = -18.31)
	_add_door(root, Vector3(25.81, 0, -18.31), -PI * 0.5, 1.35, "dark_entrance", "Выход (Ботанический угол)", false, 1.0, false, true)
	# Left Parrot Corner Exit (x = 25.81, z = 28.0)
	_add_door(root, Vector3(25.81, 0, 28.0), -PI * 0.5, 1.35, "dark_entrance", "Выход (Попугаи)", false, 1.0, false, true)

	# --- MAIN CORRIDOR BACK SIDE (x = 15.10, facing +X into corridor -> rot_y = PI/2) ---
	# 100 ICT Laboratory #2 (z = 5.2)
	_add_door(root, Vector3(15.10, 0, 5.2), PI * 0.5, 1.05, "white_glass", "100 ICT Laboratory #2", false, 1.0, true)
	_add_room_plaque(root, Vector3(15.22, 2.15, 6.25), PI * 0.5, "100", "ICT\nLABORATORY #2")

	# 103 Conference Hall Vestibule Double Doors (z = 15.2)
	_add_door(root, Vector3(15.10, 0, 15.2), PI * 0.5, 1.85, "white_double_solid", "103 Conference Hall", true, 1.0, false)
	_add_room_plaque(root, Vector3(15.22, 2.15, 16.55), PI * 0.5, "103", "ЖЫЙЫНДАР ЗАЛЫ\nCONFERENCE HALL")
	# Inner passage into Conference Hall (x = 7.66, z = 15.2)
	_add_door(root, Vector3(7.66, 0, 15.2), PI * 0.5, 1.85, "white_double_solid", "Зал Conference Hall", true, -1.0, false)

	# WC Teachers/Guests next to Conference Hall (z = 17.8)
	_add_door(root, Vector3(15.10, 0, 17.8), PI * 0.5, 0.95, "white_solid", "WC (Мугалимдер үчүн)", false, 1.0, false, false)
	_add_wc_plaque(root, Vector3(15.22, 2.12, 18.55), PI * 0.5, "M", "WC", false)
	_add_label(root, "МУГАЛИМДЕР ЖАНА\nКОНОКТОР ҮЧҮН!", Vector3(15.22, 1.62, 17.8), PI * 0.5, 0.0016, 22, Color(0.18, 0.22, 0.35), 2, Color.WHITE)

	# Склад Studio (z = 21.8)
	_add_door(root, Vector3(15.10, 0, 21.8), PI * 0.5, 1.05, "white_solid", "Склад Studio", false, 1.0)
	_add_room_plaque(root, Vector3(15.22, 2.15, 22.85), PI * 0.5, "102", "СКЛАД\nSTUDIO")

	# Locker Room (z = 27.0 & 28.4)
	_add_door(root, Vector3(15.10, 0, 27.0), PI * 0.5, 1.0, "white_solid", "Locker Room (Ж)", false, 1.0)
	_add_wc_plaque(root, Vector3(15.22, 2.12, 26.2), PI * 0.5, "Ж", "LOCKER\nROOM", true)
	_add_door(root, Vector3(15.10, 0, 28.4), PI * 0.5, 1.0, "white_solid", "Locker Room (М)", false, 1.0)
	_add_wc_plaque(root, Vector3(15.22, 2.12, 29.1), PI * 0.5, "М", "LOCKER\nROOM", false)

	# Wardrobe (z = 32.5)
	_add_door(root, Vector3(15.10, 0, 32.5), PI * 0.5, 1.75, "white_frosted", "Wardrobe (Гардероб)", true, 1.0)
	_add_room_plaque(root, Vector3(15.22, 2.15, 31.1), PI * 0.5, "", "WARDROBE\nГАРДЕРОБ")

	# 112 Robotics Laboratory (z = -11.0)
	_add_door(root, Vector3(15.10, 0, -11.0), PI * 0.5, 1.05, "white_glass", "112 Robotics Laboratory", false, 1.0, true)
	_add_room_plaque(root, Vector3(15.22, 2.15, -9.95), PI * 0.5, "112", "ROBOTICS\nLABORATORY")

	# Self Study Place 1 (z = -14.2) -> open glass bay
	_add_glass_wall_bay(root, Vector3(15.10, 0, -14.2), PI * 0.5, 3.0, 1.05, "Self Study Place")
	_add_room_plaque(root, Vector3(15.22, 2.15, -12.8), PI * 0.5, "", "SELF STUDY\nPLACE")

	# Right Wing WC Male & Female (z = -19.7 & -21.9)
	_add_door(root, Vector3(15.10, 0, -19.7), PI * 0.5, 0.95, "white_solid", "WC (Мужской)", false, 1.0, false, false)
	_add_wc_plaque(root, Vector3(15.22, 2.12, -18.95), PI * 0.5, "М", "WC", false)
	_add_door(root, Vector3(15.10, 0, -21.9), PI * 0.5, 0.95, "white_solid", "WC (Женский)", false, 1.0, false, false)
	_add_wc_plaque(root, Vector3(15.22, 2.12, -22.65), PI * 0.5, "Ж", "WC", true)
	_add_label(root, "МУГАЛИМДЕР ЖАНА\nКОНОКТОР ҮЧҮН!", Vector3(15.22, 1.62, -21.9), PI * 0.5, 0.0016, 22, Color(0.18, 0.22, 0.35), 2, Color.WHITE)

	# --- MAIN CORRIDOR FRONT SIDE (x = 18.34, facing -X into corridor -> rot_y = -PI/2) ---
	# Мурас Мини Лаб (z = -5.2) -> frameless glass wall & door (IMG_6998)
	_add_glass_wall_bay(root, Vector3(18.34, 0, -5.2), -PI * 0.5, 3.5, 1.05, "Мурас Мини Лаб")
	_add_room_plaque(root, Vector3(18.22, 2.15, -3.5), -PI * 0.5, "105a", "МУРАС\nМИНИ ЛАБ")

	# 105 Muras (z = -14.8)
	_add_door(root, Vector3(18.34, 0, -14.8), -PI * 0.5, 1.05, "white_glass", "105 Muras", false, 1.0, true)
	_add_room_plaque(root, Vector3(18.22, 2.15, -15.85), -PI * 0.5, "105", "MURAS")

	# ICT Mini Lab (z = 11.5)
	_add_door(root, Vector3(18.34, 0, 11.5), -PI * 0.5, 1.05, "white_glass", "ICT Mini Lab", false, 1.0)
	_add_room_plaque(root, Vector3(18.22, 2.15, 10.45), -PI * 0.5, "101a", "ICT\nMINI LAB")

	# ICT Laboratory #1 (z = 21.2)
	_add_door(root, Vector3(18.34, 0, 21.2), -PI * 0.5, 1.05, "white_glass", "ICT Laboratory #1", false, 1.0, true)
	_add_room_plaque(root, Vector3(18.22, 2.15, 22.25), -PI * 0.5, "101", "ICT\nLABORATORY #1")

	# Lab Подсобка (z = 30.8)
	_add_door(root, Vector3(18.34, 0, 30.8), -PI * 0.5, 1.05, "white_solid", "Lab Подсобка", false, 1.0)
	_add_room_plaque(root, Vector3(18.22, 2.15, 31.85), -PI * 0.5, "", "LAB\nПОДСОБКА")

	# --- 106 ART STUDIO (z = -23.07, x = 16.72, facing +Z -> rot_y = 0) ---
	_add_door(root, Vector3(16.72, 0, -23.07), 0.0, 1.85, "white_double_glass", "106 Art Studio", true, -1.0, false)
	_add_room_plaque(root, Vector3(18.15, 2.15, -22.95), 0.0, "106", "ART STUDIO")

	# --- LABS WING CORRIDOR (z = -16.0 facing -Z -> rot_y = PI; z = -18.5 facing +Z -> rot_y = 0) ---
	# Left side (z = -16.0):
	_add_glass_wall_bay(root, Vector3(5.2, 0, -16.0), PI, 3.1, 1.05, "Self Study Place (Labs)")
	_add_room_plaque(root, Vector3(7.0, 2.15, -16.12), PI, "", "SELF STUDY\nPLACE")

	_add_door(root, Vector3(1.0, 0, -16.0), PI, 1.05, "white_glass", "109 Wet Laboratory", false, 1.0)
	_add_room_plaque(root, Vector3(2.05, 2.15, -16.12), PI, "109", "WET\nLABORATORY")

	_add_door(root, Vector3(-11.0, 0, -16.0), PI, 1.05, "white_solid", "110 Laboratory", false, 1.0)
	_add_room_plaque(root, Vector3(-9.95, 2.15, -16.12), PI, "110", "LABORATORY")

	_add_door(root, Vector3(-15.5, 0, -16.0), PI, 1.05, "white_glass", "111 Chemistry Laboratory", false, 1.0)
	_add_room_plaque(root, Vector3(-14.45, 2.15, -16.12), PI, "111", "CHEMISTRY\nLABORATORY")

	# Right side (z = -18.5):
	_add_door(root, Vector3(5.6, 0, -18.5), 0.0, 1.05, "white_solid", "104 Accountant", false, 1.0)
	_add_room_plaque(root, Vector3(4.55, 2.15, -18.38), 0.0, "104", "ACCOUNTANT\nЭСЕПЧИ")

	_add_door(root, Vector3(1.8, 0, -18.5), 0.0, 1.05, "white_glass", "108 Physics Laboratory", false, 1.0)
	_add_room_plaque(root, Vector3(0.75, 2.15, -18.38), 0.0, "108", "PHYSICS\nLABORATORY")

	# Self study place with telescopes (frameless glass bay, x = -11.0)
	_add_glass_wall_bay(root, Vector3(-11.0, 0, -18.5), 0.0, 3.6, 1.05, "Self Study Place")
	_add_room_plaque(root, Vector3(-8.8, 2.15, -18.38), 0.0, "", "SELF STUDY\nPLACE")

	# 112 Biology Laboratory (double glass doors, x = -15.5)
	_add_door(root, Vector3(-15.5, 0, -18.5), 0.0, 1.75, "white_double_glass", "112 Biology Laboratory", true, 1.0)
	_add_room_plaque(root, Vector3(-16.85, 2.15, -18.38), 0.0, "112", "BIOLOGY\nLABORATORY")


# ==============================================================================
# 5. THREE STAIRCASES (CENTRAL WITH RED QUOTE RISERS, LEFT & RIGHT)
# ==============================================================================
func _build_stair_flight(parent: Node, start_pos: Vector3, dir: Vector3, width: float, steps: int, total_rise: float, total_run: float, with_red_quotes: bool) -> void:
	var quotes := [
		"THE JOURNEY OF A THOUSAND MILES BEGINS WITH A SINGLE STEP.",
		"Миң чакырымдык жол биринчи кадамдан башталат.",
		"MISTAKES ARE PROOF THAT YOU ARE TRYING.",
		"Кеткен ката — сен аракет кылып жатканыңдын белгиси.",
		"THE MORE YOU LEARN, THE MORE PLACES YOU'LL GO.",
		"Канчалык көп үйрөнсөң, ошончолук алыска барасың.",
		"DREAM BIG. WORK HARD. STAY HUMBLE.",
		"Чоң максат кой, талыкпай эмгектен, жөнөкөй бол.",
		"YOUR FOCUS DETERMINES YOUR DIRECTION.",
		"Көңүл бурууң багытыңды аныктайт.",
		"WHAT WE DO IN THE PRESENT SHAPES OUR FUTURE.",
		"Бүгүнкү аракетиң эртеңкиңди курат."
	]
	var step_h := total_rise / float(steps)
	var step_d := total_run / float(steps)
	var side := Vector3(-dir.z, 0, dir.x).normalized()

	for i in steps:
		var t := float(i) + 0.5
		var y := start_pos.y + (float(i) + 0.5) * step_h
		var horiz := start_pos + dir * (t * step_d)
		horiz.y = y
		var sz := Vector3(abs(dir.x) * step_d + abs(side.x) * width, step_h, abs(dir.z) * step_d + abs(side.z) * width)
		_add_box(parent, "Step_%d" % i, horiz, sz, "stair_tread", 0.0, true)

		if with_red_quotes:
			# Red riser facing -dir
			var riser_pos := start_pos + dir * (float(i) * step_d) + Vector3(0, start_pos.y + (float(i) + 0.5) * step_h - start_pos.y, 0)
			riser_pos.y = start_pos.y + (float(i) + 0.5) * step_h
			var riser_off := -dir * 0.015
			var r_sz := Vector3(abs(side.x) * (width - 0.04) + 0.01, step_h * 0.85, abs(side.z) * (width - 0.04) + 0.01)
			_add_box(parent, "RedRiser_%d" % i, riser_pos + riser_off, r_sz, "akylman_red")
			var rot_y := atan2(-dir.x, -dir.z)
			_add_label(parent, quotes[i % quotes.size()], riser_pos + riser_off * 1.8, rot_y, 0.0018, 22, Color.WHITE)

	# Stainless steel handrails on both sides
	var s_signs: Array[float] = [-1.0, 1.0]
	var k_steps: Array[float] = [0.0, 0.33, 0.66, 1.0]
	for s_sign in s_signs:
		var p0: Vector3 = start_pos + side * (s_sign * (width * 0.5 - 0.06)) + Vector3(0, 0.92, 0)
		var p1: Vector3 = start_pos + dir * total_run + side * (s_sign * (width * 0.5 - 0.06)) + Vector3(0, total_rise + 0.92, 0)
		for k in k_steps:
			var post_base: Vector3 = start_pos + dir * (total_run * k) + side * (s_sign * (width * 0.5 - 0.06)) + Vector3(0, total_rise * k, 0)
			_add_cyl(parent, "Post", post_base + Vector3(0, 0.46, 0), 0.02, 0.92, "silver_metal")
		var rail_vec: Vector3 = p1 - p0
		var rail_len: float = rail_vec.length()
		var rail_mid: Vector3 = (p0 + p1) * 0.5
		var rail := _add_cyl(parent, "Handrail", rail_mid, 0.024, rail_len, "silver_metal")
		rail.look_at_from_position(rail_mid, p1, Vector3.UP)
		rail.rotate_object_local(Vector3.RIGHT, PI * 0.5)


func _build_staircases() -> void:
	var root := Node3D.new()
	root.name = "Staircases"
	add_child(root)

	# 1. Central Staircase (x: 14.5 -> 9.0, z: -1.2, straight flight with red quote risers!)
	_build_stair_flight(root, Vector3(14.5, FLOOR_Y, -1.2), Vector3(-1, 0, 0), 2.5, 16, 4.31, 5.5, true)
	# Divider wall separating central stairs from rear exit corridor (IMG_7014)
	_add_box(root, "CentralStairDivider", Vector3(12.2, 2.25, 0.45), Vector3(5.6, 4.0, 0.2), "white_wall", 0.0, true)
	# Gray tall curtain above rear exit (IMG_7017)
	_add_box(root, "RearExitCurtain", Vector3(7.9, 5.2, 2.0), Vector3(0.08, 3.0, 2.6), "curtain_gray")

	# 2. Left Staircase (z: 23.4..26.5, keeping z: 26.7..29.4 clear for Parrot Corner!)
	_build_stair_flight(root, Vector3(19.2, FLOOR_Y, 24.1), Vector3(1, 0, 0), 1.45, 9, 2.15, 3.2, false)
	_add_box(root, "LeftStairLanding", Vector3(23.7, FLOOR_Y + 2.15, 24.9), Vector3(2.6, 0.18, 3.1), "stair_tread", 0.0, true)
	_build_stair_flight(root, Vector3(22.4, FLOOR_Y + 2.15, 25.7), Vector3(-1, 0, 0), 1.45, 9, 2.16, 3.2, false)

	# 3. Right Staircase (z: -22.9..-19.7, keeping z: -19.5..-17.0 clear for Botanical Corner & Exit!)
	_build_stair_flight(root, Vector3(19.0, FLOOR_Y, -20.4), Vector3(1, 0, 0), 1.35, 8, 2.15, 2.5, false)
	_add_box(root, "RightStairLanding", Vector3(22.35, FLOOR_Y + 2.15, -21.2), Vector3(1.7, 0.18, 3.0), "stair_tread", 0.0, true)
	_build_stair_flight(root, Vector3(21.5, FLOOR_Y + 2.15, -22.0), Vector3(-1, 0, 0), 1.35, 8, 2.16, 2.5, false)


# ==============================================================================
# 6. FOYER (RECEPTION, PILLARS, SCHOOL MODEL, MISSION WALL, PLANTS, FLAGS)
# ==============================================================================
func _add_potted_plant(parent: Node, pos: Vector3, tall: bool = true) -> void:
	var p := Node3D.new()
	p.position = pos
	parent.add_child(p)
	var pot_h := 0.58 if tall else 0.36
	var pot_r := 0.22 if tall else 0.17
	_add_box(p, "Planter", Vector3(0, pot_h * 0.5, 0), Vector3(pot_r * 2, pot_h, pot_r * 2), "pot_white", 0.0, true)
	var h := 1.45 if tall else 0.85
	_add_cyl(p, "Trunk", Vector3(0, pot_h + h * 0.35, 0), 0.04, h * 0.7, "oak_wood")
	for i in 5:
		var ang := float(i) * TAU / 5.0
		var leaf_pos := Vector3(cos(ang) * 0.22, pot_h + h * (0.55 + (i % 2) * 0.18), sin(ang) * 0.22)
		_add_box(p, "Leaf_%d" % i, leaf_pos, Vector3(0.42, 0.06, 0.22), "plant_green" if i % 2 == 0 else "plant_dark", ang)


func _build_foyer() -> void:
	var root := Node3D.new()
	root.name = "FoyerDesign"
	add_child(root)

	# --- RIGHT SIDE OF FOYER (z = -3.09 wall, facing +Z into Foyer): RECEPTION ---
	# White decorative stone column (IMG_7018)
	_add_box(root, "StoneWallAccent", Vector3(19.3, 2.15, -3.02), Vector3(1.75, 3.8, 0.14), "white_stone")
	# Wood-slat accent wall behind reception (IMG_7018)
	_add_box(root, "WoodSlatWall", Vector3(22.1, 2.15, -3.02), Vector3(3.8, 3.8, 0.12), "wood_slats")
	# Gold 'A' emblem + Blue "АКЫЛМАН ПРЕЗИДЕНТТИК ЛИЦЕЙИ" sign
	_add_box(root, "LogoA", Vector3(20.95, 2.55, -2.93), Vector3(0.45, 0.62, 0.06), "gold_metal")
	_add_label(root, "АКЫЛМАН", Vector3(22.5, 2.68, -2.91), 0.0, 0.006, 56, Color(0.08, 0.25, 0.62), 2, Color(0.04, 0.12, 0.35))
	_add_label(root, "ПРЕЗИДЕНТТИК ЛИЦЕЙИ", Vector3(22.5, 2.34, -2.91), 0.0, 0.0045, 32, Color(0.10, 0.28, 0.65))

	# Reception Desk (oak + red vertical accent stripe, IMG_7018, 7019)
	_add_box(root, "ReceptionFront", Vector3(22.2, FLOOR_Y + 0.58, -0.95), Vector3(2.8, 1.16, 0.65), "oak_wood", 0.0, true)
	_add_box(root, "ReceptionSide", Vector3(20.95, FLOOR_Y + 0.58, -1.85), Vector3(0.65, 1.16, 1.8), "oak_wood", 0.0, true)
	_add_box(root, "ReceptionRedTrim", Vector3(20.78, FLOOR_Y + 0.62, -0.71), Vector3(0.28, 1.24, 0.22), "akylman_red")
	_add_label(root, "RECEPTION / КАБЫЛДАМА", Vector3(22.2, 3.45, -1.1), 0.0, 0.0045, 34, Color(0.12, 0.16, 0.22), 4, Color.WHITE, true)

	# Lounge corner by front window (IMG_7018, 7019)
	_add_box(root, "FoyerSofa", Vector3(24.7, FLOOR_Y + 0.42, -0.4), Vector3(0.9, 0.84, 2.0), "sofa_cream", 0.0, true)
	_add_box(root, "FoyerCoffeeTable", Vector3(23.5, FLOOR_Y + 0.24, -0.4), Vector3(0.7, 0.48, 0.9), "door_white", 0.0, true)

	# --- LEFT SIDE OF FOYER (z = +9.79 wall, facing -Z into Foyer): 7 БААЛУУЛУК + PILLARS + MODEL ---
	# Two structural square pillars with decorative Kyrgyz plates (IMG_7019, 7020, 7021)
	for i in 2:
		var pz := 6.4 if i == 0 else 8.8
		var p_pos := Vector3(22.0, 2.2, pz)
		_add_box(root, "FoyerPillar_%d" % i, p_pos, Vector3(0.55, 3.9, 0.55), "white_wall", 0.0, true)
		_add_box(root, "FoyerPillarSkirt_%d" % i, Vector3(22.0, (FLOOR_Y + SKIRT_TOP) * 0.5, pz), Vector3(0.58, SKIRT_TOP - FLOOR_Y, 0.58), "skirt_gray")
		for dy in [1.95, 2.35]:
			_add_cyl(root, "PlateA", Vector3(22.29, dy, pz - 0.1), 0.14, 0.03, "akylman_red" if dy > 2.1 else "akylman_blue", Vector3(0, 0, PI * 0.5))
			_add_cyl(root, "PlateB", Vector3(21.71, dy + 0.1, pz + 0.08), 0.12, 0.03, "gold_metal", Vector3(0, 0, PI * 0.5))

	# Glass display table with 3D campus scale model (IMG_7021, 7022)
	_add_box(root, "ModelBase", Vector3(22.8, FLOOR_Y + 0.72, 7.6), Vector3(1.5, 0.10, 2.2), "oak_wood", 0.0, true)
	_add_box(root, "ModelGlass", Vector3(22.8, FLOOR_Y + 1.12, 7.6), Vector3(1.46, 0.70, 2.16), "glass_clear")
	_add_box(root, "ModelLawn", Vector3(22.8, FLOOR_Y + 0.79, 7.6), Vector3(1.36, 0.04, 2.02), "plant_green")
	_add_box(root, "ModelMiniSchool", Vector3(22.8, FLOOR_Y + 0.90, 7.6), Vector3(0.65, 0.18, 1.35), "door_white")
	_add_box(root, "ModelMiniWing", Vector3(22.45, FLOOR_Y + 0.89, 7.1), Vector3(0.45, 0.16, 0.35), "door_white")
	_add_box(root, "ModelMiniWing2", Vector3(22.45, FLOOR_Y + 0.89, 8.1), Vector3(0.45, 0.16, 0.35), "door_white")

	# 7 Баалуулук / Mission & Values Wall on z = +9.79 (IMG_7022)
	_add_box(root, "MissionPanel", Vector3(21.6, 2.15, 9.72), Vector3(5.6, 3.6, 0.04), "white_wall")
	_add_label(root, "БИЗДИН МИССИЯ: КООМГО ПАЙДАЛУУ ИНСАНДЫ ӨСТҮРҮҮ\nOUR MISSION: TO NURTURE INDIVIDUALS WHO CONTRIBUTE TO SOCIETY", Vector3(21.8, 3.35, 9.68), PI, 0.0038, 30, Color(0.15, 0.18, 0.24))
	_add_label(root, "7 БААЛУУЛУК • БААЛУУЛУКТАРЫБЫЗ\nOUR VALUES", Vector3(21.8, 2.35, 9.68), PI, 0.0046, 38, Color(0.18, 0.16, 0.14))
	_add_label(root, "ЖАРАТМАНДЫК • CREATIVITY       ТУРУКТУУЛУК • PERSEVERANCE\nКҮН САЙЫН ӨНҮГҮҮ • CONTINUOUS LEARNING       ДҮЙНӨГӨ АЧЫКТЫК", Vector3(21.8, 1.75, 9.68), PI, 0.0034, 26, Color(0.24, 0.50, 0.62))

	# Two standing flags in Foyer (Akylman Blue + Kyrgyzstan Red, IMG_7021, 7022)
	for f_idx in 2:
		var fx := 19.3 + f_idx * 0.65
		_add_cyl(root, "FlagPole_%d" % f_idx, Vector3(fx, FLOOR_Y + 1.35, 9.20), 0.02, 2.7, "oak_wood")
		_add_cyl(root, "FlagBase_%d" % f_idx, Vector3(fx, FLOOR_Y + 0.03, 9.20), 0.18, 0.06, "oak_wood")
		_add_box(root, "FlagCloth_%d" % f_idx, Vector3(fx + 0.16, FLOOR_Y + 2.05, 9.15), Vector3(0.45, 1.15, 0.08), "akylman_blue" if f_idx == 0 else "akylman_red", 0.25)

	# Clean Foyer plants tucked beside the walls (not in corridors)
	for ppos in [
		Vector3(19.0, FLOOR_Y, -2.5), Vector3(24.8, FLOOR_Y, -2.5),
		Vector3(24.8, FLOOR_Y, 9.1), Vector3(20.6, FLOOR_Y, 9.1)
	]:
		_add_potted_plant(root, ppos, true)


# ==============================================================================
# 7. CORRIDOR & SPECIALTY PROPS (DIRECTORY SIGN, FIRE BOXES, WATER COOLER, BIRDS, BOTANICAL)
# ==============================================================================
func _build_corridor_props() -> void:
	var root := Node3D.new()
	root.name = "CorridorProps"
	add_child(root)

	# Central Stairs "FLOOR 1 - КАБАТ" Directory Sign (IMG_7014)
	_add_box(root, "DirSignRed", Vector3(15.20, 2.15, 0.45), Vector3(0.03, 0.95, 0.68), "akylman_red")
	_add_box(root, "DirSignWhite", Vector3(15.22, 2.05, 0.45), Vector3(0.03, 0.70, 0.58), "door_white")
	_add_label(root, "FLOOR 1 - КАБАТ", Vector3(15.25, 2.52, 0.45), PI * 0.5, 0.0024, 30, Color.WHITE)
	_add_label(root, "LABORATORIES / ЛАБОРАТОРИЯЛАР\nART STUDIO / ИСКУССТВО БӨЛМӨСҮ\nACCOUNTANT / ЭСЕПЧИ\nRECEPTION / КАБЫЛДАМА", Vector3(15.25, 2.05, 0.45), PI * 0.5, 0.0018, 22, Color(0.55, 0.08, 0.12))

	# Red Fire Hydrant Cabinets & Vertical Red Pipes (IMG_6991, 6993, 7024)
	for fpos in [
		[Vector3(18.22, 1.45, -16.5), -PI * 0.5],
		[Vector3(18.22, 1.45, 13.8), -PI * 0.5],
		[Vector3(15.22, 1.45, -1.5), PI * 0.5],
		[Vector3(-8.5, 1.45, -16.12), PI]
	]:
		var fp: Vector3 = fpos[0]
		var fr: float = fpos[1]
		var fc := Node3D.new()
		fc.position = fp
		fc.rotation.y = fr
		root.add_child(fc)
		_add_box(fc, "FireBox", Vector3(0, 0, 0.09), Vector3(0.58, 0.72, 0.18), "fire_red")
		_add_box(fc, "FireGlass", Vector3(0, 0.04, 0.185), Vector3(0.28, 0.36, 0.02), "glass_clear")
		_add_cyl(fc, "FirePipe", Vector3(-0.22, 1.35, 0.06), 0.035, 2.3, "fire_red")

	# White Caged Radiators in corridors (IMG_7008, 7024)
	for rpos in [
		[Vector3(15.22, 0.75, 18.8), PI * 0.5],
		[Vector3(18.22, 0.75, 19.2), -PI * 0.5],
		[Vector3(-6.5, 0.75, -18.38), 0.0],
		[Vector3(-18.5, 0.75, -16.12), PI]
	]:
		_add_box(root, "Radiator", rpos[0], Vector3(1.1, 0.62, 0.16), "door_white", rpos[1])

	# Water Cooler at dead end of Labs Corridor (x = -23.95, z = -17.95, IMG_7005, 7010)
	_add_box(root, "WaterCoolerBody", Vector3(-23.95, FLOOR_Y + 0.52, -17.95), Vector3(0.38, 1.04, 0.38), "door_white", 0.0, true)
	_add_box(root, "WaterCoolerPanel", Vector3(-23.75, FLOOR_Y + 0.85, -17.95), Vector3(0.03, 0.28, 0.34), "dark_frame")

	# Blue mobile display boards in left corridor (IMG_7032)
	for bz in [24.0, 29.8]:
		_add_box(root, "MobileBoard", Vector3(15.65, FLOOR_Y + 1.15, bz), Vector3(0.06, 1.35, 1.65), "board_blue", 0.0, true)
		_add_box(root, "BoardStand", Vector3(15.65, FLOOR_Y + 0.25, bz), Vector3(0.45, 0.50, 0.06), "dark_frame")

	# --- LEFT STAIRS: GOLD STANCHIONS + PARROT CORNER (IMG_7035, 7036, 7037, 7038) ---
	for i in 5:
		var sx := 19.8 + i * 0.75
		_add_cyl(root, "Stanchion_%d" % i, Vector3(sx, FLOOR_Y + 0.45, 26.8), 0.025, 0.90, "gold_metal")
		_add_cyl(root, "StanchionBase_%d" % i, Vector3(sx, FLOOR_Y + 0.02, 26.8), 0.14, 0.04, "gold_metal")
		if i < 4:
			_add_cyl(root, "Rope_%d" % i, Vector3(sx + 0.37, FLOOR_Y + 0.72, 26.8), 0.018, 0.74, "velvet_red", Vector3(0, 0, PI * 0.5))

	# Parrot Corner (x: 22.0..25.5, z: 26.8..29.4): 3 bird cages + chairs (no corridor flowers)
	var cage_cols: Array[String] = ["gold_metal", "door_white", "plant_green"]
	for c_idx in 3:
		var col: String = cage_cols[c_idx]
		_add_box(root, "BirdCage_%d" % c_idx, Vector3(25.45, 1.75, 27.1 + c_idx * 0.58), Vector3(0.28, 0.44, 0.36), col)
	_add_label(root, "БУРЧ (ПОПУГАИ)\nPARROT CORNER", Vector3(24.0, 2.8, 28.0), 0.0, 0.004, 30, Color(0.15, 0.32, 0.20), 4, Color.WHITE, true)
	for ch_z in [27.2, 28.2]:
		_add_box(root, "ParrotChair", Vector3(23.2, FLOOR_Y + 0.24, ch_z), Vector3(0.48, 0.48, 0.48), "dark_frame")

	# --- RIGHT STAIRS: BOTANICAL CORNER (IMG_6988, 6992, 7001) ---
	_add_box(root, "BotanicalRack", Vector3(23.8, FLOOR_Y + 1.0, -22.6), Vector3(2.8, 2.0, 0.45), "dark_frame", 0.0, true)
	_add_label(root, "БОТАНИКАЛЫК БУРЧ\nBOTANICAL CORNER", Vector3(23.8, 3.1, -18.5), 0.0, 0.004, 30, Color(0.14, 0.36, 0.18), 4, Color.WHITE, true)


# ==============================================================================
# 8. ROOM INTERIORS (ACCENT WALLS, FURNITURE) & CLEAR 3D ROOM LABELS
# ==============================================================================
func _build_room_interiors_and_labels() -> void:
	var root := Node3D.new()
	root.name = "RoomInteriorsAndLabels"
	add_child(root)

	# --- Room Accent Walls & Signature Props from Photos ---
	# 100 ICT Lab 2 (yellow/ochre accent + smartboard, IMG_7025)
	_add_box(root, "Accent_ICT2", Vector3(7.9, 2.25, 8.5), Vector3(0.08, 3.8, 9.5), "accent_yellow")
	_add_box(root, "Board_ICT2", Vector3(7.96, 1.9, 8.5), Vector3(0.06, 1.2, 2.2), "dark_frame")

	# ICT Lab 1 & ICT Mini Lab (yellow/ochre accent + smartboard, IMG_7028)
	_add_box(root, "Accent_ICT1", Vector3(25.5, 2.25, 18.0), Vector3(0.08, 3.8, 9.0), "accent_yellow")
	_add_box(root, "Board_ICT1", Vector3(25.44, 1.9, 18.0), Vector3(0.06, 1.2, 2.2), "dark_frame")

	# Мурас Мини Лаб (IMG_6998: Kyrgyz rug, piano, sofas, coffee table, desk, flags)
	_add_box(root, "MurasMiniRug", Vector3(22.0, FLOOR_Y + 0.015, -5.2), Vector3(2.8, 0.02, 2.2), "kyrgyz_rug")
	_add_box(root, "MurasMiniPiano", Vector3(22.0, FLOOR_Y + 0.45, -6.75), Vector3(1.4, 0.90, 0.48), "dark_frame", 0.0, true)
	_add_box(root, "MurasMiniSofa1", Vector3(20.6, FLOOR_Y + 0.40, -5.0), Vector3(0.85, 0.80, 1.8), "sofa_cream", 0.0, true)
	_add_box(root, "MurasMiniTable", Vector3(22.2, FLOOR_Y + 0.24, -5.0), Vector3(0.7, 0.48, 0.7), "door_white", 0.0, true)
	_add_box(root, "MurasMiniDesk", Vector3(24.5, FLOOR_Y + 0.38, -5.2), Vector3(0.8, 0.76, 1.5), "oak_wood", 0.0, true)

	# 105 Muras & 112 Robotics Lab (blue accent, IMG_7008)
	_add_box(root, "Accent_Robotics", Vector3(7.9, 2.25, -7.8), Vector3(0.08, 3.8, 8.8), "accent_blue")

	# Science Labs accent walls (observed in photos!)
	_add_box(root, "Accent_Physics", Vector3(-3.0, 2.25, -24.7), Vector3(11.8, 3.8, 0.08), "accent_green")
	_add_box(root, "Accent_Bio", Vector3(-18.5, 2.25, -24.7), Vector3(10.5, 3.8, 0.08), "accent_yellow")
	_add_box(root, "Accent_Chem", Vector3(-18.5, 2.25, -9.25), Vector3(10.5, 3.8, 0.08), "accent_teal")
	_add_box(root, "Accent_Wet", Vector3(-3.0, 2.25, -9.25), Vector3(11.0, 3.8, 0.08), "accent_blue")

	# Self Study Place (Telescopes & study desks, IMG_7004)
	for tx in [-11.8, -10.2]:
		_add_box(root, "StudyDesk", Vector3(tx, FLOOR_Y + 0.37, -21.2), Vector3(0.9, 0.74, 0.65), "door_white", 0.0, true)
	_add_cyl(root, "TelescopeTube", Vector3(-12.0, FLOOR_Y + 1.35, -22.5), 0.08, 0.95, "door_white", Vector3(0.4, 0.3, 0.8))
	_add_cyl(root, "TelescopeTripod", Vector3(-12.0, FLOOR_Y + 0.62, -22.5), 0.03, 1.24, "dark_frame")

	# Conference Hall stage & rows of seats (x: -23.4..7.4, z: 13.7..29.3)
	_add_box(root, "ConfStage", Vector3(-20.8, FLOOR_Y + 0.35, 21.5), Vector3(4.5, 0.70, 14.5), "oak_wood", 0.0, true)
	for rx in range(-14, 4, 3):
		_add_box(root, "ConfRow_%d" % rx, Vector3(float(rx), FLOOR_Y + 0.42, 21.5), Vector3(0.65, 0.84, 11.5), "akylman_red", 0.0, true)

	# Classroom / Lab desks (representative clean rows inside labs & art studio)
	for room_center in [Vector3(11.4, 0, 8.5), Vector3(22.0, 0, 18.0), Vector3(-18.5, 0, -12.5), Vector3(-18.5, 0, -21.8), Vector3(-3.0, 0, -12.5), Vector3(-3.0, 0, -21.8), Vector3(11.4, 0, -7.8), Vector3(16.7, 0, -30.0)]:
		for dx in [-1.8, 0.8]:
			for dz in [-1.8, 0.0, 1.8]:
				_add_box(root, "Desk", room_center + Vector3(dx, FLOOR_Y + 0.37, dz), Vector3(1.1, 0.74, 0.6), "door_white", 0.0, true)

	# --- CLEAR 3D ROOM NAME LABELS (so every room is clearly named!) ---
	var rooms: Array = [
		[Vector3(22.0, 3.65, 3.2), "ОБЩИЙ ЗАЛ / ФОЙЕ\nMAIN FOYER"],
		[Vector3(11.4, 3.65, 8.5), "100 ICT LABORATORY #2\nИнформатика 2"],
		[Vector3(22.0, 3.65, 18.0), "101 ICT LABORATORY #1\nИнформатика 1"],
		[Vector3(22.0, 3.65, 11.5), "ICT MINI LAB\nМини-лаборатория ИКТ"],
		[Vector3(11.4, 3.65, 21.5), "СКЛАД / STUDIO\nСтудия"],
		[Vector3(11.4, 3.65, 27.2), "LOCKER ROOM\nРаздевалка"],
		[Vector3(11.4, 3.65, 32.8), "WARDROBE\nГардероб"],
		[Vector3(22.0, 3.65, 32.8), "LAB ПОДСОБКА\nПодсобное помещение"],
		[Vector3(-8.0, 3.65, 21.5), "103 CONFERENCE HALL\nЖыйындар залы"],
		[Vector3(22.0, 3.65, -5.2), "МУРАС МИНИ ЛАБ\nMuras Mini Lab"],
		[Vector3(22.0, 3.65, -12.0), "105 MURAS\nМурас кабинети"],
		[Vector3(11.4, 3.65, -7.8), "112 ROBOTICS LABORATORY\nРобототехника"],
		[Vector3(11.4, 3.65, -14.2), "SELF STUDY PLACE\nСамоподготовка"],
		[Vector3(11.4, 3.65, -20.8), "WC / ТУАЛЕТ\nСанузел"],
		[Vector3(16.7, 3.65, -30.0), "106 ART STUDIO\nАрт-студия"],
		[Vector3(5.2, 3.65, -12.5), "SELF STUDY PLACE\nЗона занятий"],
		[Vector3(5.6, 3.65, -21.8), "104 ACCOUNTANT\nБухгалтерия / Эсепчи"],
		[Vector3(-3.0, 3.65, -12.5), "109 WET LABORATORY\nМокрая лаборатория"],
		[Vector3(-11.0, 3.65, -12.5), "110 LABORATORY\nWet Mini Lab"],
		[Vector3(-18.5, 3.65, -12.5), "111 CHEMISTRY LABORATORY\nХимия"],
		[Vector3(-3.0, 3.65, -21.8), "108 PHYSICS LABORATORY\nФизика"],
		[Vector3(-11.0, 3.65, -21.8), "SELF STUDY PLACE\nАстрономия / Самоподготовка"],
		[Vector3(-18.5, 3.65, -21.8), "112 BIOLOGY LABORATORY\nБиология"],
		[Vector3(11.4, 3.65, -1.2), "ЦЕНТРАЛЬНАЯ ЛЕСТНИЦА\nCentral Stairs"],
		[Vector3(22.0, 3.65, 26.4), "ЛЕВАЯ ЛЕСТНИЦА\nLeft Stairs"],
		[Vector3(20.5, 3.65, -20.0), "ПРАВАЯ ЛЕСТНИЦА\nRight Stairs"],
	]
	for r in rooms:
		_add_label(root, r[1], r[0], 0.0, 0.0055, 38, Color(0.10, 0.14, 0.20), 6, Color.WHITE, true)
