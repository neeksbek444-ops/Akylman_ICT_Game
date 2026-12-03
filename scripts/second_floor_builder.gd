@tool
extends Node3D

# Builds the 2nd-floor interior design (matching 1st-floor corridor style without foyer),
# doors per the 2nd-floor plan, green 2xx plaques, teacher gallery, student lockers, and 2->3 stairs.

const FLOOR_Y := 4.56
const CEIL_Y := 7.86
const FloorHelpersScript := preload("res://scripts/floor_helpers.gd")

var h: FloorHelpersScript


func _ready() -> void:
	for child in get_children():
		child.queue_free()
	h = FloorHelpersScript.new()
	h.init_shared()
	_build_ceilings_and_lights()
	_build_wall_finishes()
	_build_windows()
	_build_doors_and_plaques()
	_build_stairs_and_rails()
	_build_corridor_details()
	_build_room_interiors_and_labels()


func _build_ceilings_and_lights() -> void:
	var root := Node3D.new()
	root.name = "CeilingsAndLights_F2"
	add_child(root)

	# Drop ceiling planes (skip stairwell holes at Left z:23.4..28.6 and Right z:-22.6..-18.0)
	h.add_box(root, "Ceil_F2_FarNorth", Vector3(16.7, CEIL_Y, 32.5), Vector3(17.9, 0.04, 6.8), "ceiling_grid")
	h.add_box(root, "Ceil_F2_NorthBack", Vector3(10.8, CEIL_Y, 26.0), Vector3(5.9, 0.04, 6.6), "ceiling_grid")
	h.add_box(root, "Ceil_F2_MidNorth", Vector3(16.7, CEIL_Y, 15.2), Vector3(17.9, 0.04, 15.2), "ceiling_grid")
	h.add_box(root, "Ceil_F2_Center", Vector3(16.7, CEIL_Y, 1.5), Vector3(17.9, 0.04, 12.6), "ceiling_grid")
	h.add_box(root, "Ceil_F2_MidSouth", Vector3(16.7, CEIL_Y, -11.3), Vector3(17.9, 0.04, 13.0), "ceiling_grid")
	h.add_box(root, "Ceil_F2_SouthBack", Vector3(10.8, CEIL_Y, -20.5), Vector3(5.9, 0.04, 5.8), "ceiling_grid")
	h.add_box(root, "Ceil_F2_FarSouth", Vector3(16.7, CEIL_Y, -30.5), Vector3(17.9, 0.04, 13.4), "ceiling_grid")
	h.add_box(root, "Ceil_F2_CorrStairL", Vector3(15.0, CEIL_Y, 26.0), Vector3(2.8, 0.04, 6.6), "ceiling_grid")
	h.add_box(root, "Ceil_F2_CorrStairR", Vector3(15.1, CEIL_Y, -20.8), Vector3(2.8, 0.04, 6.2), "ceiling_grid")
	h.add_box(root, "Ceil_F2_NorthWing", Vector3(-8.4, CEIL_Y, -17.0), Vector3(32.0, 0.04, 15.8), "ceiling_grid")

	# White ventilation ducts along corridor (IMG_6972, 6982)
	for z in [-31.0, -21.0, -10.0, 12.0, 21.0, 31.0]:
		h.add_box(root, "Duct_F2_%d" % int(z), Vector3(15.0, CEIL_Y - 0.16, float(z)), Vector3(2.4, 0.24, 0.42), "duct_white")
	for x in [-14.0, -6.0, 2.0]:
		h.add_box(root, "Duct_F2W_%d" % int(x), Vector3(float(x), CEIL_Y - 0.16, -17.25), Vector3(0.40, 0.24, 2.2), "duct_white")

	# Square LED lights + fill OmniLights
	var spots: Array[Vector3] = []
	for z in range(-34, 35, 4):
		spots.append(Vector3(15.0, CEIL_Y - 0.03, float(z)))
	for x in range(-22, 13, 4):
		spots.append(Vector3(float(x), CEIL_Y - 0.03, -17.25))
	var room_pts: Array[Vector3] = [
		Vector3(21.0, CEIL_Y - 0.03, 32.5), Vector3(10.8, CEIL_Y - 0.03, 32.5),
		Vector3(10.8, CEIL_Y - 0.03, 25.5), Vector3(21.0, CEIL_Y - 0.03, 13.5),
		Vector3(10.8, CEIL_Y - 0.03, 15.2), Vector3(10.8, CEIL_Y - 0.03, 6.5),
		Vector3(22.0, CEIL_Y - 0.03, 4.8), Vector3(22.0, CEIL_Y - 0.03, -1.5),
		Vector3(16.0, CEIL_Y - 0.03, 1.5), Vector3(21.0, CEIL_Y - 0.03, -11.2),
		Vector3(10.8, CEIL_Y - 0.03, -9.0), Vector3(10.8, CEIL_Y - 0.03, -31.8),
		Vector3(21.0, CEIL_Y - 0.03, -32.2), Vector3(-20.0, CEIL_Y - 0.03, -12.5),
		Vector3(-2.5, CEIL_Y - 0.03, -12.5), Vector3(-2.5, CEIL_Y - 0.03, -21.8),
		Vector3(-11.0, CEIL_Y - 0.03, -21.8), Vector3(-14.8, CEIL_Y - 0.03, -21.8),
		Vector3(-20.5, CEIL_Y - 0.03, -21.8),
	]
	spots.append_array(room_pts)

	var idx := 0
	for p in spots:
		h.add_box(root, "LED_F2_%d" % idx, p, Vector3(0.60, 0.03, 0.60), "led_light")
		if idx % 2 == 0 or idx >= 24:
			var l := OmniLight3D.new()
			l.name = "Light_F2_%d" % idx
			l.position = p - Vector3(0, 0.25, 0)
			l.light_color = Color(0.98, 0.98, 0.96)
			l.light_energy = 1.35
			l.omni_range = 10.0
			l.shadow_enabled = false
			root.add_child(l)
		idx += 1


func _build_wall_finishes() -> void:
	var root := Node3D.new()
	root.name = "WallFinishes_F2"
	add_child(root)

	# Back corridor wall x = 13.69 (z: 1.34..35.84) & x = 13.93 (z: -37.09..-4.59)
	h.add_segmented_wall_trim(root, FLOOR_Y, "z", 13.69, 1.4, 35.8, 1.0, [
		[4.0, 1.15], [13.5, 1.15], [19.8, 1.15], [23.5, 1.15], [30.2, 1.15]
	])
	h.add_segmented_wall_trim(root, FLOOR_Y, "z", 13.93, -37.0, -4.6, 1.0, [
		[-29.0, 1.15], [-24.8, 1.05], [-21.0, 1.05], [-16.0, 4.6], [-6.5, 1.15]
	])

	# Front corridor wall x = 16.27 (z: 7.9..35.9 and z: -37.09..-4.59)
	h.add_segmented_wall_trim(root, FLOOR_Y, "z", 16.27, 7.9, 35.8, -1.0, [
		[11.2, 1.15], [20.2, 1.15], [25.4, 6.2], [32.0, 1.15]
	])
	h.add_segmented_wall_trim(root, FLOOR_Y, "z", 16.27, -37.0, -4.6, -1.0, [
		[-29.5, 1.15], [-25.5, 1.15], [-20.8, 5.8], [-15.5, 1.15], [-7.5, 1.15]
	])

	# Central gallery wall x = 18.25 (z: -4.67..+8.03)
	h.add_segmented_wall_trim(root, FLOOR_Y, "z", 18.25, -4.6, 8.0, -1.0, [
		[-1.5, 1.15], [4.8, 1.15]
	])
	# Central hall side walls (z = -4.69 and z = +8.0) + back wall (x = 7.7)
	h.add_wainscot_segment(root, FLOOR_Y, Vector3(13.9, 0, -4.69), Vector3(18.2, 0, -4.69), "z", 1.0)
	h.add_wainscot_segment(root, FLOOR_Y, Vector3(13.7, 0, 8.0), Vector3(18.2, 0, 8.0), "z", -1.0)
	h.add_wainscot_segment(root, FLOOR_Y, Vector3(7.7, 0, -4.5), Vector3(7.7, 0, 1.3), "x", 1.0)

	# North/Library wing corridor walls (z = -16.12 facing -Z; z = -18.40 facing +Z)
	h.add_segmented_wall_trim(root, FLOOR_Y, "x", -16.12, -24.3, 13.8, -1.0, [
		[-16.4, 2.0], [-11.5, 1.15], [-5.5, 1.15], [5.5, 4.0]
	])
	h.add_segmented_wall_trim(root, FLOOR_Y, "x", -18.40, -24.3, 13.8, 1.0, [
		[-16.4, 2.0], [-14.8, 2.8], [-11.2, 1.15], [-5.5, 1.15], [5.5, 4.0]
	])


func _build_windows() -> void:
	var root := Node3D.new()
	root.name = "Windows_F2"
	add_child(root)

	# Front wall x = 25.81 (y: 5.35..7.55)
	for z in [32.5, 20.2, 15.5, 11.0, 5.2, -1.5, -8.5, -13.5, -25.5, -30.5, -34.5]:
		h.add_window(root, Vector3(25.81, 0, float(z)), -PI * 0.5, 2.2, 2.15, 5.35, true, false)

	# Stairwell windows (x = 25.81)
	h.add_window(root, Vector3(25.81, 0, 25.4), -PI * 0.5, 2.8, 2.5, 5.1, true, true)
	h.add_window(root, Vector3(25.81, 0, -20.8), -PI * 0.5, 2.8, 2.5, 5.1, true, true)

	# Side walls (z = 36.07 & z = -37.29)
	for x in [10.8, 21.0]:
		h.add_window(root, Vector3(float(x), 0, 36.07), PI, 2.4, 2.15, 5.35, true, false)
		h.add_window(root, Vector3(float(x), 0, -37.29), 0.0, 2.4, 2.15, 5.35, true, false)

	# North/Library wing exterior windows + Locker alcove tall window with railing (IMG_6975, 6981)
	for x in [-20.5, -12.5, -5.0, -0.5]:
		h.add_window(root, Vector3(float(x), 0, -9.0), PI, 2.2, 2.15, 5.35, true, false)
	for x in [-20.5, -11.0, -5.0, -0.5]:
		h.add_window(root, Vector3(float(x), 0, -24.98), 0.0, 2.2, 2.15, 5.35, true, false)
	# Locker alcove floor-to-ceiling window (x = -14.8, z = -24.98, IMG_6975)
	h.add_window(root, Vector3(-14.8, 0, -24.98), 0.0, 2.5, 2.95, 4.75, true, true)


func _build_doors_and_plaques() -> void:
	var root := Node3D.new()
	root.name = "DoorsAndPlaques_F2"
	add_child(root)

	# --- BACK CORRIDOR WALL (x = 13.69 & 13.93, facing +X -> PI/2) ---
	h.add_door(root, FLOOR_Y, Vector3(13.69, 0, 30.2), PI * 0.5, 1.0, "white_glass", "202 Класс (7-A)", false, 1.0, true)
	h.add_room_plaque(root, Vector3(13.81, FLOOR_Y + 1.95, 31.2), PI * 0.5, "202", "7-А КЛАСС", "green")

	h.add_door(root, FLOOR_Y, Vector3(13.69, 0, 23.5), PI * 0.5, 1.0, "white_glass", "203 Класс (7-B)", false, 1.0, true)
	h.add_room_plaque(root, Vector3(13.81, FLOOR_Y + 1.95, 24.5), PI * 0.5, "203", "7-B КЛАСС", "green")

	h.add_door(root, FLOOR_Y, Vector3(13.69, 0, 19.8), PI * 0.5, 0.95, "white_solid", "203a Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(13.81, FLOOR_Y + 1.95, 20.8), PI * 0.5, "203a", "КАБИНЕТ", "green")

	h.add_door(root, FLOOR_Y, Vector3(13.69, 0, 13.5), PI * 0.5, 1.0, "white_glass", "206 Класс (8-A)", false, 1.0, true)
	h.add_room_plaque(root, Vector3(13.81, FLOOR_Y + 1.95, 14.5), PI * 0.5, "206", "8-А КЛАСС", "green")

	h.add_door(root, FLOOR_Y, Vector3(13.69, 0, 4.0), PI * 0.5, 1.0, "white_glass", "207 Класс (8-B)", false, 1.0, true)
	h.add_room_plaque(root, Vector3(13.81, FLOOR_Y + 1.95, 5.0), PI * 0.5, "207", "8-B КЛАСС", "green")

	h.add_door(root, FLOOR_Y, Vector3(13.93, 0, -6.5), PI * 0.5, 1.0, "white_glass", "211 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(14.05, FLOOR_Y + 1.95, -5.5), PI * 0.5, "211", "КЛАСС", "green")

	h.add_door(root, FLOOR_Y, Vector3(13.93, 0, -21.0), PI * 0.5, 0.9, "white_solid", "WC 2эт (М)", false, 1.0, false, false)
	h.add_wc_plaque(root, Vector3(14.05, FLOOR_Y + 1.92, -20.25), PI * 0.5, "М", "WC", false, "green")

	h.add_door(root, FLOOR_Y, Vector3(13.93, 0, -24.8), PI * 0.5, 0.9, "white_solid", "WC 2эт (Ж)", false, 1.0, false, false)
	h.add_wc_plaque(root, Vector3(14.05, FLOOR_Y + 1.92, -25.55), PI * 0.5, "Ж", "WC", true, "green")

	h.add_door(root, FLOOR_Y, Vector3(13.93, 0, -29.0), PI * 0.5, 1.0, "white_glass", "213 8-С Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(14.05, FLOOR_Y + 1.95, -28.0), PI * 0.5, "213", "8-С КЛАСС", "green")

	# --- FRONT CORRIDOR WALL (x = 16.27 & 18.25, facing -X -> -PI/2) ---
	h.add_door(root, FLOOR_Y, Vector3(16.27, 0, 32.0), -PI * 0.5, 1.0, "white_solid", "201 Мед. пункт", false, 1.0)
	h.add_room_plaque(root, Vector3(16.15, FLOOR_Y + 1.95, 31.0), -PI * 0.5, "201", "МЕД. ПУНКТ\nMEDICAL", "green")

	h.add_door(root, FLOOR_Y, Vector3(16.27, 0, 20.2), -PI * 0.5, 1.0, "white_solid", "204 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(16.15, FLOOR_Y + 1.95, 19.2), -PI * 0.5, "204", "КАБИНЕТ", "green")

	h.add_door(root, FLOOR_Y, Vector3(16.27, 0, 11.2), -PI * 0.5, 1.0, "white_glass", "205 Класс (7-C)", false, 1.0, true)
	h.add_room_plaque(root, Vector3(16.15, FLOOR_Y + 1.95, 10.2), -PI * 0.5, "205", "7-C КЛАСС", "green")

	h.add_door(root, FLOOR_Y, Vector3(18.25, 0, 4.8), -PI * 0.5, 1.0, "white_solid", "208 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(18.13, FLOOR_Y + 1.95, 3.8), -PI * 0.5, "208", "КАБИНЕТ", "green")

	h.add_door(root, FLOOR_Y, Vector3(18.25, 0, -1.5), -PI * 0.5, 1.0, "white_solid", "209 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(18.13, FLOOR_Y + 1.95, -2.5), -PI * 0.5, "209", "КАБИНЕТ", "green")

	h.add_door(root, FLOOR_Y, Vector3(16.27, 0, -7.5), -PI * 0.5, 1.0, "white_glass", "210 Усулкана", false, 1.0, true)
	h.add_room_plaque(root, Vector3(16.15, FLOOR_Y + 1.95, -8.5), -PI * 0.5, "210", "УСУЛКАНА", "green")
	h.add_door(root, FLOOR_Y, Vector3(16.27, 0, -15.5), -PI * 0.5, 1.0, "white_glass", "210 Усулкана (выход 2)", false, 1.0)

	h.add_door(root, FLOOR_Y, Vector3(16.27, 0, -25.5), -PI * 0.5, 0.95, "white_solid", "212 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(16.15, FLOOR_Y + 1.95, -26.5), -PI * 0.5, "212", "КАБИНЕТ", "green")

	h.add_door(root, FLOOR_Y, Vector3(16.27, 0, -29.5), -PI * 0.5, 1.0, "white_glass", "214 9-А Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(16.15, FLOOR_Y + 1.95, -30.5), -PI * 0.5, "214", "9-А КЛАСС", "green")

	# --- 2ND FLOOR NORTH/LIBRARY WING ---
	h.add_door(root, FLOOR_Y, Vector3(-5.5, 0, -16.12), PI, 1.0, "white_glass", "215 Класс (9-B)", false, 1.0, true)
	h.add_room_plaque(root, Vector3(-4.45, FLOOR_Y + 1.95, -16.24), PI, "215", "9-B КЛАСС", "green")

	h.add_door(root, FLOOR_Y, Vector3(-5.5, 0, -18.40), 0.0, 1.0, "white_glass", "218 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(-6.55, FLOOR_Y + 1.95, -18.28), 0.0, "218", "КЛАСС", "green")

	h.add_door(root, FLOOR_Y, Vector3(-11.2, 0, -18.40), 0.0, 1.0, "white_solid", "217 PR Room", false, 1.0)
	h.add_room_plaque(root, Vector3(-12.25, FLOOR_Y + 1.95, -18.28), 0.0, "217", "PR ROOM", "green")

	# 216 Library Double Doors at end of corridor (x = -16.42, z = -17.25, IMG_6977)
	h.add_door(root, FLOOR_Y, Vector3(-16.42, 0, -17.25), PI * 0.5, 1.75, "white_double_solid", "216 Китепкана / Library", true, -1.0, false, true)
	h.add_room_plaque(root, Vector3(-16.30, FLOOR_Y + 1.95, -15.8), PI * 0.5, "216", "КИТЕПКАНА\nLIBRARY", "green")
	h.add_label(root, "TODAY A READER, TOMORROW A LEADER", Vector3(-16.28, FLOOR_Y + 2.58, -17.25), PI * 0.5, 0.0022, 24, Color(0.10, 0.22, 0.45), 2, Color.WHITE)


func _build_stairs_and_rails() -> void:
	var root := Node3D.new()
	root.name = "StairsAndRails_F2"
	add_child(root)

	# Guardrails around 1->2 stair landings arriving on 2nd floor
	h.add_guardrail(root, Vector3(8.8, FLOOR_Y, 0.2), Vector3(14.5, FLOOR_Y, 0.2))
	h.add_guardrail(root, Vector3(8.8, FLOOR_Y, -2.6), Vector3(14.5, FLOOR_Y, -2.6))
	h.add_guardrail(root, Vector3(19.2, FLOOR_Y, 27.3), Vector3(25.2, FLOOR_Y, 27.3))
	h.add_guardrail(root, Vector3(19.0, FLOOR_Y, -19.0), Vector3(23.2, FLOOR_Y, -19.0))

	# 2nd -> 3rd Left Staircase (rise 3.74m, y: 4.56 -> 8.30, aligned with StairCut_F3_Left)
	h.build_stair_flight(root, Vector3(19.2, FLOOR_Y, 24.1), Vector3(1, 0, 0), 1.45, 9, 1.87, 3.2)
	h.add_box(root, "F2_LeftLanding", Vector3(23.7, FLOOR_Y + 1.87, 24.9), Vector3(2.6, 0.18, 3.1), "stair_tread", 0.0, true)
	h.build_stair_flight(root, Vector3(22.4, FLOOR_Y + 1.87, 25.7), Vector3(-1, 0, 0), 1.45, 9, 1.87, 3.2)

	# 2nd -> 3rd Right Staircase (rise 3.74m, y: 4.56 -> 8.30, aligned with StairCut_F3_Right)
	h.build_stair_flight(root, Vector3(19.0, FLOOR_Y, -20.4), Vector3(1, 0, 0), 1.35, 8, 1.87, 2.5)
	h.add_box(root, "F2_RightLanding", Vector3(22.35, FLOOR_Y + 1.87, -21.2), Vector3(1.7, 0.18, 3.0), "stair_tread", 0.0, true)
	h.build_stair_flight(root, Vector3(21.5, FLOOR_Y + 1.87, -22.0), Vector3(-1, 0, 0), 1.35, 8, 1.87, 2.5)


func _build_corridor_details() -> void:
	var root := Node3D.new()
	root.name = "CorridorDetails_F2"
	add_child(root)

	# Teacher Portrait Gallery in 2nd-floor central hall (IMG_6985, 6986, 6987) - NO foyer items!
	for r in 3:
		for c in 8:
			var px := 14.3 + c * 0.48
			var py := FLOOR_Y + 1.68 + r * 0.44
			h.add_box(root, "PortraitFrame_%d_%d" % [r, c], Vector3(px, py, 7.88), Vector3(0.36, 0.28, 0.02), "dark_frame")
			h.add_box(root, "PortraitInner_%d_%d" % [r, c], Vector3(px, py, 7.865), Vector3(0.32, 0.24, 0.01), "door_white")
	for c in 5:
		for r in 3:
			var pz := 5.2 + c * 0.48
			var py := FLOOR_Y + 1.68 + r * 0.44
			h.add_box(root, "SidePortrait_%d_%d" % [r, c], Vector3(18.14, py, pz), Vector3(0.02, 0.28, 0.36), "dark_frame")
			h.add_box(root, "SidePortraitIn_%d_%d" % [r, c], Vector3(18.125, py, pz), Vector3(0.01, 0.24, 0.32), "door_white")

	# Corridor kept free of plants per request; student lockers & portrait boards below

	# White Student Lockers (7-A..9-B) in the 2nd floor locker alcove (IMG_6975, 6978, 6979, 6981)
	var labels_left: Array[String] = ["7-A", "7-B"]
	for i in 2:
		var lz := -23.5 + i * 1.4
		h.add_box(root, "LockerL_%d" % i, Vector3(-13.65, FLOOR_Y + 1.05, lz), Vector3(0.55, 2.1, 1.3), "door_white", 0.0, true)
		h.add_box(root, "LockerBadgeL_%d" % i, Vector3(-13.94, FLOOR_Y + 1.75, lz), Vector3(0.02, 0.14, 0.36), "akylman_blue")
		h.add_label(root, labels_left[i], Vector3(-13.96, FLOOR_Y + 1.75, lz), -PI * 0.5, 0.0022, 26, Color.WHITE)

	var labels_right: Array[String] = ["7-C", "8-A", "8-B", "8-C", "9-B", "9-A"]
	for i in 6:
		var lz := -24.1 + i * 0.92
		h.add_box(root, "LockerR_%d" % i, Vector3(-16.05, FLOOR_Y + 1.05, lz), Vector3(0.55, 2.1, 0.88), "door_white", 0.0, true)
		h.add_box(root, "LockerBadgeR_%d" % i, Vector3(-15.76, FLOOR_Y + 1.75, lz), Vector3(0.02, 0.14, 0.32), "akylman_blue")
		h.add_label(root, labels_right[i], Vector3(-15.74, FLOOR_Y + 1.75, lz), PI * 0.5, 0.002, 24, Color.WHITE)

	# Student portrait glass boards in 2nd-floor corridor (IMG_6972, 6982)
	h.add_box(root, "StudentBoard_8C", Vector3(14.04, FLOOR_Y + 1.75, -31.8), Vector3(0.04, 1.15, 2.6), "glass_clear")
	h.add_box(root, "StudentBoard_9A", Vector3(16.16, FLOOR_Y + 1.75, -31.8), Vector3(0.04, 1.15, 2.6), "glass_clear")


func _build_room_interiors_and_labels() -> void:
	var root := Node3D.new()
	root.name = "RoomInteriorsAndLabels_F2"
	add_child(root)

	# Classrooms desks & library bookshelves
	for rc in [
		Vector3(10.8, 0, 32.5), Vector3(10.8, 0, 25.5), Vector3(10.8, 0, 15.2),
		Vector3(10.8, 0, 6.5), Vector3(21.0, 0, 13.5), Vector3(10.8, 0, -9.0),
		Vector3(10.8, 0, -31.8), Vector3(21.0, 0, -32.2), Vector3(-2.5, 0, -12.5),
		Vector3(-2.5, 0, -21.8)
	]:
		for dx in [-1.4, 0.8]:
			for dz in [-1.5, 0.0, 1.5]:
				h.add_box(root, "Desk_F2", rc + Vector3(dx, FLOOR_Y + 0.37, dz), Vector3(1.05, 0.74, 0.58), "door_white", 0.0, true)

	# 216 Library bookshelves
	for bx in [-22.5, -20.5, -18.5]:
		h.add_box(root, "BookShelf", Vector3(bx, FLOOR_Y + 1.0, -12.5), Vector3(0.45, 2.0, 3.6), "oak_wood", 0.0, true)

	var rooms: Array = [
		[Vector3(21.0, FLOOR_Y + 2.8, 32.5), "201 МЕД. ПУНКТ\nMedical Room"],
		[Vector3(10.8, FLOOR_Y + 2.8, 32.5), "202 КЛАСС (7-A)"],
		[Vector3(10.8, FLOOR_Y + 2.8, 25.5), "203 КЛАСС (7-B)"],
		[Vector3(10.8, FLOOR_Y + 2.8, 20.2), "203a КАБИНЕТ"],
		[Vector3(21.0, FLOOR_Y + 2.8, 20.2), "204 КАБИНЕТ"],
		[Vector3(21.0, FLOOR_Y + 2.8, 13.5), "205 КЛАСС (7-C)"],
		[Vector3(10.8, FLOOR_Y + 2.8, 15.2), "206 КЛАСС (8-A)"],
		[Vector3(10.8, FLOOR_Y + 2.8, 6.5), "207 КЛАСС (8-B)"],
		[Vector3(22.0, FLOOR_Y + 2.8, 4.8), "208 КАБИНЕТ"],
		[Vector3(22.0, FLOOR_Y + 2.8, -1.5), "209 КАБИНЕТ"],
		[Vector3(21.0, FLOOR_Y + 2.8, -11.2), "210 УСУЛКАНА\nMethodical Room"],
		[Vector3(10.8, FLOOR_Y + 2.8, -9.0), "211 КЛАСС"],
		[Vector3(10.8, FLOOR_Y + 2.8, -22.5), "WC 2 ЭТАЖ\nСанузел"],
		[Vector3(21.0, FLOOR_Y + 2.8, -25.5), "212 КАБИНЕТ"],
		[Vector3(10.8, FLOOR_Y + 2.8, -31.8), "213 8-С КЛАСС"],
		[Vector3(21.0, FLOOR_Y + 2.8, -32.2), "214 9-А КЛАСС"],
		[Vector3(-2.5, FLOOR_Y + 2.8, -12.5), "215 КЛАСС (9-B)"],
		[Vector3(-20.0, FLOOR_Y + 2.8, -14.5), "216 КИТЕПКАНА\nLibrary"],
		[Vector3(-11.0, FLOOR_Y + 2.8, -21.8), "217 PR ROOM"],
		[Vector3(-2.5, FLOOR_Y + 2.8, -21.8), "218 КЛАСС"],
		[Vector3(-14.8, FLOOR_Y + 2.8, -21.8), "ШКАФЧИКИ\nStudent Lockers"],
		[Vector3(16.0, FLOOR_Y + 2.8, 1.5), "ХОЛЛ 2 ЭТАЖА\nГалерея учителей"],
	]
	for r in rooms:
		h.add_label(root, r[1], r[0], 0.0, 0.005, 36, Color(0.08, 0.24, 0.16), 6, Color.WHITE, true)
