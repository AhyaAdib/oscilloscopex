class_name CS4125A3DBuilder
extends RefCounted

const COL_CABINET := Color(0.74, 0.73, 0.70, 1.0)
const COL_FACEPLATE := Color(0.83, 0.82, 0.78, 1.0)
const COL_BEZEL := Color(0.76, 0.75, 0.71, 1.0)
const COL_RECESSED := Color(0.69, 0.68, 0.64, 1.0)
const COL_SKY_BLUE := Color(0.34, 0.62, 0.88, 1.0)
const COL_KNOB := Color(0.85, 0.84, 0.80, 1.0)
const COL_KNOB_CAP := Color(0.75, 0.74, 0.70, 1.0)
const COL_METAL_BNC := Color(0.84, 0.86, 0.89, 1.0)
const COL_INK := Color(0.09, 0.10, 0.12, 1.0)

const VOLTS_LABELS := ["5mV", "10mV", "20mV", "50mV", "0.1V", "0.2V", "0.5V", "1V", "2V", "5V"]
const VOLTS_DIAL_NUMS := ["5", "2", "1", ".5", ".2", ".1", "50", "20", "10", "5"]
const TIME_LABELS := [
	"0.2us", "0.5us", "1us", "2us", "5us",
	"10us", "20us", "50us", "0.1ms", "0.2ms",
	"0.5ms", "1ms", "2ms", "5ms", "10ms",
	"20ms", "50ms", "0.1s", "0.2s", "0.5s"
]
const TIME_DIAL_NUMS := [
	".5", ".2", ".1", "50", "20", "10", "5", "2", "1",
	".5", ".2", ".1", "50", "20", "10", "5", "2"
]

static func build_oscilloscope(parent: Node, crt_texture: ViewportTexture) -> Dictionary:
	var root := Node3D.new()
	root.name = "Kenwood_CS4125A"
	root.position = Vector3(0.01, 0.0, -0.08)
	parent.add_child(root)

	var interactables: Array[Dictionary] = []
	var snap_targets := {}

	# Full-scale 1:1 KENWOOD CS-4125A chassis dimensions so zero controls or labels overlap
	var W := 0.436
	var H := 0.186
	var D := 0.440
	var fz := D * 0.5
	var rz := -D * 0.5

	# 1. Warm-Grey Painted Steel Cabinet + Dual 11x9 Top Vent Grids + Warning Sticker + Strap Handle
	_add_box(root, "Cabinet", Vector3(W, H, D - 0.012), Vector3(0.0, H * 0.5 + 0.012, -0.002), _mat(COL_CABINET, 0.52, 0.20))

	_add_box(root, "TopWarnBody", Vector3(0.088, 0.0012, 0.135), Vector3(-0.145, H + 0.0128, 0.115), _mat(Color(0.94, 0.93, 0.87), 0.45, 0.0))
	_add_box(root, "TopWarnStripe", Vector3(0.012, 0.0014, 0.135), Vector3(-0.106, H + 0.0129, 0.115), _mat(Color(0.90, 0.76, 0.14), 0.45, 0.0))
	var warn_lbl := _add_label_3d(root, "WARNING\nHIGH VOLTAGE INSIDE\nKENWOOD CS-4125A", Vector3(-0.148, H + 0.0138, 0.115), 9, COL_INK)
	warn_lbl.outline_size = 0
	warn_lbl.rotation.x = -PI * 0.5

	var chrome_mat := _mat(COL_METAL_BNC, 0.22, 0.88)
	_add_box(root, "HandleCapL", Vector3(0.030, 0.014, 0.026), Vector3(-0.098, H + 0.019, 0.010), chrome_mat)
	_add_box(root, "HandleCapR", Vector3(0.030, 0.014, 0.026), Vector3(0.098, H + 0.019, 0.010), chrome_mat)
	_add_box(root, "HandleStrap", Vector3(0.180, 0.009, 0.020), Vector3(0.0, H + 0.027, 0.010), _mat(COL_KNOB, 0.55, 0.05))

	var hole_mat := _mat(Color(0.12, 0.13, 0.14), 0.85, 0.1)
	for side_s in [-1.0, 1.0]:
		for gx in range(11):
			for gz in range(9):
				_add_box(root, "VentHole", Vector3(0.0038, 0.002, 0.0038), Vector3(side_s * (0.042 + gx * 0.011), H + 0.0122, -0.065 - gz * 0.012), hole_mat)

	var foot_mat := _mat(Color(0.14, 0.14, 0.15), 0.85, 0.0)
	for fx in [-0.175, 0.175]:
		for fz_p in [-0.165, 0.165]:
			_add_cyl(root, "Foot", 0.017, 0.012, Vector3(fx, 0.006, fz_p), Vector3.ZERO, foot_mat)

	# 2. Black Anodized Rear Panel + 4 Multi-Fin Ribbed Grey Corner Bumpers
	_add_box(root, "RearAnodizedPanel", Vector3(W - 0.010, H - 0.006, 0.005), Vector3(0.0, H * 0.5 + 0.012, rz + 0.004), _mat(Color(0.11, 0.12, 0.13), 0.42, 0.65))
	var bumper_mat := _mat(Color(0.54, 0.54, 0.49), 0.65, 0.04)
	for bx in [-1.0, 1.0]:
		for by in [0.030, H - 0.004]:
			var b_grp := Node3D.new()
			b_grp.position = Vector3(bx * (W * 0.5 - 0.026), by, rz - 0.012)
			root.add_child(b_grp)
			for fin in range(4):
				_add_box(b_grp, "Fin", Vector3(0.038, 0.030, 0.0050), Vector3(0, 0, -fin * 0.0082), bumper_mat)
			_add_box(b_grp, "RibSpine", Vector3(0.018, 0.028, 0.034), Vector3(bx * 0.009, 0, -0.012), bumper_mat)

	var rear_ch1 := _add_bnc_jack(root, "REAR_CH1_OUT", Vector3(-0.072, 0.138, rz + 0.001), 0.90)
	rear_ch1.rotation.y = PI
	var rear_z := _add_bnc_jack(root, "REAR_Z_AXIS", Vector3(0.022, 0.138, rz + 0.001), 0.90)
	rear_z.rotation.y = PI
	var r_lbl := _add_label_3d(root, "CH 1 OUTPUT      Z.AXIS INPUT (42V PK MAX)\nSERIAL: 6090036   SELECTOR: 220V   50/60Hz MAX 30W\nKENWOOD TMI CORPORATION   MADE IN CHINA", Vector3(-0.015, 0.086, rz + 0.0005), 12, Color(0.88, 0.90, 0.92))
	r_lbl.rotation.y = PI

	# 3. Cream-Beige Front Panel & Left CRT Viewing Hood
	_add_box(root, "FrontFaceplate", Vector3(W, H + 0.006, 0.010), Vector3(0.0, H * 0.5 + 0.012, fz - 0.002), _mat(COL_FACEPLATE, 0.50, 0.05))
	# Recessed upper Trigger/Mode deck & lower-left CRT strip
	_add_box(root, "TopDeckRecess", Vector3(0.256, 0.044, 0.002), Vector3(0.080, 0.162, fz + 0.0032), _mat(COL_RECESSED, 0.60, 0.05))
	_add_box(root, "BotStripRecess", Vector3(0.164, 0.028, 0.002), Vector3(-0.128, 0.028, fz + 0.0032), _mat(COL_RECESSED, 0.60, 0.05))

	var crt_cx := -0.128
	var crt_cy := 0.118
	var crt_w := 0.136
	var crt_h := 0.110
	var bezel_mat := _mat(COL_BEZEL, 0.48, 0.06)
	_add_box(root, "CRTTopHood", Vector3(crt_w + 0.026, 0.022, 0.016), Vector3(crt_cx, crt_cy + crt_h * 0.5 + 0.010, fz + 0.005), bezel_mat)
	_add_box(root, "CRTBotHood", Vector3(crt_w + 0.026, 0.014, 0.016), Vector3(crt_cx, crt_cy - crt_h * 0.5 - 0.006, fz + 0.005), bezel_mat)
	_add_box(root, "CRTLeftHood", Vector3(0.014, crt_h + 0.032, 0.016), Vector3(crt_cx - crt_w * 0.5 - 0.006, crt_cy + 0.001, fz + 0.005), bezel_mat)
	_add_box(root, "CRTRightHood", Vector3(0.014, crt_h + 0.032, 0.016), Vector3(crt_cx + crt_w * 0.5 + 0.006, crt_cy + 0.001, fz + 0.005), bezel_mat)

	_add_label_3d(root, "KENWOOD", Vector3(crt_cx - 0.054, crt_cy + crt_h * 0.5 + 0.011, fz + 0.0138), 22, COL_INK)
	_add_label_3d(root, "20MHz OSCILLOSCOPE", Vector3(crt_cx + 0.007, crt_cy + crt_h * 0.5 + 0.010, fz + 0.0138), 11, COL_INK)
	_add_label_3d(root, "CS-4125A", Vector3(crt_cx + 0.055, crt_cy + crt_h * 0.5 + 0.011, fz + 0.0138), 18, COL_INK)

	# Dark-Teal Balanced CRT Screen
	var crt_mesh := QuadMesh.new()
	crt_mesh.size = Vector2(crt_w, crt_h)
	var crt_mat := StandardMaterial3D.new()
	crt_mat.albedo_texture = crt_texture
	crt_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	crt_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	crt_mat.emission_enabled = false
	var crt_inst := MeshInstance3D.new()
	crt_inst.name = "CRTScreenMesh"
	crt_inst.mesh = crt_mesh
	crt_inst.material_override = crt_mat
	crt_inst.position = Vector3(crt_cx, crt_cy, fz + 0.0038)
	root.add_child(crt_inst)

	# 4. BOTTOM-LEFT CRT CONTROL STRIP (POWER, LED, CAL, TRACE ROTA, FOCUS, INTEN, GND)
	_add_label_3d(root, "POWER", Vector3(-0.190, 0.036, fz + 0.0044), 12, COL_INK)
	var pwr_btn := _add_push_button(root, "power_on", "POWER (1 / 0)", Vector3(-0.190, 0.025, fz + 0.004), interactables)
	_add_label_3d(root, "1 / 0", Vector3(-0.190, 0.015, fz + 0.0044), 10, COL_INK)

	var led_mat := _mat(Color(0.16, 0.98, 0.42, 1.0), 0.25, 0.0)
	led_mat.emission_enabled = true
	led_mat.emission = Color(0.16, 0.98, 0.42, 1.0)
	led_mat.emission_energy_multiplier = 2.2
	_add_cyl(root, "PowerPilotLED", 0.0026, 0.004, Vector3(-0.171, 0.025, fz + 0.004), Vector3(PI * 0.5, 0, 0), led_mat)

	_add_label_3d(root, "CAL", Vector3(-0.153, 0.036, fz + 0.0044), 12, COL_INK)
	var cal_node := _add_bnc_jack(root, "CAL_HOOK", Vector3(-0.153, 0.025, fz + 0.004), 0.68)
	snap_targets["CAL_1VPP"] = {"node": cal_node, "kind": "tip", "label": "KENWOOD CS-4125A CAL 1Vp-p (1 kHz)", "offset": Vector3(0.0, 0.001, 0.011)}
	_add_label_3d(root, "1Vp-p 1kHz", Vector3(-0.153, 0.015, fz + 0.0044), 9, COL_INK)

	_add_rotary_knob_3d(root, "trace_rotation", "TRACE ROTA", Vector3(-0.125, 0.026, fz + 0.0035), 0.0052, Color(0.22, 0.23, 0.25), -6.0, 6.0, 0.5, 0.0, [], interactables, false)
	_add_label_3d(root, "TRACE ROTA", Vector3(-0.125, 0.015, fz + 0.0044), 9, COL_INK)

	_add_rotary_knob_3d(root, "focus", "FOCUS", Vector3(-0.098, 0.024, fz + 0.004), 0.0076, COL_KNOB, 0.05, 1.0, 0.05, 0.88, [], interactables)
	_add_rotary_knob_3d(root, "intensity", "INTEN", Vector3(-0.072, 0.024, fz + 0.004), 0.0076, COL_KNOB, 0.05, 1.0, 0.05, 0.85, [], interactables)

	_add_label_3d(root, "GND", Vector3(-0.034, 0.035, fz + 0.0044), 11, COL_INK)
	_add_cyl(root, "GNDJack", 0.0055, 0.010, Vector3(-0.034, 0.023, fz + 0.004), Vector3(PI * 0.5, 0, 0), _mat(Color(0.14, 0.14, 0.16), 0.4, 0.2))

	# 5. TOP TRIGGER & MODE DECK (Cleanly spaced, zero overlap)
	_add_label_3d(root, "MODE", Vector3(0.006, 0.180, fz + 0.0044), 12, COL_INK)
	_add_slide_switch_3d(root, "trig_mode", "AUTO  NORM  FIX  TV-F  TV-L", Vector3(0.006, 0.167, fz + 0.004), ["AUTO", "NORM", "FIX", "TV-F", "TV-L"], 0, false, interactables)

	_add_label_3d(root, "X-Y", Vector3(0.068, 0.178, fz + 0.0044), 12, COL_INK)
	_add_push_button(root, "xy_mode", "X-Y Mode (ON / OFF)", Vector3(0.068, 0.167, fz + 0.004), interactables)

	_add_label_3d(root, "SOURCE", Vector3(0.132, 0.180, fz + 0.0044), 12, COL_INK)
	_add_slide_switch_3d(root, "trig_source", "VERT  CH1  CH2  LINE  EXT", Vector3(0.132, 0.167, fz + 0.004), ["VERT", "CH1", "CH2", "LINE", "EXT"], 1, false, interactables)

	_add_label_3d(root, "TRIGGER\nLEVEL", Vector3(0.188, 0.174, fz + 0.0044), 12, COL_INK)
	_add_label_3d(root, "-              +", Vector3(0.188, 0.161, fz + 0.0044), 13, COL_INK)
	_add_rotary_knob_3d(root, "trigger_level", "TRIGGER LEVEL", Vector3(0.188, 0.151, fz + 0.004), 0.0085, COL_KNOB, -5.0, 5.0, 0.1, 0.0, [], interactables, false)

	_add_label_3d(root, "VERT\nMODE", Vector3(-0.028, 0.146, fz + 0.0044), 11, COL_INK)
	_add_slide_switch_3d(root, "vert_mode", "CH1  ALT  CHOP  ADD  CH2", Vector3(0.012, 0.146, fz + 0.004), ["CH1", "ALT", "CHOP", "ADD", "CH2"], 1, false, interactables)

	_add_label_3d(root, "CH2 INVERT", Vector3(0.068, 0.156, fz + 0.0044), 11, COL_INK)
	_add_push_button(root, "ch2_invert", "CH2 INVERT (ON / OFF)", Vector3(0.068, 0.145, fz + 0.004), interactables)

	_add_label_3d(root, "SLOPE", Vector3(0.132, 0.156, fz + 0.0044), 11, COL_INK)
	_add_push_button(root, "trigger_slope", "SLOPE (+ / -)", Vector3(0.132, 0.145, fz + 0.004), interactables)

	# Panel divider rules
	var ink_mat := _mat(Color(0.28, 0.30, 0.32), 0.8, 0.0)
	_add_box(root, "DivH", Vector3(0.252, 0.0015, 0.001), Vector3(0.080, 0.135, fz + 0.0036), ink_mat)
	_add_box(root, "DivV1", Vector3(0.0015, 0.118, 0.001), Vector3(0.041, 0.072, fz + 0.0036), ink_mat)
	_add_box(root, "DivV2", Vector3(0.0015, 0.118, 0.001), Vector3(0.123, 0.072, fz + 0.0036), ink_mat)

	# 6. COLUMN 1: CH1 or Y (x = 0.000)
	var c1x := 0.000
	_add_box(root, "HdrCH1", Vector3(0.046, 0.006, 0.001), Vector3(c1x - 0.014, 0.128, fz + 0.0036), _mat(COL_SKY_BLUE, 0.42, 0.05))
	_add_label_3d(root, "CH1 or Y", Vector3(c1x - 0.014, 0.128, fz + 0.0045), 12, Color(0.98, 0.99, 1.0))

	_add_rotary_knob_3d(root, "vert_pos_div", "POSITION", Vector3(c1x, 0.111, fz + 0.004), 0.0068, COL_KNOB, -4.0, 4.0, 0.1, 1.2, [], interactables)
	_add_label_3d(root, "VARIABLE", Vector3(c1x, 0.1005, fz + 0.0044), 10, COL_INK)
	_add_label_3d(root, "VOLTS/DIV", Vector3(c1x, 0.0955, fz + 0.0044), 12, COL_INK)
	_add_volts_dial_with_numbers(root, Vector3(c1x, 0.0725, fz + 0.0036), 0.0210)
	_add_rotary_knob_3d(root, "volts_per_div", "CH1 VOLTS/DIV (Outer)", Vector3(c1x, 0.0725, fz + 0.0042), 0.0126, COL_KNOB, 0.0, 9.0, 1.0, 7.0, VOLTS_LABELS, interactables, false)
	_add_rotary_knob_3d(root, "ch1_var", "CH1 VARIABLE/CAL (Inner)", Vector3(c1x, 0.0725, fz + 0.0165), 0.0072, COL_KNOB_CAP, 0.40, 1.00, 0.02, 1.00, [], interactables, false)

	_add_slide_switch_3d(root, "coupling", "AC   GND   DC", Vector3(c1x, 0.0385, fz + 0.004), ["AC", "GND", "DC"], 2, false, interactables)
	var ch1_bnc_node := _add_bnc_jack(root, "CH1_INPUT_BNC", Vector3(c1x + 0.013, 0.020, fz + 0.004), 0.95)
	snap_targets["CH1"] = {"node": ch1_bnc_node, "kind": "bnc", "label": "KENWOOD CS-4125A CH1 INPUT", "offset": Vector3(0, 0, 0.012)}
	_add_label_3d(root, "CH1\nINPUT\n400V PK MAX", Vector3(c1x - 0.015, 0.020, fz + 0.0044), 11, COL_INK)

	# 7. COLUMN 2: CH2 or X (x = 0.082)
	var c2x := 0.082
	_add_box(root, "HdrCH2", Vector3(0.046, 0.006, 0.001), Vector3(c2x - 0.014, 0.128, fz + 0.0036), _mat(COL_SKY_BLUE, 0.42, 0.05))
	_add_label_3d(root, "CH2 or X", Vector3(c2x - 0.014, 0.128, fz + 0.0045), 12, Color(0.98, 0.99, 1.0))

	_add_rotary_knob_3d(root, "ch2_pos", "POSITION", Vector3(c2x, 0.111, fz + 0.004), 0.0068, COL_KNOB, -4.0, 4.0, 0.1, -1.5, [], interactables)
	_add_label_3d(root, "VARIABLE", Vector3(c2x, 0.1005, fz + 0.0044), 10, COL_INK)
	_add_label_3d(root, "VOLTS/DIV", Vector3(c2x, 0.0955, fz + 0.0044), 12, COL_INK)
	_add_volts_dial_with_numbers(root, Vector3(c2x, 0.0725, fz + 0.0036), 0.0210)
	_add_rotary_knob_3d(root, "ch2_volts", "CH2 VOLTS/DIV (Outer)", Vector3(c2x, 0.0725, fz + 0.0042), 0.0126, COL_KNOB, 0.0, 9.0, 1.0, 7.0, VOLTS_LABELS, interactables, false)
	_add_rotary_knob_3d(root, "ch2_var", "CH2 VARIABLE/CAL (Inner)", Vector3(c2x, 0.0725, fz + 0.0165), 0.0072, COL_KNOB_CAP, 0.40, 1.00, 0.02, 1.00, [], interactables, false)

	_add_slide_switch_3d(root, "ch2_coupling", "AC   GND   DC", Vector3(c2x, 0.0385, fz + 0.004), ["AC", "GND", "DC"], 2, false, interactables)
	var ch2_bnc_node := _add_bnc_jack(root, "CH2_INPUT_BNC", Vector3(c2x + 0.013, 0.020, fz + 0.004), 0.95)
	snap_targets["CH2"] = {"node": ch2_bnc_node, "kind": "bnc", "label": "KENWOOD CS-4125A CH2 INPUT", "offset": Vector3(0, 0, 0.012)}
	_add_label_3d(root, "CH2\nINPUT\n400V PK MAX", Vector3(c2x - 0.015, 0.020, fz + 0.0044), 11, COL_INK)

	# 8. COLUMN 3: HORIZONTAL & SWEEP TIME/DIV (x = 0.166)
	var c3x := 0.166
	_add_box(root, "HdrHoriz", Vector3(0.068, 0.006, 0.001), Vector3(c3x, 0.128, fz + 0.0036), _mat(COL_SKY_BLUE, 0.42, 0.05))
	_add_label_3d(root, "HORIZONTAL", Vector3(c3x, 0.128, fz + 0.0045), 12, Color(0.98, 0.99, 1.0))

	_add_rotary_knob_3d(root, "horiz_pos_div", "POSITION", Vector3(c3x - 0.018, 0.111, fz + 0.004), 0.0068, COL_KNOB, -5.0, 5.0, 0.1, 0.0, [], interactables)
	_add_rotary_knob_3d(root, "sweep_var", "VARIABLE", Vector3(c3x + 0.018, 0.111, fz + 0.004), 0.0068, COL_KNOB, 0.40, 1.00, 0.02, 1.00, [], interactables)
	_add_label_3d(root, "CAL", Vector3(c3x + 0.030, 0.102, fz + 0.0044), 10, COL_INK)

	_add_label_3d(root, "SWEEP TIME/DIV", Vector3(c3x, 0.0955, fz + 0.0044), 12, COL_INK)
	_add_time_dial_with_numbers(root, Vector3(c3x, 0.0715, fz + 0.0036), 0.0220)
	_add_rotary_knob_3d(root, "time_per_div", "SWEEP TIME/DIV", Vector3(c3x, 0.0715, fz + 0.0042), 0.0130, COL_KNOB, 0.0, 19.0, 1.0, 10.0, TIME_LABELS, interactables, false)

	_add_label_3d(root, "x10 MAG", Vector3(c3x - 0.018, 0.0455, fz + 0.0044), 11, COL_INK)
	_add_push_button(root, "x10_mag", "x10 MAG (ON / OFF)", Vector3(c3x - 0.018, 0.0365, fz + 0.004), interactables)
	_add_label_3d(root, "ON / OFF", Vector3(c3x + 0.011, 0.0365, fz + 0.0044), 10, COL_INK)

	_add_bnc_jack(root, "EXT_TRIG_BNC", Vector3(c3x + 0.016, 0.020, fz + 0.004), 0.90)
	_add_label_3d(root, "EXT TRIG\nINPUT\n42V PK MAX", Vector3(c3x - 0.015, 0.020, fz + 0.0044), 11, COL_INK)

	# 9. SIGLENT SDG1032X + SMOOTH P6100 PROBES + BREADBOARD + GW INSTEK PSU (Guarded against duplicates!)
	var existing_fg := parent.get_node_or_null("Siglent_SDG1032X")
	var fg := existing_fg as Node3D if existing_fg != null else Node3D.new()
	var fg_wf_lbl: Label3D = null
	var fg_freq_lbl: Label3D = null
	var fg_amp_lbl: Label3D = null
	if existing_fg == null:
		fg.name = "Siglent_SDG1032X"
		fg.position = Vector3(-0.42, 0.0, 0.11)
		fg.rotation = Vector3(0.0, 0.46, 0.0)
		parent.add_child(fg)

		_add_box(fg, "FGChassis", Vector3(0.26, 0.115, 0.28), Vector3(0.0, 0.062, 0.0), _mat(Color(0.76, 0.77, 0.79), 0.45, 0.2))
		var b_mat := _mat(Color(0.36, 0.38, 0.41), 0.75, 0.05)
		_add_box(fg, "BumperFront", Vector3(0.272, 0.125, 0.026), Vector3(0.0, 0.063, 0.132), b_mat)
		_add_box(fg, "BumperBack", Vector3(0.272, 0.125, 0.026), Vector3(0.0, 0.063, -0.132), b_mat)

		var fg_z := 0.145
		_add_box(fg, "FGFrontPanel", Vector3(0.252, 0.106, 0.004), Vector3(0.0, 0.063, fg_z), _mat(Color(0.24, 0.25, 0.27), 0.5, 0.25))
		_add_label_3d(fg, "SIGLENT", Vector3(-0.095, 0.106, fg_z + 0.003), 18, Color(0.95, 0.96, 0.98))
		_add_label_3d(fg, "SDG1032X  30MHz Arbitrary Waveform Generator", Vector3(0.025, 0.106, fg_z + 0.003), 13, Color(0.75, 0.80, 0.85))
		_add_box(fg, "LCDBezel", Vector3(0.112, 0.068, 0.004), Vector3(-0.062, 0.064, fg_z + 0.003), _mat(Color(0.10, 0.11, 0.13), 0.3, 0.1))
		var lcd_screen := _add_box(fg, "LCDScreen", Vector3(0.102, 0.058, 0.002), Vector3(-0.062, 0.064, fg_z + 0.005), _mat(Color(0.04, 0.12, 0.18), 0.15, 0.0))
		var lcd_mat: StandardMaterial3D = lcd_screen.material_override
		lcd_mat.emission_enabled = true
		lcd_mat.emission = Color(0.05, 0.16, 0.24)
		lcd_mat.emission_energy_multiplier = 1.1

		fg_wf_lbl = _add_label_3d(fg, "CH1: SINE  [ON]", Vector3(-0.062, 0.082, fg_z + 0.007), 16, Color(1.0, 0.85, 0.25))
		fg_freq_lbl = _add_label_3d(fg, "Freq: 1000 Hz", Vector3(-0.062, 0.065, fg_z + 0.007), 16, Color(0.35, 1.0, 0.78))
		fg_amp_lbl = _add_label_3d(fg, "Ampl: 4.00 Vpp", Vector3(-0.062, 0.048, fg_z + 0.007), 16, Color(0.45, 0.85, 1.0))

		_add_push_button(fg, "fg_waveform", "FG WAVEFORM", Vector3(0.016, 0.086, fg_z + 0.004), interactables)
		_add_label_3d(fg, "WAVE", Vector3(0.016, 0.097, fg_z + 0.003), 12, Color(0.9, 0.9, 0.92))
		_add_push_button(fg, "fg_sel_ch1", "SELECT FG CH1 (Yellow)", Vector3(0.056, 0.086, fg_z + 0.004), interactables)
		_add_label_3d(fg, "CH1", Vector3(0.056, 0.097, fg_z + 0.003), 12, Color(1.0, 0.85, 0.25))
		_add_push_button(fg, "fg_sel_ch2", "SELECT FG CH2 (Cyan)", Vector3(0.092, 0.086, fg_z + 0.004), interactables)
		_add_label_3d(fg, "CH2", Vector3(0.092, 0.097, fg_z + 0.003), 12, Color(0.45, 0.85, 1.0))

		_add_rotary_knob_3d(fg, "fg_frequency", "FG FREQ", Vector3(0.018, 0.056, fg_z + 0.003), 0.011, COL_KNOB, 100.0, 5000.0, 100.0, 1000.0, [], interactables)
		_add_rotary_knob_3d(fg, "fg_amplitude", "FG AMPL", Vector3(0.058, 0.056, fg_z + 0.003), 0.010, Color(0.20, 0.21, 0.22), 0.2, 8.0, 0.2, 2.0, [], interactables)
		_add_rotary_knob_3d(fg, "fg_offset", "FG OFFSET", Vector3(0.098, 0.056, fg_z + 0.003), 0.009, Color(0.20, 0.21, 0.22), -3.0, 3.0, 0.2, 0.0, [], interactables)

		_add_label_3d(fg, "CH1 OUT", Vector3(0.048, 0.036, fg_z + 0.003), 13, Color(1.0, 0.85, 0.25))
		var fg_ch1_node := _add_bnc_jack(fg, "FG_CH1_OUT", Vector3(0.048, 0.022, fg_z + 0.006), 0.90)
		snap_targets["FG_CH1"] = {"node": fg_ch1_node, "kind": "tip", "label": "Siglent SDG1032X CH1 OUT (50Ω)", "offset": Vector3(0, 0, 0.010)}

		_add_label_3d(fg, "CH2 OUT", Vector3(0.095, 0.036, fg_z + 0.003), 13, Color(0.45, 0.85, 1.0))
		var fg_ch2_node := _add_bnc_jack(fg, "FG_CH2_OUT", Vector3(0.095, 0.022, fg_z + 0.006), 0.90)
		snap_targets["FG_CH2"] = {"node": fg_ch2_node, "kind": "tip", "label": "Siglent SDG1032X CH2 OUT (+90°)", "offset": Vector3(0, 0, 0.010)}

	var probe1 := VP5231A3DBuilder._build_p6100_probe(parent, 1, "Probe 1 (Yellow)", Color(0.95, 0.80, 0.15, 1.0), interactables, true)
	var probe2 := VP5231A3DBuilder._build_p6100_probe(parent, 2, "Probe 2 (Red)", Color(0.90, 0.22, 0.20, 1.0), interactables, true)

	var bb_data := {} if parent.get_node_or_null("BreadboardRoot") != null else Breadboard3DBuilder.build_breadboard_on_bench(parent, snap_targets, interactables)
	var psu_data := {} if parent.get_node_or_null("GWInstek_GPS3030D") != null else Psu3DBuilder.build_gps3030d_on_bench(parent, bb_data.get("root", null), interactables)

	return {
		"root": root,
		"crt_material": crt_mat,
		"power_led_material": led_mat,
		"power_button_mesh": pwr_btn,
		"probe1": probe1,
		"probe2": probe2,
		"snap_targets": snap_targets,
		"fg_wf_lbl": fg_wf_lbl,
		"fg_freq_lbl": fg_freq_lbl,
		"fg_amp_lbl": fg_amp_lbl,
		"interactables": interactables,
		"breadboard": bb_data,
		"psu": psu_data
	}

static func _add_volts_dial_with_numbers(parent: Node3D, pos: Vector3, rad: float) -> void:
	_add_cyl(parent, "VoltsBlueDisc", rad, 0.0012, pos, Vector3(PI * 0.5, 0, 0), _mat(COL_SKY_BLUE, 0.42, 0.05))
	# Radial 1-2-5 VOLTS/DIV scale numbers printed around the blue disc (matching reference photo!)
	for i in range(VOLTS_DIAL_NUMS.size()):
		var frac := float(i) / float(VOLTS_DIAL_NUMS.size() - 1)
		var ang := lerpf(deg_to_rad(225.0), deg_to_rad(-45.0), frac)
		var r_txt := rad * 0.79
		var p := pos + Vector3(cos(ang) * r_txt, sin(ang) * r_txt, 0.0009)
		_add_label_3d(parent, VOLTS_DIAL_NUMS[i], p, 11, Color(0.98, 0.99, 1.0))
	_add_label_3d(parent, "mV", pos + Vector3(rad * 1.16, rad * 0.52, 0.0008), 12, Color(0.16, 0.40, 0.68))
	_add_label_3d(parent, "V", pos + Vector3(-rad * 1.16, -rad * 0.52, 0.0008), 12, Color(0.16, 0.40, 0.68))
	_add_label_3d(parent, "CAL", pos + Vector3(rad * 0.95, -rad * 0.95, 0.0008), 11, Color(0.16, 0.40, 0.68))
	_add_label_3d(parent, "BAL", pos + Vector3(rad * 1.28, 0.012, 0.0008), 11, COL_INK)
	_add_cyl(parent, "BalTrimmer", 0.0032, 0.002, pos + Vector3(rad * 1.28, 0.005, 0.0006), Vector3(PI * 0.5, 0, 0), _mat(Color(0.16, 0.17, 0.19), 0.5, 0.2))

static func _add_time_dial_with_numbers(parent: Node3D, pos: Vector3, rad: float) -> void:
	_add_cyl(parent, "TimeBlueDisc", rad, 0.0012, pos, Vector3(PI * 0.5, 0, 0), _mat(COL_SKY_BLUE, 0.42, 0.05))
	# Radial 1-2-5 SWEEP TIME/DIV scale numbers printed around the blue disc
	for i in range(TIME_DIAL_NUMS.size()):
		var frac := float(i) / float(TIME_DIAL_NUMS.size() - 1)
		var ang := lerpf(deg_to_rad(245.0), deg_to_rad(-65.0), frac)
		var r_txt := rad * 0.80
		var p := pos + Vector3(cos(ang) * r_txt, sin(ang) * r_txt, 0.0009)
		_add_label_3d(parent, TIME_DIAL_NUMS[i], p, 10, Color(0.98, 0.99, 1.0))
	_add_label_3d(parent, "ms", pos + Vector3(-rad * 1.15, rad * 0.50, 0.0008), 10, Color(0.20, 0.45, 0.72))
	_add_label_3d(parent, "µs", pos + Vector3(rad * 1.15, 0.0, 0.0008), 10, Color(0.20, 0.45, 0.72))
	_add_label_3d(parent, "s", pos + Vector3(-rad * 1.15, -rad * 0.50, 0.0008), 10, Color(0.20, 0.45, 0.72))

static func _add_rotary_knob_3d(parent: Node3D, param_id: String, title: String, pos: Vector3, radius: float, cap_color: Color, min_v: float, max_v: float, step_v: float, init_v: float, labels: Array, interactables: Array[Dictionary], show_lbl := true) -> Node3D:
	var holder := Node3D.new()
	holder.name = "Knob_" + param_id
	holder.position = pos
	parent.add_child(holder)

	if show_lbl and title != "":
		var is_fg := param_id.begins_with("fg_")
		_add_label_3d(holder, title, Vector3(0.0, radius + 0.0050, 0.001), 10, Color(0.92, 0.94, 0.98) if is_fg else COL_INK)

	var rotor := Node3D.new()
	rotor.name = "Rotor"
	rotor.position = Vector3(0, 0, 0.001)
	holder.add_child(rotor)

	var h := 0.011
	_add_cyl(rotor, "Body", radius, h, Vector3(0, 0, h * 0.5), Vector3(PI * 0.5, 0, 0), _mat(cap_color, 0.42, 0.08))
	_add_cyl(rotor, "Cap", radius * 0.70, 0.0015, Vector3(0, 0, h + 0.0005), Vector3(PI * 0.5, 0, 0), _mat(cap_color.darkened(0.08), 0.38, 0.10))
	_add_box(rotor, "Pointer", Vector3(0.0015, radius * 0.80, 0.0018), Vector3(0.0, radius * 0.40, h + 0.0010), _mat(COL_INK, 0.3, 0.0))

	var norm := clampf((init_v - min_v) / maxf(max_v - min_v, 1e-6), 0.0, 1.0)
	rotor.rotation.z = lerpf(deg_to_rad(135.0), deg_to_rad(-135.0), norm)

	var focus_n := Node3D.new()
	focus_n.position = Vector3(0, 0, h * 0.65)
	rotor.add_child(focus_n)

	interactables.append({
		"type": "knob",
		"param_id": param_id,
		"title": title,
		"rotor": rotor,
		"focus_node": focus_n,
		"hit_radius": maxf(radius * 1.15, 0.0085),
		"ring_radius": maxf(radius * 1.25, 0.0095),
		"min": min_v,
		"max": max_v,
		"step": step_v,
		"value": init_v,
		"labels": labels
	})
	return rotor

static func _add_slide_switch_3d(parent: Node3D, param_id: String, title: String, pos: Vector3, options: Array, init_idx: int, vertical: bool, interactables: Array[Dictionary]) -> Node3D:
	var holder := Node3D.new()
	holder.name = "Switch_" + param_id
	holder.position = pos
	parent.add_child(holder)

	_add_label_3d(holder, title, Vector3(0.0, 0.0096, 0.001), 11, COL_INK)
	var sw := 0.044 if options.size() >= 5 else 0.026
	_add_box(holder, "Slot", Vector3(sw, 0.0055, 0.002), Vector3(0, 0, 0.001), _mat(Color(0.14, 0.14, 0.14), 0.8, 0.1))
	var nub := _add_box(holder, "Actuator", Vector3(0.0068, 0.0076, 0.0078), Vector3(0, 0, 0.004), _mat(COL_KNOB, 0.4, 0.1))

	var meta := {
		"type": "switch",
		"param_id": param_id,
		"title": title,
		"actuator": nub,
		"focus_node": nub,
		"hit_radius": 0.013,
		"ring_radius": 0.012,
		"options": options,
		"index": init_idx,
		"vertical": vertical,
		"slot_w": sw
	}
	VP5231A3DBuilder.update_switch_visual(meta)
	interactables.append(meta)
	return nub

static func _add_push_button(parent: Node3D, param_id: String, title: String, pos: Vector3, interactables: Array[Dictionary]) -> MeshInstance3D:
	var holder := Node3D.new()
	holder.position = pos
	parent.add_child(holder)
	_add_box(holder, "Bezel", Vector3(0.014, 0.0095, 0.002), Vector3(0, 0, 0.001), _mat(Color(0.20, 0.21, 0.23), 0.6, 0.1))
	var cap := _add_box(holder, "ButtonCap", Vector3(0.011, 0.0072, 0.007), Vector3(0, 0, 0.0035), _mat(COL_KNOB, 0.45, 0.1))
	interactables.append({
		"type": "button",
		"param_id": param_id,
		"title": title,
		"cap": cap,
		"focus_node": cap,
		"hit_radius": 0.011,
		"ring_radius": 0.010
	})
	return cap

static func _add_bnc_jack(parent: Node3D, jack_name: String, pos: Vector3, scale_f := 1.0) -> Node3D:
	var holder := Node3D.new()
	holder.name = jack_name
	holder.position = pos
	parent.add_child(holder)
	var metal_mat := _mat(COL_METAL_BNC, 0.25, 0.85)
	var insulator_mat := _mat(Color(0.92, 0.92, 0.90), 0.35, 0.0)
	_add_cyl(holder, "Flange", 0.0075 * scale_f, 0.003 * scale_f, Vector3(0, 0, 0.0015), Vector3(PI * 0.5, 0, 0), metal_mat)
	_add_cyl(holder, "Barrel", 0.0052 * scale_f, 0.012 * scale_f, Vector3(0, 0, 0.007 * scale_f), Vector3(PI * 0.5, 0, 0), metal_mat)
	_add_cyl(holder, "Dielectric", 0.0032 * scale_f, 0.0125 * scale_f, Vector3(0, 0, 0.0072 * scale_f), Vector3(PI * 0.5, 0, 0), insulator_mat)
	return holder

static func _add_box(parent: Node3D, node_name: String, sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

static func _add_cyl(parent: Node3D, node_name: String, r: float, h: float, pos: Vector3, rot: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 24
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _add_label_3d(parent: Node3D, text: String, pos: Vector3, px_size: int, col: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.pixel_size = 0.00027
	l.font_size = px_size
	l.outline_size = 1
	l.outline_modulate = Color(0.92, 0.92, 0.90, 0.65)
	l.modulate = col
	l.no_depth_test = false
	l.shaded = false
	l.position = pos
	parent.add_child(l)
	return l

static func _mat(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m
