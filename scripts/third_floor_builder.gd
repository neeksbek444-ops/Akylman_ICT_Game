@tool
extends Node3D

# Builds the 3rd-floor interior design (matching 1st/2nd floor corridors),
# distinct 3rd-floor room/door layout per the 3rd-floor plan, blue 3xx plaques, and roof.

const FLOOR_Y := 8.30
const CEIL_Y := 11.62
const FloorHelpersScript := preload("res://scripts/floor_helpers.gd")

var h: FloorHelpersScript


func _ready() -> void:
	for child in get_children():
		child.queue_free()
	h = FloorHelpersScript.new()
	h.init_shared()
	_build_ceilings_roof_and_lights()
	_build_wall_finishes()
	_build_windows()
	_build_doors_and_plaques()
	_build_rails_and_corridor_details()
	_build_room_interiors_and_labels()


func _build_ceilings_roof_and_lights() -> void:
	var root := Node3D.new()
	root.name = "CeilingsRoofLights_F3"
	add_child(root)

	# 3rd-floor Armstrong drop ceiling + flat top roof slab
	h.add_box(root, "Ceil_F3_Spine", Vector3(16.7, CEIL_Y, -0.6), Vector3(17.9, 0.04, 73.0), "ceiling_grid")
	h.add_box(root, "Ceil_F3_NorthWing", Vector3(-8.4, CEIL_Y, -17.0), Vector3(32.0, 0.04, 15.8), "ceiling_grid")
	h.add_box(root, "Roof_F3_Spine", Vector3(16.7, 11.88, -0.6), Vector3(18.6, 0.36, 73.8), "roof_gray", 0.0, true)
	h.add_box(root, "Roof_F3_NorthWing", Vector3(-8.4, 11.88, -17.0), Vector3(32.8, 0.36, 16.4), "roof_gray", 0.0, true)

	# Pitched gable roof over Conference Hall wing (as shown on 3rd-floor plan!)
	var r1: MeshInstance3D = h.add_box(root, "ConfRoofSlopeA", Vector3(-8.0, 10.6, 17.5), Vector3(31.6, 0.25, 8.6), "roof_gray", 0.0, true)
	r1.rotation.x = deg_to_rad(18.0)
	var r2: MeshInstance3D = h.add_box(root, "ConfRoofSlopeB", Vector3(-8.0, 10.6, 25.5), Vector3(31.6, 0.25, 8.6), "roof_gray", 0.0, true)
	r2.rotation.x = deg_to_rad(-18.0)
	h.add_box(root, "ConfRoofFlat", Vector3(-8.0, 8.48, 21.5), Vector3(31.2, 0.28, 15.8), "roof_gray", 0.0, true)

	# Ventilation ducts along 3rd floor corridors
	for z in [-31.0, -21.0, -10.0, 12.0, 21.0, 31.0]:
		h.add_box(root, "Duct_F3_%d" % int(z), Vector3(15.0, CEIL_Y - 0.16, float(z)), Vector3(2.4, 0.24, 0.42), "duct_white")
	for x in [-14.0, -6.0, 2.0]:
		h.add_box(root, "Duct_F3W_%d" % int(x), Vector3(float(x), CEIL_Y - 0.16, -17.25), Vector3(0.40, 0.24, 2.2), "duct_white")

	# Square LED lights + OmniLights
	var spots: Array[Vector3] = []
	for z in range(-34, 35, 4):
		spots.append(Vector3(15.0, CEIL_Y - 0.03, float(z)))
	for x in range(-22, 13, 4):
		spots.append(Vector3(float(x), CEIL_Y - 0.03, -17.25))
	var room_pts: Array[Vector3] = [
		Vector3(10.8, CEIL_Y - 0.03, 31.8), Vector3(10.8, CEIL_Y - 0.03, 20.5),
		Vector3(10.8, CEIL_Y - 0.03, 12.0), Vector3(21.0, CEIL_Y - 0.03, 32.8),
		Vector3(21.0, CEIL_Y - 0.03, 16.5), Vector3(10.8, CEIL_Y - 0.03, -0.8),
		Vector3(22.0, CEIL_Y - 0.03, 5.0), Vector3(22.0, CEIL_Y - 0.03, -1.0),
		Vector3(10.8, CEIL_Y - 0.03, -8.5), Vector3(21.0, CEIL_Y - 0.03, -10.5),
		Vector3(10.8, CEIL_Y - 0.03, -32.2), Vector3(21.0, CEIL_Y - 0.03, -32.2),
		Vector3(-19.0, CEIL_Y - 0.03, -12.5), Vector3(-9.0, CEIL_Y - 0.03, -12.5),
		Vector3(1.5, CEIL_Y - 0.03, -12.5), Vector3(-19.5, CEIL_Y - 0.03, -21.8),
		Vector3(-3.5, CEIL_Y - 0.03, -21.8),
	]
	spots.append_array(room_pts)

	var idx := 0
	for p in spots:
		h.add_box(root, "LED_F3_%d" % idx, p, Vector3(0.60, 0.03, 0.60), "led_light")
		if idx % 2 == 0 or idx >= 24:
			var l := OmniLight3D.new()
			l.name = "Light_F3_%d" % idx
			l.position = p - Vector3(0, 0.25, 0)
			l.light_color = Color(0.98, 0.98, 0.96)
			l.light_energy = 1.35
			l.omni_range = 10.0
			l.shadow_enabled = false
			root.add_child(l)
		idx += 1


func _build_wall_finishes() -> void:
	var root := Node3D.new()
	root.name = "WallFinishes_F3"
	add_child(root)

	# Back corridor wall x = 13.8
	h.add_segmented_wall_trim(root, FLOOR_Y, "z", 13.8, -37.0, 35.8, 1.0, [
		[-29.0, 1.15], [-24.5, 1.05], [-20.5, 1.05], [-15.8, 5.2],
		[-5.5, 1.15], [1.0, 1.15], [9.0, 1.15], [18.0, 1.15],
		[26.5, 1.15], [29.0, 1.15]
	])

	# Front corridor wall x = 16.3
	h.add_segmented_wall_trim(root, FLOOR_Y, "z", 16.3, 8.0, 35.8, -1.0, [
		[12.8, 1.15], [25.9, 6.8], [30.8, 1.15]
	])
	h.add_segmented_wall_trim(root, FLOOR_Y, "z", 16.3, -37.0, -4.0, -1.0, [
		[-29.0, 1.15], [-26.0, 1.15], [-20.8, 6.2], [-6.5, 1.15]
	])

	# Front-center offices wall x = 18.2 (z: -4.0..+8.0)
	h.add_segmented_wall_trim(root, FLOOR_Y, "z", 18.2, -4.0, 8.0, -1.0, [
		[0.5, 1.15], [3.5, 1.15]
	])
	h.add_wainscot_segment(root, FLOOR_Y, Vector3(13.9, 0, -4.0), Vector3(18.1, 0, -4.0), "z", 1.0)
	h.add_wainscot_segment(root, FLOOR_Y, Vector3(13.9, 0, 8.0), Vector3(18.1, 0, 8.0), "z", -1.0)

	# North wing corridor (z = -16.0 and z = -18.5)
	h.add_segmented_wall_trim(root, FLOOR_Y, "x", -16.0, -24.3, 13.8, -1.0, [
		[-15.5, 1.15], [-5.5, 1.15], [5.5, 1.15], [9.0, 4.0]
	])
	h.add_segmented_wall_trim(root, FLOOR_Y, "x", -18.5, -24.3, 13.8, 1.0, [
		[-16.0, 1.15], [-12.8, 1.15], [2.0, 1.15], [5.5, 1.15], [9.0, 4.0]
	])


func _build_windows() -> void:
	var root := Node3D.new()
	root.name = "Windows_F3"
	add_child(root)

	for z in [32.5, 19.5, 14.5, 5.2, -1.0, -8.5, -13.5, -26.0, -30.5, -34.5]:
		h.add_window(root, Vector3(25.81, 0, float(z)), -PI * 0.5, 2.2, 2.15, 9.1, true, false)

	h.add_window(root, Vector3(25.81, 0, 25.9), -PI * 0.5, 2.8, 2.5, 8.9, true, true)
	h.add_window(root, Vector3(25.81, 0, -20.8), -PI * 0.5, 2.8, 2.5, 8.9, true, true)

	for x in [10.8, 21.0]:
		h.add_window(root, Vector3(float(x), 0, 36.07), PI, 2.4, 2.15, 9.1, true, false)
		h.add_window(root, Vector3(float(x), 0, -37.29), 0.0, 2.4, 2.15, 9.1, true, false)

	for x in [-20.0, -16.0, -9.0, -1.0, 3.5]:
		h.add_window(root, Vector3(float(x), 0, -9.0), PI, 2.2, 2.15, 9.1, true, false)
		h.add_window(root, Vector3(float(x), 0, -24.98), 0.0, 2.2, 2.15, 9.1, true, false)


func _build_doors_and_plaques() -> void:
	var root := Node3D.new()
	root.name = "DoorsAndPlaques_F3"
	add_child(root)

	# --- BACK CORRIDOR WALL (x = 13.8, facing +X -> PI/2) ---
	h.add_door(root, FLOOR_Y, Vector3(13.8, 0, 29.0), PI * 0.5, 1.0, "white_glass", "301 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(13.92, FLOOR_Y + 1.95, 30.0), PI * 0.5, "301", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(13.8, 0, 26.5), PI * 0.5, 0.95, "white_solid", "302 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(13.92, FLOOR_Y + 1.95, 25.5), PI * 0.5, "302", "КАБИНЕТ", "blue")

	h.add_door(root, FLOOR_Y, Vector3(13.8, 0, 18.0), PI * 0.5, 1.0, "white_glass", "303 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(13.92, FLOOR_Y + 1.95, 19.0), PI * 0.5, "303", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(13.8, 0, 9.0), PI * 0.5, 1.0, "white_glass", "304 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(13.92, FLOOR_Y + 1.95, 10.0), PI * 0.5, "304", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(13.8, 0, 1.0), PI * 0.5, 1.0, "white_solid", "307 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(13.92, FLOOR_Y + 1.95, 0.0), PI * 0.5, "307", "КАБИНЕТ", "blue")

	h.add_door(root, FLOOR_Y, Vector3(13.8, 0, -5.5), PI * 0.5, 1.0, "white_glass", "310 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(13.92, FLOOR_Y + 1.95, -6.5), PI * 0.5, "310", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(13.8, 0, -20.5), PI * 0.5, 0.9, "white_solid", "WC 3эт (М)", false, 1.0, false, false)
	h.add_wc_plaque(root, Vector3(13.92, FLOOR_Y + 1.92, -19.75), PI * 0.5, "М", "WC", false, "blue")

	h.add_door(root, FLOOR_Y, Vector3(13.8, 0, -24.5), PI * 0.5, 0.9, "white_solid", "WC 3эт (Ж)", false, 1.0, false, false)
	h.add_wc_plaque(root, Vector3(13.92, FLOOR_Y + 1.92, -25.25), PI * 0.5, "Ж", "WC", true, "blue")

	h.add_door(root, FLOOR_Y, Vector3(13.8, 0, -29.0), PI * 0.5, 1.0, "white_glass", "312 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(13.92, FLOOR_Y + 1.95, -30.0), PI * 0.5, "312", "КЛАСС", "blue")

	# --- FRONT CORRIDOR WALL (x = 16.3 & 18.2, facing -X -> -PI/2) ---
	h.add_door(root, FLOOR_Y, Vector3(16.3, 0, 30.8), -PI * 0.5, 1.0, "white_solid", "305 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(16.18, FLOOR_Y + 1.95, 31.8), -PI * 0.5, "305", "КАБИНЕТ", "blue")

	h.add_door(root, FLOOR_Y, Vector3(16.3, 0, 12.8), -PI * 0.5, 1.0, "white_glass", "306 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(16.18, FLOOR_Y + 1.95, 13.8), -PI * 0.5, "306", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(18.2, 0, 3.5), -PI * 0.5, 1.0, "white_solid", "308 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(18.08, FLOOR_Y + 1.95, 4.5), -PI * 0.5, "308", "КАБИНЕТ", "blue")

	h.add_door(root, FLOOR_Y, Vector3(18.2, 0, 0.5), -PI * 0.5, 1.0, "white_solid", "309 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(18.08, FLOOR_Y + 1.95, -0.5), -PI * 0.5, "309", "КАБИНЕТ", "blue")

	h.add_door(root, FLOOR_Y, Vector3(16.3, 0, -6.5), -PI * 0.5, 1.0, "white_glass", "311 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(16.18, FLOOR_Y + 1.95, -7.5), -PI * 0.5, "311", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(16.3, 0, -26.0), -PI * 0.5, 0.95, "white_solid", "313 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(16.18, FLOOR_Y + 1.95, -25.0), -PI * 0.5, "313", "КАБИНЕТ", "blue")

	h.add_door(root, FLOOR_Y, Vector3(16.3, 0, -29.0), -PI * 0.5, 1.0, "white_glass", "314 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(16.18, FLOOR_Y + 1.95, -30.0), -PI * 0.5, "314", "КЛАСС", "blue")

	# --- 3RD FLOOR NORTH WING (3 classrooms on left, 2 classrooms + 1 cab + 1 cab on right) ---
	h.add_door(root, FLOOR_Y, Vector3(-15.5, 0, -16.0), PI, 1.0, "white_glass", "315 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(-16.55, FLOOR_Y + 1.95, -16.12), PI, "315", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(-5.5, 0, -16.0), PI, 1.0, "white_glass", "316 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(-6.55, FLOOR_Y + 1.95, -16.12), PI, "316", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(5.5, 0, -16.0), PI, 1.0, "white_glass", "317 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(4.45, FLOOR_Y + 1.95, -16.12), PI, "317", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(-16.0, 0, -18.5), 0.0, 1.0, "white_glass", "318 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(-17.05, FLOOR_Y + 1.95, -18.38), 0.0, "318", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(-12.8, 0, -18.5), 0.0, 0.95, "white_solid", "319 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(-11.75, FLOOR_Y + 1.95, -18.38), 0.0, "319", "КАБИНЕТ", "blue")

	h.add_door(root, FLOOR_Y, Vector3(2.0, 0, -18.5), 0.0, 1.0, "white_glass", "320 Класс", false, 1.0, true)
	h.add_room_plaque(root, Vector3(0.95, FLOOR_Y + 1.95, -18.38), 0.0, "320", "КЛАСС", "blue")

	h.add_door(root, FLOOR_Y, Vector3(5.5, 0, -18.5), 0.0, 0.95, "white_solid", "321 Кабинет", false, 1.0)
	h.add_room_plaque(root, Vector3(4.45, FLOOR_Y + 1.95, -18.38), 0.0, "321", "КАБИНЕТ", "blue")


func _build_rails_and_corridor_details() -> void:
	var root := Node3D.new()
	root.name = "CorridorDetails_F3"
	add_child(root)

	# Safety guardrails around 2->3 stairwells on 3rd floor
	h.add_guardrail(root, Vector3(19.2, FLOOR_Y, 27.3), Vector3(25.2, FLOOR_Y, 27.3))
	h.add_guardrail(root, Vector3(19.0, FLOOR_Y, -19.0), Vector3(23.2, FLOOR_Y, -19.0))

	# Fire cabinets matching 1st/2nd floor corridors (no corridor flowers)
	for fp in [Vector3(16.18, FLOOR_Y + 1.2, 16.0), Vector3(16.18, FLOOR_Y + 1.2, -14.0)]:
		h.add_box(root, "FireBox_F3", fp, Vector3(0.16, 0.70, 0.56), "fire_red")


func _build_room_interiors_and_labels() -> void:
	var root := Node3D.new()
	root.name = "RoomInteriorsAndLabels_F3"
	add_child(root)

	for rc in [
		Vector3(10.8, 0, 31.8), Vector3(10.8, 0, 20.5), Vector3(10.8, 0, 12.0),
		Vector3(21.0, 0, 16.5), Vector3(10.8, 0, -8.5), Vector3(21.0, 0, -10.5),
		Vector3(10.8, 0, -32.2), Vector3(21.0, 0, -32.2), Vector3(-19.0, 0, -12.5),
		Vector3(-9.0, 0, -12.5), Vector3(1.5, 0, -12.5), Vector3(-19.5, 0, -21.8),
		Vector3(-3.5, 0, -21.8)
	]:
		for dx in [-1.4, 0.8]:
			for dz in [-1.5, 0.0, 1.5]:
				h.add_box(root, "Desk_F3", rc + Vector3(dx, FLOOR_Y + 0.37, dz), Vector3(1.05, 0.74, 0.58), "door_white", 0.0, true)

	var rooms: Array = [
		[Vector3(10.8, FLOOR_Y + 2.8, 31.8), "301 КЛАСС"],
		[Vector3(10.8, FLOOR_Y + 2.8, 26.0), "302 КАБИНЕТ"],
		[Vector3(10.8, FLOOR_Y + 2.8, 20.5), "303 КЛАСС"],
		[Vector3(10.8, FLOOR_Y + 2.8, 12.0), "304 КЛАСС"],
		[Vector3(21.0, FLOOR_Y + 2.8, 32.8), "305 КАБИНЕТ"],
		[Vector3(21.0, FLOOR_Y + 2.8, 16.5), "306 КЛАСС"],
		[Vector3(10.8, FLOOR_Y + 2.8, -0.8), "307 КАБИНЕТ"],
		[Vector3(22.0, FLOOR_Y + 2.8, 5.0), "308 КАБИНЕТ"],
		[Vector3(22.0, FLOOR_Y + 2.8, -1.0), "309 КАБИНЕТ"],
		[Vector3(10.8, FLOOR_Y + 2.8, -8.5), "310 КЛАСС"],
		[Vector3(21.0, FLOOR_Y + 2.8, -10.5), "311 КЛАСС"],
		[Vector3(10.8, FLOOR_Y + 2.8, -22.5), "WC 3 ЭТАЖ\nСанузел"],
		[Vector3(10.8, FLOOR_Y + 2.8, -32.2), "312 КЛАСС"],
		[Vector3(21.0, FLOOR_Y + 2.8, -26.0), "313 КАБИНЕТ"],
		[Vector3(21.0, FLOOR_Y + 2.8, -32.2), "314 КЛАСС"],
		[Vector3(-19.0, FLOOR_Y + 2.8, -12.5), "315 КЛАСС"],
		[Vector3(-9.0, FLOOR_Y + 2.8, -12.5), "316 КЛАСС"],
		[Vector3(1.5, FLOOR_Y + 2.8, -12.5), "317 КЛАСС"],
		[Vector3(-19.5, FLOOR_Y + 2.8, -21.8), "318 КЛАСС"],
		[Vector3(-12.8, FLOOR_Y + 2.8, -21.8), "319 КАБИНЕТ"],
		[Vector3(-3.5, FLOOR_Y + 2.8, -21.8), "320 КЛАСС"],
		[Vector3(5.5, FLOOR_Y + 2.8, -21.8), "321 КАБИНЕТ"],
		[Vector3(16.0, FLOOR_Y + 2.8, 1.5), "ХОЛЛ 3 ЭТАЖА\nMain Hall"],
	]
	for r in rooms:
		h.add_label(root, r[1], r[0], 0.0, 0.005, 36, Color(0.08, 0.18, 0.42), 6, Color.WHITE, true)
