class_name FloorHelpers
extends RefCounted

# Shared materials and architectural geometry builders for all 3 floors.

var mat_cache: Dictionary = {}
var door_script: Script


func init_shared() -> void:
	door_script = load("res://scripts/door.gd")
	_build_materials()


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return null


func make_mat(key: String, color: Color, tex_path: String = "", roughness: float = 0.75, metallic: float = 0.0, triplanar: bool = false, uv_scale: Vector3 = Vector3.ONE, alpha: bool = false, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	if mat_cache.has(key):
		return mat_cache[key]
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
	mat_cache[key] = m
	return m


func _build_materials() -> void:
	make_mat("white_wall", Color(0.96, 0.96, 0.95), "", 0.85)
	make_mat("beige_wainscot", Color(0.90, 0.825, 0.70), "", 0.72)
	make_mat("skirt_gray", Color(0.72, 0.74, 0.77), "", 0.45)
	make_mat("marble_floor", Color(1, 1, 1), "res://assets/textures/marble_floor.png", 0.25, 0.0, true, Vector3(0.83, 0.83, 0.83))
	make_mat("ceiling_grid", Color(1, 1, 1), "res://assets/textures/ceiling_grid.png", 0.85, 0.0, true, Vector3(0.83, 0.83, 0.83))
	make_mat("led_light", Color(1, 1, 1), "", 0.2, 0.0, false, Vector3.ONE, false, Color(0.98, 0.99, 1.0), 2.4)
	make_mat("wood_slats", Color(1, 1, 1), "res://assets/textures/wood_slats.png", 0.65, 0.0, true, Vector3(0.55, 0.55, 0.55))
	make_mat("oak_wood", Color(1, 1, 1), "res://assets/textures/oak_wood.png", 0.55, 0.0, true, Vector3(0.7, 0.7, 0.7))
	make_mat("white_stone", Color(1, 1, 1), "res://assets/textures/white_stone.png", 0.9, 0.0, true, Vector3(0.8, 0.8, 0.8))
	make_mat("zebra_blinds", Color(1, 1, 1), "res://assets/textures/zebra_blinds.png", 0.8, 0.0, false, Vector3(1.5, 2.0, 1), true)
	make_mat("kyrgyz_rug", Color(1, 1, 1), "res://assets/textures/kyrgyz_rug.png", 0.9)
	make_mat("wall_mural", Color(1, 1, 1), "res://assets/textures/wall_mural.png", 0.82)
	make_mat("door_swing", Color(1, 1, 1), "res://assets/textures/door_swing.png", 0.6, 0.0, false, Vector3.ONE, true)
	make_mat("door_white", Color(0.97, 0.97, 0.97), "", 0.42)
	make_mat("door_panel_inner", Color(0.92, 0.92, 0.93), "", 0.5)
	make_mat("dark_frame", Color(0.16, 0.17, 0.19), "", 0.4, 0.4)
	make_mat("silver_metal", Color(0.78, 0.80, 0.83), "", 0.22, 0.88)
	make_mat("gold_metal", Color(0.86, 0.70, 0.26), "", 0.22, 0.9)
	make_mat("glass_clear", Color(0.78, 0.88, 0.94, 0.28), "", 0.08, 0.1, false, Vector3.ONE, true)
	make_mat("glass_frosted", Color(0.82, 0.86, 0.88, 0.72), "", 0.35, 0.0, false, Vector3.ONE, true)
	make_mat("akylman_red", Color(0.74, 0.08, 0.12), "", 0.4)
	make_mat("akylman_green", Color(0.06, 0.42, 0.26), "", 0.4)
	make_mat("akylman_blue", Color(0.12, 0.28, 0.62), "", 0.45)
	make_mat("fire_red", Color(0.78, 0.07, 0.09), "", 0.35, 0.2)
	make_mat("stair_tread", Color(0.84, 0.78, 0.70), "", 0.45)
	make_mat("plant_green", Color(0.16, 0.45, 0.20), "", 0.7)
	make_mat("plant_dark", Color(0.10, 0.34, 0.14), "", 0.75)
	make_mat("pot_white", Color(0.95, 0.95, 0.94), "", 0.4)
	make_mat("sofa_cream", Color(0.86, 0.83, 0.78), "", 0.88)
	make_mat("curtain_gray", Color(0.68, 0.70, 0.72), "", 0.85)
	make_mat("board_blue", Color(0.14, 0.42, 0.68), "", 0.75)
	make_mat("velvet_red", Color(0.62, 0.06, 0.10), "", 0.85)
	make_mat("duct_white", Color(0.93, 0.94, 0.95), "", 0.45, 0.15)
	make_mat("accent_yellow", Color(0.84, 0.65, 0.18), "", 0.65)
	make_mat("accent_blue", Color(0.14, 0.43, 0.74), "", 0.65)
	make_mat("accent_teal", Color(0.12, 0.54, 0.60), "", 0.65)
	make_mat("accent_green", Color(0.48, 0.60, 0.22), "", 0.65)
	make_mat("roof_gray", Color(0.32, 0.35, 0.39), "", 0.65, 0.25)


func add_box(parent: Node, node_name: String, pos: Vector3, size: Vector3, mat_key: String, rot_y: float = 0.0, with_collision: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat_cache[mat_key]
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


func add_cyl(parent: Node, node_name: String, pos: Vector3, radius: float, height: float, mat_key: String, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 12
	mi.mesh = cm
	mi.material_override = mat_cache[mat_key]
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func add_label(parent: Node, txt: String, pos: Vector3, rot_y: float = 0.0, px_size: float = 0.005, font_size: int = 44, color: Color = Color(0.12, 0.14, 0.18), outline_size: int = 0, outline_col: Color = Color.WHITE, billboard: bool = false, width: float = 0.0) -> Label3D:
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


func add_potted_plant(parent: Node, pos: Vector3, tall: bool = true) -> void:
	var p := Node3D.new()
	p.position = pos
	parent.add_child(p)
	var pot_h := 0.58 if tall else 0.36
	var pot_r := 0.22 if tall else 0.17
	add_box(p, "Planter", Vector3(0, pot_h * 0.5, 0), Vector3(pot_r * 2, pot_h, pot_r * 2), "pot_white", 0.0, true)
	var h := 1.45 if tall else 0.85
	add_cyl(p, "Trunk", Vector3(0, pot_h + h * 0.35, 0), 0.04, h * 0.7, "oak_wood")
	for i in 5:
		var ang := float(i) * TAU / 5.0
		var leaf_pos := Vector3(cos(ang) * 0.22, pot_h + h * (0.55 + (i % 2) * 0.18), sin(ang) * 0.22)
		add_box(p, "Leaf_%d" % i, leaf_pos, Vector3(0.42, 0.06, 0.22), "plant_green" if i % 2 == 0 else "plant_dark", ang)


func add_wainscot_segment(parent: Node, floor_y: float, p0: Vector3, p1: Vector3, normal_axis: String, normal_dir: float, offset_dist: float = 0.115) -> void:
	var length := p0.distance_to(p1)
	if length < 0.15:
		return
	var skirt_top := floor_y + 0.12
	var wainscot_top := floor_y + 1.21
	var mid := (p0 + p1) * 0.5
	var off := offset_dist * normal_dir
	var pos_skirt := mid + (Vector3(off, 0, 0) if normal_axis == "x" else Vector3(0, 0, off))
	var pos_wain := mid + (Vector3(off, 0, 0) if normal_axis == "x" else Vector3(0, 0, off))
	pos_skirt.y = (floor_y + skirt_top) * 0.5
	pos_wain.y = (skirt_top + wainscot_top) * 0.5
	var sz_skirt := Vector3(0.02, 0.12, length) if normal_axis == "x" else Vector3(length, 0.12, 0.02)
	var sz_wain := Vector3(0.02, wainscot_top - skirt_top, length) if normal_axis == "x" else Vector3(length, wainscot_top - skirt_top, 0.02)
	add_box(parent, "Skirt", pos_skirt, sz_skirt, "skirt_gray")
	add_box(parent, "Wainscot", pos_wain, sz_wain, "beige_wainscot")


func add_segmented_wall_trim(parent: Node, floor_y: float, axis: String, fixed_coord: float, start_c: float, end_c: float, normal_dir: float, gaps: Array, offset_dist: float = 0.115) -> void:
	var sorted_gaps := gaps.duplicate()
	sorted_gaps.sort_custom(func(a, b): return a[0] < b[0])
	var cursor := start_c
	for g in sorted_gaps:
		var g0: float = g[0] - g[1] * 0.5
		var g1: float = g[0] + g[1] * 0.5
		if g0 > cursor + 0.05:
			if axis == "z":
				add_wainscot_segment(parent, floor_y, Vector3(fixed_coord, 0, cursor), Vector3(fixed_coord, 0, g0), "x", normal_dir, offset_dist)
			else:
				add_wainscot_segment(parent, floor_y, Vector3(cursor, 0, fixed_coord), Vector3(g0, 0, fixed_coord), "z", normal_dir, offset_dist)
		cursor = max(cursor, g1)
	if end_c > cursor + 0.05:
		if axis == "z":
			add_wainscot_segment(parent, floor_y, Vector3(fixed_coord, 0, cursor), Vector3(fixed_coord, 0, end_c), "x", normal_dir, offset_dist)
		else:
			add_wainscot_segment(parent, floor_y, Vector3(cursor, 0, fixed_coord), Vector3(end_c, 0, fixed_coord), "z", normal_dir, offset_dist)


func add_window(parent: Node, pos: Vector3, rot_y: float, width: float, height: float, bottom_y: float, with_blinds: bool = true, with_rail: bool = false) -> void:
	var w := Node3D.new()
	w.position = Vector3(pos.x, bottom_y + height * 0.5, pos.z)
	w.rotation.y = rot_y
	parent.add_child(w)

	var t := 0.08
	add_box(w, "Top", Vector3(0, height * 0.5 - t * 0.5, 0), Vector3(width, t, 0.14), "dark_frame")
	add_box(w, "Bot", Vector3(0, -height * 0.5 + t * 0.5, 0), Vector3(width, t, 0.14), "dark_frame")
	add_box(w, "Left", Vector3(-width * 0.5 + t * 0.5, 0, 0), Vector3(t, height, 0.14), "dark_frame")
	add_box(w, "Right", Vector3(width * 0.5 - t * 0.5, 0, 0), Vector3(t, height, 0.14), "dark_frame")
	if width > 2.2:
		add_box(w, "Mullion", Vector3(0, 0, 0), Vector3(0.06, height, 0.12), "dark_frame")
	add_box(w, "Glass", Vector3.ZERO, Vector3(width - t * 2, height - t * 2, 0.02), "glass_clear")
	if with_blinds:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(width - t * 2, height * 0.72)
		q.mesh = qm
		q.material_override = mat_cache["zebra_blinds"]
		q.position = Vector3(0, height * 0.12, -0.09)
		w.add_child(q)
	if with_rail:
		var rys: Array[float] = [-height * 0.25, -height * 0.08]
		for ry in rys:
			add_cyl(w, "Rail", Vector3(0, ry, -0.18), 0.018, width - 0.15, "silver_metal", Vector3(0, 0, PI * 0.5))


func _create_single_leaf(parent: Node3D, w: float, h: float, style: String, hinge_left: bool) -> Node3D:
	var pivot := Node3D.new()
	var hx := -w * 0.5 if hinge_left else w * 0.5
	pivot.position = Vector3(hx, 0, 0)
	parent.add_child(pivot)

	var cx := w * 0.5 if hinge_left else -w * 0.5
	var handle_x := w - 0.11 if hinge_left else -(w - 0.11)

	if style == "frameless_glass":
		add_box(pivot, "GlassLeaf", Vector3(cx, h * 0.5, 0), Vector3(w - 0.02, h - 0.02, 0.025), "glass_clear", 0.0, true)
		add_box(pivot, "PatchTop", Vector3(cx * 0.15, h - 0.06, 0), Vector3(0.14, 0.08, 0.05), "silver_metal")
		add_box(pivot, "Handle", Vector3(handle_x, 1.0, 0), Vector3(0.14, 0.04, 0.10), "silver_metal")
		return pivot

	if style == "dark_entrance":
		var st := 0.08
		add_box(pivot, "StileL", Vector3(cx - w * 0.5 + st * 0.5, h * 0.5, 0), Vector3(st, h, 0.055), "dark_frame", 0.0, true)
		add_box(pivot, "StileR", Vector3(cx + w * 0.5 - st * 0.5, h * 0.5, 0), Vector3(st, h, 0.055), "dark_frame", 0.0, true)
		add_box(pivot, "TopRail", Vector3(cx, h - st * 0.5, 0), Vector3(w, st, 0.055), "dark_frame")
		add_box(pivot, "BotRail", Vector3(cx, st, 0), Vector3(w, st * 2.0, 0.055), "dark_frame")
		add_box(pivot, "Glass", Vector3(cx, h * 0.52, 0), Vector3(w - st * 2, h - st * 3, 0.02), "glass_clear", 0.0, true)
		add_box(pivot, "Handle", Vector3(handle_x, 1.0, 0), Vector3(0.04, 0.35, 0.12), "silver_metal")
		return pivot

	var stile := 0.12
	if style == "white_solid":
		add_box(pivot, "Leaf", Vector3(cx, h * 0.5, 0), Vector3(w, h, 0.048), "door_white", 0.0, true)
		add_box(pivot, "PanelTop", Vector3(cx, h * 0.62, 0), Vector3(w - 0.24, h * 0.45, 0.056), "door_panel_inner")
		add_box(pivot, "PanelBot", Vector3(cx, h * 0.20, 0), Vector3(w - 0.24, h * 0.24, 0.056), "door_panel_inner")
	else:
		add_box(pivot, "BotPanel", Vector3(cx, 0.42, 0), Vector3(w, 0.84, 0.048), "door_white", 0.0, true)
		add_box(pivot, "TopRail", Vector3(cx, h - 0.09, 0), Vector3(w, 0.18, 0.048), "door_white", 0.0, true)
		add_box(pivot, "StileA", Vector3(cx - w * 0.5 + stile * 0.5, h * 0.5, 0), Vector3(stile, h, 0.048), "door_white", 0.0, true)
		add_box(pivot, "StileB", Vector3(cx + w * 0.5 - stile * 0.5, h * 0.5, 0), Vector3(stile, h, 0.048), "door_white", 0.0, true)
		var gmat := "glass_frosted" if style == "white_frosted" else "glass_clear"
		add_box(pivot, "Glass", Vector3(cx, 1.48, 0), Vector3(w - stile * 2, h - 1.02, 0.02), gmat, 0.0, true)
	add_box(pivot, "HandlePlate", Vector3(handle_x, 0.98, 0), Vector3(0.05, 0.16, 0.07), "door_white")
	add_box(pivot, "HandleLever", Vector3(handle_x + (-0.05 if hinge_left else 0.05), 1.02, 0), Vector3(0.12, 0.028, 0.11), "silver_metal")
	return pivot


func add_door(parent: Node, floor_y: float, pos: Vector3, rot_y: float, width: float, style: String, label_text: String, is_double: bool = false, open_sign: float = 1.0, add_swing_mat: bool = false, with_transom: bool = true) -> void:
	var d := Node3D.new()
	d.name = "Door_" + label_text.replace(" ", "_").replace("#", "")
	d.position = Vector3(pos.x, floor_y, pos.z)
	d.rotation.y = rot_y
	d.set_script(door_script)
	d.set("door_label", label_text)
	parent.add_child(d)

	var door_h := 2.15
	var total_h := 2.88 if with_transom else 2.22
	var frame_mat := "dark_frame" if style == "dark_entrance" else "door_white"

	if style != "frameless_glass":
		add_box(d, "FrameL", Vector3(-width * 0.5 - 0.03, total_h * 0.5, 0), Vector3(0.07, total_h, 0.24), frame_mat)
		add_box(d, "FrameR", Vector3(width * 0.5 + 0.03, total_h * 0.5, 0), Vector3(0.07, total_h, 0.24), frame_mat)
		add_box(d, "FrameTop", Vector3(0, total_h - 0.035, 0), Vector3(width + 0.12, 0.07, 0.24), frame_mat)
		if with_transom:
			add_box(d, "TransomBar", Vector3(0, door_h + 0.035, 0), Vector3(width + 0.04, 0.07, 0.22), frame_mat)
			add_box(d, "TransomGlass", Vector3(0, (door_h + total_h) * 0.5, 0), Vector3(width - 0.04, total_h - door_h - 0.12, 0.02), "glass_clear")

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
		q.material_override = mat_cache["door_swing"]
		q.position = Vector3(0, 0.008, width * 0.45 * open_sign)
		if open_sign < 0:
			q.rotation.y = PI
		d.add_child(q)


func add_room_plaque(parent: Node, pos: Vector3, rot_y: float, num_txt: String, title_txt: String, color_type: String = "red") -> void:
	var p := Node3D.new()
	p.position = pos
	p.rotation.y = rot_y
	parent.add_child(p)

	var bg_key := "akylman_red"
	if color_type == "green":
		bg_key = "akylman_green"
	elif color_type == "blue":
		bg_key = "akylman_blue"
	add_box(p, "Back", Vector3(0, 0, 0.01), Vector3(0.74, 0.22, 0.018), bg_key)
	add_box(p, "NumBadge", Vector3(-0.24, 0.01, 0.024), Vector3(0.18, 0.19, 0.018), bg_key)
	add_box(p, "WhiteFace", Vector3(0.12, 0, 0.022), Vector3(0.46, 0.17, 0.014), "door_white")
	if num_txt != "":
		add_label(p, num_txt, Vector3(-0.24, 0.01, 0.036), 0.0, 0.0022, 34, Color.WHITE)
	add_label(p, title_txt, Vector3(0.12, 0, 0.032), 0.0, 0.0017, 26, Color(0.12, 0.12, 0.14), 0, Color.WHITE, false, 240.0)


func add_wc_plaque(parent: Node, pos: Vector3, rot_y: float, symbol: String, caption: String, is_female: bool, color_type: String = "red") -> void:
	var p := Node3D.new()
	p.position = pos
	p.rotation.y = rot_y
	parent.add_child(p)
	var bg_key := "akylman_red"
	if color_type == "green":
		bg_key = "akylman_green"
	elif color_type == "blue":
		bg_key = "akylman_blue"
	add_box(p, "Back", Vector3(0, 0, 0.01), Vector3(0.22, 0.34, 0.016), bg_key)
	add_box(p, "WhiteFace", Vector3(0, 0, 0.022), Vector3(0.17, 0.28, 0.012), "door_white")
	var col := Color(0.75, 0.10, 0.15) if is_female else Color(0.10, 0.32, 0.65)
	add_label(p, symbol, Vector3(0, 0.05, 0.032), 0.0, 0.0026, 44, col)
	add_label(p, caption, Vector3(0, -0.09, 0.032), 0.0, 0.0016, 26, Color(0.1, 0.1, 0.1))


func build_stair_flight(parent: Node, start_pos: Vector3, dir: Vector3, width: float, steps: int, total_rise: float, total_run: float) -> void:
	var step_h := total_rise / float(steps)
	var step_d := total_run / float(steps)
	var side := Vector3(-dir.z, 0, dir.x).normalized()

	for i in steps:
		var t := float(i) + 0.5
		var y := start_pos.y + (float(i) + 0.5) * step_h
		var horiz := start_pos + dir * (t * step_d)
		horiz.y = y
		var sz := Vector3(abs(dir.x) * step_d + abs(side.x) * width, step_h, abs(dir.z) * step_d + abs(side.z) * width)
		add_box(parent, "Step_%d" % i, horiz, sz, "stair_tread", 0.0, true)

	var s_signs: Array[float] = [-1.0, 1.0]
	var k_steps: Array[float] = [0.0, 0.33, 0.66, 1.0]
	for s_sign in s_signs:
		var p0: Vector3 = start_pos + side * (s_sign * (width * 0.5 - 0.06)) + Vector3(0, 0.92, 0)
		var p1: Vector3 = start_pos + dir * total_run + side * (s_sign * (width * 0.5 - 0.06)) + Vector3(0, total_rise + 0.92, 0)
		for k in k_steps:
			var post_base: Vector3 = start_pos + dir * (total_run * k) + side * (s_sign * (width * 0.5 - 0.06)) + Vector3(0, total_rise * k, 0)
			add_cyl(parent, "Post", post_base + Vector3(0, 0.46, 0), 0.02, 0.92, "silver_metal")
		var rail_vec: Vector3 = p1 - p0
		var rail_len: float = rail_vec.length()
		var rail_mid: Vector3 = (p0 + p1) * 0.5
		var rail := add_cyl(parent, "Handrail", rail_mid, 0.024, rail_len, "silver_metal")
		rail.look_at_from_position(rail_mid, p1, Vector3.UP)
		rail.rotate_object_local(Vector3.RIGHT, PI * 0.5)


func add_guardrail(parent: Node, p0: Vector3, p1: Vector3, height: float = 0.95) -> void:
	var length := p0.distance_to(p1)
	var mid := (p0 + p1) * 0.5
	for t in [0.0, 0.5, 1.0]:
		var pb := p0.lerp(p1, t)
		add_cyl(parent, "RailPost", pb + Vector3(0, height * 0.5, 0), 0.022, height, "silver_metal")
	for h in [0.35, 0.65, height]:
		var bar := add_cyl(parent, "RailBar", mid + Vector3(0, h, 0), 0.018, length, "silver_metal")
		bar.look_at_from_position(mid + Vector3(0, h, 0), p1 + Vector3(0, h, 0), Vector3.UP)
		bar.rotate_object_local(Vector3.RIGHT, PI * 0.5)
